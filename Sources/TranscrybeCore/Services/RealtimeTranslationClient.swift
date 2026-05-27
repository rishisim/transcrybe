import Foundation

public actor RealtimeTranslationClient {
    private let endpoint = URL(string: "wss://api.openai.com/v1/realtime/translations?model=gpt-realtime-translate")!
    private var socket: URLSessionWebSocketTask?
    private var receiveTask: Task<Void, Never>?
    private var onEvent: (@Sendable (RealtimeTranslationEvent) -> Void)?

    public init() {}

    public func connect(
        apiKey: String,
        targetLanguage: String,
        onEvent: @escaping @Sendable (RealtimeTranslationEvent) -> Void
    ) async throws {
        disconnect()

        guard TargetLanguage.isSupported(targetLanguage) else {
            throw RealtimeTranslationClientError.unsupportedLanguage(targetLanguage)
        }

        var request = URLRequest(url: endpoint)
        request.setValue("Bearer \(apiKey)", forHTTPHeaderField: "Authorization")
        request.setValue("transcrybe-local-macos", forHTTPHeaderField: "OpenAI-Safety-Identifier")

        let task = URLSession.shared.webSocketTask(with: request)
        socket = task
        self.onEvent = onEvent
        task.resume()

        receiveTask = Task { [weak self] in
            await self?.receiveLoop()
        }

        try await sendJSON([
            "type": "session.update",
            "session": [
                "audio": [
                    "input": [
                        "transcription": [
                            "model": "gpt-realtime-whisper",
                        ],
                        "noise_reduction": [
                            "type": "near_field",
                        ],
                    ],
                    "output": [
                        "language": targetLanguage,
                    ],
                ],
            ],
        ])
    }

    public func sendAudio(_ pcm16Data: Data) async {
        guard !pcm16Data.isEmpty else {
            return
        }

        do {
            try await sendJSON([
                "type": "session.input_audio_buffer.append",
                "audio": pcm16Data.base64EncodedString(),
            ])
        } catch {
            onEvent?(.error(error.localizedDescription))
        }
    }

    public func disconnect() {
        receiveTask?.cancel()
        receiveTask = nil
        socket?.cancel(with: .goingAway, reason: nil)
        socket = nil
        onEvent = nil
    }

    private func receiveLoop() async {
        while !Task.isCancelled {
            guard let socket else {
                return
            }

            do {
                let message = try await socket.receive()
                switch message {
                case .string(let text):
                    if let event = RealtimeEventParser.parse(text) {
                        onEvent?(event)
                    }
                case .data(let data):
                    if let text = String(data: data, encoding: .utf8),
                       let event = RealtimeEventParser.parse(text) {
                        onEvent?(event)
                    }
                @unknown default:
                    break
                }
            } catch {
                if !Task.isCancelled {
                    onEvent?(.error(error.localizedDescription))
                }
                return
            }
        }
    }

    private func sendJSON(_ object: [String: Any]) async throws {
        let data = try JSONSerialization.data(withJSONObject: object)
        guard let text = String(data: data, encoding: .utf8) else {
            throw RealtimeTranslationClientError.invalidJSON
        }
        try await socket?.send(.string(text))
    }
}

public enum RealtimeTranslationClientError: LocalizedError, Equatable, Sendable {
    case invalidJSON
    case unsupportedLanguage(String)

    public var errorDescription: String? {
        switch self {
        case .invalidJSON:
            "Could not encode the Realtime Translation event."
        case .unsupportedLanguage(let code):
            "Unsupported target language '\(code)'."
        }
    }
}

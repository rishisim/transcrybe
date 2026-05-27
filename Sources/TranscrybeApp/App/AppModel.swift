import Foundation
import TranscrybeCore

@MainActor
final class AppModel: ObservableObject {
    @Published var apiKeyInput = ""
    @Published var hasSavedAPIKey = false
    @Published var selectedLanguageCode = "en"
    @Published var status: TranslationStatus = .idle
    @Published var subtitleText = ""
    @Published var sourceTranscript = ""
    @Published var message = ""

    let keychain = KeychainStore()
    private let overlayWindow = OverlayWindowController()
    private var translator: RealtimeTranslationClient?
    private var captureService: SystemAudioCaptureService?
    private var clearSubtitleTask: Task<Void, Never>?

    init() {
        refreshSavedKeyState()
    }

    func refreshSavedKeyState() {
        hasSavedAPIKey = ((try? keychain.loadAPIKey()) ?? nil) != nil
    }

    func saveAPIKey() {
        do {
            try keychain.saveAPIKey(apiKeyInput)
            apiKeyInput = ""
            hasSavedAPIKey = true
            message = "API key saved in Keychain."
        } catch {
            message = error.localizedDescription
        }
    }

    func clearAPIKey() {
        do {
            try keychain.deleteAPIKey()
            hasSavedAPIKey = false
            message = "API key removed from Keychain."
        } catch {
            message = error.localizedDescription
        }
    }

    func startTranslation() {
        Task {
            await startTranslationAsync()
        }
    }

    func stopTranslation() {
        Task {
            await stopTranslationAsync()
        }
    }

    private func startTranslationAsync() async {
        do {
            let apiKey = try loadAPIKey()
            let language = selectedLanguageCode
            status = .starting
            subtitleText = ""
            sourceTranscript = ""
            message = ""
            overlayWindow.show(model: self)

            let translator = RealtimeTranslationClient()
            self.translator = translator
            try await translator.connect(apiKey: apiKey, targetLanguage: language) { [weak self] event in
                Task { @MainActor in
                    self?.handle(event)
                }
            }

            let captureService = SystemAudioCaptureService()
            self.captureService = captureService
            let source = try await captureService.start(
                onAudio: { data in
                    Task {
                        await translator.sendAudio(data)
                    }
                },
                onError: { [weak self] error in
                    Task { @MainActor in
                        self?.status = .failed(error)
                    }
                }
            )

            status = .listening(source: source)
            message = "Streaming \(source) audio to GPT Realtime Translate."
        } catch {
            status = .failed(error.localizedDescription)
            await stopTranslationAsync(keepMessage: true)
        }
    }

    private func stopTranslationAsync(keepMessage: Bool = false) async {
        clearSubtitleTask?.cancel()
        clearSubtitleTask = nil
        captureService?.stop()
        captureService = nil
        await translator?.disconnect()
        translator = nil
        if !keepMessage {
            status = .stopped
            message = "Translation stopped."
            subtitleText = ""
            overlayWindow.hide()
        } else if case .failed = status {
            overlayWindow.show(model: self)
        }
    }

    private func loadAPIKey() throws -> String {
        guard let apiKey = try keychain.loadAPIKey(), !apiKey.isEmpty else {
            throw AppModelError.missingAPIKey
        }
        return apiKey
    }

    private func handle(_ event: RealtimeTranslationEvent) {
        switch event {
        case .connected:
            message = "Realtime Translation connected."
        case .inputTranscriptDelta(let delta):
            sourceTranscript += delta
        case .outputTranscriptDelta(let delta):
            clearSubtitleTask?.cancel()
            subtitleText += delta
        case .outputTranscriptDone(let transcript):
            if let transcript, !transcript.isEmpty {
                subtitleText = transcript
            }
            scheduleSubtitleClear()
        case .error(let error):
            status = .failed(error)
            overlayWindow.show(model: self)
        }
    }

    private func scheduleSubtitleClear() {
        clearSubtitleTask?.cancel()
        clearSubtitleTask = Task { [weak self] in
            try? await Task.sleep(for: .seconds(7))
            await MainActor.run {
                self?.subtitleText = ""
            }
        }
    }
}

enum AppModelError: LocalizedError {
    case missingAPIKey

    var errorDescription: String? {
        switch self {
        case .missingAPIKey:
            "Save your OpenAI API key before starting translation."
        }
    }
}

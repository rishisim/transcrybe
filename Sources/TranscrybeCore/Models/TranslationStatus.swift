import Foundation

public enum TranslationStatus: Equatable, Sendable {
    case idle
    case starting
    case listening(source: String)
    case stopped
    case failed(String)

    public var title: String {
        switch self {
        case .idle:
            "Ready"
        case .starting:
            "Starting"
        case .listening:
            "Listening"
        case .stopped:
            "Stopped"
        case .failed:
            "Needs Attention"
        }
    }

    public var detail: String {
        switch self {
        case .idle:
            "Choose a target language, then start native audio capture."
        case .starting:
            "Connecting to Realtime Translation and preparing macOS audio capture."
        case .listening(let source):
            "Capturing audio from \(source) and rendering translated subtitles."
        case .stopped:
            "Translation is stopped."
        case .failed(let message):
            message
        }
    }
}

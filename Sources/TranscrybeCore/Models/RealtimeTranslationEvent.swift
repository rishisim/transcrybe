import Foundation

public enum RealtimeTranslationEvent: Equatable, Sendable {
    case connected
    case inputTranscriptDelta(String)
    case outputTranscriptDelta(String)
    case outputTranscriptDone(String?)
    case error(String)
}

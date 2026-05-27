import Foundation

public enum RealtimeEventParser {
    public static func parse(_ text: String) -> RealtimeTranslationEvent? {
        guard let data = text.data(using: .utf8),
              let object = try? JSONSerialization.jsonObject(with: data) as? [String: Any],
              let type = object["type"] as? String
        else {
            return nil
        }

        if type == "session.created" {
            return .connected
        }

        if type.contains("error") {
            return .error(errorMessage(from: object) ?? "Realtime Translation returned an error.")
        }

        if type == "session.input_transcript.delta",
           let delta = object["delta"] as? String {
            return .inputTranscriptDelta(delta)
        }

        if type == "session.output_transcript.delta",
           let delta = object["delta"] as? String {
            return .outputTranscriptDelta(delta)
        }

        if type == "session.output_transcript.done" {
            return .outputTranscriptDone(object["transcript"] as? String ?? object["text"] as? String)
        }

        return nil
    }

    private static func errorMessage(from object: [String: Any]) -> String? {
        if let message = object["message"] as? String {
            return message
        }
        if let error = object["error"] as? [String: Any] {
            return error["message"] as? String
        }
        return nil
    }
}

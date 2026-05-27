import Foundation

public struct TargetLanguage: Identifiable, Equatable, Hashable, Sendable {
    public let code: String
    public let name: String

    public var id: String { code }

    public init(code: String, name: String) {
        self.code = code
        self.name = name
    }

    public static let supported: [TargetLanguage] = [
        TargetLanguage(code: "en", name: "English"),
        TargetLanguage(code: "es", name: "Spanish"),
        TargetLanguage(code: "pt", name: "Portuguese"),
        TargetLanguage(code: "fr", name: "French"),
        TargetLanguage(code: "ja", name: "Japanese"),
        TargetLanguage(code: "ru", name: "Russian"),
        TargetLanguage(code: "zh", name: "Chinese"),
        TargetLanguage(code: "de", name: "German"),
        TargetLanguage(code: "ko", name: "Korean"),
        TargetLanguage(code: "hi", name: "Hindi"),
        TargetLanguage(code: "id", name: "Indonesian"),
        TargetLanguage(code: "vi", name: "Vietnamese"),
        TargetLanguage(code: "it", name: "Italian"),
    ]

    public static func named(_ code: String) -> TargetLanguage? {
        supported.first { $0.code == code }
    }

    public static func isSupported(_ code: String) -> Bool {
        named(code) != nil
    }
}

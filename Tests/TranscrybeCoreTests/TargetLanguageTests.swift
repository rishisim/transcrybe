import Testing
@testable import TranscrybeCore

@Test func realtimeTranslateOutputLanguagesAreValidated() {
    #expect(TargetLanguage.isSupported("en"))
    #expect(TargetLanguage.isSupported("es"))
    #expect(TargetLanguage.isSupported("vi"))
    #expect(!TargetLanguage.isSupported("ar"))
    #expect(TargetLanguage.supported.count == 13)
}

@Test func realtimeEventParserReadsTranscriptDeltas() {
    let event = RealtimeEventParser.parse(#"{"type":"session.output_transcript.delta","delta":"hola"}"#)
    #expect(event == .outputTranscriptDelta("hola"))
}

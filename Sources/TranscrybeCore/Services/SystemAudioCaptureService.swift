import CoreMedia
import Foundation
@preconcurrency import ScreenCaptureKit

public final class SystemAudioCaptureService: NSObject, SCStreamOutput, SCStreamDelegate, @unchecked Sendable {
    private let queue = DispatchQueue(label: "com.rishisim.Transcrybe.SystemAudioCapture")
    private var stream: SCStream?
    private var onAudio: (@Sendable (Data) -> Void)?
    private var onError: (@Sendable (String) -> Void)?

    public private(set) var sourceName = "system audio"

    public override init() {
        super.init()
    }

    public func start(
        preferredBundleIDs: [String] = ["com.google.Chrome", "com.google.Chrome.canary"],
        onAudio: @escaping @Sendable (Data) -> Void,
        onError: @escaping @Sendable (String) -> Void
    ) async throws -> String {
        stop()

        self.onAudio = onAudio
        self.onError = onError

        let content = try await SCShareableContent.current
        guard let display = content.displays.first else {
            throw SystemAudioCaptureError.noDisplay
        }

        let preferredApplication = content.applications.first { app in
            preferredBundleIDs.contains(app.bundleIdentifier)
        }

        let filter: SCContentFilter
        if let preferredApplication {
            sourceName = preferredApplication.applicationName
            filter = SCContentFilter(display: display, including: [preferredApplication], exceptingWindows: [])
        } else {
            sourceName = "system audio"
            filter = SCContentFilter(display: display, excludingApplications: [], exceptingWindows: [])
        }

        let configuration = SCStreamConfiguration()
        configuration.width = 2
        configuration.height = 2
        configuration.minimumFrameInterval = CMTime(value: 1, timescale: 2)
        configuration.showsCursor = false
        configuration.capturesAudio = true
        configuration.sampleRate = 24_000
        configuration.channelCount = 1
        configuration.excludesCurrentProcessAudio = true

        let stream = SCStream(filter: filter, configuration: configuration, delegate: self)
        try stream.addStreamOutput(self, type: .audio, sampleHandlerQueue: queue)
        try await stream.startCapture()

        self.stream = stream
        return sourceName
    }

    public func stop() {
        guard let stream else {
            return
        }

        self.stream = nil
        Task {
            try? await stream.stopCapture()
        }
    }

    public func stream(
        _ stream: SCStream,
        didOutputSampleBuffer sampleBuffer: CMSampleBuffer,
        of type: SCStreamOutputType
    ) {
        guard type == .audio,
              let data = PCM16AudioConverter.makePCM16Data(from: sampleBuffer)
        else {
            return
        }

        onAudio?(data)
    }

    public func stream(_ stream: SCStream, didStopWithError error: Error) {
        onError?(error.localizedDescription)
    }
}

public enum SystemAudioCaptureError: LocalizedError, Sendable {
    case noDisplay

    public var errorDescription: String? {
        switch self {
        case .noDisplay:
            "No display is available for ScreenCaptureKit audio capture."
        }
    }
}

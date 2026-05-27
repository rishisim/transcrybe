import SwiftUI
import TranscrybeCore

struct SubtitleOverlayView: View {
    @ObservedObject var model: AppModel

    var body: some View {
        VStack(spacing: 8) {
            if showsStatus {
                Text(statusText)
                    .font(.caption.weight(.semibold))
                    .foregroundStyle(.white.opacity(0.88))
                    .padding(.horizontal, 10)
                    .padding(.vertical, 5)
                    .background(statusColor.opacity(0.78), in: RoundedRectangle(cornerRadius: 6, style: .continuous))
            }

            if !model.subtitleText.isEmpty {
                Text(model.subtitleText)
                    .font(.system(size: 32, weight: .bold, design: .default))
                    .multilineTextAlignment(.center)
                    .lineLimit(3)
                    .minimumScaleFactor(0.62)
                    .foregroundStyle(.white)
                    .padding(.horizontal, 18)
                    .padding(.vertical, 12)
                    .background(.black.opacity(0.78), in: RoundedRectangle(cornerRadius: 8, style: .continuous))
                    .shadow(color: .black.opacity(0.65), radius: 8, y: 2)
            }
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .center)
        .padding(10)
    }

    private var showsStatus: Bool {
        switch model.status {
        case .starting, .listening, .failed:
            true
        case .idle, .stopped:
            false
        }
    }

    private var statusText: String {
        switch model.status {
        case .listening(let source):
            "Transcrybe listening to \(source)"
        case .starting:
            "Transcrybe starting"
        case .failed(let message):
            message
        case .idle:
            "Transcrybe ready"
        case .stopped:
            "Transcrybe stopped"
        }
    }

    private var statusColor: Color {
        switch model.status {
        case .failed:
            .red
        case .listening:
            .green
        case .starting:
            .blue
        default:
            .black
        }
    }
}

import SwiftUI
import TranscrybeCore

struct ContentView: View {
    @ObservedObject var model: AppModel

    var body: some View {
        NavigationSplitView {
            List {
                Label("Setup", systemImage: "key")
                Label("Capture", systemImage: "waveform")
                Label("Runtime", systemImage: "waveform")
            }
            .listStyle(.sidebar)
            .frame(minWidth: 170)
        } detail: {
            ScrollView {
                VStack(alignment: .leading, spacing: 22) {
                    header
                    keySection
                    chromeSection
                    runtimeSection
                    researchSection
                }
                .padding(28)
                .frame(maxWidth: 760, alignment: .leading)
            }
        }
    }

    private var header: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("Transcrybe")
                .font(.largeTitle.weight(.semibold))
            Text("A lightweight native macOS app for live YouTube subtitle translation. No Chrome extension required.")
                .font(.body)
                .foregroundStyle(.secondary)
        }
    }

    private var keySection: some View {
        GroupBox {
            VStack(alignment: .leading, spacing: 12) {
                HStack {
                    Label(model.hasSavedAPIKey ? "OpenAI API key saved" : "OpenAI API key needed", systemImage: model.hasSavedAPIKey ? "checkmark.seal.fill" : "exclamationmark.triangle")
                        .foregroundStyle(model.hasSavedAPIKey ? .green : .orange)
                    Spacer()
                    Button(role: .destructive) {
                        model.clearAPIKey()
                    } label: {
                        Label("Clear", systemImage: "trash")
                    }
                    .disabled(!model.hasSavedAPIKey)
                }

                SecureField("sk-...", text: $model.apiKeyInput)
                    .textFieldStyle(.roundedBorder)

                HStack {
                    Button {
                        model.saveAPIKey()
                    } label: {
                        Label("Save Key", systemImage: "key.fill")
                    }
                    .buttonStyle(.borderedProminent)
                    .disabled(model.apiKeyInput.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty)

                    Text("Stored locally in Keychain and used directly from this Mac app.")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                }
            }
            .padding(4)
        } label: {
            Text("Credentials")
        }
    }

    private var chromeSection: some View {
        GroupBox {
            VStack(alignment: .leading, spacing: 12) {
                Text("Transcrybe uses ScreenCaptureKit to capture Chrome's audio output and a floating overlay window for subtitles. On first run, macOS will ask for Screen & System Audio Recording permission.")
                    .foregroundStyle(.secondary)

                Picker("Translate to", selection: $model.selectedLanguageCode) {
                    ForEach(TargetLanguage.supported) { language in
                        Text(language.name).tag(language.code)
                    }
                }
                .pickerStyle(.menu)

                Text("Tip: keep Chrome playing the YouTube video normally; the overlay floats above full-screen spaces.")
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }
            .padding(4)
        } label: {
            Text("Native Capture")
        }
    }

    private var runtimeSection: some View {
        GroupBox {
            VStack(alignment: .leading, spacing: 12) {
                HStack {
                    Label(model.status.title, systemImage: statusIcon)
                        .foregroundStyle(statusColor)
                    Spacer()
                    Button {
                        model.startTranslation()
                    } label: {
                        Label("Start", systemImage: "play.fill")
                    }
                    .disabled(!model.hasSavedAPIKey)

                    Button {
                        model.stopTranslation()
                    } label: {
                        Label("Stop", systemImage: "stop.fill")
                    }
                }

                Text(model.status.detail)
                    .foregroundStyle(.secondary)

                if !model.message.isEmpty {
                    Text(model.message)
                        .font(.callout)
                }

                if !model.sourceTranscript.isEmpty {
                    VStack(alignment: .leading, spacing: 6) {
                        Text("Source transcript")
                            .font(.caption.weight(.semibold))
                            .foregroundStyle(.secondary)
                        Text(model.sourceTranscript)
                            .lineLimit(3)
                            .textSelection(.enabled)
                    }
                }
            }
            .padding(4)
        } label: {
            Text("Translation")
        }
    }

    private var researchSection: some View {
        GroupBox {
            VStack(alignment: .leading, spacing: 8) {
                Text("Product call")
                    .font(.headline)
                Text("The no-extension design is a native capture path: ScreenCaptureKit audio in, GPT Realtime Translate over WebSocket, floating subtitles out. It is a little more platform-specific than a browser extension, but it keeps Chrome clean and works beyond YouTube once permissions are granted.")
                    .foregroundStyle(.secondary)
            }
            .padding(4)
        } label: {
            Text("Architecture")
        }
    }

    private var statusIcon: String {
        switch model.status {
        case .listening:
            "checkmark.circle.fill"
        case .starting:
            "clock"
        case .failed:
            "xmark.octagon.fill"
        case .idle:
            "circle"
        case .stopped:
            "pause.circle"
        }
    }

    private var statusColor: Color {
        switch model.status {
        case .listening:
            .green
        case .starting:
            .blue
        case .failed:
            .red
        case .idle:
            .secondary
        case .stopped:
            .secondary
        }
    }
}

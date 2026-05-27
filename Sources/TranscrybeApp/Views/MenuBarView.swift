import AppKit
import SwiftUI
import TranscrybeCore

struct MenuBarView: View {
    @ObservedObject var model: AppModel
    @Environment(\.openWindow) private var openWindow

    var body: some View {
        VStack {
            Text(model.status.title)
                .font(.headline)

            Text(model.status.detail)
                .font(.caption)
                .foregroundStyle(.secondary)
                .lineLimit(2)

            Divider()

            Picker("Translate to", selection: $model.selectedLanguageCode) {
                ForEach(TargetLanguage.supported) { language in
                    Text(language.name).tag(language.code)
                }
            }

            Divider()

            Button("Start") {
                model.startTranslation()
            }
            .disabled(!model.hasSavedAPIKey)

            Button("Stop") {
                model.stopTranslation()
            }

            Divider()

            Button("Settings...") {
                openWindow(id: "settings")
                NSApp.activate(ignoringOtherApps: true)
            }

            Button("Quit") {
                NSApp.terminate(nil)
            }
        }
        .padding(6)
    }
}

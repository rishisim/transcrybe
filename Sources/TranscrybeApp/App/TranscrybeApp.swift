import SwiftUI

@main
struct TranscrybeApp: App {
    @NSApplicationDelegateAdaptor(AppDelegate.self) private var appDelegate
    @StateObject private var model = AppModel()

    var body: some Scene {
        MenuBarExtra("Transcrybe", systemImage: "captions.bubble") {
            MenuBarView(model: model)
        }

        Window("Transcrybe", id: "settings") {
            ContentView(model: model)
                .frame(minWidth: 720, minHeight: 560)
        }
        .commands {
            CommandGroup(replacing: .newItem) {}
        }
    }
}

import AppKit
import SwiftUI

@MainActor
final class OverlayWindowController {
    private var window: NSWindow?

    func show(model: AppModel) {
        if let window {
            window.orderFrontRegardless()
            return
        }

        let screenFrame = NSScreen.main?.visibleFrame ?? NSRect(x: 0, y: 0, width: 1200, height: 800)
        let width = min(screenFrame.width * 0.86, 980)
        let frame = NSRect(
            x: screenFrame.midX - width / 2,
            y: screenFrame.minY + max(64, screenFrame.height * 0.09),
            width: width,
            height: 170
        )

        let window = NSWindow(
            contentRect: frame,
            styleMask: [.borderless],
            backing: .buffered,
            defer: false
        )
        window.isOpaque = false
        window.backgroundColor = .clear
        window.level = .floating
        window.collectionBehavior = [.canJoinAllSpaces, .fullScreenAuxiliary, .stationary]
        window.ignoresMouseEvents = true
        window.hasShadow = false
        window.contentView = NSHostingView(rootView: SubtitleOverlayView(model: model))
        window.orderFrontRegardless()

        self.window = window
    }

    func hide() {
        window?.orderOut(nil)
    }
}

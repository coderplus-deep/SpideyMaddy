import SwiftUI

@MainActor
final class OverlayController {
    static let shared = OverlayController()
    private var queue: [Reminder] = []
    private var window: NSWindow?

    func show(_ reminder: Reminder) {
        queue.append(reminder)
        presentNext()
    }

    private func presentNext() {
        guard window == nil, !queue.isEmpty else { return }
        guard let screen = NSScreen.main else {
            DispatchQueue.main.asyncAfter(deadline: .now() + 2) { self.presentNext() }
            return
        }
        let panel = NSPanel(contentRect: screen.visibleFrame, styleMask: [.borderless, .nonactivatingPanel],
                            backing: .buffered, defer: false)
        panel.level = .floating
        panel.hidesOnDeactivate = false
        panel.backgroundColor = .clear
        panel.isOpaque = false
        panel.hasShadow = false
        panel.ignoresMouseEvents = true
        panel.collectionBehavior = [.canJoinAllSpaces, .stationary, .fullScreenAuxiliary]
        panel.contentView = NSHostingView(rootView: HeroOverlay(item: queue.removeFirst()) { [weak self] in
            self?.window?.orderOut(nil)
            self?.window = nil
            self?.presentNext()
        })
        window = panel
        panel.orderFrontRegardless()
    }
}

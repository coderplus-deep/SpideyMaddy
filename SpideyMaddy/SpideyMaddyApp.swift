import SwiftUI

@main
struct SpideyMaddyApp: App {
    @NSApplicationDelegateAdaptor(AppDelegate.self) private var delegate

    var body: some Scene {
        MenuBarExtra("SpideyMaddy", systemImage: "bolt.circle.fill") {
            ContentView(store: delegate.store)
        }
        .menuBarExtraStyle(.window)
    }

}

final class AppDelegate: NSObject, NSApplicationDelegate {
    lazy var store = ReminderStore { OverlayController.shared.show($0) }

    func applicationDidFinishLaunching(_ notification: Notification) {
        NSWorkspace.shared.notificationCenter.addObserver(
            self, selector: #selector(refresh), name: NSWorkspace.didWakeNotification, object: nil)
        NotificationCenter.default.addObserver(
            self, selector: #selector(refresh), name: .NSSystemClockDidChange, object: nil)
        refresh()
    }

    @objc private func refresh() { store.refresh() }
}

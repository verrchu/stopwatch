import AppKit

@main
@MainActor
final class TimeTrackerApp: NSObject, NSApplicationDelegate {
    private lazy var panel = TimerPanel()

    static func main() {
        let app = NSApplication.shared
        let delegate = TimeTrackerApp()
        app.setActivationPolicy(.accessory)
        app.delegate = delegate
        withExtendedLifetime(delegate) { app.run() }
    }

    func applicationDidFinishLaunching(_ notification: Notification) {
        panel.position(.topRight)
        panel.orderFront(nil)
    }

    func applicationDidChangeScreenParameters(_ notification: Notification) {
        panel.position(.keepVisible)
    }
}

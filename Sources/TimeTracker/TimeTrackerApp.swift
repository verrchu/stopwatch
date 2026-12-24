import AppKit

@main
@MainActor
final class TimeTrackerApp: NSObject, NSApplicationDelegate {
    private let session = TimerSession()
    private var panels: [DisplayID: TimerPanel] = [:]
    private var statusItem: NSStatusItem?

    static func main() {
        let app = NSApplication.shared
        let delegate = TimeTrackerApp()
        app.setActivationPolicy(.accessory)
        app.delegate = delegate
        withExtendedLifetime(delegate) { app.run() }
    }

    func applicationDidFinishLaunching(_ notification: Notification) {
        statusItem = TimerMenu().install()
        updatePanels()
    }

    func applicationDidChangeScreenParameters(_ notification: Notification) {
        updatePanels()
    }

    private func updatePanels() {
        let displays = DisplayID.visibleFrames()
        for id in panels.keys where displays[id] == nil {
            panels.removeValue(forKey: id)?.close()
        }
        for (id, visibleFrame) in displays {
            if let panel = panels[id] {
                panel.updateVisibleFrame(visibleFrame)
            } else {
                let panel = TimerPanel(session: session, display: id, visibleFrame: visibleFrame)
                panels[id] = panel
                panel.orderFront(nil)
            }
        }
    }
}

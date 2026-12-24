import AppKit

@MainActor
struct TimerMenu {
    private let name = "Time Tracker"
    let icon: NSImage?
    let menu = NSMenu()

    init() {
        icon = NSImage(systemSymbolName: "timer", accessibilityDescription: name)
        icon?.isTemplate = true

        let quit = menu.addItem(
            withTitle: "Quit", action: #selector(NSApplication.terminate(_:)), keyEquivalent: "q"
        )
        quit.target = NSApp
    }

    func install() -> NSStatusItem {
        let item = NSStatusBar.system.statusItem(withLength: NSStatusItem.squareLength)
        item.button?.image = icon
        item.button?.toolTip = name
        item.button?.setAccessibilityLabel(name)
        item.menu = menu
        return item
    }
}

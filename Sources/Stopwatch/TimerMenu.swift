import AppKit
import Combine

@MainActor
final class TimerMenu: NSObject {
    private let name = "Stopwatch"
    private let clock: WallClock
    private var changes: AnyCancellable?
    let icon: NSImage?
    let menu = NSMenu()

    init(clock: WallClock) {
        self.clock = clock
        icon = NSImage(systemSymbolName: "timer", accessibilityDescription: name)
        super.init()
        icon?.isTemplate = true

        let show = menu.addItem(
            withTitle: "Show Clock", action: #selector(toggleClock), keyEquivalent: ""
        )
        show.target = self
        changes = clock.$time.map { $0 != nil }.removeDuplicates().sink { visible in
            show.state = visible ? .on : .off
        }
        menu.addItem(.separator())
        let quit = menu.addItem(
            withTitle: "Quit", action: #selector(NSApplication.terminate(_:)), keyEquivalent: "q"
        )
        quit.target = NSApp
    }

    @objc func toggleClock() {
        clock.isVisible.toggle()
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

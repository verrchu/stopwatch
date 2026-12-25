import SwiftUI

@MainActor
final class TimerMenu: NSObject, NSPopoverDelegate {
    private let name = "Stopwatch"
    private let session: TimerSession
    private let clock: WallClock
    let icon: NSImage?
    let popover = NSPopover()

    init(session: TimerSession, clock: WallClock) {
        self.session = session
        self.clock = clock
        icon = NSImage(systemSymbolName: "timer", accessibilityDescription: name)
        super.init()
        icon?.isTemplate = true
        popover.behavior = .transient
        popover.appearance = NSAppearance(named: .darkAqua)
        // Extend the backing through the arrow while controls stay in the safe area.
        popover.hasFullSizeContent = true
        popover.animates = false
        popover.delegate = self
    }

    func install() -> NSStatusItem {
        NSApp.mainMenu = Self.editingMenu()
        let item = NSStatusBar.system.statusItem(withLength: NSStatusItem.squareLength)
        item.button?.image = icon
        item.button?.toolTip = name
        item.button?.setAccessibilityLabel(name)
        item.button?.target = self
        item.button?.action = #selector(toggle(_:))
        return item
    }

    // An accessory app has no storyboard menu to route editing shortcuts to the field editor.
    static func editingMenu() -> NSMenu {
        let main = NSMenu()
        main.addItem(NSMenuItem())
        main.items[0].submenu = NSMenu()
        let edit = NSMenu(title: "Edit")
        main.addItem(withTitle: "Edit", action: nil, keyEquivalent: "").submenu = edit
        edit.addItem(withTitle: "Undo", action: Selector(("undo:")), keyEquivalent: "z")
        edit.addItem(withTitle: "Redo", action: Selector(("redo:")), keyEquivalent: "Z")
        edit.addItem(withTitle: "Cut", action: #selector(NSText.cut(_:)), keyEquivalent: "x")
        edit.addItem(withTitle: "Copy", action: #selector(NSText.copy(_:)), keyEquivalent: "c")
        edit.addItem(withTitle: "Paste", action: #selector(NSText.paste(_:)), keyEquivalent: "v")
        edit.addItem(withTitle: "Select All", action: #selector(NSText.selectAll(_:)),
                     keyEquivalent: "a")
        return main
    }

    @objc func toggle(_ button: NSStatusBarButton) {
        if popover.isShown {
            popover.performClose(nil)
            return
        }

        let menu = TaskMenuView(session: session, clock: clock) { [weak self] in
            self?.popover.performClose(nil)
        }
        let host = NSHostingController(rootView: menu)
        host.sizingOptions = [.preferredContentSize]
        popover.contentViewController = host
        popover.contentSize = host.view.fittingSize
        popover.show(relativeTo: button.bounds, of: button, preferredEdge: .minY)
        // The timer floats in the same corner. Keep its menu above it and ready for typing.
        host.view.window?.level = .popUpMenu
        host.view.window?.makeKey()
    }

    func popoverDidClose(_ notification: Notification) {
        // Drop the draft and stop observing ticks while the menu is closed.
        popover.contentViewController = nil
    }
}

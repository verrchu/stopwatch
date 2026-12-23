import SwiftUI

private final class TimerHostingView: NSHostingView<TimerView> {
    override func acceptsFirstMouse(for event: NSEvent?) -> Bool { true }
}

enum TimerPlacement {
    case topRight, keepVisible

    func origin(for frame: NSRect, in visible: NSRect) -> NSPoint {
        let right = visible.maxX - frame.width
        let top = visible.maxY - frame.height
        let inset: CGFloat = 16
        let proposed = self == .topRight ? NSPoint(x: right - inset, y: top - inset) : frame.origin
        return NSPoint(
            x: max(visible.minX, min(proposed.x, right)),
            y: max(visible.minY, min(proposed.y, top))
        )
    }
}

final class TimerPanel: NSPanel, NSWindowDelegate {
    init() {
        let view = TimerHostingView(rootView: TimerView())
        super.init(
            contentRect: NSRect(origin: .zero, size: view.fittingSize),
            styleMask: [.borderless, .nonactivatingPanel],
            backing: .buffered,
            defer: false
        )
        contentView = view
        backgroundColor = .clear
        isOpaque = false
        hasShadow = false
        isMovable = true
        level = .floating
        hidesOnDeactivate = false
        becomesKeyOnlyIfNeeded = true
        collectionBehavior = [.canJoinAllSpaces, .canJoinAllApplications]
        delegate = self
    }

    override var canBecomeKey: Bool { false }

    func windowDidMove(_ notification: Notification) {
        position(.keepVisible)
    }

    func position(_ placement: TimerPlacement) {
        guard let visible = (screen ?? NSScreen.main)?.visibleFrame else { return }
        let origin = placement.origin(for: frame, in: visible)
        if origin != frame.origin { setFrameOrigin(origin) }
    }
}

import SwiftUI

private final class TimerHostingView: NSHostingView<TimerView> {
    override func acceptsFirstMouse(for event: NSEvent?) -> Bool { true }
}

final class TimerPanel: NSPanel {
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
        isMovable = false
        level = .floating
        hidesOnDeactivate = false
        becomesKeyOnlyIfNeeded = true
        collectionBehavior = [.canJoinAllSpaces, .canJoinAllApplications]
    }

    override var canBecomeKey: Bool { false }

    func position() {
        guard let visible = (screen ?? NSScreen.main)?.visibleFrame else { return }
        let inset: CGFloat = 16
        setFrameTopLeftPoint(NSPoint(x: visible.maxX - frame.width - inset, y: visible.maxY - inset))
    }
}

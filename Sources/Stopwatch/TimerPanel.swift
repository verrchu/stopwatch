import Combine
import SwiftUI

private final class TimerHostingView: NSHostingView<TimerView> {
    override func acceptsFirstMouse(for event: NSEvent?) -> Bool { true }
}

enum DisplayID: Hashable {
    case direct(CGDirectDisplayID)
    case other(ObjectIdentifier)

    @MainActor
    static func visibleFrames() -> [DisplayID: NSRect] {
        var frames: [DisplayID: NSRect] = [:]
        for screen in NSScreen.screens {
            let id = screen.cgDirectDisplayID.map(Self.direct) ?? .other(ObjectIdentifier(screen))
            frames[id] = screen.visibleFrame
        }
        return frames
    }
}

struct TimerPlacement {
    var visibleFrame: NSRect
    // Keep an inset in screen points so moving a display does not move its timer within it.
    private var inset = NSPoint(x: 16, y: 16)

    init(visibleFrame: NSRect) {
        self.visibleFrame = visibleFrame
    }

    func origin(for size: NSSize) -> NSPoint {
        let proposed = NSPoint(
            x: visibleFrame.maxX - size.width - inset.x,
            y: visibleFrame.maxY - size.height - inset.y
        )
        return clamped(proposed, for: size)
    }

    mutating func move(to frame: NSRect) {
        // Remember the visible position after a drag, even if the pointer went past the Dock.
        let origin = clamped(frame.origin, for: frame.size)
        inset.x = visibleFrame.maxX - (origin.x + frame.width)
        inset.y = visibleFrame.maxY - (origin.y + frame.height)
    }

    private func clamped(_ origin: NSPoint, for size: NSSize) -> NSPoint {
        NSPoint(
            x: max(visibleFrame.minX, min(origin.x, visibleFrame.maxX - size.width)),
            y: max(visibleFrame.minY, min(origin.y, visibleFrame.maxY - size.height))
        )
    }
}

final class TimerPanel: NSPanel, NSWindowDelegate {
    private let display: DisplayID
    private var placement: TimerPlacement
    private let session: TimerSession
    private var press = TimerPress()
    private var breakChanges: AnyCancellable?

    init(session: TimerSession, display: DisplayID, visibleFrame: NSRect) {
        self.display = display
        self.session = session
        placement = TimerPlacement(visibleFrame: visibleFrame)
        let view = TimerHostingView(rootView: TimerView(session: session))
        view.sizingOptions = []
        let size = TimerView.size
        super.init(
            contentRect: NSRect(origin: placement.origin(for: size), size: size),
            styleMask: [.borderless, .nonactivatingPanel],
            backing: .buffered,
            defer: false
        )
        // Only the overlay uses Dark Aqua. The menu bar still follows the system.
        appearance = NSAppearance(named: .darkAqua)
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
        breakChanges = session.breakChanges.sink { [weak self] onBreak in
            self?.position(onBreak: onBreak)
        }
    }

    override var canBecomeKey: Bool { false }

    override func sendEvent(_ event: NSEvent) {
        switch press.handle(event, in: frame, for: session.timer) {
        case .forward: super.sendEvent(event)
        case .consume: break
        case .drag(let proposed):
            placement.move(to: proposed)
            position()
        case .perform(let action): session.perform(action)
        }
    }

    func windowDidMove(_ notification: Notification) {
        // Keep the intended inset when a break temporarily lifts the panel above a screen edge.
        guard frame.origin != placement.origin(for: frame.size) else { return }
        // AppKit can reposition a window before the application receives a display change.
        guard DisplayID.visibleFrames()[display] == placement.visibleFrame else { return }
        placement.move(to: frame)
        position()
    }

    func windowDidChangeBackingProperties(_ notification: Notification) {
        position()
    }

    func updateVisibleFrame(_ visibleFrame: NSRect) {
        placement.visibleFrame = visibleFrame
        position()
    }

    private func position(onBreak: Bool? = nil) {
        let size = TimerShape.size(onBreak: onBreak ?? (session.breakDuration != nil),
                                   scale: backingScaleFactor)
        let target = NSRect(origin: placement.origin(for: size), size: size)
        guard target != frame else { return }
        if frame.size != size { press = TimerPress() }
        setFrame(target, display: false)
    }
}

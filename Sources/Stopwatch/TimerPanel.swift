import Combine
import SwiftUI

private final class TimerHostingView<Content: View>: NSHostingView<Content> {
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
    var showsClock: Bool
    // Keep an inset in screen points so moving a display does not move its timer within it.
    private var inset = NSPoint(x: 16, y: 16)
    private var clearance: CGFloat { showsClock ? ClockView.size.height + ClockView.gap : 0 }

    init(visibleFrame: NSRect, showsClock: Bool = false) {
        self.visibleFrame = visibleFrame
        self.showsClock = showsClock
        // Anchor the main capsule. Toggling the clock only moves it if it would clip.
        inset.y += clearance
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
            y: max(visibleFrame.minY, min(origin.y, visibleFrame.maxY - size.height - clearance))
        )
    }
}

class OverlayPanel: NSPanel {
    init(frame: NSRect, view: NSView) {
        super.init(contentRect: frame, styleMask: [.borderless, .nonactivatingPanel],
                   backing: .buffered, defer: false)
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
    }

    override var canBecomeKey: Bool { false }
}

// A separate child keeps the gap and the space to the right open to apps underneath.
final class ClockPanel: OverlayPanel {
    private let view: TimerHostingView<ClockView>

    init(time: String, above frame: NSRect) {
        view = TimerHostingView(rootView: ClockView(time: time))
        view.sizingOptions = []
        super.init(frame: ClockView.frame(above: frame), view: view)
    }

    func display(_ time: String) {
        view.rootView = ClockView(time: time)
    }

    override func sendEvent(_ event: NSEvent) {
        if (parent as? TimerPanel)?.consume(event, onClock: true) != true {
            super.sendEvent(event)
        }
    }
}

final class TimerPanel: OverlayPanel, NSWindowDelegate {
    private let display: DisplayID
    private var placement: TimerPlacement
    private let session: TimerSession
    private var press = TimerPress()
    private var breakChanges: AnyCancellable?
    private var clockChanges: AnyCancellable?
    private(set) var clockPanel: ClockPanel?

    init(session: TimerSession, clock: WallClock, display: DisplayID, visibleFrame: NSRect) {
        self.display = display
        self.session = session
        placement = TimerPlacement(visibleFrame: visibleFrame, showsClock: clock.isVisible)
        let view = TimerHostingView(rootView: TimerView(session: session))
        view.sizingOptions = []
        let size = TimerView.size
        super.init(frame: NSRect(origin: placement.origin(for: size), size: size), view: view)
        delegate = self
        breakChanges = session.breakChanges.sink { [weak self] onBreak in
            self?.position(onBreak: onBreak)
        }
        clockChanges = clock.$time.sink { [weak self] time in
            self?.showClock(time)
        }
    }

    private func showClock(_ time: String?) {
        if let time, let clockPanel {
            clockPanel.display(time)
            return
        }
        press = TimerPress()
        placement.showsClock = time != nil
        if time == nil { closeClock() }
        position()
        if let time {
            let child = ClockPanel(time: time, above: frame)
            clockPanel = child
            addChildWindow(child, ordered: .above)
        }
    }

    private func closeClock() {
        guard let clockPanel else { return }
        removeChildWindow(clockPanel)
        clockPanel.close()
        self.clockPanel = nil
    }

    func windowWillClose(_ notification: Notification) {
        clockChanges = nil
        breakChanges = nil
        closeClock()
    }

    override func sendEvent(_ event: NSEvent) {
        if !consume(event, onClock: false) { super.sendEvent(event) }
    }

    fileprivate func consume(_ event: NSEvent, onClock: Bool) -> Bool {
        switch press.handle(event, in: frame, for: session.timer, onClock: onClock) {
        case .forward: return false
        case .consume: break
        case .drag(let proposed):
            placement.move(to: proposed)
            position()
        case .perform(let action): session.perform(action)
        }
        return true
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
        if target != frame {
            if frame.size != size { press = TimerPress() }
            setFrame(target, display: false)
        }
        // AppKit follows a parent move, but adding a break also changes its height.
        let above = ClockView.frame(above: frame)
        if let clockPanel, clockPanel.frame != above {
            clockPanel.setFrame(above, display: false)
        }
    }
}

import SwiftUI

/// One pointer sequence for one panel.
struct TimerPress {
    enum Action: Equatable {
        case forward
        case consume
        case drag(CGRect)
        case perform(Stopwatch.Action)
    }

    private var press: (point: CGPoint, timer: Stopwatch)?
    private var dragging = false
    private var forwardingContextClick = false

    mutating func applyDrag(_ proposed: CGRect, to placement: inout TimerPlacement) {
        // Shift the grab only by the distance past each edge. Use the clamped target
        // before AppKit rounds the window frame so fractional pointer travel survives.
        let target = placement.move(to: proposed)
        press?.point.x += proposed.minX - target.x
        press?.point.y += proposed.minY - target.y
    }

    mutating func handle(
        _ event: NSEvent, in frame: CGRect, for timer: Stopwatch
    ) -> Action {
        switch event.type {
        case .leftMouseDown:
            self = TimerPress()
            if event.modifierFlags.contains(.control) {
                forwardingContextClick = true
                return .forward
            }
            let point = event.locationInWindow
            if TimerShape.contains(windowPoint: point, in: frame.size) { press = (point, timer) }
            return .consume
        case .leftMouseDragged, .leftMouseUp:
            if forwardingContextClick {
                if event.type == .leftMouseUp { self = TimerPress() }
                return .forward
            }
            guard let (grab, original) = press else {
                self = TimerPress()
                return .consume
            }
            let point = event.locationInWindow
            let dx = point.x - grab.x
            let dy = point.y - grab.y
            // After moving the window, the pointer can be back at the local grab point.
            if hypot(dx, dy) >= 4 { dragging = true }
            if event.type == .leftMouseDragged {
                return dragging ? .drag(frame.offsetBy(dx: dx, dy: dy)) : .consume
            }
            defer { self = TimerPress() }
            guard !dragging, !event.modifierFlags.contains(.control), timer == original,
                  let action = TimerShape.action(at: grab, in: frame.size, for: timer),
                  action == TimerShape.action(at: point, in: frame.size, for: timer) else {
                return .consume
            }
            return .perform(action)
        case .rightMouseDown:
            self = TimerPress()
            return .forward
        default:
            return .forward
        }
    }
}

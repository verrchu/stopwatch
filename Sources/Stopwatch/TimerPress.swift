import SwiftUI

/// One pointer sequence for one panel. Keep the original grab point under the pointer.
struct TimerPress {
    enum Action: Equatable {
        case forward
        case consume
        case drag(CGRect)
        case perform(Stopwatch.Action)
    }

    private var press: (point: CGPoint, timer: Stopwatch, onClock: Bool)?
    private var dragging = false
    private var forwardingContextClick = false

    mutating func handle(
        _ event: NSEvent, in frame: CGRect, for timer: Stopwatch, onClock: Bool = false
    ) -> Action {
        switch event.type {
        case .leftMouseDown:
            self = TimerPress()
            if event.modifierFlags.contains(.control) {
                forwardingContextClick = true
                return .forward
            }
            let point = event.locationInWindow
            let inside = onClock
                ? TimerShape.contains(point, inCapsule: CGRect(origin: .zero, size: ClockView.size))
                : TimerShape.contains(windowPoint: point, in: frame.size)
            if inside { press = (point, timer, onClock) }
            return .consume
        case .leftMouseDragged, .leftMouseUp:
            if forwardingContextClick {
                if event.type == .leftMouseUp { self = TimerPress() }
                return .forward
            }
            guard let (grab, original, clockGrab) = press, clockGrab == onClock else {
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
            guard !onClock, !dragging, !event.modifierFlags.contains(.control), timer == original,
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

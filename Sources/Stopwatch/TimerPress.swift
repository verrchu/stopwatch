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
    private var lastDragPoint: CGPoint?
    private var forwardingContextClick = false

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
            // Once dragging, measure each step on screen. Movement past an edge should
            // stop there, so the first step back moves the panel from its clamped position.
            let toScreen = CGAffineTransform(translationX: frame.minX, y: frame.minY)
            let pointer = point.applying(toScreen)
            let previous = lastDragPoint ?? grab.applying(toScreen)
            let dx = pointer.x - previous.x
            let dy = pointer.y - previous.y
            let dragging = lastDragPoint != nil || hypot(dx, dy) >= 4
            if event.type == .leftMouseDragged {
                guard dragging else { return .consume }
                lastDragPoint = pointer
                return .drag(frame.offsetBy(dx: dx, dy: dy))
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

import SwiftUI

/// One pointer sequence for one panel.
struct TimerPress {
    enum Action: Equatable {
        case forward
        case consume
        case drag(CGRect)
        case perform(Stopwatch.Action)
        case edit(FirstTaskEditor.Action)
    }

    private var press: (point: CGPoint, timer: Stopwatch, action: Action?)?
    private var dragging = false
    private var forwarding = false

    private mutating func adjustBreak(_ minutes: Int) -> Action {
        // Expect the new value on the next event. A different change cancels this gesture.
        let action = Stopwatch.Action.setBreakMinutes(minutes)
        press?.timer.perform(action)
        return .perform(action)
    }

    mutating func applyDrag(_ proposed: CGRect, to placement: inout TimerPlacement) {
        // Shift the grab only by the distance past each edge. Use the clamped target
        // before AppKit rounds the window frame so fractional pointer travel survives.
        let target = placement.move(to: proposed)
        press?.point.x += proposed.minX - target.x
        press?.point.y += proposed.minY - target.y
    }

    mutating func handle(
        _ event: NSEvent, in frame: CGRect, for timer: Stopwatch, editing: Bool = false
    ) -> Action {
        switch event.type {
        case .leftMouseDown:
            self = TimerPress()
            let point = event.locationInWindow
            let action = TimerShape.action(at: point, in: frame.size, for: timer, editing: editing)
            // Text selection and context clicks need the entire native event sequence.
            if event.modifierFlags.contains(.control) || action == .forward {
                forwarding = true
                return .forward
            }
            if TimerShape.contains(windowPoint: point, in: frame.size) {
                press = (point, timer, action)
                if case let .perform(.setBreakMinutes(minutes)) = action {
                    return adjustBreak(minutes)
                }
            }
            return .consume
        case .leftMouseDragged, .leftMouseUp:
            if forwarding {
                if event.type == .leftMouseUp { self = TimerPress() }
                return .forward
            }
            guard let (grab, original, action) = press else {
                self = TimerPress()
                return .consume
            }
            let point = event.locationInWindow
            if case .perform(.setBreakMinutes) = action {
                // Keep the entire sequence on the slider, even beyond either end of the panel.
                guard timer == original, !event.modifierFlags.contains(.control) else {
                    self = TimerPress()
                    return .consume
                }
                defer { if event.type == .leftMouseUp { self = TimerPress() } }
                let x = point.x - TimerShape.inset - TimerShape.symbolSize
                return adjustBreak(BreakPickerLayout.minutes(at: x))
            }
            let dx = point.x - grab.x
            let dy = point.y - grab.y
            // After moving the window, the pointer can be back at the local grab point.
            if hypot(dx, dy) >= 4 { dragging = true }
            if event.type == .leftMouseDragged {
                return dragging ? .drag(frame.offsetBy(dx: dx, dy: dy)) : .consume
            }
            defer { self = TimerPress() }
            guard !dragging, !event.modifierFlags.contains(.control), timer == original, let action,
                  action == TimerShape.action(at: point, in: frame.size, for: timer,
                                              editing: editing) else {
                return .consume
            }
            return action
        case .rightMouseDown:
            self = TimerPress()
            return .forward
        default:
            return .forward
        }
    }
}

import SwiftUI

/// One pointer sequence for one panel. Keep the original grab point under the pointer.
struct TimerPress {
    enum Action: Equatable {
        case forward
        case consume
        case drag(CGRect)
        case toggle
    }

    private var grab: CGPoint?
    private var dragging = false

    mutating func handle(_ event: NSEvent, in frame: CGRect) -> Action {
        switch event.type {
        case .leftMouseDown:
            self = TimerPress()
            guard !event.modifierFlags.contains(.control) else { return .forward }
            if TimerShape.contains(windowPoint: event.locationInWindow, in: frame.size) {
                grab = event.locationInWindow
            }
            return .consume
        case .leftMouseDragged, .leftMouseUp:
            guard let grab else { return .forward }
            let point = event.locationInWindow
            let dx = point.x - grab.x
            let dy = point.y - grab.y
            // After moving the window, the pointer can be back at the local grab point.
            if hypot(dx, dy) >= 4 { dragging = true }
            if event.type == .leftMouseDragged {
                return dragging ? .drag(frame.offsetBy(dx: dx, dy: dy)) : .consume
            }
            defer { self = TimerPress() }
            guard !dragging, !event.modifierFlags.contains(.control),
                  TimerShape.contains(windowPoint: point, in: frame.size) else { return .consume }
            return .toggle
        case .rightMouseDown:
            self = TimerPress()
            return .forward
        default:
            return .forward
        }
    }
}

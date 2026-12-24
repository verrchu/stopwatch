import SwiftUI

/// One pointer sequence for one panel. AppKit takes over once the pointer starts a drag.
struct TimerPress {
    enum Action: Equatable {
        case forward
        case consume
        case drag(NSEvent)
        case toggle
    }

    private var down: NSEvent?

    mutating func handle(_ event: NSEvent, in bounds: CGRect) -> Action {
        switch event.type {
        case .leftMouseDown:
            down = nil
            guard !event.modifierFlags.contains(.control) else { return .forward }
            if Capsule().path(in: bounds).contains(event.locationInWindow) { down = event }
            return .consume
        case .leftMouseDragged, .leftMouseUp:
            guard let start = down else { return .forward }
            let point = event.locationInWindow
            let origin = start.locationInWindow
            let moved = hypot(point.x - origin.x, point.y - origin.y) >= 4
            if event.type == .leftMouseDragged {
                guard moved else { return .consume }
                // A native window drag may finish without sending us a mouse-up.
                down = nil
                return .drag(start)
            }
            down = nil
            guard !moved, !event.modifierFlags.contains(.control),
                  Capsule().path(in: bounds).contains(point) else { return .consume }
            return .toggle
        case .rightMouseDown:
            down = nil
            return .forward
        default:
            return .forward
        }
    }
}

import SwiftUI

/// Shared bounds for SwiftUI rendering, AppKit window placement and pointer hit testing.
struct TimerShape: Shape {
    static let bubbleSize = CGSize(width: 120, height: 40)
    static let columnWidth: CGFloat = 198
    static let symbolSize: CGFloat = 41
    static let inset = (TimerView.size.width - symbolSize - 2 * columnWidth) / 2
    static let bubbleLeft = inset + symbolSize + (columnWidth - bubbleSize.width) / 2

    static func size(onBreak: Bool, scale: CGFloat) -> CGSize {
        var size = TimerView.size
        // Center the bubble under Session, two physical pixels above the 93 pt baseline.
        if onBreak { size.height = 93 - 2 / scale + bubbleSize.height / 2 }
        return size
    }

    static func action(at x: CGFloat, for timer: Stopwatch) -> Stopwatch.Action {
        if let action = timer.primaryAction { return action }
        // The two outer targets extend to the capsule edges.
        if x < inset + symbolSize { return .back }
        if x < inset + symbolSize + columnWidth { return .takeBreak }
        return .pause
    }

    func path(in rect: CGRect) -> Path {
        var path = Capsule().path(in: CGRect(origin: rect.origin, size: TimerView.size))
        if rect.height > TimerView.size.height {
            let origin = CGPoint(x: rect.minX + Self.bubbleLeft, y: rect.maxY - Self.bubbleSize.height)
            path.addPath(Capsule().path(in: CGRect(origin: origin, size: Self.bubbleSize)))
        }
        return path
    }

    static func contains(windowPoint point: CGPoint, in size: CGSize) -> Bool {
        // NSEvent measures y from the bottom. SwiftUI measures it from the top.
        let flipped = CGPoint(x: point.x, y: size.height - point.y)
        return TimerShape().path(in: CGRect(origin: .zero, size: size)).contains(flipped)
    }
}

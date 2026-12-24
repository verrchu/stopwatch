import SwiftUI

/// Shared bounds for SwiftUI rendering, AppKit window placement and pointer hit testing.
struct TimerShape: Shape {
    static let bubbleSize = CGSize(width: 120, height: 40)
    static let columnWidth: CGFloat = 198
    static let symbolSize: CGFloat = 41
    static let choiceSize = CGSize(width: 186, height: 68)
    static let inset = (TimerView.size.width - symbolSize - 2 * columnWidth) / 2
    static let bubbleLeft = inset + symbolSize + (columnWidth - bubbleSize.width) / 2

    static func size(onBreak: Bool, scale: CGFloat) -> CGSize {
        var size = TimerView.size
        // Center the bubble under Session, two physical pixels above the 93 pt baseline.
        if onBreak { size.height = 93 - 2 / scale + bubbleSize.height / 2 }
        return size
    }

    /// Only the visible buttons perform actions. The rest of the glass is for dragging.
    static func action(
        at windowPoint: CGPoint, in size: CGSize, for timer: Stopwatch
    ) -> Stopwatch.Action? {
        let point = viewPoint(windowPoint, in: size)
        let midY = TimerView.size.height / 2
        let symbol = CGRect(x: inset, y: midY - symbolSize / 2, width: symbolSize, height: symbolSize)
        if Capsule().path(in: symbol).contains(point) { return timer.primaryAction ?? .back }
        guard timer.isChoosing else { return nil }
        let left = CGRect(
            x: symbol.maxX + (columnWidth - choiceSize.width) / 2,
            y: midY - choiceSize.height / 2,
            width: choiceSize.width, height: choiceSize.height
        )
        if Capsule().path(in: left).contains(point) { return .takeBreak }
        if Capsule().path(in: left.offsetBy(dx: columnWidth, dy: 0)).contains(point) { return .pause }
        return nil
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
        TimerShape().path(in: CGRect(origin: .zero, size: size)).contains(viewPoint(point, in: size))
    }

    private static func viewPoint(_ point: CGPoint, in size: CGSize) -> CGPoint {
        // AppKit measures y from the bottom, including the space added for a break.
        CGPoint(x: point.x, y: size.height - point.y)
    }
}

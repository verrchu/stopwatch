import SwiftUI

/// Shared bounds for SwiftUI rendering, AppKit window placement and pointer hit testing.
struct TimerShape: Shape {
    static let bubbleSize = CGSize(width: 120, height: 40)
    static let bubbleLeft = 156.5 - bubbleSize.width / 2

    static func size(paused: Bool, scale: CGFloat) -> CGSize {
        var size = TimerView.size
        // Center the bubble under Session, two physical pixels above the 93 pt baseline.
        if paused { size.height = 93 - 2 / scale + bubbleSize.height / 2 }
        return size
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

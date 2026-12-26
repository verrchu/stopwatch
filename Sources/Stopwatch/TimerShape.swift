import SwiftUI

/// Shared bounds for SwiftUI rendering, AppKit window placement and pointer hit testing.
struct TimerShape: Shape {
    static let enclosure = RoundedRectangle(cornerRadius: 48, style: .continuous)
    static let headerHeight: CGFloat = 50
    static let margin: CGFloat = 7
    static let capsule = CGSize(width: 470, height: 82)
    static let bubbleSize = CGSize(width: 120, height: 40)
    static let columnWidth: CGFloat = 198
    static let symbolSize: CGFloat = 41
    static let choiceSize = CGSize(width: 186, height: 68)
    static let inset = (TimerView.size.width - symbolSize - 2 * columnWidth) / 2
    static let bubbleLeft = inset + symbolSize + (columnWidth - bubbleSize.width) / 2

    static let headerInset: CGFloat = 26
    static let clockWidth: CGFloat = 87
    static let headerSpacing: CGFloat = 18
    private static let headerLeft = margin + headerInset + clockWidth + 1 + 2 * headerSpacing
    private static let headerRight = TimerView.size.width - margin - headerInset
    private static let headerCenter = 1 + headerHeight / 2
    static let createButton = CGRect(x: headerLeft, y: headerCenter - 18,
                                     width: headerRight - headerLeft, height: 36)
    static let editorHeight: CGFloat = 34
    static let editorSpacing: CGFloat = 7
    private static let cancelButton = CGRect(x: headerRight - editorHeight,
                                             y: headerCenter - editorHeight / 2,
                                             width: editorHeight, height: editorHeight)
    private static let startButton = cancelButton.offsetBy(dx: -editorHeight - editorSpacing, dy: 0)
    static let nameField = CGRect(x: headerLeft, y: startButton.minY,
                                  width: startButton.minX - editorSpacing - headerLeft,
                                  height: editorHeight)

    /// The keyboard panel sits over the field in AppKit’s bottom-left coordinates.
    static func nameFieldFrame(in size: CGSize) -> CGRect {
        CGRect(x: nameField.minX, y: size.height - nameField.maxY,
               width: nameField.width, height: nameField.height)
    }

    static func size(onBreak: Bool) -> CGSize {
        var size = TimerView.size
        if onBreak { size.height += 27 }
        return size
    }

    /// Only the visible controls perform actions. The rest of the glass is for dragging.
    static func action(
        at windowPoint: CGPoint, in size: CGSize, for timer: Stopwatch, editing: Bool
    ) -> TimerPress.Action? {
        let point = viewPoint(windowPoint, in: size)
        if timer == .ready {
            if !editing {
                return contains(point, inCapsule: createButton) ? .edit(.create) : nil
            }
            if contains(point, inCapsule: nameField) { return .forward }
            if contains(point, inCapsule: startButton) { return .edit(.start) }
            if contains(point, inCapsule: cancelButton) { return .edit(.cancel) }
            return nil
        }
        let midY = TimerView.size.height - margin - capsule.height / 2
        let symbol = CGRect(x: inset, y: midY - symbolSize / 2, width: symbolSize, height: symbolSize)
        if contains(point, inCapsule: symbol) { return .perform(timer.primaryAction ?? .back) }
        guard timer.isChoosing else { return nil }
        if timer.breakMinutes != nil {
            let local = CGPoint(x: point.x - symbol.maxX, y: point.y - (midY - capsule.height / 2))
            if contains(local, inCapsule: BreakPickerLayout.cup) { return .perform(.takeBreak) }
            if BreakPickerLayout.slider.contains(local) {
                return .perform(.setBreakMinutes(BreakPickerLayout.minutes(at: local.x)))
            }
            return nil
        }
        let left = CGRect(
            x: symbol.maxX + (columnWidth - choiceSize.width) / 2,
            y: midY - choiceSize.height / 2,
            width: choiceSize.width, height: choiceSize.height
        )
        if contains(point, inCapsule: left) { return .perform(.chooseBreak) }
        if contains(point, inCapsule: left.offsetBy(dx: columnWidth, dy: 0)) { return .perform(.pause) }
        return nil
    }

    // Path.contains flattens curves and can miss the outer pixel of a button at 2×.
    // A horizontal capsule is a circle swept along the segment between its two end centers.
    static func contains(_ point: CGPoint, inCapsule rect: CGRect) -> Bool {
        let radius = rect.height / 2
        let closestX = min(max(point.x, rect.minX + radius), rect.maxX - radius)
        return hypot(point.x - closestX, point.y - rect.midY) <= radius
    }

    func path(in rect: CGRect) -> Path {
        var path = Self.enclosure.path(in: CGRect(origin: rect.origin, size: TimerView.size))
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

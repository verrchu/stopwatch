import Foundation
import Testing
@testable import Stopwatch

private let visible = NSRect(x: -1200, y: 48, width: 1200, height: 760)
private let panelSize = NSSize(width: 300, height: 60)

@Test func launchesInsetFromTopRight() {
    let placement = TimerPlacement(visibleFrame: visible)
    #expect(placement.origin(for: panelSize) == NSPoint(x: -316, y: 732))
}

@Test(arguments: [CGFloat(1), CGFloat(2)])
func breakKeepsTheTopRightAnchorUnlessTheBubbleWouldClip(scale: CGFloat) {
    let active = TimerShape.size(onBreak: false, scale: scale)
    let expanded = TimerShape.size(onBreak: true, scale: scale)
    #expect(active == CGSize(width: 470, height: 82))
    #expect(expanded == CGSize(width: 470, height: scale == 1 ? 111 : 112))
    var placement = TimerPlacement(visibleFrame: visible)
    let top = placement.origin(for: active).y + active.height
    #expect(placement.origin(for: expanded).y + expanded.height == top)

    let bottom = CGRect(origin: visible.origin, size: active)
    placement.move(to: bottom)
    #expect(placement.origin(for: expanded) == bottom.origin)
    #expect(placement.origin(for: active) == bottom.origin)
}

@Test(arguments: [CGFloat(1), CGFloat(2)])
func draggingABreakPanelPastTheDockKeepsItsVisibleAnchorOnRestart(scale: CGFloat) {
    let active = TimerShape.size(onBreak: false, scale: scale)
    let expanded = TimerShape.size(onBreak: true, scale: scale)
    var placement = TimerPlacement(visibleFrame: visible)
    let dragged = CGRect(origin: visible.origin, size: expanded).offsetBy(dx: 120, dy: -45)
    placement.move(to: dragged)
    let clamped = placement.origin(for: expanded)
    #expect(clamped == CGPoint(x: dragged.minX, y: visible.minY))
    let restarted = placement.origin(for: active)
    #expect(restarted.x == clamped.x)
    #expect(restarted.y + active.height == clamped.y + expanded.height)
}

@Test(arguments: [
    (NSPoint(x: -720, y: 400), NSPoint(x: -720, y: 400)),
    (NSPoint(x: -1200, y: 748), NSPoint(x: -1200, y: 748)),
    (NSPoint(x: -1320, y: 100), NSPoint(x: -1200, y: 100)),
    (NSPoint(x: -128, y: 350), NSPoint(x: -300, y: 350)),
    (NSPoint(x: -620, y: 18), NSPoint(x: -620, y: 48)),
    (NSPoint(x: -450, y: 788), NSPoint(x: -450, y: 748)),
    (NSPoint(x: 900, y: 960), NSPoint(x: -300, y: 748)),
])
func keepsPanelInViewWithMinimalMovement(origin: NSPoint, expected: NSPoint) {
    var placement = TimerPlacement(visibleFrame: visible)
    placement.move(to: NSRect(origin: origin, size: panelSize))
    #expect(placement.origin(for: panelSize) == expected)
}

@Test func draggingAcrossSharedEdgeKeepsOnePanelOnEachDisplay() {
    // A 2× built-in display and a 1× external display. AppKit supplies both frames in points.
    var laptop = TimerPlacement(visibleFrame: NSRect(x: 0, y: 62, width: 1512, height: 887))
    var external = TimerPlacement(visibleFrame: NSRect(x: 1512, y: -458, width: 2560, height: 1440))
    let size = TimerView.size
    #expect(laptop.origin(for: size) == NSPoint(x: 1026, y: 851))
    #expect(external.origin(for: size) == NSPoint(x: 3586, y: 884))

    external.move(to: NSRect(origin: NSPoint(x: 1600, y: -400), size: size))
    #expect(laptop.origin(for: size) == NSPoint(x: 1026, y: 851))
    #expect(external.origin(for: size) == NSPoint(x: 1600, y: -400))

    laptop.move(to: NSRect(origin: NSPoint(x: 2400, y: 300), size: size))
    #expect(laptop.origin(for: size) == NSPoint(x: 1042, y: 300))
    #expect(external.origin(for: size) == NSPoint(x: 1600, y: -400))

    external.move(to: NSRect(origin: NSPoint(x: 700, y: 450), size: size))
    #expect(external.origin(for: size) == NSPoint(x: 1512, y: 450))
    #expect(laptop.origin(for: size) == NSPoint(x: 1042, y: 300))
}

@Test func rearrangingAndResizingDisplaysRetainsAVisiblePosition() {
    var placement = TimerPlacement(visibleFrame: visible)
    placement.move(to: NSRect(origin: NSPoint(x: -1100, y: 100), size: panelSize))

    placement.visibleFrame = visible.offsetBy(dx: 1600, dy: -740)
    #expect(placement.origin(for: panelSize) == NSPoint(x: 500, y: -640))

    placement.visibleFrame = NSRect(x: 400, y: 100, width: 640, height: 480)
    #expect(placement.origin(for: panelSize) == NSPoint(x: 400, y: 100))
}

@Test(arguments: [CGFloat(1), CGFloat(2)])
func clockLeavesAGapAndFitsAtAllEdgesWithAndWithoutABreak(scale: CGFloat) {
    var placement = TimerPlacement(visibleFrame: visible, showsClock: true)
    let active = TimerView.size
    let initial = CGRect(origin: placement.origin(for: active), size: active)
    let clock = ClockView.frame(above: initial)
    #expect(initial.maxX == visible.maxX - 16)
    #expect(clock.maxY == visible.maxY - 16)
    #expect(clock.size == CGSize(width: 129, height: 54))
    #expect(clock.minX == initial.minX)
    #expect(clock.minY == initial.maxY + 7)
    placement.showsClock = false
    #expect(placement.origin(for: active) == initial.origin)

    for x in [visible.minX - 100, visible.maxX] {
        for y in [visible.minY - 100, visible.maxY] {
            for rest in [false, true] {
                let size = TimerShape.size(onBreak: rest, scale: scale)
                placement.showsClock = false
                placement.move(to: CGRect(origin: CGPoint(x: x, y: y), size: size))
                let hidden = CGRect(origin: placement.origin(for: size), size: size)
                placement.showsClock = true
                let shown = CGRect(origin: placement.origin(for: size), size: size)
                let above = ClockView.frame(above: shown)
                #expect(visible.contains(shown.union(above)))
                #expect(above.minX == hidden.minX)
                #expect(above.maxY == min(visible.maxY, hidden.maxY + 61))
                placement.showsClock = false
                #expect(placement.origin(for: size) == hidden.origin)
            }
        }
    }
}

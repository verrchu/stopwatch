import AppKit
import Testing
@testable import Stopwatch

private let bounds = NSRect(origin: .zero, size: TimerView.size)

private func mouse(
    _ type: NSEvent.EventType, _ x: CGFloat, _ y: CGFloat = 33,
    flags: NSEvent.ModifierFlags = []
) throws -> NSEvent {
    try #require(NSEvent.mouseEvent(
        with: type, location: NSPoint(x: x, y: y), modifierFlags: flags, timestamp: 0,
        windowNumber: 0, context: nil, eventNumber: 0, clickCount: 1, pressure: 1
    ))
}

private func click(
    _ x: CGFloat, _ y: CGFloat, timer: Stopwatch, in frame: CGRect = bounds
) throws -> TimerPress.Action {
    var press = TimerPress()
    let down = try mouse(.leftMouseDown, x, y)
    let up = try mouse(.leftMouseUp, x, y)
    #expect(press.handle(down, in: frame, for: timer) == .consume)
    let result = press.handle(up, in: frame, for: timer)
    #expect(press.handle(up, in: frame, for: timer) == .consume)
    return result
}

private let running = Stopwatch.running(since: .now, previous: .seconds(15), choosing: false)
private let choosing = Stopwatch.running(since: .now, previous: .seconds(15), choosing: true)
private let stopped = Stopwatch.paused(.init(session: .seconds(12), total: .seconds(27)))

@Test(arguments: [
    (3, 41), (16, 41), (58, 41), (17, 21), (56, 59), (37, 20), (37, 62),
    (156, 65), (156, 32), (255, 41), (354, 65), (354, 32), (467, 41)
])
func labelsDigitsCornersAndBlankGlassNeverActivatePlayback(x: Int, y: Int) throws {
    for timer in [Stopwatch.ready, running, stopped] {
        let action = try click(CGFloat(x), CGFloat(y), timer: timer)
        #expect(action == .consume)
    }
}

@Test(arguments: [(17, 41), (57, 41), (37, 41), (37, 21), (37, 61), (50, 54)])
func onlyTheCircleActivatesPlaybackOrBack(x: Int, y: Int) throws {
    for (timer, expected) in [(Stopwatch.ready, Stopwatch.Action.start), (running, .choose),
                               (stopped, .start), (choosing, .back)] {
        let action = try click(CGFloat(x), CGFloat(y), timer: timer)
        #expect(action == .perform(expected))
    }
}

@Test func tolerateJitterButNeverActAfterDraggingBack() throws {
    var press = TimerPress()
    let down = try mouse(.leftMouseDown, 37)
    let jitter = try mouse(.leftMouseDragged, 39, 35)
    let drag = try mouse(.leftMouseDragged, 37, 37)
    let up = try mouse(.leftMouseUp, 37)
    #expect(press.handle(down, in: bounds, for: .ready) == .consume)
    #expect(press.handle(jitter, in: bounds, for: .ready) == .consume)
    #expect(press.handle(up, in: bounds, for: .ready) == .perform(.start))

    #expect(press.handle(down, in: bounds, for: .ready) == .consume)
    let moved = bounds.offsetBy(dx: 0, dy: 4)
    let back = try mouse(.leftMouseDragged, 37, 29)
    #expect(press.handle(drag, in: bounds, for: .ready) == .drag(moved))
    #expect(press.handle(back, in: moved, for: .ready) == .drag(bounds))
    #expect(press.handle(up, in: bounds, for: .ready) == .consume)
}

@Test func draggingAReadingMovesThePanelAndClickingItDoesNothing() throws {
    var press = TimerPress()
    let original = bounds.offsetBy(dx: 3792, dy: 869)
    let moved = bounds.offsetBy(dx: 3673, dy: 845)
    let down = try mouse(.leftMouseDown, 174, 37)
    let drag = try mouse(.leftMouseDragged, 55, 13)
    let up = try mouse(.leftMouseUp, 174, 37)
    #expect(press.handle(down, in: original, for: .ready) == .consume)
    #expect(press.handle(drag, in: original, for: .ready) == .drag(moved))
    #expect(press.handle(up, in: moved, for: .ready) == .consume)
    #expect(press.handle(down, in: moved, for: .ready) == .consume)
    #expect(press.handle(up, in: moved, for: .ready) == .consume)
}

@Test func incrementalDragFollowsThePointerAndStaysOnItsDisplay() throws {
    let screen = NSRect(x: -1200, y: 48, width: 1200, height: 760)
    var placement = TimerPlacement(visibleFrame: screen)
    var frame = bounds.offsetBy(dx: -506, dy: 200)
    var press = TimerPress()
    let down = try mouse(.leftMouseDown, 33)
    #expect(press.handle(down, in: frame, for: .ready) == .consume)
    // Two steps to the right, a step past the display edge, then a small move back.
    for (x, expected) in [(43, -496), (53, -476), (83, -470), (31, -472)] {
        let drag = try mouse(.leftMouseDragged, CGFloat(x))
        guard case .drag(let proposed) = press.handle(drag, in: frame, for: .ready) else {
            Issue.record("Lost drag before release")
            return
        }
        placement.move(to: proposed)
        frame.origin = placement.origin(for: frame.size)
        #expect(frame.origin == NSPoint(x: CGFloat(expected), y: 200))
    }
    let up = try mouse(.leftMouseUp, 33)
    #expect(press.handle(up, in: frame, for: .ready) == .consume)
}

@Test func ignoreTransparentCornersAndReleasesOutsideTheCapsule() throws {
    var press = TimerPress()
    let corner = try mouse(.leftMouseDown, 3, 3)
    let cornerUp = try mouse(.leftMouseUp, 3, 3)
    let edge = try mouse(.leftMouseDown, 1)
    let outside = try mouse(.leftMouseUp, -1)
    let distant = try mouse(.leftMouseUp, 100)
    #expect(press.handle(corner, in: bounds, for: .ready) == .consume)
    #expect(press.handle(cornerUp, in: bounds, for: .ready) == .consume)
    #expect(press.handle(edge, in: bounds, for: .ready) == .consume)
    #expect(press.handle(outside, in: bounds, for: .ready) == .consume)
    #expect(press.handle(edge, in: bounds, for: .ready) == .consume)
    #expect(press.handle(distant, in: bounds, for: .ready) == .consume)
}

@Test func contextClicksGoToTheMenuWithoutActivating() throws {
    var press = TimerPress()
    let control = try mouse(.leftMouseDown, 36, flags: .control)
    let right = try mouse(.rightMouseDown, 36)
    let up = try mouse(.leftMouseUp, 36)
    #expect(press.handle(control, in: bounds, for: .ready) == .forward)
    #expect(press.handle(up, in: bounds, for: .ready) == .forward)
    #expect(press.handle(right, in: bounds, for: .ready) == .forward)
    #expect(press.handle(up, in: bounds, for: .ready) == .consume)
}

private let onBreak = Stopwatch.onBreak(.init(session: .seconds(3), total: .seconds(6)), since: .now)

@Test(arguments: [CGFloat(1), CGFloat(2)])
func expandedPanelKeepsOnlyThePlayCircleActive(scale: CGFloat) throws {
    let frame = CGRect(origin: .zero, size: TimerShape.size(onBreak: true, scale: scale))
    let centerY: CGFloat = scale == 1 ? 70 : 71
    for dy: CGFloat in [-20, 0, 20] {
        let action = try click(37, centerY + dy, timer: onBreak, in: frame)
        #expect(action == .perform(.start))
    }
    for dy: CGFloat in [-21, 21] {
        let action = try click(37, centerY + dy, timer: onBreak, in: frame)
        #expect(action == .consume)
    }
    // AppKit measures y from the bottom. Check the bubble, overlap and original circle center.
    for (x, y, inside) in [
        (156, 1, true), (113, 20, true), (156, 35, true), (353, 70, true), (37, 41, true),
        (97, 1, false), (156, -1, false), (256, 20, false), (400, 28, false), (2, 108, false)
    ] {
        let point = CGPoint(x: x, y: y)
        #expect(TimerShape.contains(windowPoint: point, in: frame.size) == inside)
        let action = try click(point.x, point.y, timer: onBreak, in: frame)
        #expect(action == .consume)
    }
}

@Test func draggingOrContextClickingTheBreakBubbleDoesNotStartANewSession() throws {
    let frame = CGRect(origin: .zero, size: TimerShape.size(onBreak: true, scale: 2))
    var press = TimerPress()
    let down = try mouse(.leftMouseDown, 156, 10)
    let drag = try mouse(.leftMouseDragged, 180, 15)
    let up = try mouse(.leftMouseUp, 156, 10)
    let moved = frame.offsetBy(dx: 24, dy: 5)
    #expect(press.handle(down, in: frame, for: onBreak) == .consume)
    #expect(press.handle(drag, in: frame, for: onBreak) == .drag(moved))
    #expect(press.handle(up, in: moved, for: onBreak) == .consume)
    let right = try mouse(.rightMouseDown, 156, 10)
    let control = try mouse(.leftMouseDown, 156, 10, flags: .control)
    #expect(press.handle(right, in: moved, for: onBreak) == .forward)
    #expect(press.handle(control, in: moved, for: onBreak) == .forward)
    #expect(press.handle(up, in: moved, for: onBreak) == .forward)
}

@Test func accessibilityIncludesTheBreakOnlyDuringABreak() {
    var timer = Stopwatch.ready
    let start = ContinuousClock.now
    timer.perform(.start, at: start)
    timer.perform(.choose, at: start + .seconds(2720))
    timer.perform(.takeBreak, at: start + .seconds(2720))
    let paused = TimerStatus(timer)
    let last = paused.description(session: "00:45:20", total: "02:15:20", breakTime: "05:12")
    #expect(last == "On break, Last session 00:45:20, Total 02:15:20, Break 05:12")

    timer.perform(.start, at: start + .seconds(3032))
    let running = TimerStatus(timer)
    let next = running.description(session: "00:00:00", total: "02:15:20", breakTime: nil)
    #expect(next == "Running, Session 00:00:00, Total 02:15:20")
}

@Test(arguments: [(64, 41), (156, 8), (156, 41), (156, 74), (249, 41), (76, 20)])
func clickInsideRoundedChoicesSelectsTheVisibleButton(x: Int, y: Int) throws {
    let left = try click(CGFloat(x), CGFloat(y), timer: choosing)
    let right = try click(CGFloat(x + 198), CGFloat(y), timer: choosing)
    #expect(left == .perform(.takeBreak))
    #expect(right == .perform(.pause))
}

@Test(arguments: [
    (3, 41), (17, 21), (57, 60), (60, 41), (63, 41), (64, 8), (65, 72),
    (156, 6), (156, 76), (248, 10), (250, 41), (255, 41), (261, 41),
    (262, 8), (354, 6), (354, 76), (446, 74), (448, 41), (467, 41)
])
func gapsDividerAndRoundedCutoutsCannotStopWork(x: Int, y: Int) throws {
    let action = try click(CGFloat(x), CGFloat(y), timer: choosing)
    #expect(action == .consume)
}

@Test func oneReleaseCannotOpenAndSelectAChoice() throws {
    var press = TimerPress()
    var timer = running
    let down = try mouse(.leftMouseDown, 37, 41)
    let up = try mouse(.leftMouseUp, 37, 41)
    #expect(press.handle(down, in: bounds, for: timer) == .consume)
    #expect(press.handle(up, in: bounds, for: timer) == .perform(.choose))
    timer.perform(.choose)
    #expect(press.handle(up, in: bounds, for: timer) == .consume)
    #expect(press.handle(down, in: bounds, for: timer) == .consume)
    #expect(press.handle(up, in: bounds, for: timer) == .perform(.back))
}

@Test(arguments: [37, 60, 156, 255, 354, 460])
func draggingContextClicksAndSwitchingDisplaysCannotChooseAnAction(x: Int) throws {
    var press = TimerPress()
    var timer = Stopwatch.running(since: .now, previous: .zero, choosing: true)
    let down = try mouse(.leftMouseDown, CGFloat(x))
    let drag = try mouse(.leftMouseDragged, CGFloat(x) + 10)
    let up = try mouse(.leftMouseUp, CGFloat(x))
    let right = try mouse(.rightMouseDown, CGFloat(x))
    let control = try mouse(.leftMouseDown, CGFloat(x), flags: .control)
    let moved = bounds.offsetBy(dx: 10, dy: 0)
    #expect(press.handle(down, in: bounds, for: timer) == .consume)
    #expect(press.handle(drag, in: bounds, for: timer) == .drag(moved))
    #expect(press.handle(up, in: moved, for: timer) == .consume)
    #expect(press.handle(right, in: moved, for: timer) == .forward)
    #expect(press.handle(control, in: moved, for: timer) == .forward)
    #expect(press.handle(up, in: moved, for: timer) == .forward)
    #expect(press.handle(down, in: moved, for: timer) == .consume)
    timer.perform(.back)
    #expect(press.handle(up, in: moved, for: timer) == .consume)
}

@Test(arguments: [16, 57, 63, 249, 261, 447])
func crossingAButtonEdgeInEitherDirectionCancelsTheClick(x: Int) throws {
    for (start, end) in [(x, x + 1), (x + 1, x)] {
        var press = TimerPress()
        let down = try mouse(.leftMouseDown, CGFloat(start), 41)
        let up = try mouse(.leftMouseUp, CGFloat(end), 41)
        #expect(press.handle(down, in: bounds, for: choosing) == .consume)
        #expect(press.handle(up, in: bounds, for: choosing) == .consume)
    }
}

@Test(arguments: [CGFloat(1), CGFloat(2)])
func onePixelInsideAndOutsideEachButton(scale: CGFloat) throws {
    let step = 1 / scale
    for (x, expected) in [(16.5, Stopwatch.Action.back), (63.5, .takeBreak), (261.5, .pause)] {
        let inside = try click(x + step, 41, timer: choosing)
        let outside = try click(x - step, 41, timer: choosing)
        #expect(inside == .perform(expected))
        #expect(outside == .consume)
    }
}

@Test func fractionalPixelCentersFollowTheCurvesAtBothScales() throws {
    // Along each arc, move a single physical pixel toward the top of the panel.
    for (x, y, step, expected) in [
        (20.5, 52.5, 1.0, Stopwatch.Action.back),
        (19.75, 51.75, 0.5, .back),
        (89.5, 73.5, 1.0, .takeBreak),
        (90.75, 74.25, 0.5, .takeBreak),
        (288.75, 74.25, 0.5, .pause)
    ] {
        let inside = try click(x, y, timer: choosing)
        let outside = try click(x, y + step, timer: choosing)
        #expect(inside == .perform(expected))
        #expect(outside == .consume)
    }
}

@Test func aNewSessionOnAnotherDisplayCancelsAnOldPressEvenOnTheSameButton() throws {
    var press = TimerPress()
    let down = try mouse(.leftMouseDown, 37, 41)
    let up = try mouse(.leftMouseUp, 37, 41)
    #expect(press.handle(down, in: bounds, for: .ready) == .consume)
    #expect(press.handle(up, in: bounds, for: stopped) == .consume)
    let another = Stopwatch.running(since: .now, previous: .seconds(27), choosing: false)
    #expect(press.handle(down, in: bounds, for: running) == .consume)
    #expect(press.handle(up, in: bounds, for: another) == .consume)
}

@Test func clockDragsTheMainFrameButNeverActsLikeItsButtons() throws {
    var press = TimerPress()
    let down = try mouse(.leftMouseDown, 37, 41)
    let drag = try mouse(.leftMouseDragged, 49, 37)
    let up = try mouse(.leftMouseUp, 37, 41)
    let corner = try mouse(.leftMouseDown, 1, 1)
    let context = try mouse(.leftMouseDown, 37, flags: .control)
    for timer in [Stopwatch.ready, running, choosing, stopped, onBreak] {
        let size = TimerShape.size(onBreak: timer.breakStart != nil, scale: 2)
        let frame = CGRect(origin: CGPoint(x: -600, y: 30), size: size)
        func handle(_ event: NSEvent) -> TimerPress.Action {
            press.handle(event, in: frame, for: timer, onClock: true)
        }
        #expect(handle(down) == .consume)
        #expect(handle(up) == .consume)
        #expect(handle(down) == .consume)
        #expect(handle(drag) == .drag(frame.offsetBy(dx: 12, dy: -4)))
        #expect(handle(up) == .consume)
        #expect(handle(corner) == .consume)
        #expect(handle(drag) == .consume)
        #expect(handle(up) == .consume)
        #expect(handle(context) == .forward)
        #expect(handle(up) == .forward)
        #expect(handle(down) == .consume)
        #expect(press.handle(up, in: frame, for: timer) == .consume)
    }
}

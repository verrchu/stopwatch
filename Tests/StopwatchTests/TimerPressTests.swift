import AppKit
import Testing
@testable import Stopwatch

private let bounds = NSRect(origin: .zero, size: TimerView.size)

private func mouse(
    _ type: NSEvent.EventType, _ x: CGFloat, _ y: CGFloat = 40,
    flags: NSEvent.ModifierFlags = []
) throws -> NSEvent {
    try #require(NSEvent.mouseEvent(
        with: type, location: NSPoint(x: x, y: y), modifierFlags: flags, timestamp: 0,
        windowNumber: 0, context: nil, eventNumber: 0, clickCount: 1, pressure: 1
    ))
}

private func click(
    _ x: CGFloat, _ y: CGFloat, timer: Stopwatch, in frame: CGRect = bounds, editing: Bool = false
) throws -> TimerPress.Action {
    var press = TimerPress()
    let down = try mouse(.leftMouseDown, x, y)
    let up = try mouse(.leftMouseUp, x, y)
    #expect(press.handle(down, in: frame, for: timer, editing: editing) == .consume)
    let result = press.handle(up, in: frame, for: timer, editing: editing)
    #expect(press.handle(up, in: frame, for: timer, editing: editing) == .consume)
    return result
}

private let running = Stopwatch.running(since: .now, previous: .seconds(15), controls: .readings)
private let choosing = Stopwatch.running(since: .now, previous: .seconds(15), controls: .choices)
private let picking = Stopwatch.running(since: .now, previous: .seconds(15),
                                        controls: .picker(minutes: 5, opened: .now))
private let stopped = Stopwatch.paused(.init(session: .seconds(12), total: .seconds(27)))

@Test(arguments: [
    (10, 48), (23, 48), (65, 48), (24, 28), (63, 66), (44, 27), (44, 69),
    (163, 72), (163, 39), (262, 48), (361, 72), (361, 39), (474, 48)
])
func labelsDigitsCornersAndBlankGlassNeverActivatePlayback(x: Int, y: Int) throws {
    for timer in [Stopwatch.ready, running, stopped] {
        let action = try click(CGFloat(x), CGFloat(y), timer: timer)
        #expect(action == .consume)
    }
}

@Test(arguments: [(24, 48), (64, 48), (44, 48), (44, 28), (44, 68), (57, 61)])
func onlyTheCircleActivatesPlaybackOrBack(x: Int, y: Int) throws {
    for (timer, expected) in [(running, Stopwatch.Action.choose), (stopped, .start),
                               (choosing, .back), (picking, .back)] {
        let action = try click(CGFloat(x), CGFloat(y), timer: timer)
        #expect(action == .perform(expected))
    }
    for editing in [false, true] {
        let empty = try click(CGFloat(x), CGFloat(y), timer: .ready, editing: editing)
        #expect(empty == .consume)
    }
}

@Test func tolerateJitterButNeverActAfterDraggingBack() throws {
    var press = TimerPress()
    let down = try mouse(.leftMouseDown, 44)
    let jitter = try mouse(.leftMouseDragged, 46, 42)
    let drag = try mouse(.leftMouseDragged, 44, 44)
    let up = try mouse(.leftMouseUp, 44)
    #expect(press.handle(down, in: bounds, for: stopped) == .consume)
    #expect(press.handle(jitter, in: bounds, for: stopped) == .consume)
    #expect(press.handle(up, in: bounds, for: stopped) == .perform(.start))

    #expect(press.handle(down, in: bounds, for: .ready) == .consume)
    let moved = bounds.offsetBy(dx: 0, dy: 4)
    let back = try mouse(.leftMouseDragged, 44, 36)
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

private func dragOrigin(
    _ event: NSEvent, in frame: CGRect, press: inout TimerPress, placement: inout TimerPlacement
) -> CGPoint {
    guard case .drag(let proposed) = press.handle(event, in: frame, for: .ready) else {
        Issue.record("Lost drag before release")
        return frame.origin
    }
    press.applyDrag(proposed, to: &placement)
    return placement.origin(for: frame.size)
}

@Test func incrementalDragFollowsThePointerAndStaysOnItsDisplay() throws {
    let screen = NSRect(x: -1200, y: 48, width: 1200, height: 760)
    var placement = TimerPlacement(visibleFrame: screen)
    var frame = bounds.offsetBy(dx: -506, dy: 200)
    var press = TimerPress()
    let down = try mouse(.leftMouseDown, 33)
    #expect(press.handle(down, in: frame, for: .ready) == .consume)
    // Two steps to the right, then a step past the display edge.
    for (x, expected) in [(43, -496), (42, -487), (83, -484)] {
        let drag = try mouse(.leftMouseDragged, CGFloat(x))
        frame.origin = dragOrigin(drag, in: frame, press: &press, placement: &placement)
        #expect(frame.origin == NSPoint(x: CGFloat(expected), y: 200))
    }
    let up = try mouse(.leftMouseUp, 80)
    #expect(press.handle(up, in: frame, for: .ready) == .consume)

    // A fresh press on Play still needs four points to start a new drag.
    let jitter = try mouse(.leftMouseDragged, 30)
    let drag = try mouse(.leftMouseDragged, 29)
    let release = try mouse(.leftMouseUp, 33)
    #expect(press.handle(down, in: frame, for: .ready) == .consume)
    #expect(press.handle(jitter, in: frame, for: .ready) == .consume)
    let moved = frame.offsetBy(dx: -4, dy: 0)
    #expect(press.handle(drag, in: frame, for: .ready) == .drag(moved))
    #expect(press.handle(release, in: moved, for: .ready) == .consume)
}

@Test(arguments: [
    (-1, 0), (1, 0), (0, -1), (0, 1),
    (-1, -1), (-1, 1), (1, -1), (1, 1)
])
func dragReversesImmediatelyAtEdgesAndCorners(x: Int, y: Int) throws {
    let screen = NSRect(x: -1200, y: 48, width: 1200, height: 760)
    var placement = TimerPlacement(visibleFrame: screen)
    let halfX = (screen.width - bounds.width) / 2
    let halfY = (screen.height - bounds.height) / 2
    var frame = bounds.offsetBy(dx: screen.minX + halfX, dy: screen.minY + halfY)
    let edge = frame.offsetBy(dx: CGFloat(x) * halfX, dy: CGFloat(y) * halfY)
    var press = TimerPress()
    let down = try mouse(.leftMouseDown, 44, 48)
    #expect(press.handle(down, in: frame, for: .ready) == .consume)

    // Move the pointer in screen coordinates. AppKit reports it relative to the moving panel.
    for (overrun, inward) in [(0, 0), (32, 0), (31, 1), (28, 4)] {
        let drag = try mouse(.leftMouseDragged,
                             edge.minX + 44 + CGFloat(x * overrun) - frame.minX,
                             edge.minY + 48 + CGFloat(y * overrun) - frame.minY)
        frame.origin = dragOrigin(drag, in: frame, press: &press, placement: &placement)
        #expect(frame == edge.offsetBy(dx: CGFloat(-x * inward), dy: CGFloat(-y * inward)))
    }
    let up = try mouse(.leftMouseUp, 44 + CGFloat(x * 32), 48 + CGFloat(y * 32))
    #expect(press.handle(up, in: frame, for: .ready) == .consume)
}

@Test(arguments: [CGFloat(-0.5), 0.5], [false, true])
func halfPointDragsSurviveWindowRounding(step: CGFloat, alongEdge: Bool) throws {
    let screen = NSRect(x: -1200, y: 48, width: 1200, height: 760)
    var placement = TimerPlacement(visibleFrame: screen)
    var frame = bounds.offsetBy(dx: -840, dy: 300)
    var press = TimerPress()
    let down = try mouse(.leftMouseDown, 44, 48)
    #expect(press.handle(down, in: frame, for: .ready) == .consume)

    // Start the drag, then move in half points while the displayed panel rounds down.
    // At the top edge, keep pushing upward to clamp only the vertical movement.
    let startX = frame.minX + 8
    let startY = alongEdge ? screen.maxY - frame.height : frame.minY
    for i in 0...12 {
        let x = startX + CGFloat(i) * step
        let y = startY + (alongEdge ? CGFloat(i) : 0)
        let drag = try mouse(.leftMouseDragged, x + 44 - frame.minX, y + 48 - frame.minY)
        frame.origin = dragOrigin(drag, in: frame, press: &press, placement: &placement)
        frame.origin.x.round(.down)
    }
    #expect(frame.minX == startX + 12 * step)
    #expect(frame.minY == startY)
}

@Test func ignoreTransparentCornersAndReleasesOutsideTheCapsule() throws {
    var press = TimerPress()
    let corner = try mouse(.leftMouseDown, 3, 3)
    let cornerUp = try mouse(.leftMouseUp, 3, 3)
    let edge = try mouse(.leftMouseDown, 1, 70)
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

private let onBreak = Stopwatch.onBreak(.init(session: .seconds(3), total: .seconds(6)),
                                        since: .now, planned: .seconds(300))

@Test func expandedPanelKeepsOnlyThePlayCircleActive() throws {
    let frame = CGRect(origin: .zero, size: TimerShape.size(onBreak: true))
    let centerY: CGFloat = 75
    for dy: CGFloat in [-20, 0, 20] {
        let action = try click(44, centerY + dy, timer: onBreak, in: frame)
        #expect(action == .perform(.start))
    }
    for dy: CGFloat in [-21, 21] {
        let action = try click(44, centerY + dy, timer: onBreak, in: frame)
        #expect(action == .consume)
    }
    // AppKit measures y from the bottom. Check the bubble, overlap and original circle center.
    for (x, y, inside) in [
        (163, 1, true), (113, 20, true), (163, 35, true), (360, 75, true), (44, 48, true),
        (97, 1, false), (163, -1, false), (256, 20, false), (400, 26, false), (2, 163, false)
    ] {
        let point = CGPoint(x: x, y: y)
        #expect(TimerShape.contains(windowPoint: point, in: frame.size) == inside)
        let action = try click(point.x, point.y, timer: onBreak, in: frame)
        #expect(action == .consume)
    }
}

@Test func draggingOrContextClickingTheBreakBubbleDoesNotStartANewSession() throws {
    let frame = CGRect(origin: .zero, size: TimerShape.size(onBreak: true))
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
    timer.perform(.chooseBreak, at: start + .seconds(2720))
    timer.perform(.takeBreak, at: start + .seconds(2720))
    let paused = TimerStatus(timer)
    let last = paused.description(task: "Writing", session: "00:45:20", total: "02:15:20",
                                  breakTime: "05:12")
    #expect(last == "On break, Writing, Last session 00:45:20, Task total 02:15:20, Break 05:12")

    timer.perform(.start, at: start + .seconds(3032))
    let running = TimerStatus(timer)
    let next = running.description(task: "Writing", session: "00:00:00", total: "02:15:20",
                                   breakTime: nil)
    #expect(next == "Running, Writing, Session 00:00:00, Task total 02:15:20")
}

@Test(arguments: [(71, 48), (163, 15), (163, 48), (163, 81), (256, 48), (83, 27)])
func clickInsideRoundedChoicesSelectsTheVisibleButton(x: Int, y: Int) throws {
    let left = try click(CGFloat(x), CGFloat(y), timer: choosing)
    let right = try click(CGFloat(x + 198), CGFloat(y), timer: choosing)
    #expect(left == .perform(.chooseBreak))
    #expect(right == .perform(.pause))
}

@Test(arguments: [
    (10, 48), (24, 28), (64, 67), (67, 48), (70, 48), (71, 15), (72, 79),
    (163, 13), (163, 83), (255, 17), (257, 48), (262, 48), (268, 48),
    (269, 15), (361, 13), (361, 83), (453, 81), (455, 48), (474, 48)
])
func gapsDividerAndRoundedCutoutsCannotStopWork(x: Int, y: Int) throws {
    let action = try click(CGFloat(x), CGFloat(y), timer: choosing)
    #expect(action == .consume)
}

@Test func oneReleaseCannotOpenAndSelectAChoice() throws {
    var press = TimerPress()
    var timer = running
    let down = try mouse(.leftMouseDown, 44, 48)
    let up = try mouse(.leftMouseUp, 44, 48)
    #expect(press.handle(down, in: bounds, for: timer) == .consume)
    #expect(press.handle(up, in: bounds, for: timer) == .perform(.choose))
    timer.perform(.choose)
    #expect(press.handle(up, in: bounds, for: timer) == .consume)
    #expect(press.handle(down, in: bounds, for: timer) == .consume)
    #expect(press.handle(up, in: bounds, for: timer) == .perform(.back))
}

@Test(arguments: [44, 67, 163, 262, 361, 467])
func draggingContextClicksAndSwitchingDisplaysCannotChooseAnAction(x: Int) throws {
    var press = TimerPress()
    var timer = Stopwatch.running(since: .now, previous: .zero, controls: .choices)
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

@Test(arguments: [23, 64, 70, 256, 268, 454])
func crossingAButtonEdgeInEitherDirectionCancelsTheClick(x: Int) throws {
    for (start, end) in [(x, x + 1), (x + 1, x)] {
        var press = TimerPress()
        let down = try mouse(.leftMouseDown, CGFloat(start), 48)
        let up = try mouse(.leftMouseUp, CGFloat(end), 48)
        #expect(press.handle(down, in: bounds, for: choosing) == .consume)
        #expect(press.handle(up, in: bounds, for: choosing) == .consume)
    }
}

@Test(arguments: [CGFloat(1), CGFloat(2)])
func onePixelInsideAndOutsideEachButton(scale: CGFloat) throws {
    let step = 1 / scale
    for (x, expected) in [(23.5, Stopwatch.Action.back), (70.5, .chooseBreak), (268.5, .pause)] {
        let inside = try click(x + step, 48, timer: choosing)
        let outside = try click(x - step, 48, timer: choosing)
        #expect(inside == .perform(expected))
        #expect(outside == .consume)
    }
}

@Test func fractionalPixelCentersFollowTheCurvesAtBothScales() throws {
    // Along each arc, move a single physical pixel toward the top of the panel.
    for (x, y, step, expected) in [
        (27.5, 59.5, 1.0, Stopwatch.Action.back),
        (26.75, 58.75, 0.5, .back),
        (96.5, 80.5, 1.0, .chooseBreak),
        (97.75, 81.25, 0.5, .chooseBreak),
        (295.75, 81.25, 0.5, .pause)
    ] {
        let inside = try click(x, y, timer: choosing)
        let outside = try click(x, y + step, timer: choosing)
        #expect(inside == .perform(expected))
        #expect(outside == .consume)
    }
}

@Test func aNewSessionOnAnotherDisplayCancelsAnOldPressEvenOnTheSameButton() throws {
    var press = TimerPress()
    let down = try mouse(.leftMouseDown, 44, 48)
    let up = try mouse(.leftMouseUp, 44, 48)
    #expect(press.handle(down, in: bounds, for: .ready) == .consume)
    #expect(press.handle(up, in: bounds, for: stopped) == .consume)
    let another = Stopwatch.running(since: .now, previous: .seconds(27), controls: .readings)
    #expect(press.handle(down, in: bounds, for: running) == .consume)
    #expect(press.handle(up, in: bounds, for: another) == .consume)
}

@Test(arguments: [56, 142, 320, 420])
func clockTaskNameAndHeaderDragWithoutChangingTheTimer(x: Int) throws {
    for timer in [Stopwatch.ready, running, choosing, picking, stopped, onBreak] {
        let size = TimerShape.size(onBreak: timer.breakStart != nil)
        let frame = CGRect(origin: CGPoint(x: -600, y: 30), size: size)
        let y = size.height - 26
        let down = try mouse(.leftMouseDown, CGFloat(x), y)
        let drag = try mouse(.leftMouseDragged, CGFloat(x) + 12, y - 4)
        let up = try mouse(.leftMouseUp, CGFloat(x), y)
        let context = try mouse(.leftMouseDown, CGFloat(x), y, flags: .control)
        var press = TimerPress()
        #expect(press.handle(down, in: frame, for: timer) == .consume)
        let createsTask = timer == .ready && x >= 320
        let expected = createsTask ? TimerPress.Action.edit(.create) : .consume
        #expect(press.handle(up, in: frame, for: timer) == expected)
        #expect(press.handle(down, in: frame, for: timer) == .consume)
        #expect(press.handle(drag, in: frame, for: timer) == .drag(frame.offsetBy(dx: 12, dy: -4)))
        #expect(press.handle(up, in: frame, for: timer) == .consume)
        #expect(press.handle(context, in: frame, for: timer) == .forward)
        #expect(press.handle(up, in: frame, for: timer) == .forward)
    }
}

@Test func sliderRoundsToTheNearestMarkAndClampsTheInactiveInterval() {
    // Positions are relative to the row after Back. Zero is one interval before 5.
    for i in 0...12 {
        let x = 84 + 15 * CGFloat(i)
        let minutes = max(5, i * 5)
        for offset: CGFloat in [-7.49, 0, 7.49] {
            #expect(BreakPickerLayout.minutes(at: x + offset) == minutes)
        }
        #expect(BreakPickerLayout.minutes(at: x + 7.5) == min(60, (i + 1) * 5))
    }
    #expect(BreakPickerLayout.minutes(at: -400) == 5)
    #expect(BreakPickerLayout.minutes(at: 800) == 60)
}

@Test func cupAndValueDoNotActLikeTheOldBreakAndPauseButtons() throws {
    for x: CGFloat in [73, 93, 113] {
        #expect(try click(x, 48, timer: picking) == .perform(.takeBreak))
    }
    for x: CGFloat in [72, 114, 122, 360, 413] {
        #expect(try click(x, 48, timer: picking) == .consume)
    }
    for x: CGFloat in [93, 413] {
        let down = try mouse(.leftMouseDown, x, 48)
        let drag = try mouse(.leftMouseDragged, x + 4, 48)
        let up = try mouse(.leftMouseUp, x, 48)
        var press = TimerPress()
        #expect(press.handle(down, in: bounds, for: picking) == .consume)
        #expect(press.handle(drag, in: bounds, for: picking) == .drag(bounds.offsetBy(dx: 4, dy: 0)))
        #expect(press.handle(up, in: bounds, for: picking) == .consume)
    }
}

@Test func sliderDragNeverMovesTheWidgetOrPressesAButtonEvenOutsideThePanel() throws {
    var timer = picking
    var press = TimerPress()
    // AppKit coordinates include the inset and Back. Drag across both labels and the cup.
    for (type, x, y, minutes) in [
        (NSEvent.EventType.leftMouseDown, 238.5, 48.0, 30),
        (.leftMouseDragged, 348.5, 48, 60),
        (.leftMouseDragged, 540, -40, 60),
        (.leftMouseDragged, 131.5, 48, 5),
        (.leftMouseDragged, 148.5, 48, 5),
        (.leftMouseDragged, 163.5, 48, 5),
        (.leftMouseDragged, 208.5, 120, 20),
        (.leftMouseUp, 93, 48, 5)
    ] {
        let event = try mouse(type, x, y)
        let result = press.handle(event, in: bounds, for: timer)
        #expect(result == .perform(.setBreakMinutes(minutes)))
        if case let .perform(action) = result { timer.perform(action) }
        #expect(timer.breakMinutes == minutes)
        #expect(timer.isRunning)
    }
    let up = try mouse(.leftMouseUp, 93, 48)
    #expect(press.handle(up, in: bounds, for: timer) == .consume)
}

@Test(arguments: [93, 163])
func staleCupAndSliderGesturesCannotAffectAnotherChoice(x: Int) throws {
    let down = try mouse(.leftMouseDown, CGFloat(x), 48)
    let up = try mouse(.leftMouseUp, CGFloat(x), 48)
    var press = TimerPress()
    var timer = picking
    let expected: TimerPress.Action = x == 93 ? .consume : .perform(.setBreakMinutes(5))
    #expect(press.handle(down, in: bounds, for: timer) == expected)
    timer.perform(.setBreakMinutes(35))
    #expect(press.handle(up, in: bounds, for: timer) == .consume)
    timer = picking
    #expect(press.handle(down, in: bounds, for: timer) == expected)
    timer.perform(.back)
    timer.perform(.choose)
    timer.perform(.chooseBreak, at: .now + .seconds(1))
    #expect(timer.breakMinutes == 5)
    #expect(press.handle(up, in: bounds, for: timer) == .consume)
    #expect(press.handle(down, in: bounds, for: timer) == expected)
    #expect(press.handle(up, in: bounds, for: running) == .consume)
    let context = try mouse(.leftMouseDown, CGFloat(x), 48, flags: .control)
    #expect(press.handle(context, in: bounds, for: timer) == .forward)
    #expect(press.handle(up, in: bounds, for: timer) == .forward)
}

@Test func firstTaskControlsRespectTheVisibleCapsules() throws {
    let y: CGFloat = 114
    for x: CGFloat in [158, 304, 450] {
        #expect(try click(x, y, timer: .ready) == .edit(.create))
    }
    for (x, y): (CGFloat, CGFloat) in [
        (142, 114), (156, 114), (452, 114), (158, 99), (449, 125), (304, 95), (304, 133)
    ] {
        #expect(try click(x, y, timer: .ready) == .consume)
    }
    #expect(try click(393, y, timer: .ready, editing: true) == .edit(.start))
    #expect(try click(434, y, timer: .ready, editing: true) == .edit(.cancel))
    for (x, y): (CGFloat, CGFloat) in [
        (372, 114), (379, 130), (413, 114), (419, 128), (452, 114), (434, 132)
    ] {
        #expect(try click(x, y, timer: .ready, editing: true) == .consume)
    }
}

@Test func selectingTextForwardsTheWholeGestureWithoutMovingThePanel() throws {
    var press = TimerPress()
    let down = try mouse(.leftMouseDown, 212, 114)
    let drag = try mouse(.leftMouseDragged, 420, 20)
    let up = try mouse(.leftMouseUp, 393, 114)
    for event in [down, drag, up] {
        #expect(press.handle(event, in: bounds, for: .ready, editing: true) == .forward)
    }
    #expect(press.handle(up, in: bounds, for: .ready, editing: true) == .consume)
}

@Test(arguments: [(300, false), (393, true), (434, true)])
func firstTaskButtonsSupportDragsAndRejectStaleReleases(x: Int, editing: Bool) throws {
    var press = TimerPress()
    let down = try mouse(.leftMouseDown, CGFloat(x), 114)
    let drag = try mouse(.leftMouseDragged, CGFloat(x) + 6, 116)
    let up = try mouse(.leftMouseUp, CGFloat(x), 114)
    let moved = bounds.offsetBy(dx: 6, dy: 2)
    #expect(press.handle(down, in: bounds, for: .ready, editing: editing) == .consume)
    #expect(press.handle(drag, in: bounds, for: .ready, editing: editing) == .drag(moved))
    #expect(press.handle(up, in: moved, for: .ready, editing: editing) == .consume)
    #expect(press.handle(down, in: bounds, for: .ready, editing: editing) == .consume)
    #expect(press.handle(up, in: bounds, for: .ready, editing: !editing) == .consume)
    #expect(press.handle(down, in: bounds, for: .ready, editing: editing) == .consume)
    #expect(press.handle(up, in: bounds, for: running, editing: false) == .consume)
}

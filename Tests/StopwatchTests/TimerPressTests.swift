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

@Test(arguments: [
    (3, 41), (37, 41), (156, 65), (156, 32), (255, 41), (354, 65), (354, 32), (467, 41)
])
func clickAnywhereOnTheCapsuleTogglesOnlyOnce(x: Int, y: Int) throws {
    var press = TimerPress()
    let down = try mouse(.leftMouseDown, CGFloat(x), CGFloat(y))
    let up = try mouse(.leftMouseUp, CGFloat(x), CGFloat(y))
    #expect(press.handle(down, in: bounds) == .consume)
    #expect(press.handle(up, in: bounds) == .toggle)
    #expect(press.handle(up, in: bounds) == .forward)
}

@Test func tolerateJitterButNeverToggleAfterDraggingBack() throws {
    var press = TimerPress()
    let down = try mouse(.leftMouseDown, 80)
    let jitter = try mouse(.leftMouseDragged, 82, 35)
    let drag = try mouse(.leftMouseDragged, 80, 37)
    let up = try mouse(.leftMouseUp, 80)
    #expect(press.handle(down, in: bounds) == .consume)
    #expect(press.handle(jitter, in: bounds) == .consume)
    #expect(press.handle(up, in: bounds) == .toggle)

    #expect(press.handle(down, in: bounds) == .consume)
    let moved = bounds.offsetBy(dx: 0, dy: 4)
    let back = try mouse(.leftMouseDragged, 80, 29)
    #expect(press.handle(drag, in: bounds) == .drag(moved))
    #expect(press.handle(back, in: moved) == .drag(bounds))
    #expect(press.handle(up, in: bounds) == .consume)
    #expect(press.handle(up, in: bounds) == .forward)
}

@Test func oneDragEventMovesThePanelBeforeRelease() throws {
    var press = TimerPress()
    let original = bounds.offsetBy(dx: 3792, dy: 869)
    let moved = bounds.offsetBy(dx: 3673, dy: 845)
    let down = try mouse(.leftMouseDown, 174, 37)
    let drag = try mouse(.leftMouseDragged, 55, 13)
    let up = try mouse(.leftMouseUp, 174, 37)
    #expect(press.handle(down, in: original) == .consume)
    #expect(press.handle(drag, in: original) == .drag(moved))
    #expect(press.handle(up, in: moved) == .consume)
    #expect(press.handle(down, in: moved) == .consume)
    #expect(press.handle(up, in: moved) == .toggle)
}

@Test func incrementalDragFollowsThePointerAndStaysOnItsDisplay() throws {
    let screen = NSRect(x: -1200, y: 48, width: 1200, height: 760)
    var placement = TimerPlacement(visibleFrame: screen)
    var frame = bounds.offsetBy(dx: -506, dy: 200)
    var press = TimerPress()
    let down = try mouse(.leftMouseDown, 33)
    #expect(press.handle(down, in: frame) == .consume)
    // Two steps to the right, a step past the display edge, then a small move back.
    for (x, expected) in [(43, -496), (53, -476), (83, -470), (31, -472)] {
        let drag = try mouse(.leftMouseDragged, CGFloat(x))
        guard case .drag(let proposed) = press.handle(drag, in: frame) else {
            Issue.record("Lost drag before release")
            return
        }
        placement.move(to: proposed)
        frame.origin = placement.origin(for: frame.size)
        #expect(frame.origin == NSPoint(x: CGFloat(expected), y: 200))
    }
    let up = try mouse(.leftMouseUp, 33)
    #expect(press.handle(up, in: frame) == .consume)
}

@Test func ignoreTransparentCornersAndReleasesOutsideTheCapsule() throws {
    var press = TimerPress()
    let corner = try mouse(.leftMouseDown, 3, 3)
    let cornerUp = try mouse(.leftMouseUp, 3, 3)
    let edge = try mouse(.leftMouseDown, 1)
    let outside = try mouse(.leftMouseUp, -1)
    let distant = try mouse(.leftMouseUp, 100)
    #expect(press.handle(corner, in: bounds) == .consume)
    #expect(press.handle(cornerUp, in: bounds) == .forward)
    #expect(press.handle(edge, in: bounds) == .consume)
    #expect(press.handle(outside, in: bounds) == .consume)
    #expect(press.handle(edge, in: bounds) == .consume)
    #expect(press.handle(distant, in: bounds) == .consume)
}

@Test func contextClicksGoToTheMenuWithoutToggling() throws {
    var press = TimerPress()
    let control = try mouse(.leftMouseDown, 36, flags: .control)
    let right = try mouse(.rightMouseDown, 36)
    let up = try mouse(.leftMouseUp, 36)
    #expect(press.handle(control, in: bounds) == .forward)
    #expect(press.handle(up, in: bounds) == .forward)
    #expect(press.handle(right, in: bounds) == .forward)
    #expect(press.handle(up, in: bounds) == .forward)
}

@MainActor
@Test func currentStateAndNextActionDifferEvenAtZeroSeconds() {
    let session = TimerSession()
    let start = ContinuousClock.now
    for (name, action, symbol, label) in [
        ("Ready", "Start timer", "play.fill", "Session"),
        ("Running", "Pause timer", "waveform", "Session"),
        ("Paused", "Start a new session", "pause.fill", "Last session"),
        ("Running", "Pause timer", "waveform", "Session")
    ] {
        let status = TimerStatus(session.timer)
        #expect(session.reading.session.timerDisplay == "00:00:00")
        #expect(session.reading.total.timerDisplay == "00:00:00")
        #expect(status.sessionLabel == label)
        #expect(status.name == name)
        #expect(status.action == action)
        #expect(status.symbol == symbol)
        session.toggle(at: start)
    }
}

@Test(arguments: [CGFloat(1), CGFloat(2)])
func oneClickTargetCoversBothCapsulesAndTheirOverlap(scale: CGFloat) throws {
    let frame = CGRect(origin: .zero, size: TimerShape.size(paused: true, scale: scale))
    // AppKit coordinates from the bottom of the expanded panel.
    for (x, y, inside) in [
        (156, 1, true), (113, 20, true), (156, 35, true), (353, 70, true),
        (97, 1, false), (156, -1, false), (256, 20, false), (400, 28, false), (2, 108, false)
    ] {
        var press = TimerPress()
        let down = try mouse(.leftMouseDown, CGFloat(x), CGFloat(y))
        let up = try mouse(.leftMouseUp, CGFloat(x), CGFloat(y))
        #expect(press.handle(down, in: frame) == .consume)
        #expect(press.handle(up, in: frame) == (inside ? .toggle : .forward))
    }
}

@Test func draggingOrContextClickingTheBreakBubbleDoesNotStartANewSession() throws {
    let frame = CGRect(origin: .zero, size: TimerShape.size(paused: true, scale: 2))
    var press = TimerPress()
    let down = try mouse(.leftMouseDown, 156, 10)
    let drag = try mouse(.leftMouseDragged, 180, 15)
    let up = try mouse(.leftMouseUp, 156, 10)
    let moved = frame.offsetBy(dx: 24, dy: 5)
    #expect(press.handle(down, in: frame) == .consume)
    #expect(press.handle(drag, in: frame) == .drag(moved))
    #expect(press.handle(up, in: moved) == .consume)
    let right = try mouse(.rightMouseDown, 156, 10)
    let control = try mouse(.leftMouseDown, 156, 10, flags: .control)
    #expect(press.handle(right, in: moved) == .forward)
    #expect(press.handle(control, in: moved) == .forward)
    #expect(press.handle(up, in: moved) == .forward)
}

@Test func accessibilityIncludesTheBreakOnlyWhilePaused() {
    var timer = Stopwatch.ready
    let start = ContinuousClock.now
    timer.toggle(at: start)
    timer.toggle(at: start + .seconds(2720))
    let paused = TimerStatus(timer)
    let last = paused.description(session: "00:45:20", total: "02:15:20", breakTime: "05:12")
    #expect(last == "Paused, Last session 00:45:20, Total 02:15:20, Break 05:12")

    timer.toggle(at: start + .seconds(3032))
    let running = TimerStatus(timer)
    let next = running.description(session: "00:00:00", total: "02:15:20", breakTime: nil)
    #expect(next == "Running, Session 00:00:00, Total 02:15:20")
}

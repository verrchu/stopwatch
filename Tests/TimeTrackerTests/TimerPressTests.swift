import AppKit
import Testing
@testable import TimeTracker

private let bounds = NSRect(x: 0, y: 0, width: 264, height: 67)

private func mouse(
    _ type: NSEvent.EventType, _ x: CGFloat, _ y: CGFloat = 33,
    flags: NSEvent.ModifierFlags = []
) throws -> NSEvent {
    try #require(NSEvent.mouseEvent(
        with: type, location: NSPoint(x: x, y: y), modifierFlags: flags, timestamp: 0,
        windowNumber: 0, context: nil, eventNumber: 0, clickCount: 1, pressure: 1
    ))
}

@Test(arguments: [3, 33, 60, 137, 259])
func clickAnywhereOnTheCapsuleTogglesOnlyOnce(x: Int) throws {
    var press = TimerPress()
    let down = try mouse(.leftMouseDown, CGFloat(x))
    let up = try mouse(.leftMouseUp, CGFloat(x))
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
    #expect(press.handle(drag, in: bounds) == .drag(down))
    #expect(press.handle(jitter, in: bounds) == .forward)
    #expect(press.handle(up, in: bounds) == .forward)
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
    for (name, action, symbol) in [
        ("Ready", "Start", "play.fill"),
        ("Running", "Pause", "waveform"),
        ("Paused", "Resume", "pause.fill"),
        ("Running", "Pause", "waveform")
    ] {
        let status = TimerStatus(session.timer)
        #expect(session.elapsed.timerDisplay == "00:00:00")
        #expect(status.name == name)
        #expect(status.action == action)
        #expect(status.symbol == symbol)
        session.toggle(at: start)
    }
}

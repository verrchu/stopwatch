import SwiftUI
import Testing
@testable import Stopwatch

@Test func onlyAccessibilitySettingsDarkenTheGlass() {
    #expect(TimerGlass.backingOpacity(contrast: .standard, reduceTransparency: false) == 0)
    #expect(TimerGlass.backingOpacity(contrast: .increased, reduceTransparency: false) == 0.5)
    #expect(TimerGlass.backingOpacity(contrast: .standard, reduceTransparency: true) == 1)
    #expect(TimerGlass.backingOpacity(contrast: .increased, reduceTransparency: true) == 1)
}

@Test func statusExplainsTheNextActionEvenWhenBothReadingsAreZero() {
    var timer = Stopwatch.ready
    let now = ContinuousClock.now
    for (name, action, symbol, label, next) in [
        ("Ready", "Start timer", "play.fill", "Session", Stopwatch.Action.start),
        ("Running", "Choose Break or Pause", "pause.fill", "Session", .pause),
        ("Paused", "Start a new session", "play.fill", "Last session", .start),
        ("Running", "Choose Break or Pause", "pause.fill", "Session", .takeBreak),
        ("On break", "Start a new session", "play.fill", "Last session", .start)
    ] {
        let status = TimerStatus(timer)
        #expect(timer.reading(at: now) == .init(session: .zero, total: .zero))
        #expect(status.name == name)
        #expect(status.action == action)
        #expect(status.symbol == symbol)
        #expect(status.foreground == (timer.isRunning ? TimerStatus.mint : Color.white))
        #expect(status.sessionLabel == label)
        if timer.isRunning { timer.perform(.choose, at: now) }
        timer.perform(next, at: now)
    }
}

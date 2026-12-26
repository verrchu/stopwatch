import SwiftUI
import Testing
@testable import Stopwatch

@Test func onlyAccessibilitySettingsDarkenTheGlass() {
    #expect(TimerGlass<Capsule>.backingOpacity(contrast: .standard, reduceTransparency: false) == 0)
    #expect(TimerGlass<Capsule>.backingOpacity(contrast: .increased, reduceTransparency: false) == 0.5)
    #expect(TimerGlass<Capsule>.backingOpacity(contrast: .standard, reduceTransparency: true) == 1)
    #expect(TimerGlass<Capsule>.backingOpacity(contrast: .increased, reduceTransparency: true) == 1)
}

@Test func hoverBrightensTheButtonFillAndBothEdges() {
    let rest = ButtonLight(hovered: false, reduceMotion: false)
    let hover = ButtonLight(hovered: true, reduceMotion: false)
    #expect(rest.fill == [0.09, 0.03])
    #expect(hover.fill == [0.15, 0.09])
    #expect(rest.rim == [0.32, 0.05, 0.015, 0.04, 0.20])
    #expect(hover.rim == [0.47, 0.09, 0.03, 0.065, 0.34])
}

@Test(arguments: [false, true])
func reduceMotionKeepsBothButtonTreatmentsWithoutAnimation(hovered: Bool) {
    let normal = ButtonLight(hovered: hovered, reduceMotion: false)
    let reduced = ButtonLight(hovered: hovered, reduceMotion: true)
    #expect(normal.animation == .easeInOut(duration: 0.14))
    #expect(reduced.animation == nil)
    #expect(reduced.fill == normal.fill)
    #expect(reduced.rim == normal.rim)
}

@Test func statusExplainsTheNextActionEvenWhenBothReadingsAreZero() {
    var timer = Stopwatch.ready
    let now = ContinuousClock.now
    for (name, action, symbol, label, next) in [
        ("Ready", "Play", "play.fill", "Session", Stopwatch.Action.start),
        ("Running", "Choose Break or Pause", "pause.fill", "Session", .pause),
        ("Paused", "Start a new session", "play.fill", "Last session", .start),
        ("Running", "Choose Break or Pause", "pause.fill", "Session", .chooseBreak),
        ("Running", "Choose break duration", "pause.fill", "Session", .takeBreak),
        ("On break", "Start a new session", "play.fill", "Last session", .start)
    ] {
        let status = TimerStatus(timer)
        #expect(timer.reading(at: now) == .init(session: .zero, total: .zero))
        #expect(status.display(.zero) == (timer == .ready ? "--:--:--" : "00:00:00"))
        #expect(status.name == name)
        #expect(status.action == action)
        #expect(status.symbol == symbol)
        #expect(status.foreground == (timer.isRunning ? TimerStatus.mint : Color.white))
        #expect(status.sessionLabel == label)
        if timer.isRunning && !timer.isChoosing { timer.perform(.choose, at: now) }
        timer.perform(next, at: now)
    }
}

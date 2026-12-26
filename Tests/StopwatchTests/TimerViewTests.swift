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

@Test(arguments: [
    (-1, 20, "00:00:00", "00:20:00", 0.0),
    (0, 20, "00:00:00", "00:20:00", 0.0),
    (300, 20, "00:05:00", "00:20:00", 0.25),
    (600, 20, "00:10:00", "00:20:00", 0.5),
    (1200, 20, "00:20:00", "00:20:00", 1.0),
    (1201, 20, "00:20:01", "00:20:00", 1.0),
    (300, 60, "00:05:00", "01:00:00", 1.0 / 12),
    (3661, 60, "01:01:01", "01:00:00", 1.0)
])
func breakReadingsAndProgress(
    seconds: Int, minutes: Int, elapsed: String, allotted: String, progress: Double
) throws {
    let work = Stopwatch.Reading(session: .seconds(45), total: .seconds(123))
    let timer = Stopwatch.onBreak(work, since: .now, planned: .seconds(minutes * 60))
    let status = TimerStatus(timer, breakDuration: .seconds(seconds))
    let time = try #require(status.breakTime)
    #expect(time.elapsed == elapsed)
    #expect(time.allotted == allotted)
    #expect(time.progress == CGFloat(progress))
}

@MainActor
@Test(arguments: [CGFloat(0), 0.25, 0.5, 1], [CGFloat(1), 2])
func breakFillClipsToTheWholeCapsule(progress: CGFloat, scale: CGFloat) throws {
    let size = TimerShape.capsule
    let fill = BreakFill(progress: progress)
        .frame(width: size.width, height: size.height)
        .background { Color.black }
    let renderer = ImageRenderer(content: fill)
    renderer.scale = scale
    let image = try #require(renderer.cgImage)
    let pixels = NSBitmapImageRep(cgImage: image)

    func filled(_ x: CGFloat, _ y: CGFloat) throws -> Bool {
        let color = try #require(pixels.colorAt(x: Int(x * scale), y: Int(y * scale)))
        return color.blueComponent > 0.3
    }

    // Play is 37 points from the left. Sample on both sides of the quarter and half marks.
    for x: CGFloat in [2, 37, 116, 119, 233, 237, 467] {
        #expect(try filled(x, 41) == (x < size.width * progress))
    }
    #expect(try !filled(2, 2))
    #expect(try !filled(467, 2))
    #expect(try filled(115, 2) == (progress >= 0.25))
}

import Testing
@testable import TimeTracker

@Test func startStopAndResume() {
    let start = ContinuousClock.now
    var timer = Stopwatch.ready
    #expect(!timer.isRunning)
    #expect(timer.elapsed(at: start) == .zero)

    timer.toggle(at: start)
    #expect(timer.isRunning)
    #expect(timer.elapsed(at: start + .milliseconds(101)) == .milliseconds(101))

    timer.toggle(at: start + .milliseconds(1250))
    #expect(timer == .stopped(.milliseconds(1250)))
    #expect(timer.elapsed(at: start + .seconds(60)) == .milliseconds(1250))

    timer.toggle(at: start + .seconds(60))
    #expect(timer.elapsed(at: start + .seconds(61)) == .milliseconds(2250))
    timer.toggle(at: start + .seconds(64))
    timer.toggle(at: start + .seconds(120))
    timer.toggle(at: start + .seconds(121))
    #expect(timer == .stopped(.milliseconds(6250)))
}

@Test func stoppingImmediatelyStillOffersResume() {
    let start = ContinuousClock.now
    var timer = Stopwatch.ready
    timer.toggle(at: start)
    timer.toggle(at: start)
    #expect(timer == .stopped(.zero))
    #expect(!timer.isRunning)
}

@Test func submillisecondIntervalsAccumulateWithoutRounding() {
    let start = ContinuousClock.now
    var timer = Stopwatch.ready
    for offset in 0..<3 {
        let instant = start + .seconds(offset)
        timer.toggle(at: instant)
        timer.toggle(at: instant + .microseconds(400))
    }
    #expect(timer == .stopped(.microseconds(1200)))
    #expect(timer.elapsed().timerDisplay == "00:00:00.001")
}

@Test(arguments: [
    (Duration.zero, "00:00:00.000"),
    (.microseconds(999_999), "00:00:00.999"),
    (.seconds(1), "00:00:01.000"),
    (.milliseconds(59_999), "00:00:59.999"),
    (.seconds(60), "00:01:00.000"),
    (.milliseconds(3_599_999), "00:59:59.999"),
    (.seconds(3600), "01:00:00.000"),
    (.milliseconds(86_400_007), "24:00:00.007"),
    (.seconds(360_000), "100:00:00.000"),
])
func formatsElapsedTime(duration: Duration, expected: String) {
    #expect(duration.timerDisplay == expected)
}

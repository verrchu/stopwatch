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

@Test func shortIntervalsAccumulateAcrossASecondWithoutRounding() {
    let start = ContinuousClock.now
    var timer = Stopwatch.ready
    for offset in 0..<3 {
        let instant = start + .seconds(offset)
        timer.toggle(at: instant)
        timer.toggle(at: instant + .nanoseconds(333_333_334))
    }
    #expect(timer == .stopped(.nanoseconds(1_000_000_002)))
    #expect(timer.elapsed().timerDisplay == "00:00:01")
}

@Test func displayChangesAtElapsedSecondBoundariesOnlyWhileRunning() {
    let start = ContinuousClock.now
    var timer = Stopwatch.ready
    #expect(timer.nextDisplayChange(after: start) == nil)

    timer.toggle(at: start)
    #expect(timer.nextDisplayChange(after: start) == start + .seconds(1))
    timer.toggle(at: start + .milliseconds(900))
    #expect(timer.nextDisplayChange(after: start + .seconds(1)) == nil)

    let resume = start + .seconds(60)
    timer.toggle(at: resume)
    #expect(timer.nextDisplayChange(after: resume) == resume + .milliseconds(100))
    let late = resume + .milliseconds(3250)
    #expect(timer.elapsed(at: late).timerDisplay == "00:00:04")
    #expect(timer.nextDisplayChange(after: late) == resume + .milliseconds(4100))
}

@Test(arguments: [
    (Duration.zero, "00:00:00"),
    (.nanoseconds(999_999_999), "00:00:00"),
    (.seconds(1), "00:00:01"),
    (.milliseconds(59_999), "00:00:59"),
    (.seconds(60), "00:01:00"),
    (.milliseconds(3_599_999), "00:59:59"),
    (.seconds(3600), "01:00:00"),
    (.milliseconds(86_400_007), "24:00:00"),
    (.milliseconds(359_999_999), "99:59:59"),
    (.seconds(360_000), "100:00:00"),
    (.seconds(3_600_061), "1000:01:01"),
])
func formatsElapsedTime(duration: Duration, expected: String) {
    #expect(duration.timerDisplay == expected)
}

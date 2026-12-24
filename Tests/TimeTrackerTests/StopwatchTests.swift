import Testing
@testable import TimeTracker

@Test func breakFreezesBothReadingsAndNextStartResetsJustTheSession() {
    var timer = Stopwatch.ready
    let start = ContinuousClock.now
    #expect(!timer.isRunning)
    #expect(timer.reading(at: start) == .init(session: .zero, total: .zero))

    timer.toggle(at: start)
    #expect(timer.isRunning)
    let first = Stopwatch.Reading(session: .seconds(600), total: .seconds(600))
    #expect(timer.reading(at: start + .seconds(600)) == first)
    timer.toggle(at: start + .seconds(600))
    #expect(timer == .stopped(first))

    let restart = start + .seconds(900)
    #expect(timer.reading(at: restart) == first)
    timer.toggle(at: restart)
    #expect(timer.reading(at: restart) == .init(session: .zero, total: .seconds(600)))
    let second = Stopwatch.Reading(session: .seconds(120), total: .seconds(720))
    #expect(timer.reading(at: restart + .seconds(120)) == second)
    timer.toggle(at: restart + .seconds(120))
    #expect(timer == .stopped(second))

    // Even a very short pause ends the session.
    let third = restart + .seconds(120) + .nanoseconds(1)
    timer.toggle(at: third)
    #expect(timer.reading(at: third) == .init(session: .zero, total: .seconds(720)))
    timer.toggle(at: third + .seconds(1))
    #expect(timer == .stopped(.init(session: .seconds(1), total: .seconds(721))))
}

@Test func stoppingImmediatelyPreservesThePreviousTotal() {
    let start = ContinuousClock.now
    var timer = Stopwatch.ready
    timer.toggle(at: start)
    timer.toggle(at: start + .milliseconds(101))
    let next = start + .seconds(2)
    timer.toggle(at: next)
    timer.toggle(at: next)
    #expect(timer == .stopped(.init(session: .zero, total: .milliseconds(101))))
    #expect(!timer.isRunning)
}

@Test func shortIntervalsAccumulateAcrossASecondWithoutRounding() {
    let start = ContinuousClock.now
    var timer = Stopwatch.ready
    let interval = Duration.nanoseconds(333_333_334)
    for offset in 0..<3 {
        let instant = start + .seconds(offset)
        timer.toggle(at: instant)
        #expect(timer.reading(at: instant).session == .zero)
        timer.toggle(at: instant + interval)
    }
    #expect(timer == .stopped(.init(session: interval, total: .nanoseconds(1_000_000_002))))
    #expect(timer.reading().session.timerDisplay == "00:00:00")
    #expect(timer.reading().total.timerDisplay == "00:00:01")
}

@Test func displayUpdatesAtWhicheverReadingChangesFirst() {
    let start = ContinuousClock.now
    var timer = Stopwatch.ready
    #expect(timer.nextDisplayChange(after: start) == nil)

    timer.toggle(at: start)
    #expect(timer.nextDisplayChange(after: start) == start + .seconds(1))
    timer.toggle(at: start + .milliseconds(900))
    #expect(timer.nextDisplayChange(after: start + .seconds(1)) == nil)

    let restart = start + .seconds(60)
    timer.toggle(at: restart)
    let totalTick = restart + .milliseconds(100)
    let sessionTick = restart + .seconds(1)
    #expect(timer.nextDisplayChange(after: restart) == totalTick)
    #expect(timer.reading(at: totalTick) == .init(session: .milliseconds(100), total: .seconds(1)))
    #expect(timer.nextDisplayChange(after: totalTick) == sessionTick)
    #expect(timer.reading(at: sessionTick) == .init(session: .seconds(1), total: .milliseconds(1900)))
    #expect(timer.nextDisplayChange(after: sessionTick) == restart + .milliseconds(1100))

    let late = restart + .milliseconds(3250)
    #expect(timer.reading(at: late).total.timerDisplay == "00:00:04")
    #expect(timer.nextDisplayChange(after: late) == restart + .seconds(4))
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

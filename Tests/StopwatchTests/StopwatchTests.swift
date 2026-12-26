import Testing
@testable import Stopwatch

private extension Stopwatch {
    mutating func confirmBreak(at time: ContinuousClock.Instant) {
        perform(.choose, at: time)
        perform(.chooseBreak, at: time)
        perform(.takeBreak, at: time)
    }
}

@Test func breakFreezesBothReadingsAndNextStartResetsJustTheSession() {
    var timer = Stopwatch.ready
    let start = ContinuousClock.now
    #expect(!timer.isRunning)
    #expect(timer.reading(at: start) == .init(session: .zero, total: .zero))

    timer.perform(.start, at: start)
    #expect(timer.isRunning)
    let first = Stopwatch.Reading(session: .seconds(600), total: .seconds(600))
    #expect(timer.reading(at: start + .seconds(600)) == first)
    timer.confirmBreak(at: start + .seconds(600))
    #expect(timer == .onBreak(first, since: start + .seconds(600), planned: .seconds(300)))

    let restart = start + .seconds(900)
    #expect(timer.reading(at: restart) == first)
    timer.perform(.start, at: restart)
    #expect(timer.reading(at: restart) == .init(session: .zero, total: .seconds(600)))
    let second = Stopwatch.Reading(session: .seconds(120), total: .seconds(720))
    #expect(timer.reading(at: restart + .seconds(120)) == second)
    timer.confirmBreak(at: restart + .seconds(120))
    #expect(timer == .onBreak(second, since: restart + .seconds(120), planned: .seconds(300)))

    // Even a very short break ends the session.
    let third = restart + .seconds(120) + .nanoseconds(1)
    timer.perform(.start, at: third)
    #expect(timer.reading(at: third) == .init(session: .zero, total: .seconds(720)))
    timer.confirmBreak(at: third + .seconds(1))
    #expect(timer.reading() == .init(session: .seconds(1), total: .seconds(721)))
    #expect(timer.breakStart == third + .seconds(1))
}

@Test func stoppingImmediatelyPreservesThePreviousTotal() {
    let start = ContinuousClock.now
    var timer = Stopwatch.ready
    timer.perform(.start, at: start)
    timer.confirmBreak(at: start + .milliseconds(1101))
    let next = start + .seconds(2)
    timer.perform(.start, at: next)
    timer.confirmBreak(at: next)
    let frozen = Stopwatch.Reading(session: .zero, total: .seconds(1))
    #expect(timer == .onBreak(frozen, since: next, planned: .seconds(300)))
    #expect(!timer.isRunning)
}

@Test(arguments: [
    (Duration.nanoseconds(499_999_999), Duration.zero),
    (.milliseconds(500), .seconds(1)),
    (.nanoseconds(500_000_001), .seconds(1)),
    (.milliseconds(59_500), .seconds(60)),
])
func breakRoundsTheCompletedSessionToTheNearestSecond(elapsed: Duration, expected: Duration) {
    let start = ContinuousClock.now
    var timer = Stopwatch.ready
    timer.perform(.start, at: start)
    timer.confirmBreak(at: start + elapsed)
    let frozen = Stopwatch.Reading(session: expected, total: expected)
    #expect(timer == .onBreak(frozen, since: start + elapsed, planned: .seconds(300)))
}

@Test(arguments: [
    (Duration.milliseconds(400), Duration.zero),
    (.milliseconds(600), .seconds(1)),
])
func eachShortSessionRoundsIndependently(elapsed: Duration, rounded: Duration) {
    let start = ContinuousClock.now
    var timer = Stopwatch.ready
    for offset in 0..<3 {
        let instant = start + .seconds(offset)
        timer.perform(.start, at: instant)
        #expect(timer.reading(at: instant).session == .zero)
        timer.confirmBreak(at: instant + elapsed)
        let total = rounded * (offset + 1)
        let frozen = Stopwatch.Reading(session: rounded, total: total)
        #expect(timer == .onBreak(frozen, since: instant + elapsed, planned: .seconds(300)))
    }
}

@Test func bothReadingsTickTogetherAfterRestart() {
    let start = ContinuousClock.now
    var timer = Stopwatch.ready
    #expect(timer.nextDisplayChange(after: start) == nil)

    timer.perform(.start, at: start)
    #expect(timer.nextDisplayChange(after: start) == start + .seconds(1))
    timer.confirmBreak(at: start + .milliseconds(10_750))
    #expect(timer.reading() == .init(session: .seconds(11), total: .seconds(11)))
    #expect(timer.nextDisplayChange(after: start + .seconds(11)) == start + .milliseconds(11_750))

    let restart = start + .milliseconds(60_123)
    timer.perform(.start, at: restart)
    let firstTick = restart + .seconds(1)
    for instant in [restart, restart + .milliseconds(250), firstTick - .nanoseconds(1)] {
        let reading = timer.reading(at: instant)
        #expect(reading.session.timerDisplay == "00:00:00")
        #expect(reading.total.timerDisplay == "00:00:11")
        #expect(timer.nextDisplayChange(after: instant) == firstTick)
    }
    #expect(timer.reading(at: firstTick) == .init(session: .seconds(1), total: .seconds(12)))
    #expect(timer.nextDisplayChange(after: firstTick) == restart + .seconds(2))

    // A late wake catches up and keeps the original tick schedule through a rollover.
    let late = restart + .milliseconds(48_750)
    #expect(timer.reading(at: late).session.timerDisplay == "00:00:48")
    #expect(timer.reading(at: late).total.timerDisplay == "00:00:59")
    let rollover = restart + .seconds(49)
    #expect(timer.nextDisplayChange(after: late) == rollover)
    #expect(timer.reading(at: rollover).session.timerDisplay == "00:00:49")
    #expect(timer.reading(at: rollover).total.timerDisplay == "00:01:00")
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

@Test(arguments: [
    (Duration.zero, "00:00"),
    (.nanoseconds(999_999_999), "00:00"),
    (.seconds(60), "01:00"),
    (.seconds(312), "05:12"),
    (.milliseconds(3_599_999), "59:59"),
    (.seconds(3600), "01:00:00"),
    (.seconds(360_001), "100:00:01")
])
func formatsBreakTime(duration: Duration, expected: String) {
    #expect(duration.breakDisplay == expected)
}

@Test func breakTicksFromThePreciseDecisionInstantAndStartsFreshEachTime() {
    var timer = Stopwatch.ready
    let start = ContinuousClock.now
    #expect(timer.breakStart == nil)
    timer.perform(.start, at: start)
    #expect(timer.breakStart == nil)

    let stop = start + .milliseconds(2_720_450)
    timer.confirmBreak(at: stop)
    #expect(timer.breakStart == stop)
    let firstTick = stop + .seconds(1)
    #expect(timer.nextDisplayChange(after: stop) == firstTick)
    #expect(timer.nextDisplayChange(after: firstTick - .nanoseconds(1)) == firstTick)
    #expect(timer.nextDisplayChange(after: firstTick) == stop + .seconds(2))

    // A long sleep during a break skips missed ticks and leaves both work times untouched.
    let wake = stop + .milliseconds(86_400_925)
    #expect(timer.nextDisplayChange(after: wake) == stop + .seconds(86_401))
    #expect(timer.reading(at: wake).session.timerDisplay == "00:45:20")
    #expect(timer.reading(at: wake).total.timerDisplay == "00:45:20")
    timer.perform(.start, at: wake)
    #expect(timer.breakStart == nil)
    #expect(timer.reading(at: wake).session == .zero)
    #expect(timer.nextDisplayChange(after: wake) == wake + .seconds(1))

    let nextStop = wake + .milliseconds(1_500)
    timer.confirmBreak(at: nextStop)
    #expect(timer.breakStart == nextStop)
    #expect(timer.nextDisplayChange(after: nextStop) == nextStop + .seconds(1))
    #expect(timer.reading(at: nextStop).session == .seconds(2))
    #expect(timer.reading(at: nextStop).total == .seconds(2722))
}

@Test func backKeepsTheOriginalWorkClockAndFractionalSeconds() {
    let start = ContinuousClock.now
    var timer = Stopwatch.ready
    timer.perform(.start, at: start)
    let running = timer
    timer.perform(.choose, at: start + .milliseconds(813))
    #expect(timer.isRunning)
    #expect(timer.isChoosing)
    #expect(timer.primaryAction == nil)
    #expect(timer.breakStart == nil)
    let decision = start + .milliseconds(81_250)
    #expect(timer.reading(at: decision) == running.reading(at: decision))
    #expect(timer.nextDisplayChange(after: decision) == start + .seconds(82))
    timer.perform(.back, at: decision)
    #expect(timer == running)
    #expect(timer.reading(at: decision).session == .milliseconds(81_250))
    #expect(timer.nextDisplayChange(after: decision) == start + .seconds(82))
}

@Test(arguments: [Stopwatch.Action.takeBreak, .pause])
func confirmationFreezesOnlyAtDecisionAndExcludesTimeAway(action: Stopwatch.Action) {
    let start = ContinuousClock.now
    var timer = Stopwatch.running(since: start, previous: .seconds(5400), controls: .readings)
    timer.perform(.choose, at: start + .seconds(2715))
    if action == .takeBreak { timer.perform(.chooseBreak, at: start + .seconds(2716)) }
    let stop = start + .milliseconds(2_719_500)
    timer.perform(action, at: stop)
    let frozen = Stopwatch.Reading(session: .seconds(2720), total: .seconds(8120))
    let restart = stop + .seconds(86_400)
    #expect(timer.reading(at: restart) == frozen)
    #expect(!timer.isRunning)
    #expect(!timer.isChoosing)
    if action == .pause {
        #expect(timer == .paused(frozen))
        #expect(timer.breakStart == nil)
        #expect(timer.nextDisplayChange(after: stop) == nil)
    } else {
        #expect(timer == .onBreak(frozen, since: stop, planned: .seconds(300)))
        #expect(timer.nextDisplayChange(after: stop) == stop + .seconds(1))
    }
    timer.perform(.start, at: restart)
    #expect(timer.reading(at: restart) == .init(session: .zero, total: frozen.total))
    let tick = restart + .seconds(1)
    #expect(timer.nextDisplayChange(after: restart) == tick)
    #expect(timer.reading(at: tick) == .init(session: .seconds(1), total: .seconds(8121)))
}

@Test func staleActionsCannotSkipConfirmationOrRestartAStoppedTimer() {
    let start = ContinuousClock.now
    var timer = Stopwatch.ready
    timer.perform(.start, at: start)
    let running = timer
    timer.perform(.takeBreak)
    timer.perform(.pause)
    timer.perform(.start)
    #expect(timer == running)
    timer.perform(.choose, at: start)
    timer.perform(.takeBreak)
    #expect(timer.isChoosing)
    #expect(timer.breakMinutes == nil)
    timer.perform(.pause, at: start)
    timer.perform(.choose)
    timer.perform(.takeBreak)
    timer.perform(.back)
    #expect(timer == .paused(.init(session: .zero, total: .zero)))
}

@Test(arguments: Array(stride(from: 5, through: 60, by: 5)))
func pickerKeepsWorkRunningUntilTheCupConfirmsTheChosenMinutes(minutes: Int) {
    let start = ContinuousClock.now
    var timer = Stopwatch.running(since: start, previous: .seconds(30), controls: .readings)
    let running = timer
    timer.perform(.choose, at: start + .milliseconds(800))
    timer.perform(.chooseBreak, at: start + .milliseconds(1700))
    #expect(timer.breakMinutes == 5)
    timer.perform(.setBreakMinutes(minutes), at: start + .milliseconds(2499))
    #expect(timer.breakMinutes == minutes)
    #expect(timer.isRunning && timer.isChoosing)
    #expect(timer.primaryAction == nil)
    #expect(timer.breakStart == nil)
    #expect(timer.plannedBreakDuration == nil)
    let stop = start + .milliseconds(10_500)
    #expect(timer.reading(at: stop) == running.reading(at: stop))
    #expect(timer.nextDisplayChange(after: stop) == start + .seconds(11))

    timer.perform(.takeBreak, at: stop)
    #expect(timer.breakMinutes == nil)
    #expect(timer.plannedBreakDuration == .seconds(minutes * 60))
    #expect(timer.breakStart == stop)
    let later = stop + .seconds(3700)
    #expect(timer.nextDisplayChange(after: later) == later + .seconds(1))
    #expect(timer.reading(at: later) == .init(session: .seconds(11), total: .seconds(41)))
    timer.perform(.start, at: later)
    #expect(timer.plannedBreakDuration == nil)
    #expect(timer.reading(at: later) == .init(session: .zero, total: .seconds(41)))
}

@Test func invalidDurationsAndHiddenButtonsLeaveThePickerAlone() {
    var timer = Stopwatch.ready
    timer.perform(.start)
    let running = timer
    timer.perform(.chooseBreak)
    timer.perform(.setBreakMinutes(30))
    #expect(timer == running)
    timer.perform(.choose)
    timer.perform(.chooseBreak)
    timer.perform(.setBreakMinutes(40))
    let picking = timer
    for invalid in [Int.min, -5, 0, 3, 12, 59, 65, Int.max] {
        timer.perform(.setBreakMinutes(invalid))
    }
    for action in [Stopwatch.Action.start, .pause, .choose, .chooseBreak] { timer.perform(action) }
    #expect(timer == picking)
    timer.perform(.back)
    #expect(timer == running)
    timer.perform(.choose)
    timer.perform(.chooseBreak)
    #expect(timer.breakMinutes == 5)
}

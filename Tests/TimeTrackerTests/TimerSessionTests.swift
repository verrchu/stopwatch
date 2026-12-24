import Testing
@testable import TimeTracker

@MainActor
@Test func twoDisplaysControlBothReadingsTogether() {
    let session = TimerSession()
    let laptop = TimerView(session: session)
    let external = TimerView(session: session)
    let start = ContinuousClock.now
    #expect(laptop.session.timer == .ready)
    #expect(external.session.timer == .ready)

    laptop.session.toggle(at: start)
    #expect(external.session.timer.isRunning)
    external.session.toggle(at: start + .milliseconds(1500))
    let first = Stopwatch.Reading(session: .milliseconds(1500), total: .milliseconds(1500))
    #expect(laptop.session.timer == .stopped(first))
    #expect(external.session.reading == laptop.session.reading)

    external.session.toggle(at: start + .seconds(10))
    #expect(laptop.session.timer.isRunning)
    #expect(laptop.session.reading == .init(session: .zero, total: first.total))
    laptop.session.toggle(at: start + .milliseconds(10500))
    #expect(external.session.timer == .stopped(.init(session: .milliseconds(500), total: .seconds(2))))
    #expect(external.session.reading.session.timerDisplay == "00:00:00")
    #expect(external.session.reading.total.timerDisplay == "00:00:02")
    #expect(laptop.session.reading == external.session.reading)
}

@MainActor
@Test func connectingADisplayDuringARunKeepsBothReadings() {
    let session = TimerSession()
    let start = ContinuousClock.now
    session.toggle(at: start)
    session.toggle(at: start + .seconds(2))
    session.toggle(at: start + .seconds(10))
    let newDisplay = TimerView(session: session)
    #expect(newDisplay.session.timer.isRunning)
    #expect(newDisplay.session.reading == .init(session: .zero, total: .seconds(2)))
    newDisplay.session.toggle(at: start + .seconds(47))
    #expect(session.reading == .init(session: .seconds(37), total: .seconds(39)))
    #expect(TimerView(session: session).session.timer == .stopped(session.reading))
}

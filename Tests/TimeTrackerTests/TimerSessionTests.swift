import Testing
@testable import TimeTracker

@MainActor
@Test func twoDisplaysControlOneElapsedTime() {
    let session = TimerSession()
    let laptop = TimerView(session: session)
    let external = TimerView(session: session)
    let start = ContinuousClock.now
    #expect(laptop.session.timer == .ready)
    #expect(external.session.timer == .ready)

    laptop.session.toggle(at: start)
    #expect(external.session.timer.isRunning)
    external.session.toggle(at: start + .milliseconds(1500))
    #expect(laptop.session.timer == .stopped(.milliseconds(1500)))
    #expect(laptop.session.elapsed.timerDisplay == "00:00:01")
    #expect(external.session.elapsed == laptop.session.elapsed)

    external.session.toggle(at: start + .seconds(10))
    #expect(laptop.session.timer.isRunning)
    laptop.session.toggle(at: start + .milliseconds(10500))
    #expect(external.session.timer == .stopped(.seconds(2)))
    #expect(external.session.elapsed.timerDisplay == "00:00:02")
    #expect(laptop.session.elapsed == external.session.elapsed)
}

@MainActor
@Test func connectingADisplayDuringARunKeepsTheOriginalSession() {
    let session = TimerSession()
    let start = ContinuousClock.now
    session.toggle(at: start)
    let newDisplay = TimerView(session: session)
    #expect(newDisplay.session.timer.isRunning)
    newDisplay.session.toggle(at: start + .seconds(37))
    #expect(session.elapsed == .seconds(37))
    #expect(TimerView(session: session).session.timer == .stopped(.seconds(37)))
}

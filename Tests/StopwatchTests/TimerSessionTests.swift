import Combine
import Testing
@testable import Stopwatch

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
    let first = Stopwatch.Reading(session: .seconds(2), total: .seconds(2))
    #expect(laptop.session.timer == .stopped(first, since: start + .milliseconds(1500)))
    #expect(laptop.session.breakDuration == .zero)
    #expect(external.session.breakDuration == laptop.session.breakDuration)
    #expect(external.session.reading == laptop.session.reading)

    external.session.toggle(at: start + .seconds(10))
    #expect(laptop.session.timer.isRunning)
    #expect(laptop.session.breakDuration == nil)
    #expect(laptop.session.reading == .init(session: .zero, total: first.total))
    laptop.session.toggle(at: start + .milliseconds(10500))
    #expect(external.session.timer.pausedAt == start + .milliseconds(10500))
    #expect(external.session.breakDuration == .zero)
    #expect(external.session.reading.session.timerDisplay == "00:00:01")
    #expect(external.session.reading.total.timerDisplay == "00:00:03")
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
    #expect(TimerView(session: session).session.timer.pausedAt == start + .seconds(47))
}

@MainActor
@Test func resizingPanelsSeeTheNewReadingBeforeTheNextTick() {
    let session = TimerSession()
    var states = [String]()
    let observation = session.pauseChanges.sink { paused in
        // A resize can force the hosting view to read the model synchronously.
        #expect(paused == (session.breakDuration != nil))
        let status = TimerStatus(session.timer)
        states.append(status.description(session: session.reading.session.timerDisplay,
                                         total: session.reading.total.timerDisplay,
                                         breakTime: session.breakDuration?.breakDisplay))
    }
    defer { observation.cancel() }
    let start = ContinuousClock.now
    session.toggle(at: start)
    session.toggle(at: start + .seconds(2720))
    session.toggle(at: start + .seconds(3032))
    session.toggle(at: start + .seconds(3033))
    #expect(states == [
        "Ready, Session 00:00:00, Total 00:00:00",
        "Paused, Last session 00:45:20, Total 00:45:20, Break 00:00",
        "Running, Session 00:00:00, Total 00:45:20",
        "Paused, Last session 00:00:01, Total 00:45:21, Break 00:00"
    ])
}

@MainActor
@Test func aDisplayJoiningDuringABreakSharesTheElapsedTimeAndNextStart() async throws {
    let session = TimerSession()
    let laptop = TimerView(session: session)
    var pauses = [Bool]()
    let observation = session.pauseChanges.sink { pauses.append($0) }
    defer { observation.cancel() }
    #expect(session.breakDuration == nil)

    // Use a past pause so the real update task has a missed deadline to catch up on.
    let pause = ContinuousClock.now - .seconds(312)
    laptop.session.toggle(at: pause - .seconds(2720))
    laptop.session.toggle(at: pause)
    #expect(session.breakDuration == .zero)
    let timeout = ContinuousClock.now + .seconds(2)
    while session.breakDuration == .zero && ContinuousClock.now < timeout {
        try await Task.sleep(for: .milliseconds(1))
    }

    let external = TimerView(session: session)
    let elapsed = try #require(external.session.breakDuration)
    #expect(elapsed >= .seconds(312))
    #expect(laptop.session.breakDuration == elapsed)
    #expect(external.session.reading == .init(session: .seconds(2720), total: .seconds(2720)))
    #expect(pauses == [false, true])

    external.session.toggle()
    #expect(laptop.session.breakDuration == nil)
    #expect(laptop.session.reading == .init(session: .zero, total: .seconds(2720)))
    #expect(pauses == [false, true, false])
}

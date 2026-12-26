import Combine
import Testing
@testable import Stopwatch

@MainActor
@Test func twoDisplaysControlBothReadingsTogether() {
    let session = TimerSession()
    let clock = WallClock()
    let laptop = TimerView(session: session, clock: clock)
    let external = TimerView(session: session, clock: clock)
    let start = ContinuousClock.now
    #expect(laptop.session.timer == .ready)
    #expect(external.session.timer == .ready)

    laptop.session.addTask("Writing", at: start)
    #expect(external.session.timer.isRunning)
    external.session.perform(.choose, at: start + .milliseconds(1500))
    external.session.perform(.chooseBreak, at: start + .milliseconds(1500))
    external.session.perform(.takeBreak, at: start + .milliseconds(1500))
    let first = Stopwatch.Reading(session: .seconds(2), total: .seconds(2))
    let stop = start + .milliseconds(1500)
    #expect(laptop.session.timer == .onBreak(first, since: stop, planned: .seconds(300)))
    #expect(laptop.session.breakDuration == .zero)
    #expect(external.session.breakDuration == laptop.session.breakDuration)
    #expect(external.session.reading == laptop.session.reading)

    external.session.perform(.start, at: start + .seconds(10))
    #expect(laptop.session.timer.isRunning)
    #expect(laptop.session.breakDuration == nil)
    #expect(laptop.session.reading == .init(session: .zero, total: first.total))
    laptop.session.perform(.choose, at: start + .milliseconds(10500))
    laptop.session.perform(.chooseBreak, at: start + .milliseconds(10500))
    laptop.session.perform(.takeBreak, at: start + .milliseconds(10500))
    #expect(external.session.timer.breakStart == start + .milliseconds(10500))
    #expect(external.session.breakDuration == .zero)
    #expect(external.session.reading.session.timerDisplay == "00:00:01")
    #expect(external.session.reading.total.timerDisplay == "00:00:03")
    #expect(laptop.session.reading == external.session.reading)
}

@MainActor
@Test func connectingADisplayDuringARunKeepsBothReadings() {
    let session = TimerSession()
    let clock = WallClock()
    let start = ContinuousClock.now
    session.addTask("Writing", at: start)
    session.perform(.choose, at: start + .seconds(2))
    session.perform(.chooseBreak, at: start + .seconds(2))
    session.perform(.takeBreak, at: start + .seconds(2))
    session.perform(.start, at: start + .seconds(10))
    let newDisplay = TimerView(session: session, clock: clock)
    #expect(newDisplay.session.timer.isRunning)
    #expect(newDisplay.session.reading == .init(session: .zero, total: .seconds(2)))
    newDisplay.session.perform(.choose, at: start + .seconds(47))
    newDisplay.session.perform(.chooseBreak, at: start + .seconds(47))
    newDisplay.session.perform(.takeBreak, at: start + .seconds(47))
    #expect(session.reading == .init(session: .seconds(37), total: .seconds(39)))
    #expect(TimerView(session: session, clock: clock).session.timer.breakStart == start + .seconds(47))
}

@MainActor
@Test func resizingPanelsSeeTheNewReadingBeforeTheNextTick() {
    let session = TimerSession()
    var states = [String]()
    let observation = session.breakChanges.sink { onBreak in
        // A resize can force the hosting view to read the model synchronously.
        #expect(onBreak == (session.breakDuration != nil))
        let status = TimerStatus(session.timer)
        states.append(status.description(task: session.selectedTask,
                                         session: session.reading.session.timerDisplay,
                                         total: session.reading.total.timerDisplay,
                                         breakTime: session.breakDuration?.breakDisplay))
    }
    defer { observation.cancel() }
    let start = ContinuousClock.now
    session.addTask("Writing", at: start)
    session.perform(.choose, at: start + .seconds(2720))
    session.perform(.chooseBreak, at: start + .seconds(2720))
    session.perform(.takeBreak, at: start + .seconds(2720))
    session.perform(.start, at: start + .seconds(3032))
    session.perform(.choose, at: start + .seconds(3033))
    session.perform(.chooseBreak, at: start + .seconds(3033))
    session.perform(.takeBreak, at: start + .seconds(3033))
    #expect(states == [
        "No task selected. Choose Create Task to start.",
        "On break, Writing, Last session 00:45:20, Task total 00:45:20, Break 00:00",
        "Running, Writing, Session 00:00:00, Task total 00:45:20",
        "On break, Writing, Last session 00:00:01, Task total 00:45:21, Break 00:00"
    ])
}

@MainActor
@Test func aDisplayJoiningDuringABreakSharesTheElapsedTimeAndNextStart() async throws {
    let session = TimerSession()
    let clock = WallClock()
    let laptop = TimerView(session: session, clock: clock)
    var breaks = [Bool]()
    let observation = session.breakChanges.sink { breaks.append($0) }
    defer { observation.cancel() }
    #expect(session.breakDuration == nil)

    // Use a past break so the real update task has a missed deadline to catch up on.
    let pause = ContinuousClock.now - .seconds(312)
    laptop.session.addTask("Writing", at: pause - .seconds(2720))
    laptop.session.perform(.choose, at: pause)
    laptop.session.perform(.chooseBreak, at: pause)
    laptop.session.perform(.takeBreak, at: pause)
    #expect(session.addIdleTask("Reading"))
    #expect(session.breakDuration == .zero)
    let timeout = ContinuousClock.now + .seconds(2)
    while session.breakDuration == .zero && ContinuousClock.now < timeout {
        try await Task.sleep(for: .milliseconds(1))
    }

    let external = TimerView(session: session, clock: clock)
    let elapsed = try #require(external.session.breakDuration)
    #expect(elapsed >= .seconds(312))
    #expect(external.session.timer.plannedBreakDuration == .seconds(300))
    #expect(laptop.session.breakDuration == elapsed)
    #expect(session.total(for: "Reading") == .zero)
    #expect(external.session.reading == .init(session: .seconds(2720), total: .seconds(2720)))
    #expect(breaks == [false, true])

    external.session.perform(.start)
    #expect(laptop.session.breakDuration == nil)
    #expect(laptop.session.reading == .init(session: .zero, total: .seconds(2720)))
    #expect(breaks == [false, true, false])
}

@MainActor
@Test func confirmationSharesTheRunningClockAndPauseAcrossDisplays() async throws {
    let session = TimerSession()
    let clock = WallClock()
    var changes = [Bool]()
    let subscription = session.breakChanges.sink { changes.append($0) }
    defer { subscription.cancel() }

    let start = ContinuousClock.now - .seconds(20)
    session.addTask("Writing", at: start)
    session.perform(.choose, at: start + .seconds(10))
    let joined = TimerView(session: session, clock: clock)
    #expect(joined.session.timer.isChoosing)
    let timeout = ContinuousClock.now + .seconds(2)
    while session.reading.session < .seconds(20) && ContinuousClock.now < timeout {
        try await Task.sleep(for: .milliseconds(1))
    }
    #expect(joined.session.reading.session >= .seconds(20))
    #expect(joined.session.reading.session == session.reading.total)
    #expect(session.breakDuration == nil)
    joined.session.perform(.back)
    #expect(session.timer.isRunning)
    #expect(!session.timer.isChoosing)
    session.perform(.choose)
    joined.session.perform(.pause)
    let frozen = session.reading
    #expect(frozen.session >= .seconds(20))
    let another = TimerView(session: session, clock: clock)
    #expect(another.session.timer == .paused(frozen))
    #expect(another.session.breakDuration == nil)
    another.session.perform(.start)
    #expect(joined.session.reading == .init(session: .zero, total: frozen.total))
    #expect(changes == [false])
}

@MainActor
@Test func openingAdjustingAndConfirmingABreakIsSharedAcrossDisplays() {
    let session = TimerSession()
    let clock = WallClock()
    let laptop = TimerView(session: session, clock: clock)
    let start = ContinuousClock.now
    session.addTask("Writing", at: start)
    let working = session.timer
    var breaks = [Bool]()
    let observation = session.breakChanges.sink { breaks.append($0) }
    defer { observation.cancel() }

    laptop.session.perform(.choose, at: start + .seconds(1))
    laptop.session.perform(.chooseBreak, at: start + .seconds(2))
    let external = TimerView(session: session, clock: clock)
    #expect(external.session.timer.breakMinutes == 5)
    external.session.perform(.setBreakMinutes(60), at: start + .milliseconds(4200))
    #expect(laptop.session.timer.breakMinutes == 60)
    #expect(laptop.session.reading.session == .milliseconds(4200))
    laptop.session.perform(.back, at: start + .milliseconds(4800))
    #expect(external.session.timer == working)
    #expect(external.session.reading.total == .milliseconds(4800))
    external.session.perform(.choose, at: start + .seconds(5))
    external.session.perform(.chooseBreak, at: start + .seconds(6))
    #expect(laptop.session.timer.breakMinutes == 5)
    laptop.session.perform(.setBreakMinutes(25), at: start + .seconds(7))
    #expect(external.session.timer.breakMinutes == 25)
    #expect(breaks == [false])
    external.session.perform(.takeBreak, at: start + .milliseconds(8750))
    #expect(laptop.session.timer.plannedBreakDuration == .seconds(1500))
    #expect(laptop.session.breakDuration == .zero)
    #expect(laptop.session.reading == .init(session: .seconds(9), total: .seconds(9)))
    #expect(breaks == [false, true])
}

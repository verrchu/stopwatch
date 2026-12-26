import Combine
import Testing
@testable import Stopwatch

@MainActor
@Test func returningRestoresOnlyTheChosenTaskAndStartsAFreshSession() {
    let session = TimerSession()
    let start = ContinuousClock.now
    session.addTask("Writing", at: start)
    session.addTask("Reading", at: start + .seconds(600))
    #expect(session.selectedTask == "Reading")
    #expect(session.reading == .init(session: .zero, total: .zero))
    #expect(session.total(for: "Writing") == .seconds(600))
    session.selectTask("Writing", at: start + .seconds(900))
    #expect(session.selectedTask == "Writing")
    #expect(session.reading == .init(session: .zero, total: .seconds(600)))
    session.perform(.choose, at: start + .seconds(1080))
    session.perform(.back, at: start + .seconds(1080))
    #expect(session.tasks == ["Writing", "Reading"])
    #expect(session.reading.session.timerDisplay == "00:03:00")
    #expect(session.reading.total.timerDisplay == "00:13:00")
    #expect(session.total(for: "Writing") == session.reading.total)
    #expect(session.total(for: "Reading").timerDisplay == "00:05:00")
}

@MainActor
@Test func onlyAnExplicitNameCanCreateUntitledAndQuittingClearsIt() {
    let session = TimerSession()
    let start = ContinuousClock.now
    session.perform(.start, at: start)
    #expect(session.selectedTask == nil)
    #expect(session.tasks.isEmpty)
    #expect(session.timer == .ready)
    #expect(session.addTask("Untitled", at: start))
    #expect(session.selectedTask == "Untitled")
    session.addTask("Writing", at: start + .seconds(20))
    #expect(session.reading.total == .zero)
    session.selectTask("Untitled", at: start + .seconds(25))
    #expect(session.tasks == ["Untitled", "Writing"])
    #expect(session.reading == .init(session: .zero, total: .seconds(20)))
    #expect(session.total(for: "Writing") == .seconds(5))
    session.perform(.choose, at: start + .seconds(30))
    session.perform(.chooseBreak, at: start + .seconds(30))
    session.perform(.takeBreak, at: start + .seconds(31))

    let fresh = TimerSession()
    #expect(fresh.tasks.isEmpty)
    #expect(fresh.selectedTask == nil)
    #expect(fresh.timer == .ready)
    #expect(fresh.reading == .init(session: .zero, total: .zero))
    #expect(fresh.breakDuration == nil)
    fresh.addTask("Writing")
    #expect(fresh.reading.total == .zero)
}

@MainActor
@Test func invalidNamesUnknownRowsAndReselectingLeaveWorkUninterrupted() {
    let session = TimerSession()
    let start = ContinuousClock.now
    #expect(!session.addTask("   \t\n"))
    #expect(session.timer == .ready)
    #expect(session.addTask("  Writing \n", at: start))
    let original = session.timer
    for invalid in ["", "  ", "Writing", "writing", "  WRITING", "Writing\nNotes"] {
        #expect(!session.addTask(invalid, at: start + .seconds(1)))
    }
    session.selectTask("Missing", at: start + .seconds(2))
    session.selectTask("Writing", at: start + .seconds(3))
    #expect(session.tasks == ["Writing"])
    #expect(session.timer == original)
    session.perform(.choose, at: start + .seconds(4))
    session.selectTask("Writing", at: start + .seconds(5))
    #expect(session.timer.isChoosing)
    #expect(session.timer.reading(at: start + .seconds(6)).session == .seconds(6))
    #expect(session.addTask("Reading", at: start + .seconds(7)))
    #expect(!session.addTask("writing", at: start + .seconds(8)))
    #expect(session.selectedTask == "Reading")
    #expect(session.total(for: "Writing") == .seconds(7))
    #expect(!session.timer.isChoosing)
}

@MainActor
@Test func switchingRoundsOnceAndTicksRestartAtTheSwitchInstant() {
    let session = TimerSession()
    let start = ContinuousClock.now
    session.addTask("A", at: start)
    session.addTask("B", at: start + .milliseconds(1499))
    let switched = start + .milliseconds(2999)
    session.selectTask("A", at: switched)
    #expect(session.total(for: "A") == .seconds(1))
    #expect(session.total(for: "B") == .seconds(2))
    let tick = switched + .seconds(1)
    #expect(session.timer.nextDisplayChange(after: switched) == tick)
    let before = session.timer.reading(at: tick - .nanoseconds(1))
    #expect(before.session.timerDisplay == "00:00:00")
    #expect(before.total.timerDisplay == "00:00:01")
    #expect(session.timer.reading(at: tick) == .init(session: .seconds(1), total: .seconds(2)))
    session.selectTask("B", at: tick + .milliseconds(500))
    #expect(session.reading == .init(session: .zero, total: .seconds(2)))
    #expect(session.total(for: "A") == .seconds(3))
}

@MainActor
@Test(arguments: [Stopwatch.Action.pause, .takeBreak])
func switchingFromAStopExcludesTimeAwayAndSendsOneConsistentUpdate(stop: Stopwatch.Action) {
    let session = TimerSession()
    let start = ContinuousClock.now
    var breaks = [Bool]()
    let events = session.breakChanges.sink { onBreak in
        breaks.append(onBreak)
        #expect(onBreak == (session.breakDuration != nil))
        if session.timer.isRunning {
            #expect(session.selectedTask == "A")
            #expect(session.reading == .init(session: .zero, total: .seconds(5)))
        }
    }
    defer { events.cancel() }
    session.addTask("A", at: start)
    session.addTask("B", at: start + .seconds(5))
    session.perform(.choose, at: start + .seconds(10))
    if stop == .takeBreak { session.perform(.chooseBreak, at: start + .seconds(11)) }
    session.perform(stop, at: start + .milliseconds(11500))
    #expect(session.reading == .init(session: .seconds(7), total: .seconds(7)))
    session.selectTask("A", at: start + .seconds(300))
    #expect(session.breakDuration == nil)
    #expect(session.reading == .init(session: .zero, total: .seconds(5)))
    #expect(session.total(for: "B") == .seconds(7))
    #expect(breaks == (stop == .takeBreak ? [false, true, false] : [false]))
}

@MainActor
@Test func aLateTickUpdatesTheSelectedTaskAndLeavesOtherRowsFrozen() async throws {
    let session = TimerSession()
    // Both starts are in the past. Only the second pending update should reach the menu.
    let now = ContinuousClock.now
    session.addTask("Writing", at: now - .seconds(70))
    session.addTask("Reading", at: now - .seconds(10))
    #expect(session.addIdleTask("Editing"))
    #expect(session.reading.session == .zero)
    let timeout = now + .seconds(2)
    while session.reading.session == .zero && ContinuousClock.now < timeout {
        try await Task.sleep(for: .milliseconds(1))
    }
    #expect(session.reading.session >= .seconds(10))
    #expect(session.total(for: "Reading") == session.reading.session)
    #expect(session.total(for: "Writing") == .seconds(60))
    #expect(session.total(for: "Editing") == .zero)
}

@MainActor
@Test func similarLongNamesRetainIndependentTimesAsTheListGrows() {
    let session = TimerSession()
    let start = ContinuousClock.now
    let prefix = "Autumn field guide · Coastal habitats · Chapter "
    for n in 0..<20 {
        #expect(session.addTask(prefix + String(n), at: start + .seconds(n)))
    }
    session.selectTask(prefix + "0", at: start + .seconds(40))
    #expect(session.tasks.count == 20)
    #expect(session.selectedTask == prefix + "0")
    #expect(session.reading == .init(session: .zero, total: .seconds(1)))
    #expect(session.total(for: prefix + "19") == .seconds(21))
}

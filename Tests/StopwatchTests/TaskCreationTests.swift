import SwiftUI
import Testing
@testable import Stopwatch

@MainActor
@Test func invalidFirstTaskCanBeCorrectedOrCancelledWithoutStarting() {
    let session = TimerSession()
    let draft = TaskMenuView.Draft()
    draft.target = .first
    for name in ["  \t", "Writing\nNotes"] {
        draft.name = name
        #expect(!draft.invalid)
        #expect(!draft.create(in: session))
        #expect(draft.invalid)
        #expect(draft.target == .first)
    }
    draft.cancel()
    #expect(draft.target == nil)
    #expect(draft.name.isEmpty)
    #expect(!draft.invalid)
    #expect(session.tasks.isEmpty)
    #expect(session.timer == .ready)
}

@MainActor
@Test func menuCanCreateSeveralTasksBeforeTheFirstSelection() {
    let session = TimerSession()
    let draft = TaskMenuView.Draft()
    draft.target = .first
    draft.name = " Writing "
    #expect(draft.create(in: session))
    #expect(session.tasks == ["Writing"])
    #expect(session.selectedTask == nil)
    #expect(session.timer == .ready)
    #expect(session.timer.primaryAction == nil)
    #expect(session.total(for: "Writing") == .zero)
    #expect(draft.target == nil)
    #expect(!draft.create(in: session))

    draft.target = .additional
    draft.name = "WRITING"
    #expect(!draft.create(in: session))
    #expect(draft.invalid)
    #expect(session.timer == .ready)
    draft.name = "Reading"
    #expect(!draft.invalid)
    #expect(draft.create(in: session))
    #expect(session.tasks == ["Writing", "Reading"])
    #expect(session.selectedTask == nil)
    #expect(session.timer == .ready)
    #expect(session.total(for: "Reading") == .zero)

    session.selectTask("Reading")
    #expect(session.tasks == ["Writing", "Reading"])
    #expect(session.selectedTask == "Reading")
    #expect(session.timer.isRunning)
}

@MainActor
@Test func menuCreationPreservesTheCurrentTaskAndClockInEveryState() {
    let session = TimerSession()
    let start = ContinuousClock.now
    let draft = TaskMenuView.Draft()
    func addRow(_ name: String) {
        let timer = session.timer
        let reading = session.reading
        let elapsed = session.breakDuration
        draft.target = .additional
        draft.name = name
        #expect(draft.create(in: session))
        #expect(session.tasks.last == name)
        #expect(session.total(for: name) == .zero)
        #expect(session.selectedTask == "Writing")
        #expect(session.timer == timer)
        #expect(session.reading == reading)
        #expect(session.breakDuration == elapsed)
    }

    session.addTask("Writing", at: start)
    addRow("Reading")
    session.perform(.choose, at: start + .seconds(15))
    addRow("Research")
    session.perform(.pause, at: start + .seconds(21))
    addRow("Planning")
    session.perform(.start, at: start + .seconds(26))
    session.perform(.choose, at: start + .seconds(30))
    session.perform(.chooseBreak, at: start + .seconds(30))
    addRow("Review")
    session.perform(.takeBreak, at: start + .seconds(35))
    addRow("Editing")
    #expect(session.total(for: "Writing") == .seconds(30))
    #expect(session.timer.breakStart == start + .seconds(35))
}

@MainActor
@Test func staleFirstTaskSubmissionLeavesTheExternallyStartedTaskAlone() {
    let session = TimerSession()
    let draft = TaskMenuView.Draft()
    draft.target = .first
    draft.name = "Writing"
    session.addTask("Reading")
    let running = session.timer
    #expect(!draft.create(in: session))
    #expect(draft.target == nil)
    #expect(draft.name.isEmpty)
    #expect(session.tasks == ["Reading"])
    #expect(session.timer == running)
}

@MainActor
@Test func emptyMenuExpandsInPlaceWhenTheFirstTaskAppears() {
    let session = TimerSession()
    let host = NSHostingView(rootView: TaskMenuView(session: session) {})
    let empty = host.fittingSize
    host.frame.size = empty
    host.layoutSubtreeIfNeeded()
    #expect(session.addIdleTask("Writing"))
    host.layoutSubtreeIfNeeded()
    let populated = host.fittingSize
    #expect(empty.width == 356)
    #expect(empty.height < populated.height)
    #expect(populated == NSHostingView(rootView: TaskMenuView(session: session) {}).fittingSize)
}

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
        #expect(!draft.start(in: session))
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
@Test func firstTaskStartsOnceAndTheMenuCanAddAnother() {
    let session = TimerSession()
    let draft = TaskMenuView.Draft()
    draft.target = .first
    draft.name = " Writing "
    #expect(draft.start(in: session))
    #expect(session.tasks == ["Writing"])
    #expect(session.selectedTask == "Writing")
    #expect(session.timer.isRunning)
    #expect(draft.target == nil)
    let running = session.timer

    draft.target = .additional
    draft.name = "WRITING"
    #expect(!draft.start(in: session))
    #expect(draft.invalid)
    #expect(session.timer == running)
    draft.name = "Reading"
    #expect(!draft.invalid)
    #expect(draft.start(in: session))
    #expect(session.tasks == ["Writing", "Reading"])
    #expect(session.selectedTask == "Reading")
    #expect(session.timer.isRunning)
}

@MainActor
@Test func staleFirstTaskSubmissionLeavesTheExternallyStartedTaskAlone() {
    let session = TimerSession()
    let draft = TaskMenuView.Draft()
    draft.target = .first
    draft.name = "Writing"
    session.addTask("Reading")
    let running = session.timer
    #expect(!draft.start(in: session))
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
    session.addTask("Writing")
    host.layoutSubtreeIfNeeded()
    let populated = host.fittingSize
    #expect(empty.width == 356)
    #expect(empty.height < populated.height)
    #expect(populated == NSHostingView(rootView: TaskMenuView(session: session) {}).fittingSize)
}

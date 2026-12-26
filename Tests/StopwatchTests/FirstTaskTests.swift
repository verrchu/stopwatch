import SwiftUI
import Testing
@testable import Stopwatch

@MainActor
@Test func emptyWidgetHasNoPlaybackActionUntilTheFirstTask() {
    let session = TimerSession()
    let view = TimerView(session: session, clock: WallClock())
    let editor = view.editor
    for editing in [false, true] {
        if editing { editor.perform(.create) }
        let status = TimerStatus(session.timer)
        #expect(status.display(session.reading.session) == "--:--:--")
        #expect(status.display(session.reading.total) == "--:--:--")
        #expect(session.timer.primaryAction == nil)
        #expect(status.action == "Play")
        #expect(status.symbol == "play.fill")
        let actions: [Stopwatch.Action] = [.start, .choose, .pause, .pauseImmediately,
                                           .chooseBreak, .setBreakMinutes(30), .takeBreak, .back]
        for action in actions {
            session.perform(action)
        }
        #expect(session.timer == .ready)
        #expect(session.tasks.isEmpty)
        #expect(session.selectedTask == nil)
        #expect(editor.isEditing == editing)
        #expect(NSHostingView(rootView: view).fittingSize == TimerView.size)
    }
}

@MainActor
@Test func taskNameFieldFitsItsPanelAndLinesUpWithTheHeader() {
    let editor = FirstTaskEditor(session: TimerSession())
    editor.perform(.create)
    let field = NSHostingView(rootView: FirstTaskName(editor: editor))
    let frame = TimerShape.nameFieldFrame(in: TimerView.size)
    #expect(field.fittingSize == frame.size)
    #expect(frame.minX == TimerShape.createButton.minX)
    #expect(frame.midY == TimerView.size.height - TimerShape.createButton.midY)
    #expect(frame.maxX + 2 * (TimerShape.editorSpacing + TimerShape.editorHeight)
            == TimerShape.createButton.maxX)
    for x in [frame.minX + 1, frame.midX, frame.maxX - 1] {
        let point = CGPoint(x: x, y: frame.midY)
        let action = TimerShape.action(at: point, in: TimerView.size, for: .ready, editing: true)
        #expect(action == .forward)
    }
}

@MainActor
@Test func invalidSubmissionsKeepEditingAndCancellationDiscardsTheDraft() {
    let session = TimerSession()
    let editor = FirstTaskEditor(session: session)
    var focus = [Bool]()
    editor.editingChanged = { [weak editor] in focus.append(editor?.isEditing == true) }
    editor.perform(.create)
    for invalid in ["", "\t  ", "\n", "Writing\nNotes", "Writing\u{2028}Notes"] {
        editor.name = invalid
        #expect(!editor.canStart)
        editor.perform(.start)
        #expect(editor.isEditing)
        #expect(editor.name == invalid)
        #expect(focus == [true])
        #expect(session.timer == .ready)
        #expect(session.tasks.isEmpty)
    }
    editor.name = "Draft"
    #expect(editor.canStart)
    editor.perform(.cancel)
    editor.perform(.start)
    #expect(focus == [true, false])
    #expect(!editor.isEditing)
    #expect(editor.name.isEmpty)
    #expect(!editor.canStart)
    #expect(session.tasks.isEmpty)
    editor.perform(.create)
    #expect(editor.name.isEmpty)
    #expect(focus == [true, false, true])
}

@MainActor
@Test(arguments: [false, true])
func firstSelectionDiscardsCompetingDraftsOnEveryDisplay(fromMenu: Bool) {
    let session = TimerSession()
    let clock = WallClock()
    let laptop = TimerView(session: session, clock: clock)
    let external = TimerView(session: session, clock: clock)
    let menu = TaskMenuView(session: session) {}
    laptop.editor.perform(.create)
    laptop.editor.name = "  Writing  \n"
    #expect(laptop.editor.canStart)
    #expect(!external.editor.isEditing)
    external.editor.perform(.create)
    external.editor.name = "Reading"
    #expect(laptop.editor.name != external.editor.name)

    let draft = TaskMenuView.Draft()
    draft.target = .first
    draft.name = fromMenu ? " Writing " : "Competing draft"
    if !fromMenu { laptop.editor.perform(.start) }
    #expect(draft.create(in: menu.session) == fromMenu)
    #expect(draft.target == nil)
    if fromMenu {
        #expect(laptop.editor.isEditing)
        #expect(!laptop.editor.canStart)
        laptop.editor.perform(.start)
        #expect(session.selectedTask == nil)
        #expect(session.timer == .ready)
        #expect(external.editor.canStart)
        menu.select("Writing")
    }
    let started = session.timer
    #expect(started.isRunning)
    #expect(started.primaryAction == .choose)
    for panel in [laptop, external] {
        #expect(panel.session.selectedTask == "Writing")
        #expect(!panel.editor.isEditing)
        #expect(panel.editor.name.isEmpty)
        #expect(!panel.editor.canStart)
        // A delayed accessibility action or field submission cannot replace the first task.
        panel.editor.perform(.create)
        panel.editor.name = "Stale"
        panel.editor.perform(.start)
        #expect(!panel.editor.isEditing)
        #expect(panel.session.timer == started)
        let status = TimerStatus(panel.session.timer)
        #expect(status.display(panel.session.reading.session) == "00:00:00")
        #expect(status.display(panel.session.reading.total) == "00:00:00")
    }
    #expect(menu.session.tasks == ["Writing"])
    #expect(menu.session.total(for: "Writing") == .zero)

    laptop.session.perform(.choose)
    external.session.perform(.pause)
    #expect(session.timer.primaryAction == .start)
    laptop.session.perform(.start)
    #expect(external.session.timer.isRunning)
    #expect(menu.session.tasks == ["Writing"])
}

@MainActor
@Test func widgetCanStartANewTaskWhileMenuTasksAreIdle() {
    let session = TimerSession()
    #expect(session.addIdleTask("Reading"))
    let editor = FirstTaskEditor(session: session)
    editor.perform(.create)
    editor.name = " reading "
    #expect(!editor.canStart)
    editor.perform(.start)
    #expect(editor.isEditing)
    #expect(session.selectedTask == nil)
    editor.name = "Writing"
    #expect(editor.canStart)
    editor.perform(.start)
    #expect(!editor.isEditing)
    #expect(session.tasks == ["Reading", "Writing"])
    #expect(session.selectedTask == "Writing")
    #expect(session.timer.isRunning)
    #expect(session.total(for: "Reading") == .zero)
}

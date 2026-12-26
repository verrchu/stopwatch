import AppKit
import SwiftUI
import Testing
@testable import Stopwatch

@MainActor
@Test func taskMenuUsesATransientPopoverAndStartsWithAnEmptySession() {
    let session = TimerSession()
    let item = TimerMenu(session: session)
    let icon = item.icon
    #expect(icon.isTemplate)
    #expect(icon.accessibilityDescription == "Stopwatch")
    #expect(item.popover.behavior == .transient)
    #expect(item.popover.appearance?.name == .darkAqua)
    #expect(item.popover.hasFullSizeContent)
    #expect(session.tasks.isEmpty)
    #expect(session.selectedTask == nil)
    #expect(session.timer == .ready)
}

@Test func taskMenuDarkensBrightWindowsAndRespectsTransparencySettings() {
    let standard = TaskMenuView.backingOpacity(contrast: .standard, reduceTransparency: false)
    let increased = TaskMenuView.backingOpacity(contrast: .increased, reduceTransparency: false)
    #expect(standard >= 0.65)
    #expect(increased > standard)
    #expect(increased < 1)
    for contrast in [ColorSchemeContrast.standard, .increased] {
        #expect(TaskMenuView.backingOpacity(contrast: contrast, reduceTransparency: true) == 1)
    }
}

@MainActor
@Test func taskNameEditingCommandsTargetTheFirstResponder() throws {
    let main = TimerMenu.editingMenu()
    let edit = try #require(main.item(withTitle: "Edit")?.submenu)
    for (key, selector) in [
        ("a", #selector(NSText.selectAll(_:))), ("x", #selector(NSText.cut(_:))),
        ("c", #selector(NSText.copy(_:))), ("v", #selector(NSText.paste(_:)))
    ] {
        let item = try #require(edit.items.first { $0.keyEquivalent == key })
        #expect(item.action == selector)
        #expect(item.keyEquivalentModifierMask == .command)
        #expect(item.target == nil)
    }
}

@MainActor
@Test func menuActionsUpdateAllDisplaysAndKeepTheListOpen() {
    let session = TimerSession()
    let clock = WallClock()
    let panel = TimerView(session: session, clock: clock)
    let external = TimerView(session: session, clock: clock)
    var closes = 0
    let menu = TaskMenuView(session: session) { closes += 1 }
    #expect(session.addIdleTask("Writing"))
    #expect(session.addIdleTask("Reading"))
    menu.select("Writing")
    #expect(panel.session.selectedTask == "Writing")
    menu.select("Reading")
    let running = session.timer
    menu.select("Reading")
    #expect(session.timer == running)
    menu.select("Reading", pause: true)
    let frozen = session.reading
    for display in [panel, external] {
        #expect(display.session.selectedTask == "Reading")
        #expect(display.session.timer == .paused(frozen))
        #expect(display.session.breakDuration == nil)
    }

    menu.select("Reading")
    #expect(session.timer.isRunning)
    #expect(session.reading == .init(session: .zero, total: frozen.total))
    panel.session.perform(.choose)
    #expect(external.session.timer.isChoosing)
    panel.session.perform(.chooseBreak)
    panel.session.perform(.takeBreak)
    #expect(menu.session.breakDuration == .zero)
    menu.select("Reading", pause: true)
    #expect(menu.session.breakDuration == .zero)
    menu.select("Writing")
    #expect(panel.session.breakDuration == nil)
    #expect(panel.session.selectedTask == "Writing")
    #expect(panel.session.timer.isRunning)
    // A delayed Pause for the old row must leave the new task alone.
    menu.select("Reading", pause: true)
    #expect(session.timer.isRunning)
    #expect(!session.timer.isChoosing)
    panel.session.perform(.choose)
    menu.select("Writing", pause: true)
    #expect(!session.timer.isRunning)
    #expect(session.breakDuration == nil)
    menu.select("Writing")
    #expect(session.timer.isRunning)
    #expect(session.reading.session == .zero)
    #expect(closes == 0)
}

@MainActor
@Test func menuPausePreservesRoundedReadingsAndPlayResumesTheTask() {
    let session = TimerSession()
    let start = ContinuousClock.now
    #expect(session.addIdleTask("Writing"))
    #expect(session.addIdleTask("Reading"))
    session.selectTask("Writing", at: start)
    session.selectTask("Reading", at: start + .seconds(90))
    session.selectTask("Writing", at: start + .seconds(100))
    session.perform(.pauseImmediately, at: start + .milliseconds(110_500))
    let frozen = Stopwatch.Reading(session: .seconds(11), total: .seconds(101))
    #expect(session.timer == .paused(frozen))
    #expect(session.total(for: "Reading") == .seconds(10))
    session.selectTask("Writing", at: start + .seconds(200))
    #expect(session.reading == .init(session: .zero, total: frozen.total))
    #expect(session.tasks == ["Writing", "Reading"])
}

@MainActor
@Test func longNamesAndLargeListsKeepTheMenuAndOverlayInBounds() {
    let clock = WallClock()
    let session = TimerSession()
    func menuSize() -> CGSize {
        NSHostingView(rootView: TaskMenuView(session: session) {}).fittingSize
    }
    let empty = menuSize()
    #expect(empty.width == 356)
    for n in 1...5 {
        session.addTask("Autumn field guide · Coastal habitats · Chapter \(n)")
    }
    let five = menuSize()
    #expect(five.width == empty.width)
    #expect(five.height > empty.height)
    session.addTask(String(repeating: "paragraph ", count: 40) + "Draft")
    #expect(menuSize() == five)
    let running = NSHostingView(rootView: TimerView(session: session, clock: clock))
    #expect(running.fittingSize == TimerShape.size(onBreak: false))
    session.perform(.choose)
    session.perform(.chooseBreak)
    for minutes in [5, 30, 60] {
        session.perform(.setBreakMinutes(minutes))
        let choosing = NSHostingView(rootView: TimerView(session: session, clock: clock))
        #expect(choosing.fittingSize == TimerShape.size(onBreak: false))
    }
    session.perform(.takeBreak)
    let onBreak = NSHostingView(rootView: TimerView(session: session, clock: clock))
    #expect(onBreak.fittingSize == TimerShape.size(onBreak: true))
}

@MainActor
@Test(arguments: [false, true])
func menuSwitchOrPauseDiscardsAnUnconfirmedBreak(pause: Bool) {
    let session = TimerSession()
    let menu = TaskMenuView(session: session) {}
    session.addTask("Writing")
    #expect(session.addIdleTask("Reading"))
    session.perform(.choose)
    session.perform(.chooseBreak)
    session.perform(.setBreakMinutes(20))
    menu.select(pause ? "Writing" : "Reading", pause: pause)
    #expect(session.selectedTask == (pause ? "Writing" : "Reading"))
    #expect(session.timer.isRunning == !pause)
    #expect(session.timer.breakMinutes == nil)
    let expected = session.timer
    session.perform(.setBreakMinutes(10))
    session.perform(.takeBreak)
    #expect(session.timer == expected)
    #expect(session.breakDuration == nil)
    #expect(session.timer.plannedBreakDuration == nil)
}

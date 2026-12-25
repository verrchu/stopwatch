import AppKit
import SwiftUI
import Testing
@testable import Stopwatch

@MainActor
@Test func taskMenuUsesATransientPopoverAndStartsWithAnEmptySession() throws {
    let session = TimerSession()
    let item = TimerMenu(session: session)
    let icon = try #require(item.icon)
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
@Test func menuControlsChoosePauseOrSwitchOnEveryDisplay() {
    let session = TimerSession()
    let clock = WallClock()
    let panel = TimerView(session: session, clock: clock)
    var closes = 0
    let menu = TaskMenuView(session: session) { closes += 1 }
    session.addTask("Writing")
    session.addTask("Reading")
    let running = session.timer
    menu.select("Reading")
    #expect(session.timer == running)
    menu.select("Reading", pause: true)
    #expect(panel.session.timer.isChoosing)
    #expect(session.timer.isRunning)
    panel.session.perform(.takeBreak)
    #expect(menu.session.breakDuration == .zero)
    menu.select("Writing")
    #expect(panel.session.breakDuration == nil)
    #expect(panel.session.selectedTask == "Writing")
    #expect(panel.session.timer.isRunning)
    // A delayed Pause for the old row must leave the new task alone.
    menu.select("Reading", pause: true)
    #expect(!session.timer.isChoosing)
    menu.select("Writing", pause: true)
    panel.session.perform(.pause)
    #expect(!session.timer.isRunning)
    menu.select("Writing")
    #expect(session.timer.isRunning)
    #expect(session.reading.session == .zero)
    #expect(closes == 6)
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
    session.perform(.takeBreak)
    let onBreak = NSHostingView(rootView: TimerView(session: session, clock: clock))
    #expect(onBreak.fittingSize == TimerShape.size(onBreak: true))
}

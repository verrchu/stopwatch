import AppKit
import Testing
@testable import TimeTracker

@MainActor
@Test func menuBarIconOffersOnlyQuit() throws {
    let timerMenu = TimerMenu()
    let icon = try #require(timerMenu.icon)
    #expect(icon.isTemplate)
    #expect(icon.accessibilityDescription == "Time Tracker")

    #expect(timerMenu.menu.numberOfItems == 1)
    let quit = try #require(timerMenu.menu.items.first)
    #expect(quit.title == "Quit")
    #expect(quit.action == #selector(NSApplication.terminate(_:)))
    #expect(quit.keyEquivalent == "q")
}

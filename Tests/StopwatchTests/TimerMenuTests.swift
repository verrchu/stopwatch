import AppKit
import Testing
@testable import Stopwatch

@MainActor
@Test func menuBarIconOffersOnlyQuit() throws {
    let timerMenu = TimerMenu()
    let icon = try #require(timerMenu.icon)
    #expect(icon.isTemplate)
    #expect(icon.accessibilityDescription == "Stopwatch")

    #expect(timerMenu.menu.numberOfItems == 1)
    let quit = try #require(timerMenu.menu.items.first)
    #expect(quit.title == "Quit")
    #expect(quit.action == #selector(NSApplication.terminate(_:)))
    #expect(quit.keyEquivalent == "q")
}

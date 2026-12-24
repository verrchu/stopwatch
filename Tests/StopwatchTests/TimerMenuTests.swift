import AppKit
import Testing
@testable import Stopwatch

@MainActor
@Test func menuBarIconOffersClockVisibilityAndQuit() throws {
    let suite = UUID().uuidString
    let defaults = try #require(UserDefaults(suiteName: suite))
    defer { defaults.removePersistentDomain(forName: suite) }
    let clock = WallClock(defaults: defaults)
    let timerMenu = TimerMenu(clock: clock)
    let icon = try #require(timerMenu.icon)
    #expect(icon.isTemplate)
    #expect(icon.accessibilityDescription == "Stopwatch")

    let items = timerMenu.menu.items
    try #require(items.count == 3)
    let show = items[0]
    #expect(show.title == "Show Clock")
    #expect(show.target === timerMenu)
    #expect(show.action == #selector(TimerMenu.toggleClock))
    #expect(show.state == .on)
    #expect(clock.time != nil)

    timerMenu.toggleClock()
    #expect(show.state == .off)
    #expect(clock.time == nil)
    let relaunched = WallClock(defaults: try #require(UserDefaults(suiteName: suite)))
    #expect(!relaunched.isVisible)
    #expect(TimerMenu(clock: relaunched).menu.items[0].state == .off)
    timerMenu.toggleClock()
    #expect(show.state == .on)
    #expect(WallClock(defaults: defaults).isVisible)

    #expect(items[1].isSeparatorItem)
    let quit = items[2]
    #expect(quit.title == "Quit")
    #expect(quit.action == #selector(NSApplication.terminate(_:)))
    #expect(quit.keyEquivalent == "q")
}

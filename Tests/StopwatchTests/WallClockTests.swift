import AppKit
import Combine
import Testing
@testable import Stopwatch

@Test(arguments: [
    (0.0, 0, "00:00", 60.0),
    (59.75, 0, "00:00", 0.25),
    (60.0, 0, "00:01", 60.0),
    (43_199.5, 0, "11:59", 0.5),
    (43_200.0, 0, "12:00", 60.0),
    (86_399.5, 0, "23:59", 0.5),
    (86_400.0, 0, "00:00", 60.0),
    (0.0, 20_700, "05:45", 60.0),
    (0.0, -28_800, "16:00", 60.0)
])
func localClockUses24HoursAndTargetsTheNextMinute(
    seconds: TimeInterval, offset: Int, expected: String, delay: TimeInterval
) throws {
    var calendar = Calendar(identifier: .gregorian)
    calendar.timeZone = try #require(TimeZone(secondsFromGMT: offset))
    let reading = WallClock.reading(at: Date(timeIntervalSince1970: seconds), calendar: calendar)
    #expect(reading.text == expected)
    #expect(reading.delay == delay)
}

@MainActor
private func waitForClock(_ clock: WallClock, at date: Date) async throws {
    let expected = WallClock.reading(at: date).text
    let timeout = ContinuousClock.now + .seconds(2)
    while clock.time != expected && ContinuousClock.now < timeout {
        try await Task.sleep(for: .milliseconds(5))
    }
    #expect(clock.time == expected)
}

@MainActor
@Test func updatesAtTheMinuteAndResamplesAfterClockChanges() async throws {
    var now = Date(timeIntervalSinceReferenceDate: 59.975)
    let clock = WallClock { now }
    #expect(clock.time == WallClock.reading(at: now).text)
    // A late wakeup may have missed several minutes.
    now = now.addingTimeInterval(187)
    try await waitForClock(clock, at: now)

    for name in [Notification.Name.NSSystemClockDidChange, .NSSystemTimeZoneDidChange] {
        now = now.addingTimeInterval(-3600)
        NotificationCenter.default.post(name: name, object: nil)
        try await waitForClock(clock, at: now)
    }
    now = now.addingTimeInterval(7200)
    NSWorkspace.shared.notificationCenter.post(name: NSWorkspace.didWakeNotification, object: nil)
    try await waitForClock(clock, at: now)
}

@MainActor
@Test func previouslyHiddenClockIsVisibleAtLaunch() {
    // Override the test process's launch arguments without writing any preferences to disk.
    let defaults = UserDefaults.standard
    let domain = UserDefaults.argumentDomain
    let original = defaults.volatileDomain(forName: domain)
    var launch = original
    launch["showClock"] = false
    defaults.removeVolatileDomain(forName: domain)
    defaults.setVolatileDomain(launch, forName: domain)
    defer {
        defaults.removeVolatileDomain(forName: domain)
        defaults.setVolatileDomain(original, forName: domain)
    }
    #expect(defaults.object(forKey: "showClock") as? Bool == false)
    let now = Date.now
    let clock = WallClock { now }
    #expect(clock.time == WallClock.reading(at: now).text)
}

@MainActor
@Test func sharedClockTicksOnBothDisplaysInEveryTimerState() {
    var now = Date.now
    let clock = WallClock { now }
    let session = TimerSession()
    let laptop = TimerView(session: session, clock: clock)
    let external = TimerView(session: session, clock: clock)
    var laptopTimes: [String] = []
    var externalTimes: [String] = []
    let first = laptop.clock.$time.sink { laptopTimes.append($0) }
    let second = external.clock.$time.sink { externalTimes.append($0) }
    defer { first.cancel(); second.cancel() }
    let actions: [Stopwatch.Action?] = [
        nil, .start, .choose, .pause, .start, .choose, .chooseBreak, .setBreakMinutes(35), .takeBreak
    ]
    for action in actions {
        if action == .start, session.selectedTask == nil {
            session.addTask("Writing")
        } else if let action {
            session.perform(action)
        }
        let state = session.timer
        let count = laptopTimes.count
        now = now.addingTimeInterval(60)
        clock.refresh()
        #expect(laptopTimes.last == WallClock.reading(at: now).text)
        #expect(laptopTimes.count == count + 1)
        #expect(laptopTimes == externalTimes)
        #expect(session.timer == state)
    }
}

import Foundation

enum Stopwatch: Equatable {
    struct Reading: Equatable {
        let session: Duration
        let total: Duration
    }

    enum Action {
        case start, choose, back, takeBreak, pause, pauseImmediately
    }

    case ready
    case running(since: ContinuousClock.Instant, previous: Duration, choosing: Bool)
    case paused(Reading)
    case onBreak(Reading, since: ContinuousClock.Instant)

    var breakStart: ContinuousClock.Instant? {
        guard case let .onBreak(_, since) = self else { return nil }
        return since
    }

    var isRunning: Bool {
        if case .running = self { return true }
        return false
    }

    var isChoosing: Bool {
        if case .running(_, _, true) = self { return true }
        return false
    }

    var primaryAction: Action? {
        if self == .ready || isChoosing { return nil }
        return isRunning ? .choose : .start
    }

    func reading(at now: ContinuousClock.Instant = .now) -> Reading {
        switch self {
        case .ready:
            return Reading(session: .zero, total: .zero)
        case let .running(since, previous, _):
            let session = since.duration(to: now)
            return Reading(session: session, total: previous + session)
        case let .paused(last), let .onBreak(last, _):
            return last
        }
    }

    /// Round once when a session ends, whether by switching tasks, pausing or taking a break.
    func completedReading(at now: ContinuousClock.Instant) -> Reading {
        guard case let .running(since, previous, _) = self else { return reading(at: now) }
        let elapsed = since.duration(to: now)
        let rounded = Duration.seconds((elapsed + .milliseconds(500)).components.seconds)
        return Reading(session: rounded, total: previous + rounded)
    }

    func nextDisplayChange(after now: ContinuousClock.Instant) -> ContinuousClock.Instant? {
        let since: ContinuousClock.Instant
        switch self {
        case .ready, .paused: return nil
        case let .running(start, _, _), let .onBreak(_, start): since = start
        }
        let wholeSeconds = since.duration(to: now).components.seconds
        return since + .seconds(wholeSeconds + 1)
    }

    mutating func perform(_ action: Action, at now: ContinuousClock.Instant = .now) {
        switch (self, action) {
        case (.ready, .start), (.paused, .start), (.onBreak, .start):
            self = .running(since: now, previous: reading(at: now).total, choosing: false)
        case let (.running(since, previous, false), .choose),
             let (.running(since, previous, true), .back):
            // The confirmation changes the controls only. Keep the original tick schedule.
            self = .running(since: since, previous: previous, choosing: action == .choose)
        case (.running(_, _, true), .pause), (.running, .pauseImmediately):
            // Only the menu can skip the widget's choice.
            self = .paused(completedReading(at: now))
        case (.running(_, _, true), .takeBreak):
            self = .onBreak(completedReading(at: now), since: now)
        default:
            // An action on another display may already have changed the controls.
            return
        }
    }
}

extension Duration {
    var breakDisplay: String {
        let seconds = components.seconds
        guard seconds < 3600 else { return timerDisplay }
        return String(format: "%02lld:%02lld", seconds / 60, seconds % 60)
    }

    var timerDisplay: String {
        let seconds = components.seconds
        return String(format: "%02lld:%02lld:%02lld", seconds / 3600, seconds / 60 % 60, seconds % 60)
    }
}

import Foundation

enum Stopwatch: Equatable {
    struct Reading: Equatable {
        let session: Duration
        let total: Duration
    }

    case ready
    case running(since: ContinuousClock.Instant, previous: Duration)
    case stopped(Reading, since: ContinuousClock.Instant)

    var pausedAt: ContinuousClock.Instant? {
        guard case let .stopped(_, since) = self else { return nil }
        return since
    }

    var isRunning: Bool {
        if case .running = self { return true }
        return false
    }

    func reading(at now: ContinuousClock.Instant = .now) -> Reading {
        switch self {
        case .ready:
            return Reading(session: .zero, total: .zero)
        case let .running(since, previous):
            let session = since.duration(to: now)
            return Reading(session: session, total: previous + session)
        case let .stopped(last, _):
            return last
        }
    }

    func nextDisplayChange(after now: ContinuousClock.Instant) -> ContinuousClock.Instant? {
        let since: ContinuousClock.Instant
        switch self {
        case .ready: return nil
        case let .running(start, _), let .stopped(_, start): since = start
        }
        let wholeSeconds = since.duration(to: now).components.seconds
        return since + .seconds(wholeSeconds + 1)
    }

    mutating func toggle(at now: ContinuousClock.Instant = .now) {
        if case let .running(since, previous) = self {
            // Round once at pause so every new session starts with a whole-second total.
            let elapsed = since.duration(to: now)
            let rounded = Duration.seconds((elapsed + .milliseconds(500)).components.seconds)
            self = .stopped(Reading(session: rounded, total: previous + rounded), since: now)
        } else {
            self = .running(since: now, previous: reading(at: now).total)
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

import Foundation

enum Stopwatch: Equatable {
    struct Reading: Equatable {
        let session: Duration
        let total: Duration
    }

    case ready
    case running(since: ContinuousClock.Instant, previous: Duration)
    case stopped(Reading)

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
        case let .stopped(last):
            return last
        }
    }

    func nextDisplayChange(after now: ContinuousClock.Instant) -> ContinuousClock.Instant? {
        guard case let .running(since, _) = self else { return nil }
        let wholeSeconds = since.duration(to: now).components.seconds
        return since + .seconds(wholeSeconds + 1)
    }

    mutating func toggle(at now: ContinuousClock.Instant = .now) {
        if case let .running(since, previous) = self {
            // Round once at pause so every new session starts with a whole-second total.
            let elapsed = since.duration(to: now)
            let rounded = Duration.seconds((elapsed + .milliseconds(500)).components.seconds)
            self = .stopped(Reading(session: rounded, total: previous + rounded))
        } else {
            self = .running(since: now, previous: reading(at: now).total)
        }
    }
}

extension Duration {
    var timerDisplay: String {
        let seconds = components.seconds
        return String(format: "%02lld:%02lld:%02lld", seconds / 3600, seconds / 60 % 60, seconds % 60)
    }
}

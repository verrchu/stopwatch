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
        guard isRunning else { return nil }
        // Past sessions can put the total a fraction of a second ahead of the session.
        let current = reading(at: now)
        return now + min(current.session.untilNextSecond, current.total.untilNextSecond)
    }

    mutating func toggle(at now: ContinuousClock.Instant = .now) {
        let current = reading(at: now)
        self = isRunning ? .stopped(current) : .running(since: now, previous: current.total)
    }
}

extension Duration {
    fileprivate var untilNextSecond: Duration {
        let fraction = self - .seconds(components.seconds)
        return .seconds(1) - fraction
    }

    var timerDisplay: String {
        let seconds = components.seconds
        return String(format: "%02lld:%02lld:%02lld", seconds / 3600, seconds / 60 % 60, seconds % 60)
    }
}

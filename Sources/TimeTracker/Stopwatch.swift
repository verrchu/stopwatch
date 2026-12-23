import Foundation

enum Stopwatch: Equatable {
    case ready
    case running(since: ContinuousClock.Instant, previous: Duration)
    case stopped(Duration)

    var isRunning: Bool {
        if case .running = self { return true }
        return false
    }

    func elapsed(at now: ContinuousClock.Instant = .now) -> Duration {
        switch self {
        case .ready: .zero
        case let .running(since, previous): previous + since.duration(to: now)
        case let .stopped(elapsed): elapsed
        }
    }

    func nextDisplayChange(after now: ContinuousClock.Instant) -> ContinuousClock.Instant? {
        guard isRunning else { return nil }
        let total = elapsed(at: now)
        let fraction = total - .seconds(total.components.seconds)
        return now + (.seconds(1) - fraction)
    }

    mutating func toggle(at now: ContinuousClock.Instant = .now) {
        let total = elapsed(at: now)
        self = isRunning ? .stopped(total) : .running(since: now, previous: total)
    }
}

extension Duration {
    var timerDisplay: String {
        let seconds = components.seconds
        return String(format: "%02lld:%02lld:%02lld", seconds / 3600, seconds / 60 % 60, seconds % 60)
    }
}

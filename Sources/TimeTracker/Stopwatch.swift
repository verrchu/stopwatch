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

    mutating func toggle(at now: ContinuousClock.Instant = .now) {
        let total = elapsed(at: now)
        self = isRunning ? .stopped(total) : .running(since: now, previous: total)
    }
}

extension Duration {
    var timerDisplay: String {
        let (seconds, attoseconds) = components
        return String(
            format: "%02lld:%02lld:%02lld.%03lld",
            seconds / 3600, seconds / 60 % 60, seconds % 60, attoseconds / 1_000_000_000_000_000
        )
    }
}

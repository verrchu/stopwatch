import Combine

/// One shared clock sample for the work and break readings on every panel.
@MainActor
final class TimerSession: ObservableObject {
    @Published private var sample = (timer: Stopwatch.ready, now: ContinuousClock.now)
    private var updates: Task<Void, Never>?

    var timer: Stopwatch { sample.timer }
    var reading: Stopwatch.Reading { timer.reading(at: sample.now) }
    var breakDuration: Duration? { timer.pausedAt?.duration(to: sample.now) }

    var pauseChanges: some Publisher<Bool, Never> {
        $sample.map { $0.timer.pausedAt != nil }.removeDuplicates()
    }

    func toggle(at now: ContinuousClock.Instant = .now) {
        updates?.cancel()
        var next = timer
        next.toggle(at: now)
        sample = (next, now)

        updates = Task { [weak self] in
            var tick = now
            while let deadline = self?.timer.nextDisplayChange(after: tick) {
                do {
                    try await Task.sleep(until: deadline, clock: .continuous)
                } catch {
                    return
                }
                guard !Task.isCancelled else { return }
                tick = .now
                self?.sample.now = tick
            }
        }
    }

    deinit {
        updates?.cancel()
    }
}

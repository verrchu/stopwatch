import Combine

/// One shared clock sample for the work and break readings on every panel.
@MainActor
final class TimerSession: ObservableObject {
    @Published private var sample = (timer: Stopwatch.ready, now: ContinuousClock.now)
    private let didChangeBreak = PassthroughSubject<Bool, Never>()
    private var updates: Task<Void, Never>?

    var timer: Stopwatch { sample.timer }
    var reading: Stopwatch.Reading { timer.reading(at: sample.now) }
    var breakDuration: Duration? { timer.breakStart?.duration(to: sample.now) }

    var breakChanges: some Publisher<Bool, Never> {
        didChangeBreak.prepend(timer.breakStart != nil).removeDuplicates()
    }

    func perform(_ action: Stopwatch.Action, at now: ContinuousClock.Instant = .now) {
        var next = timer
        next.perform(action, at: now)
        guard next != timer else { return }
        sample = (next, now)
        // The same work clock continues through the choice and Back.
        if action == .choose || action == .back { return }

        updates?.cancel()
        // A panel resize lays out SwiftUI synchronously. @Published sends before the
        // assignment, so notify panels separately once the new reading is available.
        didChangeBreak.send(next.breakStart != nil)

        guard next.nextDisplayChange(after: now) != nil else { return }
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

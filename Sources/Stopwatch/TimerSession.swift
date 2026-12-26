import Combine
import Foundation

/// Publish each task change and clock sample to the menu and every panel together.
@MainActor
final class TimerSession: ObservableObject {
    private struct Sample {
        var names: [String] = []
        var selected: String?
        // Only inactive tasks need a saved duration. The stopwatch owns the selected task.
        var inactive: [String: Duration] = [:]
        var timer = Stopwatch.ready
        var now = ContinuousClock.now
    }

    @Published private var sample = Sample()
    private let didChangeBreak = PassthroughSubject<Bool, Never>()
    private var updates: Task<Void, Never>?

    var timer: Stopwatch { sample.timer }
    var reading: Stopwatch.Reading { timer.reading(at: sample.now) }
    var breakDuration: Duration? { timer.breakStart?.duration(to: sample.now) }
    var tasks: [String] { sample.names }
    var selectedTask: String? { sample.selected }

    func total(for name: String) -> Duration {
        selectedTask == name ? reading.total : sample.inactive[name] ?? .zero
    }

    var breakChanges: some Publisher<Bool, Never> {
        didChangeBreak.prepend(timer.breakStart != nil).removeDuplicates()
    }

    var firstSelection: some Publisher<String, Never> {
        $sample.compactMap(\.selected).first()
    }

    func validatedTaskName(_ draft: String) -> String? {
        let name = draft.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !name.isEmpty, !name.contains(where: \.isNewline),
              !tasks.contains(where: { $0.caseInsensitiveCompare(name) == .orderedSame })
        else { return nil }
        return name
    }

    @discardableResult
    func addTask(_ draft: String, at now: ContinuousClock.Instant = .now) -> Bool {
        guard let name = validatedTaskName(draft) else { return false }
        switchTask(to: name, at: now)
        return true
    }

    func addIdleTask(_ draft: String) -> Bool {
        guard let name = validatedTaskName(draft) else { return false }
        var next = sample
        next.names.append(name)
        next.inactive[name] = .zero
        // Publish the row without resampling or rescheduling the work or break clock.
        sample = next
        return true
    }

    func selectTask(_ name: String, at now: ContinuousClock.Instant = .now) {
        if name == selectedTask {
            // A delayed Play must leave an already-running session alone.
            perform(.start, at: now)
        } else if sample.inactive[name] != nil {
            switchTask(to: name, at: now)
        }
    }

    private func switchTask(to name: String, at now: ContinuousClock.Instant) {
        var next = sample
        if let old = selectedTask {
            next.inactive[old] = timer.completedReading(at: now).total
        }
        let previous = next.inactive.removeValue(forKey: name)
        if previous == nil { next.names.append(name) }
        next.selected = name
        next.timer = .running(since: now, previous: previous ?? .zero, controls: .readings)
        publish(next, at: now)
    }

    func perform(_ action: Stopwatch.Action, at now: ContinuousClock.Instant = .now) {
        guard selectedTask != nil else { return }
        var next = sample
        next.timer.perform(action, at: now)
        guard next.timer != timer else { return }
        // Opening, adjusting or dismissing the controls leaves the same work clock running.
        publish(next, at: now, keepTick: timer.isRunning && next.timer.isRunning)
    }

    private func publish(_ state: Sample, at now: ContinuousClock.Instant, keepTick: Bool = false) {
        var next = state
        next.now = now
        sample = next
        if keepTick { return }
        updates?.cancel()
        // A panel resize lays out SwiftUI synchronously. @Published sends before the
        // assignment, so notify panels separately once the new reading is available.
        didChangeBreak.send(next.timer.breakStart != nil)

        guard next.timer.nextDisplayChange(after: now) != nil else { return }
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

import AppKit
import Combine

/// One local clock for every display. Hiding it stops minute updates, never elapsed time.
@MainActor
final class WallClock: ObservableObject {
    @Published private(set) var time: String?
    private let defaults: UserDefaults
    private let now: () -> Date
    private var changes: AnyCancellable?
    private var update: Task<Void, Never>?

    var isVisible: Bool {
        didSet {
            guard isVisible != oldValue else { return }
            defaults.set(isVisible, forKey: "showClock")
            refresh()
        }
    }

    init(defaults: UserDefaults = .standard, now: @escaping () -> Date = Date.init) {
        self.defaults = defaults
        self.now = now
        isVisible = defaults.object(forKey: "showClock") as? Bool ?? true
        let system = NotificationCenter.default
        let workspace = NSWorkspace.shared.notificationCenter
        changes = system.publisher(for: .NSSystemClockDidChange)
            .merge(with: system.publisher(for: .NSSystemTimeZoneDidChange),
                   workspace.publisher(for: NSWorkspace.didWakeNotification))
            .receive(on: DispatchQueue.main)
            .sink { [weak self] _ in self?.refresh() }
        refresh()
    }

    func refresh() {
        update?.cancel()
        guard isVisible else {
            if time != nil { time = nil }
            return
        }

        let sample = Self.reading(at: now())
        let deadline = ContinuousClock.now + .seconds(sample.delay)
        if time != sample.text { time = sample.text }
        update = Task { [weak self] in
            do {
                try await Task.sleep(until: deadline, clock: .continuous)
            } catch {
                return
            }
            guard !Task.isCancelled else { return }
            self?.refresh()
        }
    }

    // Recompute the next local minute after every wakeup, even if a tick was delayed.
    nonisolated static func reading(
        at date: Date, calendar: Calendar = .autoupdatingCurrent
    ) -> (text: String, delay: TimeInterval) {
        let hour = calendar.component(.hour, from: date)
        let minute = calendar.component(.minute, from: date)
        let next = calendar.dateInterval(of: .minute, for: date)?.end
        return (String(format: "%02d:%02d", hour, minute), next?.timeIntervalSince(date) ?? 60)
    }

    deinit { update?.cancel() }
}

import SwiftUI

// Select the property wrapper. The standalone SDK 27 tools lack the @State macro plugin.
private typealias ViewState<Value> = SwiftUI.State<Value>

struct TimerView: View {
    @ViewState private var timer = Stopwatch.ready
    @ViewState private var now = ContinuousClock.now

    private var action: String {
        switch timer {
        case .ready: "Start"
        case .running: "Stop"
        case .stopped: "Resume"
        }
    }

    var body: some View {
        VStack(spacing: 8) {
            Text(verbatim: timer.elapsed(at: now).timerDisplay)
                .font(.system(size: 44, weight: .light))
                .monospacedDigit()
                .lineLimit(1)
                .minimumScaleFactor(0.35)
                .frame(width: 212, height: 54)
                .contentShape(Rectangle())
                .gesture(WindowDragGesture())
                .allowsWindowActivationEvents()
                .help("Drag to move the timer. Control-click to quit Time Tracker.")
                .task(id: timer) {
                    while let next = timer.nextDisplayChange(after: now) {
                        do {
                            try await Task.sleep(until: next, clock: .continuous)
                        } catch {
                            return
                        }
                        now = .now
                    }
                }

            Button {
                now = .now
                timer.toggle(at: now)
            } label: {
                Label(action, systemImage: timer.isRunning ? "stop.fill" : "play.fill")
                    .font(.system(size: 14, weight: .semibold))
                    .frame(width: 82)
            }
            .accessibilityLabel(action)
            .controlSize(.large)
            .buttonStyle(.borderedProminent)
            .buttonBorderShape(.capsule)
            .tint(.accentColor)
        }
        .padding(.horizontal, 14)
        .padding(.top, 10)
        .padding(.bottom, 16)
        .glassEffect(.regular, in: RoundedRectangle(cornerRadius: 28, style: .continuous))
        .environment(\.appearsActive, true)
        .contextMenu {
            Button("Quit Time Tracker") { NSApp.terminate(nil) }
        }
    }
}

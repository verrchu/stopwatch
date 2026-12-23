import SwiftUI

// Select the property wrapper. The standalone SDK 27 tools lack the @State macro plugin.
private typealias ViewState<Value> = SwiftUI.State<Value>

struct TimerView: View {
    @ViewState private var timer = Stopwatch.ready

    private var action: String {
        switch timer {
        case .ready: "Start"
        case .running: "Stop"
        case .stopped: "Resume"
        }
    }

    var body: some View {
        HStack(spacing: 12) {
            TimelineView(.animation(minimumInterval: 1.0 / 30, paused: !timer.isRunning)) { _ in
                Text(verbatim: timer.elapsed().timerDisplay)
                    .font(.system(size: 23, weight: .semibold, design: .rounded))
                    .monospacedDigit()
                    .lineLimit(1)
                    .minimumScaleFactor(0.65)
                    .frame(width: 156)
            }
            .contentShape(Rectangle())
            .gesture(WindowDragGesture())
            .allowsWindowActivationEvents()
            .help("Drag to move the timer. Control-click to quit Time Tracker.")

            Button {
                timer.toggle()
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
        .padding(.leading, 18)
        .padding([.vertical, .trailing], 8)
        .glassEffect(.regular, in: .capsule)
        .environment(\.appearsActive, true)
        .contextMenu {
            Button("Quit Time Tracker") { NSApp.terminate(nil) }
        }
    }
}

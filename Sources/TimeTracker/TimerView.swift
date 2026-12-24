import SwiftUI

struct TimerView: View {
    @ObservedObject var session: TimerSession

    private var action: String {
        switch session.timer {
        case .ready: "Start"
        case .running: "Stop"
        case .stopped: "Resume"
        }
    }

    var body: some View {
        VStack(spacing: 8) {
            Text(verbatim: session.elapsed.timerDisplay)
                .font(.system(size: 44, weight: .light))
                .monospacedDigit()
                .lineLimit(1)
                .minimumScaleFactor(0.35)
                .frame(width: 212, height: 54)
                .contentShape(Rectangle())
                .gesture(WindowDragGesture())
                .allowsWindowActivationEvents()
                .help("Drag to move the timer. Control-click to quit Time Tracker.")

            Button {
                session.toggle()
            } label: {
                Label(action, systemImage: session.timer.isRunning ? "stop.fill" : "play.fill")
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

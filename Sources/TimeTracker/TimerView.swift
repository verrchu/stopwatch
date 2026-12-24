import SwiftUI

struct TimerStatus {
    let name: String
    let action: String
    let symbol: String
    let background: Color
    let sessionLabel: String

    init(_ timer: Stopwatch) {
        switch timer {
        case .ready:
            (name, action, symbol) = ("Ready", "Start timer", "play.fill")
            background = .white.opacity(0.17)
            sessionLabel = "Session"
        case .running:
            (name, action, symbol) = ("Running", "Pause timer", "waveform")
            background = .mint
            sessionLabel = "Session"
        case .stopped:
            (name, action, symbol) = ("Paused", "Start a new session", "pause.fill")
            background = .orange
            sessionLabel = "Last session"
        }
    }
}

struct TimerView: View {
    nonisolated static let size = CGSize(width: 470, height: 82)
    @ObservedObject var session: TimerSession
    @Environment(\.colorScheme) private var colorScheme

    var body: some View {
        let status = TimerStatus(session.timer)
        let reading = session.reading
        let current = reading.session.timerDisplay
        let total = reading.total.timerDisplay
        HStack(spacing: 0) {
            Image(systemName: status.symbol)
                .font(.system(size: 20, weight: .bold))
                .foregroundStyle(session.timer == .ready ? Color.white : .black.opacity(0.83))
                .frame(width: 41, height: 41)
                .background(status.background, in: Circle())
            HStack(spacing: 0) {
                column("Session", current)
                column("Total", total)
            }
            .overlay {
                Rectangle()
                    .fill(.white.opacity(0.24))
                    .frame(width: 1, height: 46)
            }
        }
        .foregroundStyle(.white)
        .frame(width: Self.size.width, height: Self.size.height)
        .background(.black.opacity(colorScheme == .light ? 0.50 : 0.33), in: Capsule())
        .glassEffect(.regular, in: Capsule())
        .contentShape(Capsule())
        .environment(\.appearsActive, true)
        .accessibilityElement(children: .ignore)
        .accessibilityAddTraits(.isButton)
        .accessibilityLabel(status.action)
        .accessibilityValue("\(status.name), \(status.sessionLabel) \(current), Total \(total)")
        .accessibilityAction { session.toggle() }
        .help("\(status.name). Click to \(status.action.lowercased()). Drag to move. Control-click to quit.")
        .contextMenu {
            Button("Quit Time Tracker") { NSApp.terminate(nil) }
        }
    }

    private func column(_ title: String, _ value: String) -> some View {
        VStack(spacing: 0) {
            Text(verbatim: title)
                .font(.system(size: 14, weight: .medium))
                .frame(height: 16)
            Text(verbatim: value)
                .font(.system(size: 40, weight: .light))
                .monospacedDigit()
                .lineLimit(1)
                .minimumScaleFactor(0.35)
                .frame(width: 181, height: 48)
        }
        .frame(width: 198)
        .padding(.bottom, 2)
    }
}

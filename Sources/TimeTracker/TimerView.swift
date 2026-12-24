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
    nonisolated static let size = CGSize(width: 264, height: 82)
    @ObservedObject var session: TimerSession
    @Environment(\.colorScheme) private var colorScheme

    var body: some View {
        let status = TimerStatus(session.timer)
        let reading = session.reading
        let elapsed = reading.session.timerDisplay
        let total = reading.total.timerDisplay
        HStack(spacing: 10) {
            Image(systemName: status.symbol)
                .font(.system(size: 20, weight: .bold))
                .foregroundStyle(session.timer == .ready ? Color.white : .black.opacity(0.83))
                .frame(width: 41, height: 41)
                .background(status.background, in: Circle())
            VStack(spacing: 0) {
                Text(verbatim: elapsed)
                    .font(.system(size: 36, weight: .light))
                    .frame(height: 40)
                HStack(alignment: .firstTextBaseline, spacing: 8) {
                    Text("Total")
                        .font(.system(size: 14, weight: .medium))
                        .foregroundStyle(.white.opacity(0.8))
                    Text(verbatim: total)
                        .font(.system(size: 16))
                }
            }
            .monospacedDigit()
            .lineLimit(1)
            .minimumScaleFactor(0.35)
            .frame(width: 164)
            .padding(.bottom, 2)
        }
        .foregroundStyle(.white)
        .padding(.trailing, 6)
        .frame(width: Self.size.width, height: Self.size.height)
        .background(.black.opacity(colorScheme == .light ? 0.50 : 0.33), in: Capsule())
        .glassEffect(.regular, in: Capsule())
        .contentShape(Capsule())
        .environment(\.appearsActive, true)
        .accessibilityElement(children: .ignore)
        .accessibilityAddTraits(.isButton)
        .accessibilityLabel(status.action)
        .accessibilityValue("\(status.name), \(status.sessionLabel) \(elapsed), Total \(total)")
        .accessibilityAction { session.toggle() }
        .help("\(status.name). Click to \(status.action.lowercased()). Drag to move. Control-click to quit.")
        .contextMenu {
            Button("Quit Time Tracker") { NSApp.terminate(nil) }
        }
    }
}

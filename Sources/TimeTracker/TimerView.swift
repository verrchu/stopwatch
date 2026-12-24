import SwiftUI

struct TimerStatus {
    let name: String
    let action: String
    let symbol: String
    let background: Color

    init(_ timer: Stopwatch) {
        switch timer {
        case .ready:
            (name, action, symbol, background) = ("Ready", "Start", "play.fill", .white.opacity(0.17))
        case .running:
            (name, action, symbol, background) = ("Running", "Pause", "waveform", .mint)
        case .stopped:
            (name, action, symbol, background) = ("Paused", "Resume", "pause.fill", .orange)
        }
    }
}

struct TimerView: View {
    @ObservedObject var session: TimerSession
    @Environment(\.colorScheme) private var colorScheme

    var body: some View {
        let status = TimerStatus(session.timer)
        let elapsed = session.elapsed.timerDisplay
        HStack(spacing: 10) {
            Image(systemName: status.symbol)
                .font(.system(size: 20, weight: .bold))
                .foregroundStyle(session.timer == .ready ? Color.white : .black.opacity(0.83))
                .frame(width: 41, height: 41)
                .background(status.background, in: Circle())
            Text(verbatim: elapsed)
                .font(.system(size: 40, weight: .light))
                .monospacedDigit()
                .lineLimit(1)
                .minimumScaleFactor(0.35)
                .frame(width: 181, height: 52)
        }
        .foregroundStyle(.white)
        .padding(.trailing, 6)
        .frame(width: 264, height: 67)
        .background(.black.opacity(colorScheme == .light ? 0.50 : 0.33), in: Capsule())
        .glassEffect(.regular, in: Capsule())
        .contentShape(Capsule())
        .environment(\.appearsActive, true)
        .accessibilityElement(children: .ignore)
        .accessibilityAddTraits(.isButton)
        .accessibilityLabel("\(status.action) timer")
        .accessibilityValue("\(status.name), \(elapsed)")
        .accessibilityAction { session.toggle() }
        .help("\(status.name). Click to \(status.action.lowercased()). Drag to move. Control-click to quit.")
        .contextMenu {
            Button("Quit Time Tracker") { NSApp.terminate(nil) }
        }
    }
}

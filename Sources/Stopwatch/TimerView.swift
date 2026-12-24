import SwiftUI

struct TimerStatus {
    let name: String
    let action: String
    let symbol: String
    let background: Color
    let sessionLabel: String

    func description(session: String, total: String, breakTime: String?) -> String {
        let work = "\(name), \(sessionLabel) \(session), Total \(total)"
        guard let breakTime else { return work }
        return "\(work), Break \(breakTime)"
    }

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
    @Environment(\.colorSchemeContrast) private var contrast
    @Environment(\.accessibilityReduceTransparency) private var reduceTransparency
    @Environment(\.displayScale) private var displayScale

    nonisolated static func backingOpacity(
        contrast: ColorSchemeContrast, reduceTransparency: Bool
    ) -> Double {
        if reduceTransparency { return 1 }
        return contrast == .increased ? 0.5 : 0
    }

    private var backing: Color {
        .black.opacity(Self.backingOpacity(contrast: contrast, reduceTransparency: reduceTransparency))
    }

    private var rim: LinearGradient {
        LinearGradient(
            colors: [0.82, 0.13, 0.025, 0.09, 0.70].map { Color.white.opacity($0) },
            startPoint: .top, endPoint: .bottom
        )
    }

    var body: some View {
        let status = TimerStatus(session.timer)
        let reading = session.reading
        let current = reading.session.timerDisplay
        let total = reading.total.timerDisplay
        let breakTime = session.breakDuration?.breakDisplay
        let size = TimerShape.size(paused: breakTime != nil, scale: displayScale)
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
        .background(backing, in: Capsule())
        .glassEffect(.regular, in: Capsule())
        .overlay {
            Capsule().strokeBorder(rim, lineWidth: 1)
                .allowsHitTesting(false)
        }
        .frame(height: size.height, alignment: .top)
        .overlay(alignment: .bottomLeading) {
            if let breakTime {
                bubble(breakTime).offset(x: TimerShape.bubbleLeft)
            }
        }
        .contentShape(TimerShape())
        .environment(\.appearsActive, true)
        .accessibilityElement(children: .ignore)
        .accessibilityAddTraits(.isButton)
        .accessibilityLabel(status.action)
        .accessibilityValue(status.description(session: current, total: total, breakTime: breakTime))
        .accessibilityAction { session.toggle() }
        .help("\(status.name). Click to \(status.action.lowercased()). Drag to move. Control-click to quit.")
        .contextMenu {
            Button("Quit Stopwatch") { NSApp.terminate(nil) }
        }
    }

    private func bubble(_ time: String) -> some View {
        HStack(spacing: 9) {
            Image(systemName: "cup.and.saucer.fill")
                .font(.system(size: 17, weight: .medium))
                .fixedSize()
            Text(verbatim: time)
                .font(.system(size: 22, weight: .medium))
                .monospacedDigit()
                .lineLimit(1)
                .minimumScaleFactor(0.35)
        }
        .foregroundStyle(colorScheme == .dark ? Color.white : Color.black)
        .shadow(color: colorScheme == .dark ? .black : .white, radius: 1)
        .padding(.horizontal, 12)
        .frame(width: TimerShape.bubbleSize.width, height: TimerShape.bubbleSize.height)
        .background(backing, in: Capsule())
        .glassEffect(.clear, in: Capsule())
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

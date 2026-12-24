import SwiftUI

struct TimerStatus {
    let name: String
    let action: String
    let symbol: String
    let foreground: Color
    let sessionLabel: String

    func description(session: String, total: String, breakTime: String?) -> String {
        let work = "\(name), \(sessionLabel) \(session), Total \(total)"
        guard let breakTime else { return work }
        return "\(work), Break \(breakTime)"
    }

    static let mint = Color(red: 0.45, green: 0.99, blue: 0.85)

    init(_ timer: Stopwatch) {
        symbol = timer.isRunning ? "pause.fill" : "play.fill"
        foreground = timer.isRunning ? Self.mint : .white
        switch timer {
        case .ready:
            (name, action) = ("Ready", "Start timer")
            sessionLabel = "Session"
        case .running:
            (name, action) = ("Running", "Choose Break or Pause")
            sessionLabel = "Session"
        case .paused, .onBreak:
            name = timer.breakStart == nil ? "Paused" : "On break"
            action = "Start a new session"
            sessionLabel = "Last session"
        }
    }
}

struct TimerGlass: ViewModifier {
    @Environment(\.colorSchemeContrast) private var contrast
    @Environment(\.accessibilityReduceTransparency) private var reduceTransparency

    nonisolated static func backingOpacity(
        contrast: ColorSchemeContrast, reduceTransparency: Bool
    ) -> Double {
        if reduceTransparency { return 1 }
        return contrast == .increased ? 0.5 : 0
    }

    func body(content: Content) -> some View {
        let opacity = Self.backingOpacity(contrast: contrast, reduceTransparency: reduceTransparency)
        let rim = LinearGradient(
            colors: [0.82, 0.13, 0.025, 0.09, 0.70].map { Color.white.opacity($0) },
            startPoint: .top, endPoint: .bottom
        )
        content
            .background(.black.opacity(opacity), in: Capsule())
            .glassEffect(.regular, in: Capsule())
            .overlay {
                Capsule().strokeBorder(rim, lineWidth: 1)
                    .allowsHitTesting(false)
            }
    }
}

struct ButtonLight {
    let fill: [Double]
    let rim: [Double]
    let animation: Animation?

    init(hovered: Bool, reduceMotion: Bool) {
        fill = hovered ? [0.15, 0.09] : [0.09, 0.03]
        rim = hovered ? [0.47, 0.09, 0.03, 0.065, 0.34] : [0.32, 0.05, 0.015, 0.04, 0.20]
        animation = reduceMotion ? nil : .easeInOut(duration: 0.14)
    }
}

private struct ButtonSurface: ViewModifier {
    private final class Hover: ObservableObject {
        @Published var active = false
    }

    // Keep hover local to each visible control on each display.
    @StateObject private var hover = Hover()
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    func body(content: Content) -> some View {
        let light = ButtonLight(hovered: hover.active, reduceMotion: reduceMotion)
        content
            .background {
                Capsule()
                    .fill(gradient(light.fill))
                    .overlay { Capsule().strokeBorder(gradient(light.rim), lineWidth: 1) }
                    .animation(light.animation, value: hover.active)
                    .allowsHitTesting(false)
            }
            .contentShape(Capsule())
            .onHover { hover.active = $0 }
    }

    private func gradient(_ opacity: [Double]) -> LinearGradient {
        LinearGradient(colors: opacity.map { Color.white.opacity($0) },
                       startPoint: .top, endPoint: .bottom)
    }
}

struct TimerView: View {
    nonisolated static let size = CGSize(width: 470, height: 82)
    @ObservedObject var session: TimerSession
    @Environment(\.displayScale) private var displayScale

    var body: some View {
        let status = TimerStatus(session.timer)
        let reading = session.reading
        let current = reading.session.timerDisplay
        let total = reading.total.timerDisplay
        let breakTime = session.breakDuration?.breakDisplay
        let size = TimerShape.size(onBreak: breakTime != nil, scale: displayScale)
        let value = status.description(session: current, total: total, breakTime: breakTime)
        Group {
            if let action = session.timer.primaryAction {
                readings(status, current, total)
                    .frame(width: Self.size.width, height: Self.size.height)
                    .modifier(TimerGlass())
                    .frame(height: size.height, alignment: .top)
                    .overlay(alignment: .bottomLeading) {
                        if let breakTime {
                            bubble(breakTime).offset(x: TimerShape.bubbleLeft)
                        }
                    }
                    .accessibilityElement(children: .ignore)
                    .accessibilityAddTraits(.isButton)
                    .accessibilityLabel(status.action)
                    .accessibilityValue(value)
                    .accessibilityAction { session.perform(action) }
                    .help("\(status.name). Click to \(status.action.lowercased()). Drag to move. Control-click to quit.")
            } else {
                choices
                    .frame(width: Self.size.width, height: Self.size.height)
                    .modifier(TimerGlass())
                    .accessibilityElement(children: .contain)
                    .accessibilityLabel(status.action)
                    .accessibilityValue(value)
            }
        }
        .foregroundStyle(.white)
        .contentShape(TimerShape())
        // Keep the visual columns aligned with the panel's left-to-right pointer targets.
        .environment(\.layoutDirection, .leftToRight)
        .environment(\.appearsActive, true)
        .contextMenu {
            Button("Quit Stopwatch") { NSApp.terminate(nil) }
        }
    }

    private func readings(_ status: TimerStatus, _ current: String, _ total: String) -> some View {
        HStack(spacing: 0) {
            Image(systemName: status.symbol)
                .font(.system(size: 20, weight: .bold))
                .foregroundStyle(status.foreground)
                .frame(width: TimerShape.symbolSize, height: TimerShape.symbolSize)
                .modifier(ButtonSurface())
            HStack(spacing: 0) {
                column("Session", current)
                column("Total", total)
            }
            .overlay { divider }
        }
    }

    private var divider: some View {
        Rectangle()
            .fill(.white.opacity(0.24))
            .frame(width: 1, height: 46)
            .allowsHitTesting(false)
    }

    private var choices: some View {
        HStack(spacing: 0) {
            Button { session.perform(.back) } label: {
                Image(systemName: "arrow.left")
                    .font(.system(size: 20, weight: .bold))
                    .foregroundStyle(TimerStatus.mint)
                    .frame(width: TimerShape.symbolSize, height: TimerShape.symbolSize)
                    .modifier(ButtonSurface())
                    .padding(.leading, TimerShape.inset)
                    .frame(height: Self.size.height)
                    .contentShape(Rectangle())
            }
            .accessibilityLabel("Back")
            .help("Return to the running timer without stopping")
            HStack(spacing: 0) {
                Button { session.perform(.takeBreak) } label: {
                    choiceLabel("Break", symbol: "cup.and.saucer.fill")
                }
                .help("End this session and start a timed break")
                Button { session.perform(.pause) } label: {
                    choiceLabel("Pause", symbol: "pause.fill")
                }
                .help("End this session without timing a break")
            }
            .overlay { divider }
            .padding(.trailing, TimerShape.inset)
        }
        .buttonStyle(.plain)
    }

    private func choiceLabel(_ title: String, symbol: String) -> some View {
        HStack(spacing: 9) {
            Image(systemName: symbol)
                .font(.system(size: 20, weight: .semibold))
                .accessibilityHidden(true)
            Text(title).font(.system(size: 25, weight: .semibold))
        }
        .foregroundStyle(.white)
        .frame(width: 186, height: 68)
        .modifier(ButtonSurface())
        .frame(width: TimerShape.columnWidth, height: TimerView.size.height)
        .contentShape(Rectangle())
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
        .foregroundStyle(.white)
        .shadow(color: .black, radius: 1)
        .padding(.horizontal, 12)
        .frame(width: TimerShape.bubbleSize.width, height: TimerShape.bubbleSize.height)
        .modifier(TimerGlass())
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
        .frame(width: TimerShape.columnWidth)
        .padding(.bottom, 2)
    }
}

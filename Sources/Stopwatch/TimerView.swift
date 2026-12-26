import SwiftUI

struct TimerStatus {
    let name: String
    let action: String
    let symbol: String
    let foreground: Color
    let sessionLabel: String
    let empty: Bool
    let breakTime: (elapsed: String, allotted: String, progress: CGFloat)?

    func description(task: String?, session: String, total: String) -> String {
        guard let title = task else { return "No task selected. Choose Create Task to start." }
        var value = "\(name), \(title)"
        if let breakTime {
            value += ", Elapsed \(breakTime.elapsed), Allotted \(breakTime.allotted)"
        }
        return "\(value), \(sessionLabel) \(session), Task total \(total)"
    }

    static let mint = Color(red: 0.45, green: 0.99, blue: 0.85)

    func display(_ duration: Duration) -> String {
        empty ? "--:--:--" : duration.timerDisplay
    }

    init(_ timer: Stopwatch, breakDuration: Duration? = nil) {
        if let breakDuration, let allotted = timer.plannedBreakDuration, allotted > .zero {
            // Only the fill stops at the allotted time. Elapsed keeps counting until Play.
            let elapsed = max(.zero, breakDuration)
            breakTime = (elapsed.timerDisplay, allotted.timerDisplay, min(1, elapsed / allotted))
        } else {
            breakTime = nil
        }
        empty = timer == .ready
        symbol = timer.isRunning ? "pause.fill" : "play.fill"
        foreground = timer.isRunning ? Self.mint : .white
        switch timer {
        case .ready:
            (name, action) = ("Ready", "Play")
            sessionLabel = "Session"
        case .running:
            name = "Running"
            action = timer.breakMinutes == nil ? "Choose Break or Pause" : "Choose break duration"
            sessionLabel = "Session"
        case .paused, .onBreak:
            name = timer.breakStart == nil ? "Paused" : "On break"
            action = "Start a new session"
            sessionLabel = "Last session"
        }
    }
}

struct TimerGlass<S: InsettableShape>: ViewModifier {
    let shape: S
    @Environment(\.colorSchemeContrast) private var contrast
    @Environment(\.accessibilityReduceTransparency) private var reduceTransparency

    init(shape: S = Capsule()) {
        self.shape = shape
    }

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
            .background(.black.opacity(opacity), in: shape)
            .glassEffect(.regular, in: shape)
            .overlay {
                shape.strokeBorder(rim, lineWidth: 1)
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

final class HoverState: ObservableObject {
    @Published var active = false
}

struct ButtonSurface: ViewModifier {
    // Keep hover local to each visible control on each display.
    @StateObject private var hover = HoverState()
    @Environment(\.isEnabled) private var enabled
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    func body(content: Content) -> some View {
        let light = ButtonLight(hovered: enabled && hover.active, reduceMotion: reduceMotion)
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

struct BreakFill: View {
    let progress: CGFloat

    var body: some View {
        let blue = LinearGradient(
            colors: [Color(red: 0.23, green: 0.53, blue: 0.94).opacity(0.67),
                     Color(red: 0.13, green: 0.35, blue: 0.79).opacity(0.61)],
            startPoint: .top, endPoint: .bottom
        )
        // Clip the whole track so the advancing edge stays straight, even behind Play.
        GeometryReader { area in
            let width = area.size.width * progress
            if width > 0 {
                Rectangle()
                    .fill(blue)
                    .frame(width: width)
                    .overlay(alignment: .trailing) {
                        if progress < 1 {
                            Rectangle().fill(.white.opacity(0.23)).frame(width: min(1, width))
                        }
                    }
            }
        }
        .clipShape(Capsule())
        .allowsHitTesting(false)
        .accessibilityHidden(true)
    }
}

struct TimerView: View {
    nonisolated static let size = CGSize(
        width: TimerShape.capsule.width + 2 * TimerShape.margin,
        height: 1 + TimerShape.headerHeight + TimerShape.capsule.height + TimerShape.margin
    )
    @ObservedObject var session: TimerSession
    @ObservedObject var clock: WallClock
    let editor: FirstTaskEditor

    init(session: TimerSession, clock: WallClock) {
        self.session = session
        self.clock = clock
        editor = FirstTaskEditor(session: session)
    }

    var body: some View {
        let status = TimerStatus(session.timer, breakDuration: session.breakDuration)
        let reading = session.reading
        let current = status.display(reading.session)
        let total = status.display(reading.total)
        let value = status.description(task: session.selectedTask, session: current, total: total)
        VStack(spacing: 0) {
            header
            Group {
                if session.timer.isChoosing {
                    choices
                        .accessibilityElement(children: .contain)
                        .accessibilityLabel(status.action)
                        .accessibilityValue(value)
                } else {
                    readings(status, current, total, action: session.timer.primaryAction, value: value)
                }
            }
            .frame(width: TimerShape.capsule.width, height: TimerShape.capsule.height)
            .background {
                if let time = status.breakTime {
                    BreakFill(progress: time.progress)
                }
            }
            .modifier(TimerGlass())
        }
        .padding([.horizontal, .bottom], TimerShape.margin)
        .padding(.top, 1)
        .modifier(TimerGlass(shape: TimerShape.enclosure))
        .foregroundStyle(.white)
        .contentShape(TimerShape.enclosure)
        // Keep the visual columns aligned with the panel's left-to-right pointer targets.
        .environment(\.layoutDirection, .leftToRight)
        .environment(\.appearsActive, true)
        .help("Drag to move. Control-click to quit.")
        .contextMenu {
            Button("Quit Stopwatch") { NSApp.terminate(nil) }
        }
    }

    private var header: some View {
        HStack(spacing: TimerShape.headerSpacing) {
            Text(verbatim: clock.time)
                .font(.system(size: 32, weight: .regular))
                .monospacedDigit()
                .fixedSize()
                .frame(width: TimerShape.clockWidth)
                .accessibilityLabel("Local time")
                .accessibilityValue(clock.time)
            Rectangle().fill(.white.opacity(0.23)).frame(width: 1, height: 24)
                .accessibilityHidden(true)
            if let name = session.selectedTask {
                Text(verbatim: name)
                    .font(.system(size: 23, weight: .medium))
                    .lineLimit(1)
                    .truncationMode(.middle)
                    .help(name)
                    .accessibilityHidden(true)
                Spacer(minLength: 0)
            } else {
                FirstTaskView(editor: editor, session: session)
            }
        }
        .padding(.horizontal, TimerShape.headerInset)
        .frame(width: TimerShape.capsule.width, height: TimerShape.headerHeight)
    }

    private func readings(
        _ status: TimerStatus, _ current: String, _ total: String,
        action: Stopwatch.Action?, value: String
    ) -> some View {
        HStack(spacing: 0) {
            Button {
                if let action { session.perform(action) }
            } label: {
                symbol(status.symbol, color: status.foreground)
            }
            .buttonStyle(.plain)
            .shadow(color: .black.opacity(status.breakTime == nil ? 0 : 0.24), radius: 1, y: 1)
            .disabled(action == nil)
            .opacity(action == nil ? 0.38 : 1)
            .accessibilityLabel(status.action)
            .accessibilityValue(value)
            .help(action == nil ? "Create a task to start timing" : status.action)
            HStack(spacing: 0) {
                if let time = status.breakTime {
                    column("Elapsed", time.elapsed, empty: false)
                    column("Allotted", time.allotted, empty: false)
                } else {
                    column("Session", current, empty: status.empty)
                    column("Task total", total, empty: status.empty)
                }
            }
            .overlay { divider }
            .shadow(color: .black.opacity(status.breakTime == nil ? 0 : 0.26), radius: 1, y: 1)
            // The button already announces the state, both readings and any timed break.
            .accessibilityHidden(true)
        }
    }

    private func symbol(_ name: String, color: Color) -> some View {
        Image(systemName: name)
            .font(.system(size: 20, weight: .bold))
            .foregroundStyle(color)
            .frame(width: TimerShape.symbolSize, height: TimerShape.symbolSize)
            .modifier(ButtonSurface())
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
                symbol("arrow.left", color: TimerStatus.mint)
            }
            .accessibilityLabel("Back")
            .help("Return to the running timer without stopping")
            if let minutes = session.timer.breakMinutes {
                BreakPicker(minutes: minutes) { [timer = session.timer] action in
                    guard session.timer == timer else { return }
                    session.perform(action)
                }
            } else {
                HStack(spacing: 0) {
                    Button { session.perform(.chooseBreak) } label: {
                        choiceLabel("Break", symbol: "cup.and.saucer.fill")
                    }
                    .help("Choose a break duration while work keeps counting")
                    .frame(width: TimerShape.columnWidth)
                    Button { session.perform(.pause) } label: {
                        choiceLabel("Pause", symbol: "pause.fill")
                    }
                    .help("End this session without timing a break")
                    .frame(width: TimerShape.columnWidth)
                }
                .overlay { divider }
            }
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
        .frame(width: TimerShape.choiceSize.width, height: TimerShape.choiceSize.height)
        .modifier(ButtonSurface())
    }

    private func column(_ title: String, _ value: String, empty: Bool) -> some View {
        VStack(spacing: 0) {
            Text(verbatim: title)
                .font(.system(size: 14, weight: .medium))
                .frame(height: 16)
            Text(verbatim: value)
                .font(.system(size: 40, weight: .light))
                .monospacedDigit()
                .tracking(empty ? 2.2 : 0)
                .foregroundStyle(.white.opacity(empty ? 0.74 : 1))
                .lineLimit(1)
                .minimumScaleFactor(0.35)
                .frame(width: 181, height: 48)
        }
        .frame(width: TimerShape.columnWidth)
        .padding(.bottom, 2)
    }
}

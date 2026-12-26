import SwiftUI

/// Coordinates in the two columns to the right of Back, shared by drawing and hit testing.
enum BreakPickerLayout {
    static let size = CGSize(width: 2 * TimerShape.columnWidth, height: TimerShape.capsule.height)
    static let cup = CGRect(x: 8, y: (size.height - TimerShape.symbolSize) / 2,
                            width: TimerShape.symbolSize, height: TimerShape.symbolSize)
    static let stops = Stopwatch.maximumBreakMinutes / Stopwatch.breakStep
    static let spacing: CGFloat = 15
    static let zero: CGFloat = 84
    static let end = zero + CGFloat(stops) * spacing
    // Include both endpoint labels in the slider's hit area.
    static let slider = CGRect(x: zero - 24, y: 0, width: end - zero + 54, height: size.height)

    static func minutes(at x: CGFloat) -> Int {
        let tick = ((x - zero) / spacing).rounded()
        return Stopwatch.breakStep * Int(min(max(tick, 1), CGFloat(stops)))
    }
}

struct BreakPicker: View {
    let minutes: Int
    let perform: (Stopwatch.Action) -> Void

    private typealias Layout = BreakPickerLayout
    private var mint: Color { TimerStatus.mint }
    private var center: CGFloat { Layout.size.height / 2 }

    var body: some View {
        ZStack(alignment: .topLeading) {
            Button { perform(.takeBreak) } label: {
                Image(systemName: "cup.and.saucer.fill")
                    .font(.system(size: 18, weight: .medium))
                    .foregroundStyle(.white)
                    .frame(width: Layout.cup.width, height: Layout.cup.height)
                    .modifier(ButtonSurface())
            }
            .accessibilityLabel("Start a \(minutes)-minute break")
            .help("Start a \(minutes)-minute break")
            .position(x: Layout.cup.midX, y: center)

            slider
                .position(x: Layout.slider.midX, y: center)

            HStack(alignment: .firstTextBaseline, spacing: 4) {
                Text(verbatim: String(minutes))
                    .font(.system(size: 36, weight: .medium))
                    .monospacedDigit()
                Text("min")
                    .font(.system(size: 19, weight: .medium))
            }
            .fixedSize()
            .accessibilityHidden(true)
            .position(x: 349, y: center)
        }
        .frame(width: Layout.size.width, height: Layout.size.height)
    }

    private var slider: some View {
        let zero = Layout.zero - Layout.slider.minX
        let step = Layout.spacing
        let travel = Layout.end - Layout.zero
        let selected = CGFloat(minutes / Stopwatch.breakStep) * step

        return ZStack(alignment: .topLeading) {
            Text("0")
                .opacity(0.65)
                .position(x: zero - 17, y: center)
            Text(verbatim: String(Stopwatch.maximumBreakMinutes))
                .opacity(0.82)
                .position(x: zero + travel + 21, y: center)

            // The hollow zero and first interval stay inactive at every duration.
            Capsule()
                .fill(.black.opacity(0.25))
                .frame(width: step, height: 4)
                .position(x: zero + step / 2, y: center)
            Circle()
                .strokeBorder(.white.opacity(0.55), lineWidth: 1.2)
                .frame(width: 6, height: 6)
                .position(x: zero, y: center)
            Capsule()
                .fill(.white.opacity(0.28))
                .frame(width: travel - step, height: 4)
                .position(x: zero + (travel + step) / 2, y: center)
            Capsule()
                .fill(mint)
                .frame(width: selected - step, height: 4)
                .position(x: zero + (selected + step) / 2, y: center)
            ForEach(1...Layout.stops, id: \.self) { i in
                Circle()
                    .fill(i * Stopwatch.breakStep < minutes ? mint : .white.opacity(0.8))
                    .frame(width: 5.5, height: 5.5)
                    .position(x: zero + CGFloat(i) * step, y: center)
            }
            Circle()
                .fill(.white)
                .frame(width: 20, height: 20)
                .shadow(color: .black.opacity(0.26), radius: 2, y: 1)
                .position(x: zero + selected, y: center)
        }
        .font(.system(size: 13, weight: .medium))
        .monospacedDigit()
        .frame(width: Layout.slider.width, height: Layout.slider.height)
        .contentShape(Rectangle())
        .help("Click or drag to choose a break duration")
        .accessibilityRepresentation {
            let value = Binding(get: { Double(minutes) }, set: { perform(.setBreakMinutes(Int($0))) })
            let step = Double(Stopwatch.breakStep)
            Slider(value: value, in: step...Double(Stopwatch.maximumBreakMinutes), step: step) {
                Text("Break duration")
            }
            .accessibilityValue("\(minutes) minutes")
        }
    }
}

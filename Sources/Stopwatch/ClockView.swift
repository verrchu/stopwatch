import SwiftUI

struct ClockView: View {
    nonisolated static let size = CGSize(width: 129, height: 54)
    nonisolated static let gap: CGFloat = 7
    let time: String

    nonisolated static func frame(above timer: CGRect) -> CGRect {
        CGRect(origin: CGPoint(x: timer.minX, y: timer.maxY + gap), size: size)
    }

    var body: some View {
        Text(verbatim: time)
            .font(.system(size: 32, weight: .regular))
            .monospacedDigit()
            .fixedSize()
            .foregroundStyle(.white)
            .frame(width: Self.size.width, height: Self.size.height)
            .modifier(TimerGlass())
            .environment(\.appearsActive, true)
            .contentShape(Capsule())
            .accessibilityLabel("Local time")
            .accessibilityValue(time)
            .help("Drag to move. Control-click to quit.")
            .contextMenu {
                Button("Quit Stopwatch") { NSApp.terminate(nil) }
            }
    }
}

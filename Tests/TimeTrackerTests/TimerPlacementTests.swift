import Foundation
import Testing
@testable import TimeTracker

private let visible = NSRect(x: -1200, y: 48, width: 1200, height: 760)
private let panelSize = NSSize(width: 300, height: 60)

@Test func launchesInsetFromTopRight() {
    let panel = NSRect(origin: .zero, size: panelSize)
    let origin = TimerPlacement.topRight.origin(for: panel, in: visible)
    #expect(origin == NSPoint(x: -316, y: 732))
}

@Test(arguments: [
    (NSPoint(x: -720, y: 400), NSPoint(x: -720, y: 400)),
    (NSPoint(x: -1200, y: 748), NSPoint(x: -1200, y: 748)),
    (NSPoint(x: -1320, y: 100), NSPoint(x: -1200, y: 100)),
    (NSPoint(x: -128, y: 350), NSPoint(x: -300, y: 350)),
    (NSPoint(x: -620, y: 18), NSPoint(x: -620, y: 48)),
    (NSPoint(x: -450, y: 788), NSPoint(x: -450, y: 748)),
    (NSPoint(x: 900, y: 960), NSPoint(x: -300, y: 748)),
])
func keepsPanelInViewWithMinimalMovement(origin: NSPoint, expected: NSPoint) {
    let panel = NSRect(origin: origin, size: panelSize)
    #expect(TimerPlacement.keepVisible.origin(for: panel, in: visible) == expected)
}

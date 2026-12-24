import SwiftUI
import Testing
@testable import Stopwatch

@Test func onlyAccessibilitySettingsDarkenTheGlass() {
    #expect(TimerView.backingOpacity(contrast: .standard, reduceTransparency: false) == 0)
    #expect(TimerView.backingOpacity(contrast: .increased, reduceTransparency: false) == 0.5)
    #expect(TimerView.backingOpacity(contrast: .standard, reduceTransparency: true) == 1)
    #expect(TimerView.backingOpacity(contrast: .increased, reduceTransparency: true) == 1)
}

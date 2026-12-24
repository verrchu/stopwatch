import SwiftUI
import Testing
@testable import Stopwatch

@Test func onlyAccessibilitySettingsDarkenTheGlass() {
    #expect(TimerGlass.backingOpacity(contrast: .standard, reduceTransparency: false) == 0)
    #expect(TimerGlass.backingOpacity(contrast: .increased, reduceTransparency: false) == 0.5)
    #expect(TimerGlass.backingOpacity(contrast: .standard, reduceTransparency: true) == 1)
    #expect(TimerGlass.backingOpacity(contrast: .increased, reduceTransparency: true) == 1)
}

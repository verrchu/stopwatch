import AppKit
import Testing
@testable import Stopwatch

@MainActor
@Test(arguments: [1, 2])
func menuBarIconKeepsFourSegmentsAndAnUpwardBeam(scale: Int) throws {
    let icon = TimerMenu(session: TimerSession()).icon
    #expect(icon.size == NSSize(width: 18, height: 18))
    let pixels = 18 * scale
    let bitmap = try #require(NSBitmapImageRep(
        bitmapDataPlanes: nil, pixelsWide: pixels, pixelsHigh: pixels, bitsPerSample: 8,
        samplesPerPixel: 4, hasAlpha: true, isPlanar: false, colorSpaceName: .deviceRGB,
        bytesPerRow: 0, bitsPerPixel: 0
    ))
    let context = try #require(NSGraphicsContext(bitmapImageRep: bitmap))
    NSGraphicsContext.saveGraphicsState()
    defer { NSGraphicsContext.restoreGraphicsState() }
    NSGraphicsContext.current = context
    context.cgContext.scaleBy(x: CGFloat(scale), y: CGFloat(scale))
    icon.draw(in: NSRect(origin: .zero, size: icon.size))

    // Sample the centers of strokes and gaps, allowing for antialiasing at both scales.
    func filled(_ angle: CGFloat, radius: CGFloat) throws -> Bool {
        let radians = angle * .pi / 180
        let x = Int((9 + radius * cos(radians)) * CGFloat(scale))
        let y = Int((9 - radius * sin(radians)) * CGFloat(scale))
        let color = try #require(bitmap.colorAt(x: x, y: y))
        return color.alphaComponent > 0.5
    }

    for angle: CGFloat in [90, 180, 260, 345] {
        #expect(try filled(angle, radius: 4.65))
    }
    for gap: CGFloat in [147, 211, 318] {
        #expect(try !filled(gap, radius: 4.65))
        #expect(try filled(gap, radius: 7.25))
    }
    #expect(try filled(52, radius: 2.5))
    #expect(try !filled(25, radius: 7.25))
}

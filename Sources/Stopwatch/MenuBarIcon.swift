import AppKit

enum MenuBarIcon {
    static func image(accessibilityDescription: String) -> NSImage {
        // Draw at the display's backing scale. The 16-point mark has a one-point margin.
        let image = NSImage(size: NSSize(width: 18, height: 18), flipped: false) { rect in
            guard let context = NSGraphicsContext.current?.cgContext else { return false }
            context.saveGState()
            defer { context.restoreGState() }
            context.translateBy(x: rect.midX, y: rect.midY)
            context.setStrokeColor(gray: 0, alpha: 1)
            context.setFillColor(gray: 0, alpha: 1)
            context.setLineCap(.round)

            let degree = CGFloat.pi / 180
            let beamAngle = 52 * degree
            let outerRadius: CGFloat = 7.25
            let outerWidth: CGFloat = 1.5
            let endAngle = 358 * degree
            context.setLineWidth(outerWidth)
            context.addArc(center: .zero, radius: outerRadius, startAngle: beamAngle,
                           endAngle: endAngle, clockwise: false)
            context.strokePath()

            // The four session arcs need visible gaps even at 1×.
            context.setLineWidth(1.3)
            let segments = [(beamAngle, 133 * degree), (161 * degree, 197 * degree),
                            (225 * degree, 304 * degree), (332 * degree, endAngle)]
            for (start, end) in segments {
                context.addArc(center: .zero, radius: 4.65, startAngle: start,
                               endAngle: end, clockwise: false)
                context.strokePath()
            }

            // The beam widens to meet the rounded end of the outer ring.
            context.rotate(by: beamAngle)
            context.move(to: CGPoint(x: 0, y: -0.55))
            context.addArc(center: CGPoint(x: outerRadius, y: 0), radius: outerWidth / 2,
                           startAngle: -.pi / 2, endAngle: .pi / 2, clockwise: false)
            context.addArc(center: .zero, radius: 0.55, startAngle: .pi / 2,
                           endAngle: .pi * 1.5, clockwise: false)
            context.closePath()
            context.fillPath()
            return true
        }
        image.isTemplate = true
        image.accessibilityDescription = accessibilityDescription
        return image
    }
}

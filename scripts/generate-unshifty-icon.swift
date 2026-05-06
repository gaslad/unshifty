import AppKit
import Foundation

let outputURL = URL(fileURLWithPath: CommandLine.arguments[1], isDirectory: true)

let sizes: [(name: String, pixels: Int)] = [
    ("icon_16x16.png", 16),
    ("icon_16x16@2x.png", 32),
    ("icon_32x32.png", 32),
    ("icon_32x32@2x.png", 64),
    ("icon_128x128.png", 128),
    ("icon_128x128@2x.png", 256),
    ("icon_256x256.png", 256),
    ("icon_256x256@2x.png", 512),
    ("icon_512x512.png", 512),
    ("icon_512x512@2x.png", 1024)
]

for size in sizes {
    let image = NSImage(size: NSSize(width: size.pixels, height: size.pixels))

    image.lockFocus()
    drawIcon(size: CGFloat(size.pixels))
    image.unlockFocus()

    guard
        let tiff = image.tiffRepresentation,
        let bitmap = NSBitmapImageRep(data: tiff),
        let png = bitmap.representation(using: .png, properties: [:])
    else {
        fatalError("Failed to render icon size \(size.pixels)")
    }

    try png.write(to: outputURL.appendingPathComponent(size.name))
}

func drawIcon(size: CGFloat) {
    let rect = CGRect(x: 0, y: 0, width: size, height: size)
    NSGraphicsContext.current?.imageInterpolation = .high

    let background = NSBezierPath(roundedRect: rect.insetBy(dx: size * 0.06, dy: size * 0.06), xRadius: size * 0.22, yRadius: size * 0.22)
    NSColor(calibratedRed: 0.045, green: 0.034, blue: 0.036, alpha: 1).setFill()
    background.fill()

    let gradient = NSGradient(colors: [
        NSColor(calibratedRed: 0.80, green: 0.08, blue: 0.10, alpha: 1),
        NSColor(calibratedRed: 0.18, green: 0.03, blue: 0.045, alpha: 1)
    ])
    gradient?.draw(in: background, angle: 42)

    let glass = NSBezierPath(roundedRect: rect.insetBy(dx: size * 0.11, dy: size * 0.11), xRadius: size * 0.18, yRadius: size * 0.18)
    NSColor(calibratedWhite: 1, alpha: 0.075).setFill()
    glass.fill()

    let center = CGPoint(x: size * 0.50, y: size * 0.54)
    let outerRadius = size * 0.30
    let ringRect = CGRect(
        x: center.x - outerRadius,
        y: center.y - outerRadius,
        width: outerRadius * 2,
        height: outerRadius * 2
    )

    let ringBack = NSBezierPath(ovalIn: ringRect)
    NSColor(calibratedRed: 0.03, green: 0.025, blue: 0.028, alpha: 0.92).setFill()
    ringBack.fill()

    let ring = NSBezierPath(ovalIn: ringRect.insetBy(dx: size * 0.018, dy: size * 0.018))
    NSColor(calibratedRed: 0.98, green: 0.09, blue: 0.10, alpha: 1).setStroke()
    ring.lineWidth = max(2.0, size * 0.052)
    ring.stroke()

    let shine = NSBezierPath()
    shine.appendArc(
        withCenter: center,
        radius: outerRadius - size * 0.018,
        startAngle: 100,
        endAngle: 156,
        clockwise: false
    )
    NSColor(calibratedWhite: 1, alpha: 0.34).setStroke()
    shine.lineCapStyle = .round
    shine.lineWidth = max(1.5, size * 0.030)
    shine.stroke()

    let triangle = NSBezierPath()
    triangle.move(to: CGPoint(x: size * 0.45, y: size * 0.42))
    triangle.line(to: CGPoint(x: size * 0.45, y: size * 0.66))
    triangle.line(to: CGPoint(x: size * 0.65, y: size * 0.54))
    triangle.close()
    NSColor(calibratedWhite: 1, alpha: 0.95).setFill()
    triangle.fill()

    let scriptPlate = NSBezierPath(roundedRect: CGRect(x: size * 0.25, y: size * 0.18, width: size * 0.50, height: size * 0.17), xRadius: size * 0.045, yRadius: size * 0.045)
    NSColor(calibratedRed: 0.02, green: 0.018, blue: 0.02, alpha: 0.66).setFill()
    scriptPlate.fill()

    NSColor(calibratedWhite: 1, alpha: 0.76).setStroke()
    for index in 0..<2 {
        let y = size * (0.29 - CGFloat(index) * 0.06)
        let line = NSBezierPath()
        line.move(to: CGPoint(x: size * 0.33, y: y))
        line.line(to: CGPoint(x: size * 0.67, y: y))
        line.lineCapStyle = .round
        line.lineWidth = max(1.4, size * 0.013)
        line.stroke()
    }
}

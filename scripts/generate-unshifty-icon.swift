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
    NSColor(calibratedRed: 0.03, green: 0.035, blue: 0.045, alpha: 1).setFill()
    background.fill()

    let gradient = NSGradient(colors: [
        NSColor(calibratedRed: 0.13, green: 0.55, blue: 0.78, alpha: 1),
        NSColor(calibratedRed: 0.64, green: 0.88, blue: 0.63, alpha: 1)
    ])
    gradient?.draw(in: background, angle: 36)

    let glass = NSBezierPath(roundedRect: rect.insetBy(dx: size * 0.11, dy: size * 0.11), xRadius: size * 0.18, yRadius: size * 0.18)
    NSColor(calibratedWhite: 1, alpha: 0.10).setFill()
    glass.fill()

    let anchorRect = CGRect(
        x: size * 0.21,
        y: size * 0.34,
        width: size * 0.58,
        height: size * 0.32
    )
    let anchor = NSBezierPath(roundedRect: anchorRect, xRadius: size * 0.08, yRadius: size * 0.08)
    NSColor(calibratedRed: 0.02, green: 0.025, blue: 0.03, alpha: 0.86).setFill()
    anchor.fill()

    NSColor(calibratedWhite: 1, alpha: 0.88).setStroke()
    anchor.lineWidth = max(1.5, size * 0.018)
    anchor.stroke()

    let pupil = NSBezierPath(ovalIn: CGRect(x: size * 0.39, y: size * 0.41, width: size * 0.22, height: size * 0.18))
    NSColor(calibratedRed: 0.72, green: 0.98, blue: 0.89, alpha: 1).setFill()
    pupil.fill()

    let highlight = NSBezierPath(ovalIn: CGRect(x: size * 0.48, y: size * 0.49, width: size * 0.05, height: size * 0.04))
    NSColor(calibratedWhite: 1, alpha: 0.95).setFill()
    highlight.fill()

    let lineColor = NSColor(calibratedWhite: 1, alpha: 0.82)
    lineColor.setStroke()

    for index in 0..<3 {
        let y = size * (0.28 - CGFloat(index) * 0.055)
        let line = NSBezierPath()
        line.move(to: CGPoint(x: size * 0.30, y: y))
        line.line(to: CGPoint(x: size * 0.70, y: y))
        line.lineCapStyle = .round
        line.lineWidth = max(1.4, size * 0.015)
        line.stroke()
    }
}

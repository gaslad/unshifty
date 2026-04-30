import CoreGraphics

enum EdgeChromeMath {
    static func positionScrubScale(totalHeight: CGFloat, lensHeight: CGFloat) -> CGFloat {
        max(1, totalHeight / max(1, lensHeight))
    }
}

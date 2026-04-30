import CoreGraphics

enum EdgeChromeMath {
    static func positionScrubScale(totalHeight: CGFloat, lensHeight: CGFloat) -> CGFloat {
        let scrollableDistance = max(0, totalHeight - lensHeight)
        return max(1, scrollableDistance / max(1, lensHeight))
    }
}

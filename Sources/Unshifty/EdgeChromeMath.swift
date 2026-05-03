import CoreGraphics

enum EdgeChromeMath {
    static func positionScrubScale(totalHeight: CGFloat, anchorHeight: CGFloat) -> CGFloat {
        let scrollableDistance = max(0, totalHeight - anchorHeight)
        return max(1, scrollableDistance / max(1, anchorHeight))
    }
}

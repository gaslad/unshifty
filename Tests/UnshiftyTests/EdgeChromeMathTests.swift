import XCTest
@testable import Unshifty

final class EdgeChromeMathTests: XCTestCase {
    func testPositionScrubScaleIsOneWhenHeightsMatch() {
        XCTAssertEqual(
            EdgeChromeMath.positionScrubScale(totalHeight: 600, anchorHeight: 600),
            1,
            accuracy: 0.001
        )
    }

    func testPositionScrubScaleExpandsForLongScripts() {
        XCTAssertEqual(
            EdgeChromeMath.positionScrubScale(totalHeight: 6000, anchorHeight: 600),
            9,
            accuracy: 0.001
        )
    }

    func testPositionScrubScaleClampsShortScriptsToOne() {
        XCTAssertEqual(
            EdgeChromeMath.positionScrubScale(totalHeight: 300, anchorHeight: 600),
            1,
            accuracy: 0.001
        )
    }

    func testPositionScrubScaleAvoidsDivideByZeroWhenAnchorHeightIsZero() {
        XCTAssertEqual(
            EdgeChromeMath.positionScrubScale(totalHeight: 600, anchorHeight: 0),
            600,
            accuracy: 0.001
        )
    }
}

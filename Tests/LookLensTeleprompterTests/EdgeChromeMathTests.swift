import XCTest
@testable import LookLensTeleprompter

final class EdgeChromeMathTests: XCTestCase {
    func testPositionScrubScaleIsOneWhenHeightsMatch() {
        XCTAssertEqual(
            EdgeChromeMath.positionScrubScale(totalHeight: 600, lensHeight: 600),
            1,
            accuracy: 0.001
        )
    }

    func testPositionScrubScaleExpandsForLongScripts() {
        XCTAssertEqual(
            EdgeChromeMath.positionScrubScale(totalHeight: 6000, lensHeight: 600),
            10,
            accuracy: 0.001
        )
    }

    func testPositionScrubScaleClampsShortScriptsToOne() {
        XCTAssertEqual(
            EdgeChromeMath.positionScrubScale(totalHeight: 300, lensHeight: 600),
            1,
            accuracy: 0.001
        )
    }

    func testPositionScrubScaleAvoidsDivideByZeroWhenLensHeightIsZero() {
        XCTAssertEqual(
            EdgeChromeMath.positionScrubScale(totalHeight: 600, lensHeight: 0),
            600,
            accuracy: 0.001
        )
    }
}

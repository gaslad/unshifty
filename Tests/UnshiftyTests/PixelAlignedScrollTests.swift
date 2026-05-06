import XCTest
@testable import Unshifty

final class PixelAlignedScrollTests: XCTestCase {
    func testAlignsToBackingPixelGrid() {
        XCTAssertEqual(
            PixelAlignedScroll.alignedOffset(10.24, displayScale: 2),
            10,
            accuracy: 0.001
        )
        XCTAssertEqual(
            PixelAlignedScroll.alignedOffset(10.26, displayScale: 2),
            10.5,
            accuracy: 0.001
        )
    }

    func testFallsBackToWholePointsWhenDisplayScaleIsInvalid() {
        XCTAssertEqual(
            PixelAlignedScroll.alignedOffset(10.6, displayScale: 0),
            11,
            accuracy: 0.001
        )
    }
}

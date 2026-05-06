import XCTest
@testable import Unshifty

final class LensFadeMaskTests: XCTestCase {
    func testKeepsMiddleTwentyPercentFullyReadable() {
        let stops = LensFadeMask.stops()

        XCTAssertEqual(stops[1], LensFadeMaskStop(opacity: 1, location: 0.40))
        XCTAssertEqual(stops[2], LensFadeMaskStop(opacity: 1, location: 0.60))
    }

    func testRampsLinearlyFromEdgesToReadableBand() {
        let stops = LensFadeMask.stops()

        XCTAssertEqual(stops[0], LensFadeMaskStop(opacity: 0.01, location: 0))
        XCTAssertEqual(stops[1], LensFadeMaskStop(opacity: 1, location: 0.40))
        XCTAssertEqual(stops[2], LensFadeMaskStop(opacity: 1, location: 0.60))
        XCTAssertEqual(stops[3], LensFadeMaskStop(opacity: 0.01, location: 1))
    }
}

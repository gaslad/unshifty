import XCTest
@testable import Unshifty

final class AnchorLimitsTests: XCTestCase {
    func testAvailableSizeCapsAnchorAtEightyFivePercentOfWindow() {
        let limits = AnchorLimits.availableSize(in: CGSize(width: 3000, height: 2400))

        XCTAssertEqual(limits.width, 2550, accuracy: 0.001)
        XCTAssertEqual(limits.height, 2040, accuracy: 0.001)
    }

    func testAvailableSizeReservesRoomForChromeInConstrainedWindow() {
        let limits = AnchorLimits.availableSize(in: CGSize(width: 900, height: 600))

        XCTAssertEqual(limits.width, 680, accuracy: 0.001)
        XCTAssertEqual(limits.height, 380, accuracy: 0.001)
    }

    func testAvailableSizePreservesMinimumsForVerySmallWindow() {
        let limits = AnchorLimits.availableSize(in: CGSize(width: 320, height: 240))

        XCTAssertEqual(limits.width, 260, accuracy: 0.001)
        XCTAssertEqual(limits.height, 120, accuracy: 0.001)
    }
}

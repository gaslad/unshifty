import XCTest
@testable import Unshifty

final class LensTextWarpTests: XCTestCase {
    func testReadableBandStaysFlat() {
        XCTAssertEqual(
            LensTextWarp.values(midYRatio: 0.50),
            LensTextWarpValues(
                horizontalScale: 1,
                verticalScale: 1,
                rotationDegrees: 0,
                blurRadius: 0
            )
        )
    }

    func testTopAndBottomEdgesWarpSymmetrically() {
        let top = LensTextWarp.values(midYRatio: 0)
        let bottom = LensTextWarp.values(midYRatio: 1)

        XCTAssertEqual(top.horizontalScale, 0.980, accuracy: 0.001)
        XCTAssertEqual(top.verticalScale, 0.992, accuracy: 0.001)
        XCTAssertEqual(top.blurRadius, 0, accuracy: 0.001)
        XCTAssertEqual(abs(top.rotationDegrees), 0, accuracy: 0.001)
        XCTAssertEqual(top.horizontalScale, bottom.horizontalScale, accuracy: 0.001)
        XCTAssertEqual(top.verticalScale, bottom.verticalScale, accuracy: 0.001)
        XCTAssertEqual(top.blurRadius, bottom.blurRadius, accuracy: 0.001)
        XCTAssertEqual(top.rotationDegrees, -bottom.rotationDegrees, accuracy: 0.001)
    }

    func testWarpBuildsUpTowardEdges() {
        let readable = LensTextWarp.values(midYRatio: 0.40)
        let upperMid = LensTextWarp.values(midYRatio: 0.20)
        let edge = LensTextWarp.values(midYRatio: 0)

        XCTAssertGreaterThan(readable.horizontalScale, upperMid.horizontalScale)
        XCTAssertGreaterThan(upperMid.horizontalScale, edge.horizontalScale)
        XCTAssertEqual(readable.rotationDegrees, 0, accuracy: 0.001)
        XCTAssertEqual(upperMid.rotationDegrees, 0, accuracy: 0.001)
        XCTAssertEqual(edge.rotationDegrees, 0, accuracy: 0.001)
    }
}

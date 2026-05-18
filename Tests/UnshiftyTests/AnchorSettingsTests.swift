import XCTest
@testable import Unshifty

@MainActor
final class AnchorSettingsTests: XCTestCase {
    override func setUp() {
        super.setUp()
        clearAnchorPositionDefaults()
    }

    override func tearDown() {
        clearAnchorPositionDefaults()
        super.tearDown()
    }

    func testAnchorDefaultsToWindowCenter() {
        let anchor = AnchorSettings()
        let center = anchor.anchorCenter(
            in: CGSize(width: 1000, height: 800),
            anchorSize: CGSize(width: 240, height: 240)
        )

        XCTAssertEqual(center.x, 500, accuracy: 0.001)
        XCTAssertEqual(center.y, 400, accuracy: 0.001)
    }

    func testMovingAnchorClampsInsideWindow() {
        let anchor = AnchorSettings()
        anchor.moveAnchorCenter(
            to: CGPoint(x: 20, y: 790),
            in: CGSize(width: 1000, height: 800),
            anchorSize: CGSize(width: 240, height: 240)
        )

        let center = anchor.anchorCenter(
            in: CGSize(width: 1000, height: 800),
            anchorSize: CGSize(width: 240, height: 240)
        )
        XCTAssertEqual(center.x, 120, accuracy: 0.001)
        XCTAssertEqual(center.y, 680, accuracy: 0.001)
    }

    func testAnchorPositionPersistsAsWindowRatio() {
        let anchor = AnchorSettings()
        anchor.moveAnchorCenter(
            to: CGPoint(x: 750, y: 200),
            in: CGSize(width: 1000, height: 800),
            anchorSize: CGSize(width: 240, height: 240)
        )

        let restored = AnchorSettings()
        let center = restored.anchorCenter(
            in: CGSize(width: 1200, height: 600),
            anchorSize: CGSize(width: 240, height: 240)
        )
        XCTAssertEqual(center.x, 900, accuracy: 0.001)
        XCTAssertEqual(center.y, 150, accuracy: 0.001)
    }

    private func clearAnchorPositionDefaults() {
        let defaults = UserDefaults.standard
        defaults.removeObject(forKey: "anchor.centerXRatio")
        defaults.removeObject(forKey: "anchor.centerYRatio")
    }
}

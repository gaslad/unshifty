import XCTest
@testable import Unshifty

final class LensOpticEffectTests: XCTestCase {
    func testSettingsScaleWithAnchorSize() {
        let small = LensOpticEffect.settings(for: CGSize(width: 300, height: 300))
        let large = LensOpticEffect.settings(for: CGSize(width: 600, height: 600))

        XCTAssertGreaterThan(large.distortionPixels, small.distortionPixels)
        XCTAssertGreaterThan(large.chromaticPixels, small.chromaticPixels)
        XCTAssertGreaterThan(large.maxSampleOffset.width, small.maxSampleOffset.width)
    }

    func testSettingsUseMinimumsForTinyAnchors() {
        let settings = LensOpticEffect.settings(for: CGSize(width: 10, height: 10))

        XCTAssertEqual(settings.distortionPixels, 0.75, accuracy: 0.001)
        XCTAssertEqual(settings.chromaticPixels, 0.2, accuracy: 0.001)
        XCTAssertGreaterThan(settings.maxSampleOffset.width, 0.95)
    }
}

import XCTest
@testable import LookLensTeleprompter

@MainActor
final class AppearanceTests: XCTestCase {
    override func setUp() async throws {
        try await super.setUp()
        let defaults = UserDefaults.standard
        for key in defaults.dictionaryRepresentation().keys {
            defaults.removeObject(forKey: key)
        }
    }

    func testResetAnchorOffsetCentersFirstVisibleLineSkippingBlanks() {
        let appearance = Appearance()
        appearance.fadeEnabled = false
        let heading = headingFixture()
        let lines = [
            RenderedMarkdownLine(id: -1, style: .blank, marker: nil, content: AttributedString(" ")),
            heading
        ]

        let anchor = appearance.resetAnchorOffset(in: lines, lensHeight: 600)

        let expected = (600 + appearance.estimatedLineHeight(of: heading)) / 2
        XCTAssertEqual(anchor, expected, accuracy: 0.001)
    }

    func testResetAnchorOffsetIgnoresBottomFadeWhenCentering() {
        let appearance = Appearance()
        appearance.fadeEnabled = true
        appearance.bottomFadeDepth = 0.40
        let heading = headingFixture()

        let anchor = appearance.resetAnchorOffset(in: [heading], lensHeight: 600)

        let expected = (600 + appearance.estimatedLineHeight(of: heading)) / 2
        XCTAssertEqual(anchor, expected, accuracy: 0.001)
    }

    func testResetAnchorOffsetCapsAtLensHeight() {
        let appearance = Appearance()
        appearance.fontSize = 400

        let anchor = appearance.resetAnchorOffset(in: [headingFixture()], lensHeight: 600)

        XCTAssertEqual(anchor, 600, accuracy: 0.001)
    }

    func testResetAnchorOffsetReturnsZeroForEmptyLines() {
        let appearance = Appearance()

        XCTAssertEqual(appearance.resetAnchorOffset(in: [], lensHeight: 600), 0, accuracy: 0.001)
    }

    private func headingFixture() -> RenderedMarkdownLine {
        try! XCTUnwrap(MarkdownRenderer.render("# Title").first)
    }
}

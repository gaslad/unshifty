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

    func testResetAnchorOffsetLandsFirstLineAtLensTopWithoutFade() {
        let appearance = Appearance()
        appearance.fadeEnabled = false

        let anchor = appearance.resetAnchorOffset(in: [headingFixture()], lensHeight: 600)

        // No prefix, no fade pad → first line top at lens top: offset = lensHeight.
        XCTAssertEqual(anchor, 600, accuracy: 0.001)
    }

    func testResetAnchorOffsetSubtractsTopFadeBand() {
        let appearance = Appearance()
        appearance.fadeEnabled = true
        appearance.topFadeDepth = 0.20
        let heading = headingFixture()

        let anchor = appearance.resetAnchorOffset(in: [heading], lensHeight: 600)

        // Top fade pushes the first line below the fade band:
        //   offset = lensHeight - topFadePadding = 600 - 120 = 480.
        XCTAssertEqual(anchor, 480, accuracy: 0.001)
    }

    func testResetAnchorOffsetAccountsForLeadingBlankPrefix() {
        let appearance = Appearance()
        appearance.fadeEnabled = false
        let blank = RenderedMarkdownLine(id: -1, style: .blank, marker: nil, content: AttributedString(" "))
        let heading = headingFixture()
        let lines = [blank, heading]

        let anchor = appearance.resetAnchorOffset(in: lines, lensHeight: 600)

        // Prefix shifts the anchor up by (blankHeight + lineSpacing) so the
        // first visible line still lands at the lens top.
        let blankHeight = appearance.estimatedLineHeight(of: blank)
        let expected = 600 + blankHeight + appearance.lineSpacing
        XCTAssertEqual(anchor, expected, accuracy: 0.001)
    }

    func testResetAnchorOffsetIgnoresBottomFade() {
        let appearance = Appearance()
        appearance.fadeEnabled = true
        appearance.bottomFadeDepth = 0.40
        appearance.topFadeDepth = 0
        let heading = headingFixture()

        let anchor = appearance.resetAnchorOffset(in: [heading], lensHeight: 600)

        XCTAssertEqual(anchor, 600, accuracy: 0.001)
    }

    func testResetAnchorOffsetClampsTallLineToLensHeight() {
        let appearance = Appearance()
        appearance.fontSize = 400
        appearance.fadeEnabled = false

        let anchor = appearance.resetAnchorOffset(in: [headingFixture()], lensHeight: 600)

        // No leading blanks, so the cap is just lensHeight.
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

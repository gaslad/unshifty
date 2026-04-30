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

        XCTAssertEqual(anchor, 0, accuracy: 0.001)
    }

    func testResetAnchorOffsetIgnoresTopFadeBand() {
        let appearance = Appearance()
        appearance.fadeEnabled = true
        appearance.topFadeDepth = 0.20
        let heading = headingFixture()

        let anchor = appearance.resetAnchorOffset(in: [heading], lensHeight: 600)

        XCTAssertEqual(anchor, 0, accuracy: 0.001)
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
        let expected = blankHeight + appearance.lineSpacing
        XCTAssertEqual(anchor, expected, accuracy: 0.001)
    }

    func testResetAnchorOffsetIgnoresBottomFade() {
        let appearance = Appearance()
        appearance.fadeEnabled = true
        appearance.bottomFadeDepth = 0.40
        appearance.topFadeDepth = 0
        let heading = headingFixture()

        let anchor = appearance.resetAnchorOffset(in: [heading], lensHeight: 600)

        XCTAssertEqual(anchor, 0, accuracy: 0.001)
    }

    func testResetAnchorOffsetDoesNotDependOnLineHeight() {
        let appearance = Appearance()
        appearance.fontSize = 400
        appearance.fadeEnabled = false

        let anchor = appearance.resetAnchorOffset(in: [headingFixture()], lensHeight: 600)

        XCTAssertEqual(anchor, 0, accuracy: 0.001)
    }

    func testTotalContentHeightDoesNotAddTrailingLineSpacing() {
        let appearance = Appearance()
        let lines = MarkdownRenderer.render("""
        # Title
        Body
        """)

        let expected = lines
            .map { appearance.estimatedLineHeight(of: $0) }
            .reduce(0, +) + appearance.lineSpacing

        XCTAssertEqual(appearance.totalContentHeight(in: lines), expected, accuracy: 0.001)
    }

    func testMaximumReadableOffsetStopsAtContentBottom() {
        let appearance = Appearance()
        appearance.fontSize = 80
        let lines = MarkdownRenderer.render("""
        # Title
        Body one
        Body two
        Body three
        Body four
        Body five
        """)

        let totalHeight = appearance.totalContentHeight(in: lines)
        let lensHeight: CGFloat = 240

        XCTAssertEqual(
            appearance.maximumReadableOffset(in: lines, lensHeight: lensHeight),
            totalHeight - lensHeight,
            accuracy: 0.001
        )
    }

    func testMaximumReadableOffsetDoesNotGoBeforeResetForShortScript() {
        let appearance = Appearance()
        let lines = [headingFixture()]

        XCTAssertEqual(
            appearance.maximumReadableOffset(in: lines, lensHeight: 600),
            appearance.resetAnchorOffset(in: lines, lensHeight: 600),
            accuracy: 0.001
        )
    }

    func testResetAnchorOffsetReturnsZeroForEmptyLines() {
        let appearance = Appearance()

        XCTAssertEqual(appearance.resetAnchorOffset(in: [], lensHeight: 600), 0, accuracy: 0.001)
    }

    private func headingFixture() -> RenderedMarkdownLine {
        try! XCTUnwrap(MarkdownRenderer.render("# Title").first)
    }
}

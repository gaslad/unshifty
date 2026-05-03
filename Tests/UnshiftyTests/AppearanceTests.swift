import XCTest
@testable import Unshifty

@MainActor
final class AppearanceTests: XCTestCase {
    override func setUp() async throws {
        try await super.setUp()
        let defaults = UserDefaults.standard
        for key in defaults.dictionaryRepresentation().keys {
            defaults.removeObject(forKey: key)
        }
    }

    func testResetAnchorOffsetLandsFirstLineAtAnchorBottomWithoutFade() {
        let appearance = Appearance()
        appearance.fadeEnabled = false

        let anchor = appearance.resetAnchorOffset(in: [headingFixture()], anchorHeight: 600)

        // Renderer bakes a full-anchor spacer above the script, so reset is
        // simply the leading-blank prefix (zero here) — the spacer itself
        // does the work of landing the first line at the anchor bottom.
        XCTAssertEqual(anchor, 0, accuracy: 0.001)
    }

    func testResetAnchorOffsetIgnoresFade() {
        let appearance = Appearance()
        appearance.fadeEnabled = true
        appearance.fadeAmount = 0.20
        let heading = headingFixture()

        let anchor = appearance.resetAnchorOffset(in: [heading], anchorHeight: 600)

        XCTAssertEqual(anchor, 0, accuracy: 0.001)
    }

    func testResetAnchorOffsetAccountsForLeadingBlankPrefix() {
        let appearance = Appearance()
        appearance.fadeEnabled = false
        let blank = RenderedMarkdownLine(id: -1, style: .blank, marker: nil, content: AttributedString(" "))
        let heading = headingFixture()
        let lines = [blank, heading]
        let anchorHeight: CGFloat = 600

        let anchor = appearance.resetAnchorOffset(in: lines, anchorHeight: anchorHeight)

        let blankHeight = appearance.estimatedLineHeight(of: blank)
        let expected = blankHeight + appearance.lineSpacing
        XCTAssertEqual(anchor, expected, accuracy: 0.001)
    }

    func testResetAnchorOffsetIgnoresHeavyFade() {
        let appearance = Appearance()
        appearance.fadeEnabled = true
        appearance.fadeAmount = 0.40
        let heading = headingFixture()

        let anchor = appearance.resetAnchorOffset(in: [heading], anchorHeight: 600)

        XCTAssertEqual(anchor, 0, accuracy: 0.001)
    }

    func testResetAnchorOffsetDoesNotDependOnLineHeight() {
        let appearance = Appearance()
        appearance.fontSize = 400
        appearance.fadeEnabled = false

        let anchor = appearance.resetAnchorOffset(in: [headingFixture()], anchorHeight: 600)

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

    func testMaximumReadableOffsetLandsScriptBottomAtAnchorTop() {
        // End-of-playback scrolls the script fully off the top of the anchor,
        // so max = anchorHeight + totalContentHeight (script bottom at anchor top).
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
        let anchorHeight: CGFloat = 240

        XCTAssertEqual(
            appearance.maximumReadableOffset(in: lines, anchorHeight: anchorHeight),
            (anchorHeight + totalHeight) * 1.50,
            accuracy: 0.001
        )
    }

    func testMaximumReadableOffsetUsesMeasuredHeightWhenLargerThanEstimate() {
        let appearance = Appearance()
        let lines = MarkdownRenderer.render("Body")
        let anchorHeight: CGFloat = 240
        let measured: CGFloat = 5_000

        XCTAssertEqual(
            appearance.maximumReadableOffset(
                in: lines,
                anchorHeight: anchorHeight,
                measuredTotalHeight: measured
            ),
            (anchorHeight + measured) * 1.50,
            accuracy: 0.001
        )
    }

    func testMaximumReadableOffsetIncludesAFullAnchorEvenForShortScripts() {
        // Even a single-line script needs `anchorHeight` of scroll past the
        // reset position so the line can travel from anchor bottom to anchor top.
        let appearance = Appearance()
        let lines = [headingFixture()]
        let anchorHeight: CGFloat = 600
        let total = appearance.totalContentHeight(in: lines)

        XCTAssertEqual(
            appearance.maximumReadableOffset(in: lines, anchorHeight: anchorHeight),
            (anchorHeight + total) * 1.50,
            accuracy: 0.001
        )
    }

    func testResetAnchorOffsetReturnsZeroForEmptyLines() {
        let appearance = Appearance()

        XCTAssertEqual(appearance.resetAnchorOffset(in: [], anchorHeight: 600), 0, accuracy: 0.001)
    }

    private func headingFixture() -> RenderedMarkdownLine {
        try! XCTUnwrap(MarkdownRenderer.render("# Title").first)
    }
}

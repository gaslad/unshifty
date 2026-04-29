import XCTest
@testable import LookLensTeleprompter

final class MarkdownRendererTests: XCTestCase {
    func testBlankLineBetweenParagraphsProducesBlankStyle() {
        // An entirely-whitespace source falls back to the placeholder, so to
        // exercise the .blank branch the blank line has to sit between content.
        let lines = MarkdownRenderer.render("First\n\nSecond")
        XCTAssertEqual(lines.count, 3)
        guard case .blank = lines[1].style else {
            return XCTFail("Expected middle line to be .blank, got \(lines[1].style)")
        }
    }

    func testHeadingLevels() {
        for level in 1...6 {
            let prefix = String(repeating: "#", count: level)
            let lines = MarkdownRenderer.render("\(prefix) Heading text")
            guard case .heading(let parsedLevel) = lines[0].style else {
                return XCTFail("Expected heading at level \(level)")
            }
            XCTAssertEqual(parsedLevel, level)
        }
    }

    func testHeadingDepthCapsAtSix() {
        // Seven hashes should NOT parse as a heading; falls through to paragraph.
        let lines = MarkdownRenderer.render("####### Too deep")
        guard case .paragraph = lines[0].style else {
            return XCTFail("Expected fallback to .paragraph for >6-hash heading")
        }
    }

    func testHeadingRequiresSpaceAfterHashes() {
        let lines = MarkdownRenderer.render("##NoSpace")
        guard case .paragraph = lines[0].style else {
            return XCTFail("Heading without space after hashes should not parse as heading")
        }
    }

    func testUnorderedListMarkers() {
        for marker in ["-", "*", "+"] {
            let lines = MarkdownRenderer.render("\(marker) Item text")
            guard case .listItem = lines[0].style else {
                return XCTFail("Expected .listItem for marker '\(marker)'")
            }
            XCTAssertEqual(lines[0].marker, "-")
        }
    }

    func testOrderedListPreservesNumber() {
        let lines = MarkdownRenderer.render("3. Third item")
        guard case .listItem = lines[0].style else {
            return XCTFail("Expected .listItem for ordered list")
        }
        XCTAssertEqual(lines[0].marker, "3.")
    }

    func testBlockquoteStripsPrefix() {
        let lines = MarkdownRenderer.render("> A wise quote")
        guard case .blockquote = lines[0].style else {
            return XCTFail("Expected .blockquote")
        }
        XCTAssertEqual(String(lines[0].content.characters), "A wise quote")
    }

    func testSeparatorVariants() {
        for sep in ["---", "***", "___"] {
            let lines = MarkdownRenderer.render(sep)
            guard case .separator = lines[0].style else {
                return XCTFail("Expected .separator for '\(sep)'")
            }
        }
    }

    // MARK: - pause cue regression: [pause:5sec] used to fail because the
    // `s` strip ran before `sec`, leaving `5ec` which Double() rejects.
    func testPauseCuePlainNumber() {
        let lines = MarkdownRenderer.render("[pause:3]")
        guard case .cue(let seconds) = lines[0].style else {
            return XCTFail("Expected .cue style")
        }
        XCTAssertEqual(seconds, 3.0, accuracy: 0.001)
    }

    func testPauseCueWithSSuffix() {
        let lines = MarkdownRenderer.render("[pause:3s]")
        guard case .cue(let seconds) = lines[0].style else {
            return XCTFail("Expected .cue style for [pause:3s]")
        }
        XCTAssertEqual(seconds, 3.0, accuracy: 0.001)
    }

    func testPauseCueWithSecSuffix_regression() {
        let lines = MarkdownRenderer.render("[pause:5sec]")
        guard case .cue(let seconds) = lines[0].style else {
            return XCTFail("Expected .cue style for [pause:5sec] (regression: 's' replaced before 'sec')")
        }
        XCTAssertEqual(seconds, 5.0, accuracy: 0.001)
    }

    func testPauseCueFractional() {
        let lines = MarkdownRenderer.render("[pause:1.5]")
        guard case .cue(let seconds) = lines[0].style else {
            return XCTFail("Expected .cue style for fractional pause")
        }
        XCTAssertEqual(seconds, 1.5, accuracy: 0.001)
    }

    func testLineIdsAreDeterministicAndSequential() {
        // Wave 5 fix: ids switched from UUID() to Int (line index).
        let source = "First\nSecond\nThird"
        let lines = MarkdownRenderer.render(source)
        XCTAssertEqual(lines.count, 3)
        XCTAssertEqual(lines[0].id, 0)
        XCTAssertEqual(lines[1].id, 1)
        XCTAssertEqual(lines[2].id, 2)
    }

    func testRenderIsStableAcrossCalls() {
        let source = "# Title\n\n- Item one\n- Item two\n[pause:2]"
        let first = MarkdownRenderer.render(source)
        let second = MarkdownRenderer.render(source)
        XCTAssertEqual(first.count, second.count)
        for (a, b) in zip(first, second) {
            XCTAssertEqual(a.id, b.id)
            XCTAssertEqual(a.style, b.style)
        }
    }

    func testCRLFIsNormalized() {
        let lines = MarkdownRenderer.render("First\r\nSecond")
        XCTAssertEqual(lines.count, 2)
        guard case .paragraph = lines[0].style else {
            return XCTFail("Expected .paragraph for first CRLF line")
        }
    }
}

import XCTest
@testable import Unshifty

final class TeleprompterScriptFormatterTests: XCTestCase {
    func testUniversalPromptIsBrandAgnostic() {
        let prompt = TeleprompterScriptFormatter.universalPrompt.lowercased()

        XCTAssertFalse(prompt.contains("metagas"))
        XCTAssertFalse(prompt.contains("episode"))
        XCTAssertFalse(prompt.contains("mask on"))
        XCTAssertFalse(prompt.contains("repo open"))
        XCTAssertFalse(prompt.contains("brand/voice"))
        XCTAssertFalse(prompt.contains("script-teleprompter.md"))
    }

    func testCleanForReadingStripsProductionNotation() {
        let source = """
        **Length target:** 5 min
        ## BEAT 1 - Cold open - 0:00-0:30
        **HOOK:** Open with the human version.

        ### DELIVERY
        > This is the line they actually read.
        [DIRECTION: show the product on screen]

        ---

        **DIRECTION**
        CAMERA PUSH IN
        - **AI** is easier when the words are clean.
        """

        let cleaned = TeleprompterScriptFormatter.cleanForReading(source)

        XCTAssertEqual(
            cleaned,
            """
            Open with the human version.

            This is the line they actually read.

            * * *

            AI is easier when the words are clean.
            """
        )
    }

    func testCleanForReadingKeepsPauseCues() {
        let source = """
        Take the pause.
        [pause:3]
        Continue after the beat.
        """

        let cleaned = TeleprompterScriptFormatter.cleanForReading(source)

        XCTAssertEqual(
            cleaned,
            """
            Take the pause.
            [pause:3]
            Continue after the beat.
            """
        )
    }

    func testPromptIncludesCurrentScriptInsideDelimiters() {
        let prompt = TeleprompterScriptFormatter.prompt(for: "# Title\n\nRead this.")

        XCTAssertTrue(prompt.contains("<<<UNSHIFTY_SCRIPT>>>"))
        XCTAssertTrue(prompt.contains("# Title\n\nRead this."))
        XCTAssertTrue(prompt.contains("<<<END_UNSHIFTY_SCRIPT>>>"))
    }

    func testPromptMentionsTranscriptChunkMerging() {
        let prompt = TeleprompterScriptFormatter.universalPrompt

        XCTAssertTrue(prompt.contains("transcript-style inputs"))
        XCTAssertTrue(prompt.contains("merge adjacent transcript chunks"))
    }

    func testCleanForReadingStripsTranscriptMetadataAndMergesTimestampChunks() {
        let source = """
        Video: https://www.youtube.com/watch?v=oLu32YpiIJw

        Source: rendered YouTube page

        0:00 There's a way to create beautiful designs, beautiful websites,

        0:06 beautiful apps, beautiful motion and I just learned about it.

        0:14 It's using skills and the entire process of this is what we explained on this podcast.
        """

        let cleaned = TeleprompterScriptFormatter.cleanForReading(source)

        XCTAssertEqual(
            cleaned,
            """
            There's a way to create beautiful designs, beautiful websites, beautiful apps, beautiful motion and I just learned about it.
            It's using skills and the entire process of this is what we explained on this podcast.
            """
        )
    }
}

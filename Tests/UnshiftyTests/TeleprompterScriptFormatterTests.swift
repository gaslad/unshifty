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

    func testCleanForReadingDropsBareClockTimestamps() {
        let source = """
        14:43
        I need explicit approval before spawning the eval subagents.
        14:44
        yes
        """

        let cleaned = TeleprompterScriptFormatter.cleanForReading(source)

        XCTAssertEqual(
            cleaned,
            """
            I need explicit approval before spawning the eval subagents.

            yes
            """
        )
    }

    func testCleanForReadingDropsAgentStatusBanners() {
        let source = """
        Worked for 8m 7s
        Done.
        Working for 2m 15s
        Running ./doctor.sh
        Edited 5 files
        Created 6 files, edited 1 file, explored 1 file
        Listed files, ran 4 commands
        Read the actual line that should remain.
        """

        let cleaned = TeleprompterScriptFormatter.cleanForReading(source)

        XCTAssertEqual(
            cleaned,
            "Read the actual line that should remain."
        )
    }

    func testCleanForReadingDropsCommitLines() {
        let source = """
        Committed: 2c44b44 test: add autoresearcher weekly profile fixture
        2c44b44
        commit e8bd658
        Keep this line.
        """

        let cleaned = TeleprompterScriptFormatter.cleanForReading(source)

        XCTAssertEqual(cleaned, "Keep this line.")
    }

    func testCleanForReadingDropsBareFilenamesAndPaths() {
        let source = """
        /Users/gaston/Projects/Skills/autoresearcher/evals/fixtures/weekly-profile/
        findings-summary.md
        NEXT.md
        ~/Projects/foo/bar.swift
        ./doctor.sh
        Sentence that should stay.
        """

        let cleaned = TeleprompterScriptFormatter.cleanForReading(source)

        XCTAssertEqual(cleaned, "Sentence that should stay.")
    }

    func testCleanForReadingDropsDiffStatsAndShellCommands() {
        let source = """
        +71 -21
        10 files changed
        cd /Users/gaston/Projects/Skills
        git status --short
        npm install
        Real sentence remains.
        """

        let cleaned = TeleprompterScriptFormatter.cleanForReading(source)

        XCTAssertEqual(cleaned, "Real sentence remains.")
    }

    func testCleanForReadingDropsUIChromeTokens() {
        let source = """
        Open
        Undo
        Review
        Show 1 more
        Show 2 more files
        Document · MD
        Spoken line here.
        """

        let cleaned = TeleprompterScriptFormatter.cleanForReading(source)

        XCTAssertEqual(cleaned, "Spoken line here.")
    }

    func testCleanForReadingStripsYAMLFrontmatter() {
        let source = """
        ---
        title: A draft
        slug: a-draft
        tags: [one, two]
        ---

        The spoken line lives below the frontmatter.
        """

        let cleaned = TeleprompterScriptFormatter.cleanForReading(source)

        XCTAssertEqual(cleaned, "The spoken line lives below the frontmatter.")
    }

    func testCleanForReadingStripsFencedCodeBlocks() {
        let source = """
        Read this aloud.

        ```swift
        let x = 1
        print(x)
        ```

        And then read this.
        """

        let cleaned = TeleprompterScriptFormatter.cleanForReading(source)

        XCTAssertEqual(
            cleaned,
            """
            Read this aloud.

            And then read this.
            """
        )
    }

    func testCleanForReadingHandlesAgentTranscriptSample() {
        let source = """
        14:43
        I need explicit approval before spawning the two eval subagents.

        Please reply exactly: yes, run the two subagents for the profile-backed weekly eval.

        14:43
        yes
        14:44


        Worked for 8m 7s
        Done.

        Committed: 2c44b44 test: add autoresearcher weekly profile fixture

        Edited 5 files
        +71 -21
        Undo
        Review

        findings-summary.md
        Document · MD
        Open
        """

        let cleaned = TeleprompterScriptFormatter.cleanForReading(source)

        XCTAssertEqual(
            cleaned,
            """
            I need explicit approval before spawning the two eval subagents.

            Please reply exactly: yes, run the two subagents for the profile-backed weekly eval.

            yes
            """
        )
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

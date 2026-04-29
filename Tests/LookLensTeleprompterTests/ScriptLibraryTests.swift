import XCTest
@testable import LookLensTeleprompter

@MainActor
final class ScriptLibraryTests: XCTestCase {
    private var temporaryDirectory: URL!
    private var scriptsURL: URL!

    override func setUp() async throws {
        try await super.setUp()

        temporaryDirectory = FileManager.default
            .temporaryDirectory
            .appendingPathComponent("LookLensTeleprompterTests-\(UUID().uuidString)", isDirectory: true)
        scriptsURL = temporaryDirectory.appendingPathComponent("scripts.json")
    }

    override func tearDown() async throws {
        if let temporaryDirectory {
            try? FileManager.default.removeItem(at: temporaryDirectory)
        }

        scriptsURL = nil
        temporaryDirectory = nil
        try await super.tearDown()
    }

    func testUpdateScriptPersistsAndOnlyMirrorsActiveScript() {
        let library = ScriptLibrary(scriptsURL: scriptsURL)
        library.createScript()
        let inactiveID = library.selectedScriptID!
        library.createScript()
        let activeID = library.selectedScriptID!
        let originalActiveTitle = library.scriptTitle
        let originalActiveMarkdown = library.script

        library.updateScript(
            id: inactiveID,
            title: "Inactive Edited",
            markdown: "# Inactive\n\nChanged"
        )

        XCTAssertEqual(library.scripts.first(where: { $0.id == inactiveID })?.title, "Inactive Edited")
        XCTAssertEqual(library.scripts.first(where: { $0.id == inactiveID })?.markdown, "# Inactive\n\nChanged")
        XCTAssertEqual(library.scriptTitle, originalActiveTitle)
        XCTAssertEqual(library.script, originalActiveMarkdown)

        library.updateScript(
            id: activeID,
            title: "Active Edited",
            markdown: "# Active\n\nChanged"
        )

        XCTAssertEqual(library.scripts.first(where: { $0.id == activeID })?.title, "Active Edited")
        XCTAssertEqual(library.scripts.first(where: { $0.id == activeID })?.markdown, "# Active\n\nChanged")
        XCTAssertEqual(library.scriptTitle, "Active Edited")
        XCTAssertEqual(library.script, "# Active\n\nChanged")

        let reloaded = ScriptLibrary(scriptsURL: scriptsURL)
        XCTAssertEqual(reloaded.scripts.first(where: { $0.id == inactiveID })?.title, "Inactive Edited")
        XCTAssertEqual(reloaded.scripts.first(where: { $0.id == activeID })?.markdown, "# Active\n\nChanged")
    }

    func testDuplicateScriptCapturesLiveEditsBeforeDuplicating() {
        let library = ScriptLibrary(scriptsURL: scriptsURL)
        library.createScript()
        let originalID = library.selectedScriptID!
        library.scriptTitle = "Live Title"
        library.script = "# Live\n\nUnsaved edit"

        library.duplicateScript(originalID)

        XCTAssertEqual(library.scripts.first?.title, "Live Title Copy")
        XCTAssertEqual(library.scripts.first?.markdown, "# Live\n\nUnsaved edit")
        XCTAssertNotEqual(library.scripts.first?.id, originalID)
        XCTAssertEqual(library.scripts.first(where: { $0.id == originalID })?.title, "Live Title")
        XCTAssertEqual(library.scripts.first(where: { $0.id == originalID })?.markdown, "# Live\n\nUnsaved edit")
    }

    func testDeletingLastScriptLeavesEmptyLibraryWithoutAutoSeed() {
        let library = ScriptLibrary(scriptsURL: scriptsURL)
        library.createScript()
        let scriptID = library.selectedScriptID!

        library.deleteScript(scriptID)

        XCTAssertEqual(library.scripts, [])
        XCTAssertNil(library.selectedScriptID)
        XCTAssertEqual(library.scriptTitle, "")
        XCTAssertEqual(library.script, "")

        let reloaded = ScriptLibrary(scriptsURL: scriptsURL)
        XCTAssertEqual(reloaded.scripts, [])
        XCTAssertNil(reloaded.selectedScriptID)
        XCTAssertEqual(reloaded.scriptTitle, "")
        XCTAssertEqual(reloaded.script, "")
    }

    func testSelectScriptSavesPreviousActiveScriptBeforeSwitching() {
        let library = ScriptLibrary(scriptsURL: scriptsURL)
        library.createScript()
        let firstID = library.selectedScriptID!
        library.createScript()
        let secondID = library.selectedScriptID!

        library.scriptTitle = "Second Unsaved"
        library.script = "# Second\n\nUnsaved body"
        library.selectScript(firstID)

        let second = library.scripts.first(where: { $0.id == secondID })
        XCTAssertEqual(second?.title, "Second Unsaved")
        XCTAssertEqual(second?.markdown, "# Second\n\nUnsaved body")
        XCTAssertEqual(library.selectedScriptID, firstID)
    }

    func testImportMarkdownSavesPreviousActiveScriptBeforeImporting() throws {
        let library = ScriptLibrary(scriptsURL: scriptsURL)
        library.createScript()
        let originalID = library.selectedScriptID!
        library.scriptTitle = "Original Unsaved"
        library.script = "# Original\n\nUnsaved body"

        let importURL = temporaryDirectory.appendingPathComponent("Imported Draft.md")
        try FileManager.default.createDirectory(at: temporaryDirectory, withIntermediateDirectories: true)
        try "# Imported\n\nBody".write(to: importURL, atomically: true, encoding: .utf8)

        XCTAssertTrue(library.importMarkdown(from: importURL))

        let original = library.scripts.first(where: { $0.id == originalID })
        XCTAssertEqual(original?.title, "Original Unsaved")
        XCTAssertEqual(original?.markdown, "# Original\n\nUnsaved body")
        XCTAssertEqual(library.scriptTitle, "Imported Draft")
        XCTAssertEqual(library.script, "# Imported\n\nBody")
    }

    func testScriptsPersistAcrossLibraryInstances() {
        let library = ScriptLibrary(scriptsURL: scriptsURL)
        library.createScript()
        let scriptID = library.selectedScriptID!
        library.updateScript(
            id: scriptID,
            title: "Persistent Script",
            markdown: "# Persistent\n\nRound trip"
        )

        let reloaded = ScriptLibrary(scriptsURL: scriptsURL)

        XCTAssertEqual(reloaded.scripts.count, 1)
        XCTAssertEqual(reloaded.selectedScriptID, scriptID)
        XCTAssertEqual(reloaded.scriptTitle, "Persistent Script")
        XCTAssertEqual(reloaded.script, "# Persistent\n\nRound trip")
        XCTAssertEqual(reloaded.scripts.first?.id, scriptID)
    }
}

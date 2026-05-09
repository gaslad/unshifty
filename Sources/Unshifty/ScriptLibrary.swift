import Foundation
import SwiftUI

@MainActor
final class ScriptLibrary: ObservableObject {
    struct EditorOpenRequest: Equatable {
        let id = UUID()
        let scriptID: UUID
    }

    @Published var scripts: [PromptScript] = []
    @Published var selectedScriptID: UUID?
    @Published var scriptTitle: String = ""
    @Published var script: String = "" {
        didSet { scheduleRender() }
    }
    @Published private(set) var renderedLines: [RenderedMarkdownLine] = []
    @Published var editorOpenRequest: EditorOpenRequest?
    @Published var isInlineEditing = false

    /// Called whenever the active script changes (selection or reset). The app wires this
    /// to `PlaybackEngine.resetScroll()` so playback returns to the top of new content.
    var onSelectionChange: (() -> Void)?

    private let scriptsURL: URL
    private var renderTask: Task<Void, Never>?

    init(scriptsURL: URL? = nil) {
        self.scriptsURL = scriptsURL ?? ScriptLibrary.defaultScriptsURL()
        loadScripts()
        renderTask?.cancel()
        renderedLines = MarkdownRenderer.render(script)
    }

    func createScript() {
        saveCurrentScript()

        let next = PromptScript(
            title: nextUntitledScriptName(),
            markdown: """
            # New Script

            Start typing your teleprompter script here.

            - Use Markdown for simple structure.
            - **Bold** important beats.
            - _Italicize_ delivery notes.
            """
        )

        scripts.insert(next, at: 0)
        selectScript(next.id, shouldSaveCurrent: false)
        persistScripts()
    }

    func selectScript(_ id: UUID, shouldSaveCurrent: Bool = true) {
        if shouldSaveCurrent {
            saveCurrentScript()
        }

        guard let selected = scripts.first(where: { $0.id == id }) else {
            return
        }

        selectedScriptID = selected.id
        scriptTitle = selected.title
        script = selected.markdown
        onSelectionChange?()
    }

    func deleteScript(_ id: UUID) {
        guard let index = scripts.firstIndex(where: { $0.id == id }) else { return }
        scripts.remove(at: index)

        if selectedScriptID == id {
            if let next = scripts.first {
                selectScript(next.id, shouldSaveCurrent: false)
            } else {
                clearSelection()
            }
        }

        persistScripts()
    }

    /// Clears every published field tied to the active selection. Used when the
    /// last script is deleted; downstream views (the anchor, the chip, the editor)
    /// must handle a `nil` `selectedScriptID` and an empty `script` body.
    func clearSelection() {
        selectedScriptID = nil
        scriptTitle = ""
        script = ""
        onSelectionChange?()
    }

    func duplicateScript(_ id: UUID) {
        // Persist any in-flight edits to the active script first, so duplicating the
        // currently-selected script captures what the user sees in the editor rather
        // than the last saved snapshot.
        saveCurrentScript()

        guard let source = scripts.first(where: { $0.id == id }) else { return }
        let copy = PromptScript(
            title: "\(source.title) Copy",
            markdown: source.markdown
        )
        scripts.insert(copy, at: 0)
        selectScript(copy.id, shouldSaveCurrent: false)
        persistScripts()
    }

    func requestEditorOpen(for id: UUID) {
        editorOpenRequest = EditorOpenRequest(scriptID: id)
    }

    func requestEditorOpenForSelectedScript() {
        guard let selectedScriptID else { return }
        requestEditorOpen(for: selectedScriptID)
    }

    @discardableResult
    func importMarkdown(from url: URL) -> Bool {
        guard let data = try? Data(contentsOf: url),
              let text = String(data: data, encoding: .utf8) else {
            return false
        }

        saveCurrentScript()

        let title = url.deletingPathExtension().lastPathComponent
        let script = PromptScript(title: title.isEmpty ? "Imported Script" : title, markdown: text)
        scripts.insert(script, at: 0)
        selectScript(script.id, shouldSaveCurrent: false)
        persistScripts()
        return true
    }

    func loadDemoScript() {
        saveCurrentScript()
        let demo = PromptScript(title: "Welcome to Unshifty", markdown: Self.demoMarkdown)
        scripts.insert(demo, at: 0)
        selectScript(demo.id, shouldSaveCurrent: false)
        persistScripts()
    }

    static let demoMarkdown = """
    # Welcome to Unshifty

    Your teleprompter is ready.

    **Pace yourself.** The scroll speed adjusts to your rhythm — slower when you pause, faster when you're in flow.

    ## Getting Started

    Press **Space** to start scrolling. Double-click anywhere to edit this script inline.

    - **Bold** your key beats so they pop on camera.
    - _Italicize_ delivery cues and stage directions.
    - Use headings to break your script into segments.

    ## Tips for Great Reads

    > Breathe at every heading. Your audience won't notice the pause — but they'll notice if you don't take one.

    Right-click the anchor for colors, fonts, alignment, and countdown. Everything you need is one gesture away.

    ---

    _Replace this demo with your own script whenever you're ready. ⌘N creates a blank one, or ⌘O opens a Markdown file._
    """

    @discardableResult
    func exportCurrentScript(to url: URL) -> Bool {
        saveCurrentScript()
        guard let data = script.data(using: .utf8) else { return false }
        do {
            try data.write(to: url, options: [.atomic])
            return true
        } catch {
            return false
        }
    }

    func saveCurrentScript() {
        guard let selectedScriptID else {
            return
        }

        let cleanTitle = scriptTitle.trimmingCharacters(in: .whitespacesAndNewlines)
        let title = cleanTitle.isEmpty ? "Untitled Script" : cleanTitle

        if let index = scripts.firstIndex(where: { $0.id == selectedScriptID }) {
            scripts[index].title = title
            scripts[index].markdown = script
            scripts[index].updatedAt = Date()
            scriptTitle = title
            persistScripts()
        }
    }

    /// Mutate a specific script's fields without changing which one is active.
    /// The Scripts editor uses this so a user can edit a non-active script
    /// without yanking teleprompter playback. When the edited script IS the
    /// active one, the change is mirrored into `scriptTitle`/`script` so the
    /// anchor reflects edits live. Persists to disk on every call — fine for
    /// the expected scale (small JSON, few hundred scripts max).
    func updateScript(id: UUID, title: String? = nil, markdown: String? = nil) {
        guard let index = scripts.firstIndex(where: { $0.id == id }) else { return }

        if let title {
            scripts[index].title = title
            if id == selectedScriptID {
                scriptTitle = title
            }
        }
        if let markdown {
            scripts[index].markdown = markdown
            if id == selectedScriptID {
                script = markdown
            }
        }
        scripts[index].updatedAt = Date()
        persistScripts()
    }

    private func scheduleRender() {
        renderTask?.cancel()
        let source = script
        renderTask = Task { @MainActor [weak self] in
            try? await Task.sleep(for: .milliseconds(120))
            guard let self, !Task.isCancelled else { return }
            self.renderedLines = MarkdownRenderer.render(source)
        }
    }

    private func loadScripts() {
        let decoder = JSONDecoder()
        decoder.dateDecodingStrategy = .iso8601

        if
            let data = try? Data(contentsOf: scriptsURL),
            let savedScripts = try? decoder.decode([PromptScript].self, from: data)
        {
            scripts = savedScripts.sorted { $0.updatedAt > $1.updatedAt }
        }

        if let firstScript = scripts.first {
            selectedScriptID = firstScript.id
            scriptTitle = firstScript.title
            script = firstScript.markdown
        }
    }

    private func persistScripts() {
        let encoder = JSONEncoder()
        encoder.dateEncodingStrategy = .iso8601
        encoder.outputFormatting = [.prettyPrinted, .sortedKeys]

        do {
            let directory = scriptsURL.deletingLastPathComponent()
            try FileManager.default.createDirectory(at: directory, withIntermediateDirectories: true)
            let data = try encoder.encode(scripts)
            try data.write(to: scriptsURL, options: [.atomic])
        } catch {
            assertionFailure("Failed to persist scripts: \(error)")
        }
    }

    private func nextUntitledScriptName() -> String {
        let base = "Untitled Script"
        let existingTitles = Set(scripts.map(\.title))

        guard existingTitles.contains(base) else {
            return base
        }

        var index = 2
        while existingTitles.contains("\(base) \(index)") {
            index += 1
        }

        return "\(base) \(index)"
    }

    private static func defaultScriptsURL() -> URL {
        let baseURL = FileManager.default.urls(for: .applicationSupportDirectory, in: .userDomainMask).first
            ?? URL(fileURLWithPath: NSTemporaryDirectory(), isDirectory: true)

        return baseURL
            .appendingPathComponent("Unshifty", isDirectory: true)
            .appendingPathComponent("scripts.json")
    }

    /// Strips the most common Markdown noise (headings, bold/italic markers,
    /// list bullets, link syntax, blank lines) from a script body and returns
    /// a single-line preview clamped to `limit` characters. Used by the Scripts
    /// sidebar to show what each script is about without the user having to
    /// open it.
    static func markdownPreview(_ markdown: String, limit: Int) -> String {
        let lines = markdown.split(whereSeparator: \.isNewline)
        var pieces: [String] = []
        var collected = 0

        for raw in lines {
            var line = String(raw)
            line = line.replacingOccurrences(of: #"^\s*#{1,6}\s*"#, with: "", options: .regularExpression)
            line = line.replacingOccurrences(of: #"^\s*[-*+]\s+"#, with: "", options: .regularExpression)
            line = line.replacingOccurrences(of: #"^\s*\d+\.\s+"#, with: "", options: .regularExpression)
            line = line.replacingOccurrences(of: #"^\s*>\s*"#, with: "", options: .regularExpression)
            line = line.replacingOccurrences(of: #"\*\*([^*]+)\*\*"#, with: "$1", options: .regularExpression)
            line = line.replacingOccurrences(of: #"\*([^*]+)\*"#, with: "$1", options: .regularExpression)
            line = line.replacingOccurrences(of: #"_([^_]+)_"#, with: "$1", options: .regularExpression)
            line = line.replacingOccurrences(of: #"`([^`]+)`"#, with: "$1", options: .regularExpression)
            line = line.replacingOccurrences(of: #"\[([^\]]+)\]\([^)]+\)"#, with: "$1", options: .regularExpression)
            line = line.trimmingCharacters(in: .whitespaces)

            guard !line.isEmpty else { continue }

            pieces.append(line)
            collected += line.count
            if collected >= limit { break }
        }

        let joined = pieces.joined(separator: " ")
        if joined.count <= limit {
            return joined
        }

        let endIndex = joined.index(joined.startIndex, offsetBy: limit)
        return String(joined[..<endIndex]).trimmingCharacters(in: .whitespaces) + "…"
    }
}

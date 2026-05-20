import AppKit
import SwiftUI
import UniformTypeIdentifiers

struct ScriptEditorView: View {
    @EnvironmentObject private var library: ScriptLibrary
    @Environment(\.dismiss) private var dismiss
    @State private var editorPreviewID: UUID?
    @State private var searchQuery: String = ""
    @State private var sortOption: SortOption = .recent
    @State private var pendingDeleteID: UUID?
    @State private var showDeleteConfirm = false
    @State private var bodyFocusRequest = UUID()
    @State private var cleanupPreview: CleanupPreview?
    @State private var cleanupAlreadyClean = false
    @State private var chatGPTHintVisible = false

    enum SortOption: String, CaseIterable, Identifiable {
        case recent = "Recent"
        case alphabetical = "A–Z"
        var id: String { rawValue }
    }

    var body: some View {
        HStack(spacing: 0) {
            sidebar
                .frame(width: 260)

            Divider()

            editorPane
        }
        .background(Color(nsColor: .windowBackgroundColor))
        .onAppear {
            applyInitialPreviewSelection()
            requestBodyFocus()
        }
        .onChange(of: library.selectedScriptID) { _, newID in
            // If the active script changed externally (e.g. via the chip in the
            // control panel), follow the change in the editor unless the user
            // had already navigated to a different preview.
            if let newID, editorPreviewID == nil {
                editorPreviewID = newID
            }
        }
        .onChange(of: library.editorOpenRequest) { _, request in
            guard let request else { return }
            editorPreviewID = request.scriptID
            requestBodyFocus()
        }
        .alert("Delete script?", isPresented: $showDeleteConfirm) {
            Button("Cancel", role: .cancel) {
                pendingDeleteID = nil
            }
            Button("Delete", role: .destructive) {
                if let id = pendingDeleteID {
                    if id == editorPreviewID {
                        editorPreviewID = library.scripts.first(where: { $0.id != id })?.id
                    }
                    library.deleteScript(id)
                }
                pendingDeleteID = nil
            }
        } message: {
            Text("This cannot be undone.")
        }
        .alert("Already prompter-ready", isPresented: $cleanupAlreadyClean) {
            Button("OK", role: .cancel) { }
        } message: {
            Text("The cleaner didn't find anything to change.")
        }
        .sheet(item: $cleanupPreview) { preview in
            CleanupPreviewSheet(
                preview: preview,
                onApply: { applyCleanup(preview) },
                onCancel: { cleanupPreview = nil }
            )
        }
    }

    // MARK: - Sidebar

    private var sidebar: some View {
        VStack(spacing: 0) {
            sidebarHeader

            if library.scripts.isEmpty {
                emptyState
                    .frame(maxWidth: .infinity, maxHeight: .infinity)
            } else if visibleScripts.isEmpty {
                noResultsState
                    .frame(maxWidth: .infinity, maxHeight: .infinity)
            } else {
                List(selection: previewSelectionBinding) {
                    ForEach(visibleScripts) { script in
                        ScriptListRow(
                            script: script,
                            isActive: script.id == library.selectedScriptID,
                            onDuplicate: { library.duplicateScript(script.id) },
                            onExport: { exportScript(script.id) },
                            onDelete: {
                                pendingDeleteID = script.id
                                showDeleteConfirm = true
                            }
                        )
                        .tag(script.id)
                        .listRowInsets(EdgeInsets(top: 2, leading: 8, bottom: 2, trailing: 8))
                        .contextMenu {
                            if script.id != library.selectedScriptID {
                                Button {
                                    library.selectScript(script.id)
                                } label: {
                                    Label("Use in Teleprompter", systemImage: "play.circle")
                                }
                            }

                            Button {
                                editorPreviewID = script.id
                                requestBodyFocus()
                            } label: {
                                Label("Edit script", systemImage: "pencil")
                            }

                            Divider()

                            Button {
                                library.duplicateScript(script.id)
                            } label: {
                                Label("Duplicate script", systemImage: "doc.on.doc")
                            }

                            Button {
                                exportScript(script.id)
                            } label: {
                                Label("Export Markdown…", systemImage: "square.and.arrow.up")
                            }

                            Divider()

                            Button(role: .destructive) {
                                pendingDeleteID = script.id
                                showDeleteConfirm = true
                            } label: {
                                Label("Delete script", systemImage: "trash")
                            }
                        }
                        .onTapGesture(count: 2) {
                            library.selectScript(script.id)
                        }
                    }
                }
                .listStyle(.sidebar)
                .searchable(text: $searchQuery, placement: .automatic, prompt: "Search scripts")
            }

            sidebarFooter
        }
    }

    private var sidebarHeader: some View {
        HStack(spacing: 6) {
            Image(systemName: "text.book.closed")
                .foregroundStyle(.secondary)
            Text("Scripts")
                .font(.headline)

            Spacer()

            Menu {
                Picker("Sort", selection: $sortOption) {
                    ForEach(SortOption.allCases) { option in
                        Text(option.rawValue).tag(option)
                    }
                }
            } label: {
                Image(systemName: "arrow.up.arrow.down")
            }
            .menuStyle(.borderlessButton)
            .fixedSize()
            .help("Sort scripts")

            Button {
                let beforeIDs = Set(library.scripts.map(\.id))
                library.createScript()
                if let newID = library.scripts.first(where: { !beforeIDs.contains($0.id) })?.id {
                    editorPreviewID = newID
                }
            } label: {
                Image(systemName: "plus")
            }
            .buttonStyle(.plain)
            .help("New script")
        }
        .padding(.horizontal, 12)
        .padding(.top, 12)
        .padding(.bottom, 6)
    }

    private var sidebarFooter: some View {
        HStack(spacing: 6) {
            Button {
                importMarkdown()
            } label: {
                Label("Import", systemImage: "square.and.arrow.down")
            }
            Button {
                if let id = editorPreviewID {
                    exportScript(id)
                }
            } label: {
                Label("Export", systemImage: "square.and.arrow.up")
            }
            .disabled(editorPreviewID == nil)
        }
        .controlSize(.small)
        .padding(8)
    }

    private var emptyState: some View {
        VStack(spacing: 12) {
            Image(systemName: "text.book.closed")
                .font(.system(size: 36))
                .foregroundStyle(.tertiary)
            Text("No scripts yet")
                .font(.headline)
            Text("Create your first script or import a Markdown file.")
                .font(.caption)
                .foregroundStyle(.secondary)
                .multilineTextAlignment(.center)
                .padding(.horizontal, 16)
            VStack(spacing: 6) {
                Button("New Script") {
                    let beforeIDs = Set(library.scripts.map(\.id))
                    library.createScript()
                    if let newID = library.scripts.first(where: { !beforeIDs.contains($0.id) })?.id {
                        editorPreviewID = newID
                    }
                }
                .buttonStyle(.borderedProminent)
                Button("Import Markdown…") {
                    importMarkdown()
                }
                .buttonStyle(.borderless)
            }
            .padding(.top, 4)
        }
        .padding(20)
    }

    private var noResultsState: some View {
        VStack(spacing: 8) {
            Image(systemName: "magnifyingglass")
                .font(.system(size: 24))
                .foregroundStyle(.tertiary)
            Text("No scripts match \"\(searchQuery)\"")
                .font(.caption)
                .foregroundStyle(.secondary)
                .multilineTextAlignment(.center)
        }
        .padding(20)
    }

    // MARK: - Editor pane

    @ViewBuilder
    private var editorPane: some View {
        if editorPreviewID == nil {
            VStack(spacing: 8) {
                Image(systemName: "text.book.closed")
                    .font(.system(size: 40))
                    .foregroundStyle(.tertiary)
                Text("Select or create a script to start editing.")
                    .foregroundStyle(.secondary)
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity)
            .contextMenu {
                Button {
                    let beforeIDs = Set(library.scripts.map(\.id))
                    library.createScript()
                    if let newID = library.scripts.first(where: { !beforeIDs.contains($0.id) })?.id {
                        editorPreviewID = newID
                    }
                } label: {
                    Label("New script", systemImage: "plus")
                }

                Button {
                    pasteScriptFromPasteboard()
                } label: {
                    Label("Paste script", systemImage: "doc.on.clipboard")
                }
                .disabled(pasteboardScriptText == nil)

                Button {
                    importMarkdown()
                } label: {
                    Label("Import script…", systemImage: "square.and.arrow.down")
                }
            }
        } else {
            VStack(alignment: .leading, spacing: 8) {
                TextField("Script title", text: titleBinding)
                    .font(.title2)
                    .textFieldStyle(.plain)
                    .padding(.horizontal, 16)
                    .padding(.top, 14)

                Divider()

                VStack(alignment: .trailing, spacing: 4) {
                    HStack(spacing: 8) {
                        Spacer()

                        Button {
                            cleanCurrentScriptForTeleprompter()
                        } label: {
                            Label("Clean-up the script", systemImage: "wand.and.sparkles")
                        }
                        .buttonStyle(.borderedProminent)
                        .help("Preview a teleprompter-ready version. You'll approve before it replaces the script.")

                        Button {
                            sendCurrentScriptToChatGPT()
                        } label: {
                            Label("Clean with ChatGPT", systemImage: "sparkles")
                        }
                        .buttonStyle(.bordered)
                        .help("Copies the prompt + script and opens chatgpt.com. Paste with ⌘V.")

                        Button {
                            copyTeleprompterCleanupPrompt()
                        } label: {
                            Label("Copy AI Cleanup Prompt", systemImage: "doc.on.clipboard")
                        }
                        .buttonStyle(.bordered)
                    }

                    if chatGPTHintVisible {
                        Text("Prompt + script copied. Paste in ChatGPT with ⌘V.")
                            .font(.caption)
                            .foregroundStyle(.secondary)
                            .transition(.opacity)
                    }
                }
                .padding(.horizontal, 12)
                .padding(.top, 6)

                ScriptBodyTextEditor(
                    text: markdownBinding,
                    focusRequest: bodyFocusRequest,
                    onCleanUp: cleanCurrentScriptForTeleprompter,
                    onCopyCleanupPrompt: copyTeleprompterCleanupPrompt,
                    onSendToChatGPT: sendCurrentScriptToChatGPT
                )
                .padding(.horizontal, 12)
                .frame(maxWidth: .infinity, maxHeight: .infinity)

                Divider()

                HStack {
                    Spacer()

                    Button {
                        saveAndReturnToReader()
                    } label: {
                        Label("Save", systemImage: "checkmark.circle.fill")
                    }
                    .buttonStyle(.borderedProminent)
                    .controlSize(.large)
                }
                .padding(.horizontal, 16)
                .padding(.vertical, 14)
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity)
            .toolbar {
                if showUseInTeleprompter {
                    ToolbarItem(placement: .primaryAction) {
                        Button {
                            if let id = editorPreviewID {
                                library.selectScript(id)
                            }
                        } label: {
                            Label("Use in Teleprompter", systemImage: "play.circle")
                        }
                        .help("Load this script into the teleprompter (resets playback)")
                    }
                }
            }
            .onDrop(of: [.fileURL], isTargeted: nil) { providers in
                handleDrop(providers: providers)
            }
        }
    }

    private var showUseInTeleprompter: Bool {
        guard let previewID = editorPreviewID else { return false }
        return previewID != library.selectedScriptID
    }

    private func applyInitialPreviewSelection() {
        guard editorPreviewID == nil else { return }
        if let request = library.editorOpenRequest {
            editorPreviewID = request.scriptID
        } else {
            editorPreviewID = library.selectedScriptID ?? library.scripts.first?.id
        }
    }

    private func requestBodyFocus() {
        DispatchQueue.main.async {
            bodyFocusRequest = UUID()
        }
    }

    // MARK: - Bindings

    private var visibleScripts: [PromptScript] {
        var filtered = library.scripts

        if !searchQuery.isEmpty {
            let q = searchQuery.lowercased()
            filtered = filtered.filter {
                $0.title.lowercased().contains(q) || $0.markdown.lowercased().contains(q)
            }
        }

        switch sortOption {
        case .recent:
            filtered.sort { $0.updatedAt > $1.updatedAt }
        case .alphabetical:
            filtered.sort { $0.title.localizedCaseInsensitiveCompare($1.title) == .orderedAscending }
        }

        return filtered
    }

    private var previewSelectionBinding: Binding<UUID?> {
        Binding(
            get: { editorPreviewID },
            set: { newID in
                if let newID, newID != editorPreviewID {
                    editorPreviewID = newID
                }
            }
        )
    }

    private var titleBinding: Binding<String> {
        Binding(
            get: {
                guard let id = editorPreviewID,
                      let script = library.scripts.first(where: { $0.id == id }) else { return "" }
                if id == library.selectedScriptID {
                    return library.scriptTitle
                }
                return script.title
            },
            set: { newValue in
                guard let id = editorPreviewID else { return }
                library.updateScript(id: id, title: newValue)
            }
        )
    }

    private var markdownBinding: Binding<String> {
        Binding(
            get: {
                guard let id = editorPreviewID,
                      let script = library.scripts.first(where: { $0.id == id }) else { return "" }
                if id == library.selectedScriptID {
                    return library.script
                }
                return script.markdown
            },
            set: { newValue in
                guard let id = editorPreviewID else { return }
                library.updateScript(id: id, markdown: newValue)
            }
        )
    }

    // MARK: - Teleprompter cleanup

    private func cleanCurrentScriptForTeleprompter() {
        guard let id = editorPreviewID,
              let script = library.scripts.first(where: { $0.id == id }) else { return }

        let cleaned = TeleprompterScriptFormatter.cleanForReading(script.markdown)
        guard cleaned != script.markdown else {
            cleanupAlreadyClean = true
            return
        }
        cleanupPreview = CleanupPreview(scriptID: id, original: script.markdown, cleaned: cleaned)
    }

    private func applyCleanup(_ preview: CleanupPreview) {
        guard let scriptID = preview.scriptID else { return }
        library.updateScript(id: scriptID, markdown: preview.cleaned)
        cleanupPreview = nil
    }

    private func copyTeleprompterCleanupPrompt() {
        guard let id = editorPreviewID,
              let script = library.scripts.first(where: { $0.id == id }) else { return }

        let pasteboard = NSPasteboard.general
        pasteboard.clearContents()
        pasteboard.setString(
            TeleprompterScriptFormatter.prompt(for: script.markdown),
            forType: .string
        )
    }

    private func sendCurrentScriptToChatGPT() {
        guard let id = editorPreviewID,
              let script = library.scripts.first(where: { $0.id == id }) else { return }

        let pasteboard = NSPasteboard.general
        pasteboard.clearContents()
        pasteboard.setString(
            TeleprompterScriptFormatter.prompt(for: script.markdown),
            forType: .string
        )

        if let url = URL(string: "https://chatgpt.com/") {
            NSWorkspace.shared.open(url)
        }

        withAnimation(.easeInOut(duration: 0.2)) {
            chatGPTHintVisible = true
        }

        DispatchQueue.main.asyncAfter(deadline: .now() + 6) {
            withAnimation(.easeInOut(duration: 0.3)) {
                chatGPTHintVisible = false
            }
        }
    }

    private func saveAndReturnToReader() {
        guard let id = editorPreviewID else { return }
        library.selectScript(id)
        library.saveCurrentScript()
        dismiss()
    }

    // MARK: - File handling

    private func handleDrop(providers: [NSItemProvider]) -> Bool {
        guard let provider = providers.first else { return false }

        provider.loadItem(forTypeIdentifier: UTType.fileURL.identifier, options: nil) { item, _ in
            guard let data = item as? Data,
                  let url = URL(dataRepresentation: data, relativeTo: nil) else { return }

            DispatchQueue.main.async {
                let beforeIDs = Set(library.scripts.map(\.id))
                _ = library.importMarkdown(from: url)
                if let newID = library.scripts.first(where: { !beforeIDs.contains($0.id) })?.id {
                    editorPreviewID = newID
                }
            }
        }

        return true
    }

    private func importMarkdown() {
        let panel = NSOpenPanel()
        panel.allowedContentTypes = [.plainText, UTType(filenameExtension: "md") ?? .text]
        panel.allowsMultipleSelection = false
        panel.canChooseDirectories = false

        if panel.runModal() == .OK, let url = panel.url {
            let beforeIDs = Set(library.scripts.map(\.id))
            _ = library.importMarkdown(from: url)
            if let newID = library.scripts.first(where: { !beforeIDs.contains($0.id) })?.id {
                editorPreviewID = newID
            }
        }
    }

    private var pasteboardScriptText: String? {
        guard let raw = NSPasteboard.general.string(forType: .string) else { return nil }
        let trimmed = raw.trimmingCharacters(in: .whitespacesAndNewlines)
        return trimmed.isEmpty ? nil : raw
    }

    private func pasteScriptFromPasteboard() {
        guard let text = pasteboardScriptText else { return }
        let beforeIDs = Set(library.scripts.map(\.id))
        library.createScript(title: "Pasted Script", markdown: text)
        if let newID = library.scripts.first(where: { !beforeIDs.contains($0.id) })?.id {
            editorPreviewID = newID
        }
    }

    private func exportScript(_ id: UUID) {
        guard let script = library.scripts.first(where: { $0.id == id }) else { return }
        let panel = NSSavePanel()
        panel.allowedContentTypes = [UTType(filenameExtension: "md") ?? .text]
        panel.nameFieldStringValue = "\(script.title).md"

        if panel.runModal() == .OK, let url = panel.url {
            try? script.markdown.data(using: .utf8)?.write(to: url, options: [.atomic])
        }
    }
}

struct CleanupPreview: Identifiable {
    let id = UUID()
    let scriptID: UUID?
    let original: String
    let cleaned: String
}

struct CleanupPreviewSheet: View {
    let preview: CleanupPreview
    let onApply: () -> Void
    let onCancel: () -> Void

    @State private var showOriginal = false

    var body: some View {
        VStack(spacing: 0) {
            HStack(alignment: .firstTextBaseline) {
                VStack(alignment: .leading, spacing: 2) {
                    Text("Cleaned script preview")
                        .font(.headline)
                    Text(summary)
                        .font(.caption)
                        .foregroundStyle(.secondary)
                }
                Spacer()
                Toggle(isOn: $showOriginal) {
                    Text("Show original")
                }
                .toggleStyle(.switch)
                .controlSize(.small)
            }
            .padding(.horizontal, 20)
            .padding(.top, 18)
            .padding(.bottom, 10)

            Divider()

            ScrollView {
                Text(showOriginal ? preview.original : preview.cleaned)
                    .font(.system(.body, design: .default))
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .textSelection(.enabled)
                    .padding(20)
            }
            .background(Color(nsColor: .textBackgroundColor))

            Divider()

            HStack {
                Text("Apply will replace your script. Cmd-Z still undoes the change inside the editor.")
                    .font(.caption)
                    .foregroundStyle(.secondary)
                Spacer()
                Button("Cancel", role: .cancel) { onCancel() }
                    .keyboardShortcut(.cancelAction)
                Button {
                    onApply()
                } label: {
                    Text("Apply cleaned version")
                }
                .buttonStyle(.borderedProminent)
                .keyboardShortcut(.defaultAction)
            }
            .padding(.horizontal, 20)
            .padding(.vertical, 14)
        }
        .frame(minWidth: 640, minHeight: 480)
    }

    private var summary: String {
        let originalLines = preview.original.split(separator: "\n", omittingEmptySubsequences: false).count
        let cleanedLines = preview.cleaned.split(separator: "\n", omittingEmptySubsequences: false).count
        let originalWords = preview.original.split(whereSeparator: \.isWhitespace).count
        let cleanedWords = preview.cleaned.split(whereSeparator: \.isWhitespace).count
        return "\(originalLines) lines → \(cleanedLines) lines · \(originalWords) words → \(cleanedWords) words"
    }
}

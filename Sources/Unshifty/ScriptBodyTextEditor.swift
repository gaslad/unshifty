import AppKit
import SwiftUI

struct ScriptBodyTextEditor: NSViewRepresentable {
    @Binding var text: String

    let focusRequest: UUID
    let onCleanUp: () -> Void
    let onCopyCleanupPrompt: () -> Void
    let onSendToChatGPT: () -> Void

    func makeCoordinator() -> Coordinator {
        Coordinator(parent: self)
    }

    func makeNSView(context: Context) -> NSScrollView {
        let scrollView = NSScrollView()
        scrollView.drawsBackground = false
        scrollView.borderType = .noBorder
        scrollView.hasVerticalScroller = true
        scrollView.hasHorizontalScroller = false
        scrollView.autohidesScrollers = true

        let textView = ScriptBodyNSTextView()
        textView.delegate = context.coordinator
        textView.menuCoordinator = context.coordinator
        textView.isEditable = true
        textView.isSelectable = true
        textView.isRichText = false
        textView.importsGraphics = false
        textView.usesFindBar = true
        textView.allowsUndo = true
        textView.drawsBackground = false
        textView.isHorizontallyResizable = false
        textView.isVerticallyResizable = true
        textView.autoresizingMask = [.width]
        textView.textContainerInset = NSSize(width: 12, height: 10)
        textView.minSize = NSSize(width: 0, height: 0)
        textView.maxSize = NSSize(width: CGFloat.greatestFiniteMagnitude, height: CGFloat.greatestFiniteMagnitude)
        textView.string = text

        scrollView.documentView = textView
        context.coordinator.attach(textView: textView)
        context.coordinator.applyStyle()
        context.coordinator.focusIfNeeded()

        return scrollView
    }

    func updateNSView(_ scrollView: NSScrollView, context: Context) {
        context.coordinator.parent = self
        guard let textView = context.coordinator.textView else { return }

        if textView.string != text {
            context.coordinator.replaceTextFromExternalUpdate(text)
        }

        context.coordinator.applyStyle()
        context.coordinator.updateLayoutFrame(in: scrollView)
        context.coordinator.focusIfNeeded()
    }

    final class Coordinator: NSObject, NSTextViewDelegate {
        var parent: ScriptBodyTextEditor
        weak var textView: NSTextView?
        var isApplyingExternalTextChange = false
        private var lastFocusRequest: UUID?

        init(parent: ScriptBodyTextEditor) {
            self.parent = parent
        }

        func attach(textView: NSTextView) {
            self.textView = textView
        }

        func textDidChange(_ notification: Notification) {
            guard !isApplyingExternalTextChange, let textView else { return }
            parent.text = textView.string
            updateLayoutFrame(in: textView.enclosingScrollView)
        }

        func replaceTextFromExternalUpdate(_ newText: String) {
            guard let textView else { return }
            let previousText = textView.string
            registerWholeTextUndo(restoring: previousText)
            applyWholeText(newText)
        }

        private func restoreWholeTextFromUndo(_ text: String) {
            guard let textView else { return }
            let currentText = textView.string
            registerWholeTextUndo(restoring: currentText)
            applyWholeText(text)
            parent.text = text
        }

        private func registerWholeTextUndo(restoring text: String) {
            textView?.undoManager?.registerUndo(withTarget: self) { coordinator in
                coordinator.restoreWholeTextFromUndo(text)
            }
            textView?.undoManager?.setActionName("Clean-up the script")
        }

        private func applyWholeText(_ text: String) {
            guard let textView else { return }
            isApplyingExternalTextChange = true
            let selectedRange = textView.selectedRange()
            textView.string = text
            let safeLocation = min(selectedRange.location, (text as NSString).length)
            let safeLength = min(selectedRange.length, max(0, (text as NSString).length - safeLocation))
            textView.setSelectedRange(NSRange(location: safeLocation, length: safeLength))
            isApplyingExternalTextChange = false
            updateLayoutFrame(in: textView.enclosingScrollView)
        }

        func makeContextMenu(for event: NSEvent, in textView: NSTextView) -> NSMenu {
            selectForContextClick(event, in: textView)

            let menu = NSMenu()
            let hasSelection = textView.selectedRange().length > 0

            if hasSelection {
                menu.addItem(item("Clean-up the script", action: #selector(cleanUpScript), symbol: "wand.and.sparkles"))
                menu.addItem(item("Trim to selection", action: #selector(trimToSelection), symbol: "scissors"))
                menu.addItem(item("Highlight selection", action: #selector(highlightSelection), symbol: "highlighter"))
                menu.addItem(item("Add pause after selection", action: #selector(addPause), symbol: "pause.circle"))
                menu.addItem(.separator())
                menu.addItem(item("Delete selection", action: #selector(deleteSelection), symbol: "trash"))
            } else {
                menu.addItem(item("Add pause here", action: #selector(addPause), symbol: "pause.circle"))
                let paste = item("Paste", action: #selector(pasteText), symbol: "doc.on.clipboard")
                paste.isEnabled = NSPasteboard.general.string(forType: .string) != nil
                menu.addItem(paste)
                menu.addItem(.separator())
                menu.addItem(item("Format script", action: #selector(cleanUpScript), symbol: "wand.and.sparkles"))
            }

            let aiItem = NSMenuItem(title: "AI cleanup", action: nil, keyEquivalent: "")
            let aiMenu = NSMenu()
            aiMenu.addItem(item("Clean with ChatGPT", action: #selector(sendToChatGPT), symbol: "sparkles"))
            aiMenu.addItem(item("Copy cleanup prompt", action: #selector(copyCleanupPrompt), symbol: "doc.on.clipboard"))
            aiItem.submenu = aiMenu
            menu.addItem(.separator())
            menu.addItem(aiItem)

            return menu
        }

        func applyStyle() {
            guard let textView else { return }

            let font = NSFont.monospacedSystemFont(ofSize: NSFont.systemFontSize, weight: .regular)
            let paragraph = NSMutableParagraphStyle()
            paragraph.lineBreakMode = .byWordWrapping
            paragraph.lineSpacing = 2

            let attributes: [NSAttributedString.Key: Any] = [
                .font: font,
                .foregroundColor: NSColor.textColor,
                .paragraphStyle: paragraph
            ]

            textView.defaultParagraphStyle = paragraph
            textView.typingAttributes = attributes
            textView.font = font
            textView.textColor = .textColor

            guard let storage = textView.textStorage else { return }
            let fullRange = NSRange(location: 0, length: storage.length)
            storage.beginEditing()
            storage.addAttributes(attributes, range: fullRange)
            storage.endEditing()
        }

        func updateLayoutFrame(in scrollView: NSScrollView?) {
            guard let textView,
                  let scrollView,
                  let layoutManager = textView.layoutManager,
                  let textContainer = textView.textContainer else {
                return
            }

            textView.frame.size.width = scrollView.contentView.bounds.width
            textContainer.containerSize = NSSize(
                width: max(120, scrollView.contentView.bounds.width - textView.textContainerInset.width * 2),
                height: .greatestFiniteMagnitude
            )
            textContainer.widthTracksTextView = true

            layoutManager.ensureLayout(for: textContainer)
            let usedRect = layoutManager.usedRect(for: textContainer)
            textView.frame.size.height = max(scrollView.contentView.bounds.height, ceil(usedRect.height + textView.textContainerInset.height * 2))
        }

        func focusIfNeeded() {
            guard lastFocusRequest != parent.focusRequest, let textView else { return }
            lastFocusRequest = parent.focusRequest
            DispatchQueue.main.async {
                textView.window?.makeFirstResponder(textView)
            }
        }

        @objc private func cleanUpScript() {
            parent.onCleanUp()
        }

        @objc private func copyCleanupPrompt() {
            parent.onCopyCleanupPrompt()
        }

        @objc private func sendToChatGPT() {
            parent.onSendToChatGPT()
        }

        @objc private func trimToSelection() {
            guard let textView else { return }
            let range = textView.selectedRange()
            guard range.length > 0 else { return }

            let selected = (textView.string as NSString)
                .substring(with: range)
                .trimmingCharacters(in: .whitespacesAndNewlines)
            replace(range: NSRange(location: 0, length: (textView.string as NSString).length), with: selected)
            textView.setSelectedRange(NSRange(location: 0, length: (selected as NSString).length))
        }

        @objc private func highlightSelection() {
            guard let textView else { return }
            let range = textView.selectedRange()
            guard range.length > 0 else { return }

            let selected = (textView.string as NSString).substring(with: range)
            replace(range: range, with: "**\(selected)**")
        }

        @objc private func addPause() {
            guard let textView else { return }
            let range = textView.selectedRange()
            let insertion = range.location + range.length
            insertPause(at: insertion)
        }

        @objc private func deleteSelection() {
            guard let textView else { return }
            let range = textView.selectedRange()
            guard range.length > 0 else { return }
            replace(range: range, with: "")
        }

        @objc private func pasteText() {
            textView?.paste(nil)
        }

        private func item(_ title: String, action: Selector, symbol: String) -> NSMenuItem {
            let item = NSMenuItem(title: title, action: action, keyEquivalent: "")
            item.target = self
            item.image = NSImage(systemSymbolName: symbol, accessibilityDescription: title)
            return item
        }

        private func selectForContextClick(_ event: NSEvent, in textView: NSTextView) {
            let clickIndex = characterIndex(for: event, in: textView)
            let selectedRange = textView.selectedRange()

            if selectedRange.length > 0, NSLocationInRange(clickIndex, selectedRange) {
                return
            }

            textView.setSelectedRange(NSRange(location: clickIndex, length: 0))
        }

        private func characterIndex(for event: NSEvent, in textView: NSTextView) -> Int {
            guard let layoutManager = textView.layoutManager,
                  let textContainer = textView.textContainer else {
                return (textView.string as NSString).length
            }

            let localPoint = textView.convert(event.locationInWindow, from: nil)
            let containerOrigin = textView.textContainerOrigin
            let containerPoint = NSPoint(
                x: localPoint.x - containerOrigin.x,
                y: localPoint.y - containerOrigin.y
            )

            layoutManager.ensureLayout(for: textContainer)
            let glyphIndex = layoutManager.glyphIndex(for: containerPoint, in: textContainer)
            return min(layoutManager.characterIndexForGlyph(at: glyphIndex), (textView.string as NSString).length)
        }

        private func insertPause(at location: Int) {
            guard let textView else { return }
            let text = textView.string as NSString
            let safeLocation = min(max(0, location), text.length)
            let previous = safeLocation > 0 ? text.substring(with: NSRange(location: safeLocation - 1, length: 1)) : "\n"
            let next = safeLocation < text.length ? text.substring(with: NSRange(location: safeLocation, length: 1)) : "\n"

            var cue = "[pause:2]"
            if previous != "\n" { cue = "\n\n" + cue }
            if next != "\n" { cue += "\n\n" }

            replace(range: NSRange(location: safeLocation, length: 0), with: cue)
        }

        private func replace(range: NSRange, with replacement: String) {
            guard let textView,
                  let storage = textView.textStorage,
                  textView.shouldChangeText(in: range, replacementString: replacement) else {
                return
            }

            storage.replaceCharacters(in: range, with: replacement)
            textView.didChangeText()

            let caret = min(range.location + (replacement as NSString).length, storage.length)
            textView.setSelectedRange(NSRange(location: caret, length: 0))
        }
    }
}

private final class ScriptBodyNSTextView: NSTextView {
    weak var menuCoordinator: ScriptBodyTextEditor.Coordinator?

    override func menu(for event: NSEvent) -> NSMenu? {
        guard let menuCoordinator else { return super.menu(for: event) }
        return menuCoordinator.makeContextMenu(for: event, in: self)
    }
}

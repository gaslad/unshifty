import AppKit
import SwiftUI

struct InlineAnchorTextEditor: NSViewRepresentable {
    @Binding var text: String
    @Binding var scrollOffset: CGFloat

    let fontSize: CGFloat
    let fontDesign: PromptFontDesign
    let fontWeight: PromptFontWeight
    let lineSpacing: CGFloat
    let textAlignment: PromptTextAlignment
    let textColor: Color
    let visibleWidth: CGFloat
    let textPadding: CGFloat
    let initialScrollOffset: CGFloat
    let initialCaretViewportPoint: CGPoint?
    let horizontalVisualOffset: CGFloat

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
        scrollView.contentView.postsBoundsChangedNotifications = true

        let textContainer = NSTextContainer(
            containerSize: NSSize(
                width: max(120, visibleWidth - textPadding * 2),
                height: .greatestFiniteMagnitude
            )
        )
        textContainer.widthTracksTextView = true

        let layoutManager = NSLayoutManager()
        layoutManager.addTextContainer(textContainer)

        let textStorage = NSTextStorage(string: text)
        textStorage.addLayoutManager(layoutManager)

        let textView = NSTextView(frame: .zero, textContainer: textContainer)
        textView.delegate = context.coordinator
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
        textView.textContainerInset = NSSize(width: textPadding, height: textPadding)
        textView.maxSize = NSSize(width: CGFloat.greatestFiniteMagnitude, height: CGFloat.greatestFiniteMagnitude)
        textView.minSize = NSSize(width: 0, height: 0)

        scrollView.documentView = textView
        context.coordinator.attach(textView: textView, scrollView: scrollView)
        context.coordinator.applyTextStyling()

        DispatchQueue.main.async {
            context.coordinator.applyInitialScrollAndFocus()
        }

        return scrollView
    }

    func updateNSView(_ scrollView: NSScrollView, context: Context) {
        context.coordinator.parent = self
        context.coordinator.updateVisibleWidth(visibleWidth)

        guard let textView = context.coordinator.textView else { return }

        if textView.string != text {
            context.coordinator.replaceTextFromExternalUpdate(text)
        }

        context.coordinator.applyTextStyling()
        context.coordinator.applyInitialScrollAndFocus()
    }

    final class Coordinator: NSObject, NSTextViewDelegate {
        var parent: InlineAnchorTextEditor
        weak var textView: NSTextView?
        weak var scrollView: NSScrollView?
        var isApplyingExternalTextChange = false
        private var didApplyInitialScroll = false
        private var boundsObserver: NSObjectProtocol?

        init(parent: InlineAnchorTextEditor) {
            self.parent = parent
        }

        deinit {
            if let boundsObserver {
                NotificationCenter.default.removeObserver(boundsObserver)
            }
        }

        func attach(textView: NSTextView, scrollView: NSScrollView) {
            self.textView = textView
            self.scrollView = scrollView

            boundsObserver = NotificationCenter.default.addObserver(
                forName: NSView.boundsDidChangeNotification,
                object: scrollView.contentView,
                queue: .main
            ) { [weak self] _ in
                guard let self, let scrollView = self.scrollView else { return }
                self.parent.scrollOffset = scrollView.contentView.bounds.origin.y
            }
        }

        func textDidChange(_ notification: Notification) {
            guard !isApplyingExternalTextChange, let textView else { return }
            parent.text = textView.string
            applyTextStyling()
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
            textView.setSelectedRange(NSRange(location: safeLocation, length: 0))
            isApplyingExternalTextChange = false
            applyTextStyling()
        }

        func updateVisibleWidth(_ width: CGFloat) {
            guard let textView, let textContainer = textView.textContainer else { return }

            let clampedWidth = max(120, width)
            textContainer.containerSize = NSSize(
                width: max(120, clampedWidth - parent.textPadding * 2),
                height: .greatestFiniteMagnitude
            )
            textView.frame.size.width = clampedWidth
            updateLayoutFrame()
        }

        func applyTextStyling() {
            guard let textView else { return }

            let font = nsFont(
                size: parent.fontSize,
                design: parent.fontDesign,
                weight: parent.fontWeight
            )
            let paragraph = NSMutableParagraphStyle()
            paragraph.alignment = parent.textAlignment.nsTextAlignment
            paragraph.lineSpacing = max(0, parent.lineSpacing - fontLineHeight(font))
            paragraph.lineBreakMode = .byWordWrapping

            let attributes: [NSAttributedString.Key: Any] = [
                .font: font,
                .foregroundColor: NSColor(parent.textColor),
                .paragraphStyle: paragraph
            ]

            textView.defaultParagraphStyle = paragraph
            textView.typingAttributes = attributes
            textView.insertionPointColor = NSColor(parent.textColor)
            textView.textColor = NSColor(parent.textColor)
            textView.font = font
            textView.alignment = parent.textAlignment.nsTextAlignment

            guard let storage = textView.textStorage else { return }
            let fullRange = NSRange(location: 0, length: storage.length)
            storage.beginEditing()
            storage.setAttributes(attributes, range: fullRange)
            storage.endEditing()
            updateLayoutFrame()
        }

        func applyInitialScrollAndFocus() {
            guard !didApplyInitialScroll,
                  let scrollView,
                  let textView,
                  let layoutManager = textView.layoutManager,
                  let textContainer = textView.textContainer else {
                return
            }

            didApplyInitialScroll = true
            let targetOffset = max(0, parent.initialScrollOffset)

            scrollView.layoutSubtreeIfNeeded()
            layoutManager.ensureLayout(for: textContainer)
            updateLayoutFrame()

            let maxOffset = max(0, textView.bounds.height - scrollView.contentView.bounds.height)
            let clampedOffset = min(targetOffset, maxOffset)
            scrollView.contentView.scroll(to: NSPoint(x: 0, y: clampedOffset))
            scrollView.reflectScrolledClipView(scrollView.contentView)
            parent.scrollOffset = clampedOffset

            let caretViewportPoint = parent.initialCaretViewportPoint ?? CGPoint(x: 6, y: 6)
            let caretX = max(0, min(parent.visibleWidth, caretViewportPoint.x - parent.horizontalVisualOffset))
            let caretY = max(0, min(scrollView.contentView.bounds.height, caretViewportPoint.y))
            let insertionPoint = NSPoint(
                x: caretX,
                y: clampedOffset + caretY
            )
            let glyphIndex = layoutManager.glyphIndex(for: insertionPoint, in: textContainer)
            let characterIndex = min(layoutManager.characterIndexForGlyph(at: glyphIndex), textView.string.count)
            textView.setSelectedRange(initialSelectionRange(near: characterIndex, in: textView))
            textView.window?.makeFirstResponder(textView)
        }

        private func initialSelectionRange(near characterIndex: Int, in textView: NSTextView) -> NSRange {
            let text = textView.string as NSString
            guard text.length > 0 else { return NSRange(location: 0, length: 0) }

            let clampedIndex = min(max(0, characterIndex), max(0, text.length - 1))
            let wordIndex = nearestWordCharacterIndex(in: text, around: clampedIndex) ?? clampedIndex
            let proposedRange = NSRange(location: wordIndex, length: 0)
            let wordRange = textView.selectionRange(forProposedRange: proposedRange, granularity: .selectByWord)

            if wordRange.length > 0,
               text.substring(with: wordRange).rangeOfCharacter(from: .alphanumerics) != nil {
                return wordRange
            }

            return NSRange(location: wordIndex, length: 0)
        }

        private func nearestWordCharacterIndex(in text: NSString, around index: Int) -> Int? {
            guard text.length > 0 else { return nil }

            if isWordCharacter(text.character(at: index)) {
                return index
            }

            for distance in 1..<text.length {
                let backward = index - distance
                if backward >= 0, isWordCharacter(text.character(at: backward)) {
                    return backward
                }

                let forward = index + distance
                if forward < text.length, isWordCharacter(text.character(at: forward)) {
                    return forward
                }
            }

            return nil
        }

        private func isWordCharacter(_ scalarValue: unichar) -> Bool {
            guard let scalar = UnicodeScalar(Int(scalarValue)) else { return false }
            return CharacterSet.alphanumerics.contains(scalar) || scalar == "_"
        }

        private func updateLayoutFrame() {
            guard let textView,
                  let layoutManager = textView.layoutManager,
                  let textContainer = textView.textContainer else {
                return
            }

            layoutManager.ensureLayout(for: textContainer)
            let usedRect = layoutManager.usedRect(for: textContainer)
            let height = ceil(usedRect.height + textView.textContainerInset.height * 2)
            textView.frame.size.height = max(1, height)
        }

        private func fontLineHeight(_ font: NSFont) -> CGFloat {
            font.ascender - font.descender + font.leading
        }

        private func nsFont(size: CGFloat, design: PromptFontDesign, weight: PromptFontWeight) -> NSFont {
            let base = NSFont.systemFont(ofSize: size, weight: weight.nsWeight)

            switch design {
            case .system:
                return base
            case .monospaced:
                return NSFont.monospacedSystemFont(ofSize: size, weight: weight.nsWeight)
            case .rounded:
                if let descriptor = base.fontDescriptor.withDesign(.rounded),
                   let font = NSFont(descriptor: descriptor, size: size) {
                    return font
                }
                return base
            case .serif:
                if let descriptor = base.fontDescriptor.withDesign(.serif),
                   let font = NSFont(descriptor: descriptor, size: size) {
                    return font
                }
                return base
            }
        }
    }
}

private extension PromptTextAlignment {
    var nsTextAlignment: NSTextAlignment {
        switch self {
        case .leading:
            return .left
        case .center:
            return .center
        case .trailing:
            return .right
        }
    }
}

import AppKit
import Combine
import SwiftUI

@MainActor
final class Appearance: ObservableObject {
    private static let resetScriptTopRatioFromTop: CGFloat = 0.90
    private static let endScriptBottomRatioFromTop: CGFloat = 0.30

    @Published var fontSize: Double = 42
    @Published var fontDesign: PromptFontDesign = .system
    @Published var fontWeight: PromptFontWeight = .regular
    @Published var textAlignment: PromptTextAlignment = .center
    @Published var fadeEnabled = true
    /// Fraction of the anchor height that fades in/out at each edge (symmetric
    /// top and bottom). 0 = no fade, 0.4 = aggressive.
    @Published var fadeAmount: Double = 0.20
    @Published var backgroundColor: Color = Theme.default.promptBackground
    @Published var backgroundOpacity: Double = 1
    @Published var textColor: Color = Theme.default.promptText
    @Published var progressBarEnabled = true
    /// Whether the anchor-edge ring (rendered in the active theme's `primary`,
    /// used for setup/resize feedback) is shown when pointer activity reveals
    /// the Anchor chrome.
    @Published var anchorRingEnabled = true

    private var cancellables = Set<AnyCancellable>()

    init() {
        load()
        bind()
    }

    var promptFont: Font {
        .system(size: fontSize, weight: fontWeight.weight, design: fontDesign.design)
    }

    var lineSpacing: CGFloat {
        max(6, CGFloat(fontSize) * 0.24)
    }

    func adjustFontSize(by delta: Double) {
        fontSize = clamped(fontSize + delta, to: 18...120)
    }

    /// Rough estimate of the rendered height for one line of a given style. Used by
    /// heading navigation to compute approximate y-positions without doing a full
    /// SwiftUI layout pass.
    func estimatedLineHeight(of line: RenderedMarkdownLine) -> CGFloat {
        switch line.style {
        case .blank:
            return max(4, CGFloat(fontSize) * 0.4)
        case .heading(let level):
            let scale: CGFloat
            switch level {
            case 1: scale = 1.45
            case 2: scale = 1.28
            case 3: scale = 1.14
            default: scale = 1.06
            }
            return CGFloat(fontSize) * scale * 1.2
        case .listItem, .paragraph, .blockquote:
            return CGFloat(fontSize) * 1.2
        case .separator:
            return max(4, CGFloat(fontSize) * 0.4) + 1
        case .cue:
            return CGFloat(fontSize) * 0.55 * 1.5 + 12
        }
    }

    /// Total estimated content height for an entire rendered script.
    func totalContentHeight(in lines: [RenderedMarkdownLine]) -> CGFloat {
        var y: CGFloat = 0
        for (index, line) in lines.enumerated() {
            y += estimatedLineHeight(of: line)
            if index < lines.count - 1 {
                y += lineSpacing
            }
        }
        return y
    }

    /// Deterministic fallback for rendered content height that accounts for
    /// text wrapping at the current lens content width. SwiftUI's live
    /// `GeometryReader` measurement can still be larger and win, but this keeps
    /// long scripts from clamping early if that async preference is stale.
    func wrappedContentHeight(in lines: [RenderedMarkdownLine], contentWidth: CGFloat) -> CGFloat {
        let width = max(1, contentWidth)
        var y: CGFloat = 0

        for (index, line) in lines.enumerated() {
            y += wrappedLineHeight(of: line, contentWidth: width)
            if index < lines.count - 1 {
                y += lineSpacing
            }
        }

        return y
    }

    /// Returns y-positions of every heading line within the rendered content.
    func headingOffsets(in lines: [RenderedMarkdownLine]) -> [CGFloat] {
        var y: CGFloat = 0
        var positions: [CGFloat] = []
        for line in lines {
            if case .heading = line.style {
                positions.append(y)
            }
            y += estimatedLineHeight(of: line) + lineSpacing
        }
        return positions
    }

    func resetAnchorOffset(in lines: [RenderedMarkdownLine], anchorHeight: CGFloat) -> CGFloat {
        // ScriptScroller bakes a full-anchor spacer above the script, so
        // offset = leadingPrefix lands the first visible line at the anchor
        // bottom. Add 10% of the anchor height so reset places that line's top
        // at 90% from the top while any leading blank lines stay above it.
        guard let leadingPrefix = leadingVisiblePrefixHeight(in: lines) else { return 0 }
        let startInsetFromBottom = anchorHeight * (1 - Self.resetScriptTopRatioFromTop)
        return max(0, leadingPrefix + startInsetFromBottom)
    }

    func maximumReadableOffset(
        in lines: [RenderedMarkdownLine],
        anchorHeight: CGFloat,
        measuredTotalHeight: CGFloat? = nil
    ) -> CGFloat {
        // End-of-playback stops with the script bottom 30% down the anchor.
        // The full-anchor spacer + script total + offset cancel out so that
        // frame_y of script_bottom = anchorHeight + total − offset.
        //
        // `measuredTotalHeight` (when provided) wins over the estimate because
        // estimates ignore text wrapping; long paragraphs render much taller
        // than `estimatedLineHeight × lineCount`.
        let resetOffset = resetAnchorOffset(in: lines, anchorHeight: anchorHeight)
        let total = max(measuredTotalHeight ?? 0, totalContentHeight(in: lines))
        let endInsetFromTop = anchorHeight * Self.endScriptBottomRatioFromTop
        let endOffset = anchorHeight + total - endInsetFromTop
        return max(resetOffset, endOffset)
    }

    private func leadingVisiblePrefixHeight(in lines: [RenderedMarkdownLine]) -> CGFloat? {
        var prefixHeight: CGFloat = 0
        for (index, line) in lines.enumerated() {
            if case .blank = line.style {
                if index > 0 { prefixHeight += lineSpacing }
                prefixHeight += estimatedLineHeight(of: line)
                continue
            }
            if index > 0 { prefixHeight += lineSpacing }
            return prefixHeight
        }

        return nil
    }

    private func wrappedLineHeight(of line: RenderedMarkdownLine, contentWidth: CGFloat) -> CGFloat {
        switch line.style {
        case .blank, .separator, .cue:
            return estimatedLineHeight(of: line)
        case .heading(let level):
            let scale: CGFloat
            switch level {
            case 1: scale = 1.45
            case 2: scale = 1.28
            case 3: scale = 1.14
            default: scale = 1.06
            }
            let font = nsFont(size: CGFloat(fontSize) * scale, weight: .bold)
            return max(estimatedLineHeight(of: line), textHeight(line.content, font: font, width: contentWidth))
        case .listItem:
            let textWidth = max(1, contentWidth - 30)
            let font = nsFont(size: CGFloat(fontSize), weight: fontWeight.nsWeight)
            return max(estimatedLineHeight(of: line), textHeight(line.content, font: font, width: textWidth))
        case .paragraph:
            let font = nsFont(size: CGFloat(fontSize), weight: fontWeight.nsWeight)
            return max(estimatedLineHeight(of: line), textHeight(line.content, font: font, width: contentWidth))
        case .blockquote:
            let textWidth = max(1, contentWidth - 15)
            let font = nsFont(size: CGFloat(fontSize), weight: fontWeight.nsWeight)
            return max(estimatedLineHeight(of: line), textHeight(line.content, font: font, width: textWidth))
        }
    }

    private func textHeight(_ content: AttributedString, font: NSFont, width: CGFloat) -> CGFloat {
        let text = String(content.characters)
        let paragraph = NSMutableParagraphStyle()
        paragraph.lineBreakMode = .byWordWrapping

        let rect = (text as NSString).boundingRect(
            with: CGSize(width: width, height: .greatestFiniteMagnitude),
            options: [.usesLineFragmentOrigin, .usesFontLeading],
            attributes: [
                .font: font,
                .paragraphStyle: paragraph
            ]
        )

        return ceil(rect.height)
    }

    private func nsFont(size: CGFloat, weight: NSFont.Weight) -> NSFont {
        let base = NSFont.systemFont(ofSize: size, weight: weight)

        switch fontDesign {
        case .system:
            return base
        case .monospaced:
            return NSFont.monospacedSystemFont(ofSize: size, weight: weight)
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

    func playbackProgress(
        in lines: [RenderedMarkdownLine],
        anchorHeight: CGFloat,
        currentOffset: CGFloat,
        resetOffset: CGFloat
    ) -> Double {
        let maximumOffset = maximumReadableOffset(in: lines, anchorHeight: anchorHeight)
        let readableDistance = max(1, maximumOffset - resetOffset)
        let current = min(readableDistance, max(0, currentOffset - resetOffset))
        return Double(current / readableDistance)
    }

    private func load() {
        fontSize = Persistence.read(Keys.fontSize, default: fontSize)
        fontDesign = Persistence.readEnum(Keys.fontDesign, default: fontDesign)
        fontWeight = Persistence.readEnum(Keys.fontWeight, default: fontWeight)
        textAlignment = Persistence.readEnum(Keys.textAlignment, default: textAlignment)
        fadeEnabled = Persistence.read(Keys.fadeEnabled, default: fadeEnabled)
        fadeAmount = Persistence.read(Keys.fadeAmount, default: fadeAmount)
        backgroundColor = Persistence.readColor(Keys.backgroundColor, default: backgroundColor)
        backgroundOpacity = Persistence.read(Keys.backgroundOpacity, default: backgroundOpacity)
        textColor = Persistence.readColor(Keys.textColor, default: textColor)
        progressBarEnabled = Persistence.read(Keys.progressBarEnabled, default: progressBarEnabled)
        anchorRingEnabled = Persistence.read(Keys.anchorRingEnabled, default: anchorRingEnabled)
    }

    private func bind() {
        // dropFirst() so we don't immediately re-save the value we just loaded.
        $fontSize.dropFirst().sink { Persistence.write($0, forKey: Keys.fontSize) }.store(in: &cancellables)
        $fontDesign.dropFirst().sink { Persistence.writeEnum($0, forKey: Keys.fontDesign) }.store(in: &cancellables)
        $fontWeight.dropFirst().sink { Persistence.writeEnum($0, forKey: Keys.fontWeight) }.store(in: &cancellables)
        $textAlignment.dropFirst().sink { Persistence.writeEnum($0, forKey: Keys.textAlignment) }.store(in: &cancellables)
        $fadeEnabled.dropFirst().sink { Persistence.write($0, forKey: Keys.fadeEnabled) }.store(in: &cancellables)
        $fadeAmount.dropFirst().sink { Persistence.write($0, forKey: Keys.fadeAmount) }.store(in: &cancellables)
        $backgroundColor.dropFirst().sink { Persistence.writeColor($0, forKey: Keys.backgroundColor) }.store(in: &cancellables)
        $backgroundOpacity.dropFirst().sink { Persistence.write($0, forKey: Keys.backgroundOpacity) }.store(in: &cancellables)
        $textColor.dropFirst().sink { Persistence.writeColor($0, forKey: Keys.textColor) }.store(in: &cancellables)
        $progressBarEnabled.dropFirst().sink { Persistence.write($0, forKey: Keys.progressBarEnabled) }.store(in: &cancellables)
        $anchorRingEnabled.dropFirst().sink { Persistence.write($0, forKey: Keys.anchorRingEnabled) }.store(in: &cancellables)
    }

    private enum Keys {
        static let fontSize = "appearance.fontSize"
        static let fontDesign = "appearance.fontDesign"
        static let fontWeight = "appearance.fontWeight"
        static let textAlignment = "appearance.textAlignment"
        static let fadeEnabled = "appearance.fadeEnabled"
        static let fadeAmount = "appearance.fadeAmount"
        static let backgroundColor = "appearance.backgroundColor"
        static let backgroundOpacity = "appearance.backgroundOpacity"
        static let textColor = "appearance.textColor"
        static let progressBarEnabled = "appearance.progressBarEnabled"
        static let anchorRingEnabled = "appearance.anchorRingEnabled"
    }
}

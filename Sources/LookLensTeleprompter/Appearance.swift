import Combine
import SwiftUI

@MainActor
final class Appearance: ObservableObject {
    @Published var fontSize: Double = 42
    @Published var fontDesign: PromptFontDesign = .system
    @Published var fontWeight: PromptFontWeight = .regular
    @Published var textAlignment: PromptTextAlignment = .center
    @Published var fadeEnabled = true
    @Published var fadePreviewActive = false
    /// Fraction of the lens height occupied by the top fade-in band (0 = no fade
    /// on this edge, 0.9 = very gradual). Independent per edge so users can set
    /// a long top fade and a short bottom fade for stationary copy under camera.
    @Published var topFadeDepth: Double = 0.20
    @Published var bottomFadeDepth: Double = 0.20
    @Published var backgroundColor = Color(red: 0.012, green: 0.014, blue: 0.018)
    @Published var backgroundOpacity: Double = 1
    @Published var textColor = Color.white
    @Published var hudEnabled = true
    @Published var progressBarEnabled = true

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
        for line in lines {
            y += estimatedLineHeight(of: line) + lineSpacing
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

    func resetAnchorOffset(in lines: [RenderedMarkdownLine], lensHeight: CGFloat) -> CGFloat {
        // Walk leading blanks, summing their rendered height + spacing so we
        // know where the first visible line actually sits in the VStack.
        var prefixHeight: CGFloat = 0
        var firstVisibleLine: RenderedMarkdownLine?
        for (index, line) in lines.enumerated() {
            if case .blank = line.style {
                if index > 0 { prefixHeight += lineSpacing }
                prefixHeight += estimatedLineHeight(of: line)
                continue
            }
            if index > 0 { prefixHeight += lineSpacing }
            firstVisibleLine = line
            break
        }

        guard let firstVisibleLine else { return 0 }

        // Land the first visible line at the top of the lens (just under
        // any top-fade band) so rewind returns to the actual start of the
        // script — title clearly visible, read top-to-bottom as the script
        // scrolls up. ScriptScroller renders content at y = lensHeight -
        // offset, so an offset of `lensHeight + prefixHeight` puts the
        // first visible line's top edge at y = 0; subtracting the top-fade
        // pad nudges it just below the fade band so it isn't fading out
        // when the reader sees it.
        let lineHeight = estimatedLineHeight(of: firstVisibleLine)
        let topFadePadding = fadeEnabled ? CGFloat(topFadeDepth) * lensHeight : 0
        let anchor = lensHeight + prefixHeight - topFadePadding
        return min(lensHeight + prefixHeight, max(lineHeight + prefixHeight, anchor))
    }

    func playbackProgress(
        in lines: [RenderedMarkdownLine],
        lensHeight: CGFloat,
        currentOffset: CGFloat,
        resetOffset: CGFloat
    ) -> Double {
        let totalHeight = totalContentHeight(in: lines)
        let completionOffset = max(1, totalHeight + lensHeight - resetOffset)
        let current = min(completionOffset, max(0, currentOffset - resetOffset))
        return Double(current / completionOffset)
    }

    private func load() {
        fontSize = Persistence.read(Keys.fontSize, default: fontSize)
        fontDesign = Persistence.readEnum(Keys.fontDesign, default: fontDesign)
        fontWeight = Persistence.readEnum(Keys.fontWeight, default: fontWeight)
        textAlignment = Persistence.readEnum(Keys.textAlignment, default: textAlignment)
        fadeEnabled = Persistence.read(Keys.fadeEnabled, default: fadeEnabled)
        topFadeDepth = Persistence.read(Keys.topFadeDepth, default: topFadeDepth)
        bottomFadeDepth = Persistence.read(Keys.bottomFadeDepth, default: bottomFadeDepth)
        backgroundColor = Persistence.readColor(Keys.backgroundColor, default: backgroundColor)
        backgroundOpacity = Persistence.read(Keys.backgroundOpacity, default: backgroundOpacity)
        textColor = Persistence.readColor(Keys.textColor, default: textColor)
        hudEnabled = Persistence.read(Keys.hudEnabled, default: hudEnabled)
        progressBarEnabled = Persistence.read(Keys.progressBarEnabled, default: progressBarEnabled)
    }

    private func bind() {
        // dropFirst() so we don't immediately re-save the value we just loaded.
        $fontSize.dropFirst().sink { Persistence.write($0, forKey: Keys.fontSize) }.store(in: &cancellables)
        $fontDesign.dropFirst().sink { Persistence.writeEnum($0, forKey: Keys.fontDesign) }.store(in: &cancellables)
        $fontWeight.dropFirst().sink { Persistence.writeEnum($0, forKey: Keys.fontWeight) }.store(in: &cancellables)
        $textAlignment.dropFirst().sink { Persistence.writeEnum($0, forKey: Keys.textAlignment) }.store(in: &cancellables)
        $fadeEnabled.dropFirst().sink { Persistence.write($0, forKey: Keys.fadeEnabled) }.store(in: &cancellables)
        $topFadeDepth.dropFirst().sink { Persistence.write($0, forKey: Keys.topFadeDepth) }.store(in: &cancellables)
        $bottomFadeDepth.dropFirst().sink { Persistence.write($0, forKey: Keys.bottomFadeDepth) }.store(in: &cancellables)
        $backgroundColor.dropFirst().sink { Persistence.writeColor($0, forKey: Keys.backgroundColor) }.store(in: &cancellables)
        $backgroundOpacity.dropFirst().sink { Persistence.write($0, forKey: Keys.backgroundOpacity) }.store(in: &cancellables)
        $textColor.dropFirst().sink { Persistence.writeColor($0, forKey: Keys.textColor) }.store(in: &cancellables)
        $hudEnabled.dropFirst().sink { Persistence.write($0, forKey: Keys.hudEnabled) }.store(in: &cancellables)
        $progressBarEnabled.dropFirst().sink { Persistence.write($0, forKey: Keys.progressBarEnabled) }.store(in: &cancellables)
    }

    private enum Keys {
        static let fontSize = "appearance.fontSize"
        static let fontDesign = "appearance.fontDesign"
        static let fontWeight = "appearance.fontWeight"
        static let textAlignment = "appearance.textAlignment"
        static let fadeEnabled = "appearance.fadeEnabled"
        static let topFadeDepth = "appearance.topFadeDepth"
        static let bottomFadeDepth = "appearance.bottomFadeDepth"
        static let backgroundColor = "appearance.backgroundColor"
        static let backgroundOpacity = "appearance.backgroundOpacity"
        static let textColor = "appearance.textColor"
        static let hudEnabled = "appearance.hudEnabled"
        static let progressBarEnabled = "appearance.progressBarEnabled"
    }
}

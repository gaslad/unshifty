import SwiftUI

struct TeleprompterViewport: View {
    @EnvironmentObject private var appearance: Appearance
    @EnvironmentObject private var playback: PlaybackEngine
    @EnvironmentObject private var library: ScriptLibrary
    @EnvironmentObject private var anchor: AnchorSettings
    @EnvironmentObject private var chrome: ChromeVisibility
    @Environment(\.theme) private var theme
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var dragResizeStart: CGSize?
    @State private var pinchResizeStart: CGSize?
    @State private var fontPinchStart: Double?
    @State private var scrubStart: CGFloat?
    @State private var isInlineEditing = false
    @State private var isInlineCleaning = false
    @State private var inlineEditorScrollOffset: CGFloat = 0
    @State private var inlineEditorInitialScrollOffset: CGFloat = 0
    @State private var inlineEditorInitialCaretPoint: CGPoint?
    @State private var inlineEditEntryPlaybackOffset: CGFloat = 0
    @State private var inlineCleanupPreview: CleanupPreview?
    @State private var anchorMoveStartCenter: CGPoint?
    /// Actual rendered height of the script content, measured via `GeometryReader`.
    /// Estimates from `estimatedLineHeight` ignore text wrapping, so long
    /// paragraphs render much taller than the estimate. We feed the measured
    /// value into `maximumReadableOffset` so playback can scroll to the real end.
    @State private var measuredScriptHeight: CGFloat = 0
    let anchorSize: CGSize
    let maxAnchorSize: CGSize
    let windowSize: CGSize

    var body: some View {
        let activeViewportSize = isInlineEditing ? inlineEditorFrameSize : anchorSize

        ZStack {
            RoundedRectangle(cornerRadius: 8, style: .continuous)
                .fill(.clear)

            if isInlineEditing {
                inlineEditorSurface
            } else {
                TimelineView(.animation) { context in
                    ScriptScroller(
                        offset: playback.currentOffset(at: context.date),
                        anchorSize: anchorSize
                    )
                }
                .frame(width: anchorSize.width, height: anchorSize.height)
                .coordinateSpace(name: LensTextWarp.coordinateSpaceName)
                .lensOpticEffect(size: anchorSize)
                .clipShape(Circle())
                .mask {
                    fadeMask
                }
                .overlay {
                    Circle()
                        .stroke(theme.primary, lineWidth: 6)
                        // Two-layer glow mirrors the website hero: tight primary@40%
                        // close to the ring, plus a wider primary@18% halo.
                        .shadow(color: theme.primaryGlow, radius: 20, x: 0, y: 0)
                        .shadow(color: theme.primary.opacity(0.18), radius: 60, x: 0, y: 0)
                        .opacity(anchorRingOpacity)
                        .animation(.easeOut(duration: 0.2), value: appearance.anchorRingEnabled)
                        .animation(anchorRingVisibilityAnimation, value: chrome.isVisible)
                        .allowsHitTesting(false)
                }
                .scaleEffect(
                    x: anchor.mirrorHorizontal ? -1 : 1,
                    y: anchor.mirrorVertical ? -1 : 1
                )
                .contentShape(Circle())
                .simultaneousGesture(textPinchGesture)
                .simultaneousGesture(textScrubGesture)
            }

            if !isInlineEditing {
                if appearance.anchorRingEnabled && chrome.isVisible {
                    anchorSetupHandle
                }
            }
        }
        .frame(width: activeViewportSize.width, height: activeViewportSize.height)
        .accessibilityLabel("Centered teleprompter reading box")
        .anchorContextMenu(anchorSize: activeViewportSize)
        .animation(.easeOut(duration: 0.22), value: chrome.isVisible)
        .onContinuousHover { phase in
            switch phase {
            case .active:
                registerPointerActivity()
            case .ended:
                break
            }
        }
        .gesture(
            SpatialTapGesture(count: 2)
                .onEnded { value in
                    guard !isInlineEditing else { return }
                    beginInlineEditing(at: value.location)
                }
        )
        .onAppear {
            configurePlaybackRange()
        }
        .onChange(of: library.renderedLines) {
            invalidateMeasuredScriptHeight()
            configurePlaybackRange()
        }
        .onChange(of: appearance.fontSize) {
            invalidateMeasuredScriptHeight()
            configurePlaybackRange()
        }
        .onChange(of: appearance.fontDesign) {
            invalidateMeasuredScriptHeight()
            configurePlaybackRange()
        }
        .onChange(of: appearance.fontWeight) {
            invalidateMeasuredScriptHeight()
            configurePlaybackRange()
        }
        .onChange(of: anchorSize) {
            invalidateMeasuredScriptHeight()
            configurePlaybackRange()
        }
        .onPreferenceChange(ScriptContentHeightKey.self) { newHeight in
            guard newHeight > 0, abs(newHeight - measuredScriptHeight) > 0.5 else { return }
            measuredScriptHeight = newHeight
            configurePlaybackRange()
        }
        .onChange(of: playback.isPlaying) { _, isPlaying in
            if isPlaying, isInlineEditing {
                endInlineEditing(syncVisibleRegion: true)
            }
        }
        .onChange(of: library.selectedScriptID) { _, newID in
            if newID == nil, isInlineEditing {
                library.isInlineEditing = false
                isInlineEditing = false
            }
        }
        .onExitCommand {
            guard isInlineEditing else { return }
            endInlineEditing(syncVisibleRegion: true)
        }
        .sheet(item: $inlineCleanupPreview) { preview in
            CleanupPreviewSheet(
                preview: preview,
                onApply: { applyInlineCleanup(preview) },
                onCancel: { inlineCleanupPreview = nil }
            )
        }
    }

    private var anchorRingOpacity: Double {
        guard appearance.anchorRingEnabled else { return 0 }
        return chrome.isVisible ? 1 : 0.01
    }

    private var anchorRingVisibilityAnimation: Animation {
        .easeOut(duration: chrome.isVisible ? 0.22 : 5.0)
    }

    @ViewBuilder
    private var anchorSetupHandle: some View {
        let diameter = min(anchorSize.width, anchorSize.height)
        let radius = diameter / 2
        let handleOffset = radius * 0.72

        ZStack {
            // Pinch-to-resize hit region covering the anchor interior. Truly
            // transparent (Color.clear) but hit-testable via `contentShape`,
            // and uses `highPriorityGesture` so it wins over the script body's
            // text-font pinch gesture below it in the ZStack.
            Color.clear
                .contentShape(Circle())
                .highPriorityGesture(anchorCirclePinchResizeGesture(diameter: diameter))
                .simultaneousGesture(anchorCircleDragMoveGesture)
                .help("Drag the ring to move the Anchor.")
                .accessibilityLabel("Move Anchor")

            // Diagonal drag handle. Uses `.position()` (not `.offset()`)
            // because `.offset` only shifts rendering, not the layout/hit
            // region — which made the drag gesture untriggerable.
            anchorResizeHandle(anchorDiameter: diameter)
                .position(
                    x: diameter / 2 + handleOffset,
                    y: diameter / 2 + handleOffset
                )
        }
        .frame(width: diameter, height: diameter)
        .animation(nil, value: anchorSize)
        .animation(.easeOut(duration: 0.18), value: playback.isPlaying)
    }

    private func registerPointerActivity() {
        chrome.register()
    }

    private func beginInlineEditing(at tapLocation: CGPoint) {
        guard library.selectedScriptID != nil else { return }

        let currentOffset = playback.currentOffset(at: Date())
        let topVisibleOffset = currentOffset
        let clampedTap = CGPoint(
            x: max(0, min(anchorSize.width, tapLocation.x)),
            y: max(0, min(anchorSize.height, tapLocation.y))
        )

        if playback.isPlaying {
            playback.togglePlayback()
        }

        inlineEditEntryPlaybackOffset = currentOffset
        inlineEditorInitialScrollOffset = topVisibleOffset
        inlineEditorScrollOffset = topVisibleOffset
        inlineEditorInitialCaretPoint = clampedTap
        isInlineEditing = true
        library.isInlineEditing = true
        registerPointerActivity()
    }

    private func endInlineEditing(syncVisibleRegion: Bool) {
        if syncVisibleRegion {
            playback.setOffset(max(0, inlineEditEntryPlaybackOffset))
        }
        inlineEditorInitialCaretPoint = nil
        isInlineEditing = false
        library.isInlineEditing = false
        NSApp.keyWindow?.makeFirstResponder(nil)
        registerPointerActivity()
    }

    private var progressStroke: StrokeStyle {
        StrokeStyle(lineWidth: 4, lineCap: .round)
    }

    private var resetAnchorOffset: CGFloat {
        appearance.resetAnchorOffset(in: library.renderedLines, anchorHeight: anchorSize.height)
    }

    /// Effective total script height. Estimates ignore wrapping, so a measured
    /// height (taller than the deterministic wrapped fallback) wins.
    private var effectiveTotalHeight: CGFloat {
        max(measuredScriptHeight, deterministicWrappedScriptHeight)
    }

    private var scriptContentWidth: CGFloat {
        calculatedScriptContentWidth(for: anchorSize)
    }

    private var deterministicWrappedScriptHeight: CGFloat {
        appearance.wrappedContentHeight(
            in: library.renderedLines,
            contentWidth: scriptContentWidth
        )
    }

    private var maximumReadableOffset: CGFloat {
        appearance.maximumReadableOffset(
            in: library.renderedLines,
            anchorHeight: anchorSize.height,
            measuredTotalHeight: effectiveTotalHeight
        )
    }

    private func configurePlaybackRange() {
        playback.configureResetOffset(resetAnchorOffset, maximumOffset: maximumReadableOffset)
    }

    private func invalidateMeasuredScriptHeight() {
        measuredScriptHeight = 0
    }

    private func anchorResizeHandle(anchorDiameter: CGFloat) -> some View {
        ZStack {
            // Larger transparent hit region so drag is forgiving.
            Color.white.opacity(0.0001)
                .frame(width: 48, height: 48)

            Circle()
                .fill(.black.opacity(0.80))
                .frame(width: 28, height: 28)
                .overlay {
                    Circle()
                        .stroke(theme.primary.opacity(0.95), lineWidth: 2)
                }

            Image(systemName: "arrow.left.and.right")
                .font(.system(size: 12, weight: .bold))
                .foregroundStyle(theme.primary)
                .rotationEffect(.degrees(45))
        }
        .shadow(color: theme.primaryGlow, radius: 4, x: 0, y: 0)
        .contentShape(Rectangle())
        .help("Drag to resize the Anchor.")
        .highPriorityGesture(anchorCircleDragResizeGesture(anchorDiameter: anchorDiameter))
    }

    private func anchorCircleDragResizeGesture(anchorDiameter: CGFloat) -> some Gesture {
        // `coordinateSpace: .global` is critical: during resize, the local
        // coordinate space changes (the handle's parent frame is shrinking
        // or growing) which makes a `.local` translation oscillate between
        // frames and double-render the ring. Global stays stable.
        DragGesture(minimumDistance: 1, coordinateSpace: .global)
            .onChanged { value in
                let start = dragResizeStart ?? CGSize(width: anchorDiameter, height: anchorDiameter)
                dragResizeStart = start

                // Project the (global) translation onto the diagonal axis
                // (down-right). For a unit diagonal pull, both components
                // contribute equally; the divisor keeps the gain at ~1pt of
                // diameter per 1pt of cursor movement so the handle tracks
                // the cursor rather than racing ahead of it.
                let diagonalDelta = (value.translation.width + value.translation.height) / CGFloat(sqrt(2.0))
                resizeCircularAnchor(diameter: start.width + diagonalDelta * 2)
                registerPointerActivity()
            }
            .onEnded { _ in
                dragResizeStart = nil
            }
    }

    private var anchorCircleDragMoveGesture: some Gesture {
        DragGesture(minimumDistance: 4, coordinateSpace: .global)
            .onChanged { value in
                guard !anchor.anchorLocked else { return }
                let start = anchorMoveStartCenter ?? anchor.anchorCenter(
                    in: windowSize,
                    anchorSize: anchorSize
                )
                anchorMoveStartCenter = start

                anchor.moveAnchorCenter(
                    to: CGPoint(
                        x: start.x + value.translation.width,
                        y: start.y + value.translation.height
                    ),
                    in: windowSize,
                    anchorSize: anchorSize
                )
                registerPointerActivity()
            }
            .onEnded { _ in
                anchorMoveStartCenter = nil
            }
    }

    private func anchorCirclePinchResizeGesture(diameter: CGFloat) -> some Gesture {
        MagnificationGesture()
            .onChanged { scale in
                let start = pinchResizeStart ?? CGSize(width: diameter, height: diameter)
                pinchResizeStart = start

                resizeCircularAnchor(diameter: start.width * scale)
                registerPointerActivity()
            }
            .onEnded { _ in
                pinchResizeStart = nil
            }
    }

    /// Pinch on the text body (outside the HUD ring) resizes the script font.
    /// The HUD ring uses `simultaneousGesture` on a circular hit-region, so a
    /// pinch starting inside the ring resizes the anchor; a pinch on the bare
    /// text resizes the font.
    private var textPinchGesture: some Gesture {
        MagnificationGesture()
            .onChanged { scale in
                if fontPinchStart == nil { fontPinchStart = appearance.fontSize }
                let start = fontPinchStart ?? appearance.fontSize
                let next = start * Double(scale)
                appearance.fontSize = max(18, min(120, next))
                registerPointerActivity()
            }
            .onEnded { _ in fontPinchStart = nil }
    }

    /// Click and drag on the text body to scrub through the script. Pulls the
    /// content with the cursor 1:1 — drag down to rewind, drag up to fast
    /// forward — so it feels like grabbing the page. The 10pt minimumDistance
    /// keeps the existing double-tap-to-edit gesture intact.
    private var textScrubGesture: some Gesture {
        DragGesture(minimumDistance: 10, coordinateSpace: .local)
            .onChanged { value in
                guard !anchor.anchorLocked else { return }
                if scrubStart == nil { scrubStart = playback.currentOffset(at: Date()) }
                let start = scrubStart ?? 0
                let scrubTranslation = value.translation.height * (anchor.mirrorVertical ? -1 : 1)
                playback.setOffset(start - scrubTranslation)
                registerPointerActivity()
            }
            .onEnded { _ in scrubStart = nil }
    }

    private func resizeCircularAnchor(diameter: CGFloat) {
        let maxDiameter = min(maxAnchorSize.width, maxAnchorSize.height)
        let clampedDiameter = min(max(diameter, 220), maxDiameter)
        anchor.resizeAnchor(
            width: clampedDiameter,
            height: clampedDiameter,
            maxSize: CGSize(width: maxDiameter, height: maxDiameter)
        )
    }

    private func distance(from point: CGPoint, to center: CGPoint) -> CGFloat {
        hypot(point.x - center.x, point.y - center.y)
    }

    @ViewBuilder
    private var fadeMask: some View {
        if appearance.fadeEnabled {
            LensTextFadeMask()
        } else {
            Rectangle().fill(.black)
        }
    }

    private var inlineEditor: some View {
        let editorWidth = inlineEditorFrameSize.width
        let editorHeight = inlineEditorFrameSize.height

        return InlineAnchorTextEditor(
            text: inlineScriptBinding,
            scrollOffset: $inlineEditorScrollOffset,
            fontSize: editTextFontSize,
            fontDesign: appearance.fontDesign,
            fontWeight: appearance.fontWeight,
            lineSpacing: editTextLineHeight,
            textAlignment: appearance.textAlignment,
            textColor: appearance.textColor,
            visibleWidth: editorWidth,
            textPadding: editTextPadding,
            initialScrollOffset: inlineEditorInitialScrollOffset,
            initialCaretViewportPoint: inlineEditorInitialCaretPoint,
            horizontalVisualOffset: alignmentCompensation
        )
        .frame(width: editorWidth, height: editorHeight)
        .offset(x: alignmentCompensation)
        .frame(width: editorWidth, height: editorHeight)
        .clipped()
        .mask {
            fadeMask
        }
    }

    private var inlineEditorSurface: some View {
        ZStack(alignment: .topTrailing) {
            inlineEditor

            if isInlineCleaning {
                InlineCleaningScanOverlay(reduceMotion: reduceMotion)
                    .frame(width: inlineEditorFrameSize.width, height: inlineEditorFrameSize.height)
                    .transition(.opacity)
                    .allowsHitTesting(false)
            }

            VStack {
                HStack {
                    Spacer()

                    InlineCleanButton(isCleaning: isInlineCleaning) {
                        cleanInlineScriptForTeleprompter()
                    }
                }

                Spacer()

                HStack {
                    Spacer()

                    InlineSaveButton {
                        saveInlineScriptAndExit()
                    }
                }
            }
            .padding(16)
            .offset(x: 54)
        }
        .animation(.easeOut(duration: 0.16), value: isInlineCleaning)
    }

    private func cleanInlineScriptForTeleprompter() {
        guard !isInlineCleaning else { return }

        let cleaned = TeleprompterScriptFormatter.cleanForReading(library.script)
        guard cleaned != library.script else {
            runInlineCleaningFeedback()
            return
        }

        inlineCleanupPreview = CleanupPreview(
            scriptID: library.selectedScriptID,
            original: library.script,
            cleaned: cleaned
        )
    }

    private func applyInlineCleanup(_ preview: CleanupPreview) {
        if let selectedScriptID = preview.scriptID {
            library.updateScript(id: selectedScriptID, markdown: preview.cleaned)
        } else {
            library.script = preview.cleaned
        }
        inlineCleanupPreview = nil
        inlineEditorScrollOffset = 0
        runInlineCleaningFeedback()
    }

    private func runInlineCleaningFeedback() {
        isInlineCleaning = true
        registerPointerActivity()

        Task { @MainActor in
            let duration: UInt64 = reduceMotion ? 180_000_000 : 720_000_000
            try? await Task.sleep(nanoseconds: duration)
            isInlineCleaning = false
            registerPointerActivity()
        }
    }

    private func saveInlineScriptAndExit() {
        library.saveCurrentScript()
        endInlineEditing(syncVisibleRegion: true)
    }

    private var inlineScriptBinding: Binding<String> {
        Binding(
            get: { library.script },
            set: { newValue in
                if let selectedScriptID = library.selectedScriptID {
                    library.updateScript(id: selectedScriptID, markdown: newValue)
                } else {
                    library.script = newValue
                }
            }
        )
    }
    private var editTextFontSize: CGFloat { CGFloat(appearance.fontSize) }
    private var editTextLineHeight: CGFloat { editTextFontSize * 1.5 }
    private var editTextPadding: CGFloat { 16 }
    private var inlineEditorFrameSize: CGSize {
        CGSize(
            width: min(600, maxAnchorSize.width),
            height: min(800, maxAnchorSize.height)
        )
    }

    private var alignmentCompensation: CGFloat {
        let spaceWidth = editTextFontSize * 0.62
        let offset = spaceWidth * 3
        switch appearance.textAlignment {
        case .leading:
            return offset
        case .trailing:
            return -offset
        case .center:
            return 0
        }
    }

}

private struct InlineCleanButton: View {
    @Environment(\.theme) private var theme
    @State private var isHovering = false
    let isCleaning: Bool
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            Text(isCleaning ? "Cleaning" : "Clean-up the script")
                .font(.system(size: 14, weight: .semibold))
                .lineLimit(1)
                .foregroundStyle(theme.ink)
                .frame(height: 40)
                .padding(.horizontal, 16)
        }
        .buttonStyle(
            InlineCleanButtonStyle(
                theme: theme,
                isHovering: isHovering,
                isDisabled: isCleaning
            )
        )
        .disabled(isCleaning)
        .onHover { hovering in
            isHovering = hovering && !isCleaning
        }
        .accessibilityLabel(isCleaning ? "Cleaning script" : "Clean-up the script")
        .help("Clean-up the script for teleprompter reading")
    }
}

private struct InlineSaveButton: View {
    @Environment(\.theme) private var theme
    @State private var isHovering = false
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            Text("Save")
                .font(.system(size: 14, weight: .semibold))
                .lineLimit(1)
                .foregroundStyle(theme.ink)
                .frame(height: 40)
                .padding(.horizontal, 20)
        }
        .buttonStyle(
            InlineCleanButtonStyle(
                theme: theme,
                isHovering: isHovering,
                isDisabled: false
            )
        )
        .onHover { hovering in
            isHovering = hovering
        }
        .accessibilityLabel("Save")
        .help("Save and return to reader mode")
    }
}

private struct InlineCleanButtonStyle: ButtonStyle {
    let theme: Theme
    let isHovering: Bool
    let isDisabled: Bool

    func makeBody(configuration: Configuration) -> some View {
        let fill = if configuration.isPressed {
            theme.primaryPressed
        } else if isHovering {
            theme.primaryHover
        } else {
            theme.primary
        }

        configuration.label
            .background {
                RoundedRectangle(cornerRadius: 8, style: .continuous)
                    .fill(fill)
            }
            .overlay {
                RoundedRectangle(cornerRadius: 8, style: .continuous)
                    .stroke(theme.primaryGlow.opacity(isHovering ? 0.9 : 0.45), lineWidth: 1)
            }
            .shadow(
                color: theme.primaryGlow.opacity(configuration.isPressed ? 0.25 : 0.55),
                radius: configuration.isPressed ? 2 : 7,
                x: 0,
                y: configuration.isPressed ? 1 : 3
            )
            .scaleEffect(configuration.isPressed ? 0.96 : 1)
            .offset(y: configuration.isPressed ? 1 : 0)
            .opacity(isDisabled ? 0.72 : 1)
            .animation(.easeOut(duration: 0.10), value: configuration.isPressed)
            .animation(.easeOut(duration: 0.16), value: isHovering)
            .animation(.easeOut(duration: 0.16), value: isDisabled)
    }
}

private struct InlineCleaningScanOverlay: View {
    @Environment(\.theme) private var theme
    let reduceMotion: Bool

    var body: some View {
        GeometryReader { proxy in
            if reduceMotion {
                RoundedRectangle(cornerRadius: 8, style: .continuous)
                    .fill(theme.primary.opacity(0.10))
            } else {
                TimelineView(.animation) { context in
                    let duration = 0.72
                    let progress = context.date.timeIntervalSinceReferenceDate
                        .truncatingRemainder(dividingBy: duration) / duration
                    let bandHeight = max(88, proxy.size.height * 0.16)
                    let travel = proxy.size.height + bandHeight
                    let offsetY = (-proxy.size.height / 2) - (bandHeight / 2) + (travel * progress)

                    ZStack {
                        RoundedRectangle(cornerRadius: 8, style: .continuous)
                            .fill(theme.primary.opacity(0.05))

                        LinearGradient(
                            colors: [
                                .clear,
                                theme.primary.opacity(0.08),
                                theme.primary.opacity(0.34),
                                theme.primary.opacity(0.08),
                                .clear
                            ],
                            startPoint: .top,
                            endPoint: .bottom
                        )
                        .frame(height: bandHeight)
                        .offset(y: offsetY)
                    }
                    .clipShape(RoundedRectangle(cornerRadius: 8, style: .continuous))
                }
            }
        }
    }
}

private struct ScriptScroller: View {
    @EnvironmentObject private var library: ScriptLibrary
    @EnvironmentObject private var appearance: Appearance
    @Environment(\.displayScale) private var displayScale
    let offset: CGFloat
    let anchorSize: CGSize

    var body: some View {
        let alignedOffset = PixelAlignedScroll.alignedOffset(offset, displayScale: displayScale)

        // Leading full-anchor spacer keeps the script anchored just below the
        // anchor at rewind, so the first line lands near the anchor bottom.
        // End of playback stops when the script tail is nearly out of view.
        VStack(spacing: 0) {
            Color.clear.frame(height: anchorSize.height)
            MarkdownScriptView(
                lines: library.renderedLines,
                contentWidth: calculatedScriptContentWidth(for: anchorSize),
                anchorHeight: anchorSize.height
            )
            .offset(x: alignmentCompensation)
            .opacity(library.script.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty ? 0.45 : 1)
        }
        .frame(width: anchorSize.width, alignment: .top)
        .fixedSize(horizontal: false, vertical: true)
        // Measure the scrollable content here. The VStack includes the leading
        // full-anchor spacer, so the script-only height is `proxy.size.height
        // − anchorSize.height`. Reading on the OUTER stack (after `.fixedSize`)
        // gives a reliable post-layout size that an inner `.background` was
        // returning as 0.
        .background(
            GeometryReader { proxy in
                Color.clear
                    .preference(
                        key: ScriptContentHeightKey.self,
                        value: max(0, proxy.size.height - anchorSize.height)
                    )
            }
        )
        .offset(y: -alignedOffset)
        .frame(width: anchorSize.width, height: anchorSize.height, alignment: .top)
        .clipped()
        .accessibilityHidden(true)
    }
}

enum PixelAlignedScroll {
    static func alignedOffset(_ offset: CGFloat, displayScale: CGFloat) -> CGFloat {
        let scale = max(1, displayScale)
        return (offset * scale).rounded() / scale
    }
}

private func calculatedScriptContentWidth(for anchorSize: CGSize) -> CGFloat {
    max(80, anchorSize.width - 48)
}
struct ScriptContentHeightKey: PreferenceKey {
    static var defaultValue: CGFloat = 0
    static func reduce(value: inout CGFloat, nextValue: () -> CGFloat) {
        value = nextValue()
    }
}

private extension ScriptScroller {
    var alignmentCompensation: CGFloat {
        let spaceWidth = CGFloat(appearance.fontSize) * 0.32
        let offset = spaceWidth * 3
        switch appearance.textAlignment {
        case .leading:
            return offset
        case .trailing:
            return -offset
        case .center:
            return 0
        }
    }
}

private struct MarkdownScriptView: View {
    @EnvironmentObject private var appearance: Appearance
    let lines: [RenderedMarkdownLine]
    let contentWidth: CGFloat
    let anchorHeight: CGFloat

    var body: some View {
        VStack(alignment: appearance.textAlignment.horizontalAlignment, spacing: appearance.lineSpacing) {
            ForEach(lines) { line in
                lineView(line)
            }
        }
        .frame(width: contentWidth, alignment: appearance.textAlignment.frameAlignment)
        .fixedSize(horizontal: false, vertical: true)
    }

    @ViewBuilder
    private func lineView(_ line: RenderedMarkdownLine) -> some View {
        switch line.style {
        case .blank:
            Color.clear
                .frame(height: max(4, appearance.fontSize * 0.4))
        case .heading(let level):
            warpedLine {
                Text(line.content)
                    .font(headingFont(level: level))
                    .foregroundStyle(appearance.textColor)
                    .multilineTextAlignment(appearance.textAlignment.textAlignment)
                    .frame(width: contentWidth, alignment: appearance.textAlignment.frameAlignment)
                    .fixedSize(horizontal: false, vertical: true)
            }
        case .listItem:
            warpedLine {
                HStack(alignment: .firstTextBaseline, spacing: 10) {
                    Text(line.marker ?? "-")
                        .font(appearance.promptFont)
                        .foregroundStyle(appearance.textColor)
                        .frame(minWidth: 20, alignment: .trailing)

                    Text(line.content)
                        .font(appearance.promptFont)
                        .foregroundStyle(appearance.textColor)
                        .multilineTextAlignment(appearance.textAlignment.textAlignment)
                        .fixedSize(horizontal: false, vertical: true)
                }
                .frame(width: contentWidth, alignment: appearance.textAlignment.frameAlignment)
            }
        case .paragraph:
            warpedLine {
                Text(line.content)
                    .font(appearance.promptFont)
                    .foregroundStyle(appearance.textColor)
                    .multilineTextAlignment(appearance.textAlignment.textAlignment)
                    .frame(width: contentWidth, alignment: appearance.textAlignment.frameAlignment)
                    .fixedSize(horizontal: false, vertical: true)
            }
        case .blockquote:
            warpedLine {
                HStack(alignment: .top, spacing: 12) {
                    Rectangle()
                        .fill(appearance.textColor.opacity(0.55))
                        .frame(width: 3)
                    Text(line.content)
                        .italic()
                        .font(appearance.promptFont)
                        .foregroundStyle(appearance.textColor.opacity(0.85))
                        .multilineTextAlignment(appearance.textAlignment.textAlignment)
                        .fixedSize(horizontal: false, vertical: true)
                }
                .frame(width: contentWidth, alignment: appearance.textAlignment.frameAlignment)
            }
        case .separator:
            warpedLine {
                Rectangle()
                    .fill(appearance.textColor.opacity(0.4))
                    .frame(width: contentWidth * 0.6, height: 1)
                    .padding(.vertical, max(4, appearance.fontSize * 0.4))
                    .frame(width: contentWidth, alignment: .center)
            }
        case .cue(let seconds):
            warpedLine {
                HStack(spacing: 8) {
                    Image(systemName: "pause.circle.fill")
                    Text(line.content)
                        .font(.system(size: appearance.fontSize * 0.55, weight: .semibold, design: .rounded))
                }
                .foregroundStyle(appearance.textColor.opacity(0.75))
                .padding(.horizontal, 14)
                .padding(.vertical, 6)
                .background(appearance.textColor.opacity(0.15), in: Capsule())
                .accessibilityLabel("Pause cue \(Int(seconds)) seconds")
                .frame(width: contentWidth, alignment: .center)
            }
        }
    }

    private func warpedLine<Content: View>(@ViewBuilder content: () -> Content) -> some View {
        content()
            .lensTextWarp(anchorHeight: anchorHeight)
    }

    private func headingFont(level: Int) -> Font {
        let scale: Double

        switch level {
        case 1: scale = 1.45
        case 2: scale = 1.28
        case 3: scale = 1.14
        default: scale = 1.06
        }

        return .system(
            size: appearance.fontSize * scale,
            weight: .bold,
            design: appearance.fontDesign.design
        )
    }
}

import SwiftUI

struct TeleprompterViewport: View {
    @EnvironmentObject private var appearance: Appearance
    @EnvironmentObject private var playback: PlaybackEngine
    @EnvironmentObject private var library: ScriptLibrary
    @EnvironmentObject private var lens: LensSettings
    @EnvironmentObject private var chrome: ChromeVisibility
    @State private var dragResizeStart: CGSize?
    @State private var pinchResizeStart: CGSize?
    @State private var fontPinchStart: Double?
    @State private var scrubStart: CGFloat?
    @State private var isInlineEditing = false
    @State private var inlineEditorScrollOffset: CGFloat = 0
    @State private var inlineEditorInitialScrollOffset: CGFloat = 0
    @State private var inlineEditorInitialCaretPoint: CGPoint?
    @State private var inlineEditEntryPlaybackOffset: CGFloat = 0
    /// Cached total height. Computed once when content/font changes; the HUD reads
    /// it 60–120 times per second so we don't want it inside the TimelineView body.
    @State private var cachedTotalHeight: CGFloat = 0
    let lensSize: CGSize
    let maxLensSize: CGSize

    var body: some View {
        let activeViewportSize = isInlineEditing ? inlineEditorFrameSize : lensSize

        ZStack {
            RoundedRectangle(cornerRadius: 8, style: .continuous)
                .fill(.clear)

            if isInlineEditing {
                inlineEditor
            } else {
                TimelineView(.animation) { context in
                    ScriptScroller(
                        offset: playback.currentOffset(at: context.date),
                        lensSize: lensSize
                    )
                }
                .frame(width: lensSize.width, height: lensSize.height)
                .clipped()
                .mask {
                    fadeMask
                }
                .overlay {
                    fadeOverlay
                }
                .scaleEffect(
                    x: lens.mirrorHorizontal ? -1 : 1,
                    y: lens.mirrorVertical ? -1 : 1
                )
                .contentShape(Rectangle())
                .simultaneousGesture(textPinchGesture)
                .simultaneousGesture(textScrubGesture)
            }

            if !isInlineEditing {
                TimelineView(.animation) { context in
                    if let count = playback.countdownRemaining(at: context.date) {
                        countdownView(count: count)
                    }
                }
                .allowsHitTesting(false)

                TimelineView(.animation) { context in
                    if appearance.hudEnabled {
                        lensCircleOverlay(at: context.date)
                    }
                }
            }
        }
        .frame(width: activeViewportSize.width, height: activeViewportSize.height)
        .accessibilityLabel("Centered teleprompter reading box")
        .lensContextMenu()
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
            cachedTotalHeight = appearance.totalContentHeight(in: library.renderedLines)
            playback.configureResetOffset(resetAnchorOffset)
        }
        .onChange(of: library.renderedLines) {
            cachedTotalHeight = appearance.totalContentHeight(in: library.renderedLines)
            playback.configureResetOffset(resetAnchorOffset)
        }
        .onChange(of: appearance.fontSize) {
            cachedTotalHeight = appearance.totalContentHeight(in: library.renderedLines)
            playback.configureResetOffset(resetAnchorOffset)
        }
        .onChange(of: appearance.fadeEnabled) {
            playback.configureResetOffset(resetAnchorOffset)
        }
        .onChange(of: appearance.bottomFadeDepth) {
            playback.configureResetOffset(resetAnchorOffset)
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
    }

    @ViewBuilder
    private func lensCircleOverlay(at date: Date) -> some View {
        let diameter = min(lensSize.width, lensSize.height) * circleHUDScale
        let dotSize: CGFloat = 12
        let radius = max(1, diameter / 2 - progressStroke.lineWidth / 2)
        let resizeHandleOffset = radius * 0.72
        let progress = circularProgress(at: date)
        let angle = (progress * 360) - 90
        let radians = angle * .pi / 180
        let dotOffset = CGSize(
            width: cos(radians) * radius,
            height: sin(radians) * radius
        )

        ZStack {
            if playback.isPlaying {
                if appearance.hudEnabled && progress > 0 {
                    Circle()
                        .trim(from: 0, to: progress)
                        .stroke(.red, style: progressStroke)
                        .rotationEffect(.degrees(-90))
                        .shadow(color: .red.opacity(0.70), radius: 4, x: 0, y: 0)
                }

                if appearance.hudEnabled {
                    Circle()
                        .fill(.red)
                        .frame(width: dotSize, height: dotSize)
                        .shadow(color: .red.opacity(0.60), radius: 5, x: 0, y: 0)
                        .offset(dotOffset)
                }
            } else {
                Circle()
                    .stroke(.red, style: progressStroke)
                    .shadow(color: .red.opacity(0.60), radius: 5, x: 0, y: 0)
                    .opacity((chrome.isVisible && !lens.lensLocked) ? 1 : 0)

                Circle()
                    .fill(.clear)
                    .contentShape(Circle())
                    .simultaneousGesture(lensCircleDragResizeGesture(diameter: diameter))
                    .simultaneousGesture(lensCirclePinchResizeGesture(diameter: diameter))
                    .allowsHitTesting(chrome.isVisible && !lens.lensLocked)

                if chrome.isVisible && !lens.lensLocked {
                    lensResizeHandle(diameter: diameter)
                        .offset(x: resizeHandleOffset, y: resizeHandleOffset)
                }
            }
        }
        .frame(width: diameter, height: diameter)
        .animation(.linear(duration: 0.12), value: progress)
        .animation(.easeOut(duration: 0.18), value: playback.isPlaying)
    }

    @ViewBuilder
    private func countdownView(count: Int) -> some View {
        ZStack {
            Circle()
                .fill(.black.opacity(0.55))
                .frame(width: min(lensSize.width, lensSize.height) * 0.6, height: min(lensSize.width, lensSize.height) * 0.6)

            Text("\(count)")
                .font(.system(size: min(lensSize.width, lensSize.height) * 0.45, weight: .bold, design: .rounded))
                .foregroundStyle(appearance.textColor)
                .monospacedDigit()
        }
        .frame(width: lensSize.width, height: lensSize.height)
        .transition(.opacity.combined(with: .scale))
    }

    private func registerPointerActivity() {
        chrome.register()
    }

    private func beginInlineEditing(at tapLocation: CGPoint) {
        guard library.selectedScriptID != nil else { return }

        let currentOffset = playback.currentOffset(at: Date())
        let topVisibleOffset = max(0, currentOffset - lensSize.height)
        let clampedTap = CGPoint(
            x: max(0, min(lensSize.width, tapLocation.x)),
            y: max(0, min(lensSize.height, tapLocation.y))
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

    private func circularProgress(at date: Date) -> Double {
        appearance.playbackProgress(
            in: library.renderedLines,
            lensHeight: lensSize.height,
            currentOffset: playback.currentOffset(at: date),
            resetOffset: playback.currentResetOffset
        )
    }

    private var progressStroke: StrokeStyle {
        StrokeStyle(lineWidth: 4, lineCap: .round)
    }

    private var circleHUDScale: CGFloat {
        1.1
    }

    private var resetAnchorOffset: CGFloat {
        appearance.resetAnchorOffset(in: library.renderedLines, lensHeight: lensSize.height)
    }

    private func lensResizeHandle(diameter: CGFloat) -> some View {
        ZStack {
            Circle()
                .fill(.black.opacity(0.80))
                .frame(width: 28, height: 28)
                .overlay {
                    Circle()
                        .stroke(.red.opacity(0.95), lineWidth: 2)
                }

            Image(systemName: "arrow.left.and.right")
                .font(.system(size: 12, weight: .bold))
                .foregroundStyle(.red)
                .rotationEffect(.degrees(45))
        }
        .shadow(color: .red.opacity(0.50), radius: 4, x: 0, y: 0)
        .contentShape(Rectangle())
        .padding(10)
        .help("Drag to resize the lens.")
        .gesture(lensCircleDragResizeGesture(diameter: diameter))
    }

    private func lensCircleDragResizeGesture(diameter: CGFloat) -> some Gesture {
        DragGesture(minimumDistance: 4)
            .onChanged { value in
                guard !lens.lensLocked else { return }
                let start = dragResizeStart ?? CGSize(width: diameter, height: diameter)
                dragResizeStart = start

                let center = CGPoint(x: diameter / 2, y: diameter / 2)
                let startDistance = distance(from: value.startLocation, to: center)
                let currentDistance = distance(from: value.location, to: center)
                resizeCircularLens(diameter: start.width + (currentDistance - startDistance) * 2)
                registerPointerActivity()
            }
            .onEnded { _ in
                dragResizeStart = nil
            }
    }

    private func lensCirclePinchResizeGesture(diameter: CGFloat) -> some Gesture {
        MagnificationGesture()
            .onChanged { scale in
                guard !lens.lensLocked else { return }
                let start = pinchResizeStart ?? CGSize(width: diameter, height: diameter)
                pinchResizeStart = start

                resizeCircularLens(diameter: start.width * scale)
                registerPointerActivity()
            }
            .onEnded { _ in
                pinchResizeStart = nil
            }
    }

    /// Pinch on the text body (outside the HUD ring) resizes the script font.
    /// The HUD ring uses `simultaneousGesture` on a circular hit-region, so a
    /// pinch starting inside the ring resizes the lens; a pinch on the bare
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
                if scrubStart == nil { scrubStart = playback.currentOffset(at: Date()) }
                let start = scrubStart ?? 0
                let scrubTranslation = value.translation.height * (lens.mirrorVertical ? -1 : 1)
                playback.setOffset(start - scrubTranslation)
                registerPointerActivity()
            }
            .onEnded { _ in scrubStart = nil }
    }

    private func resizeCircularLens(diameter: CGFloat) {
        let maxDiameter = min(maxLensSize.width, maxLensSize.height)
        let clampedDiameter = min(max(diameter, 220), maxDiameter)
        lens.resizeLens(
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
            LinearGradient(
                stops: fadeGradientStops(
                    topEdge: .clear,
                    topMid: .black.opacity(0.35),
                    center: .black,
                    bottomMid: .black.opacity(0.35),
                    bottomEdge: .clear
                ),
                startPoint: .top,
                endPoint: .bottom
            )
        } else {
            Rectangle().fill(.black)
        }
    }

    private var inlineEditor: some View {
        let editorWidth = inlineEditorFrameSize.width
        let editorHeight = inlineEditorFrameSize.height

        return InlineLensTextEditor(
            text: inlineScriptBinding,
            scrollOffset: $inlineEditorScrollOffset,
            fontSize: editTextFontSize,
            fontDesign: appearance.fontDesign,
            fontWeight: .regular,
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
        .overlay {
            fadeOverlay
        }
    }

    @ViewBuilder
    private var fadeOverlay: some View {
        if appearance.fadeEnabled {
            Circle()
                .fill(
                    LinearGradient(
                        stops: fadeGradientStops(
                            topEdge: fadeTintColor.opacity(fadeTintEdgeOpacity),
                            topMid: fadeTintColor.opacity(fadeTintMidOpacity),
                            center: .clear,
                            bottomMid: fadeTintColor.opacity(fadeTintMidOpacity),
                            bottomEdge: fadeTintColor.opacity(fadeTintEdgeOpacity)
                        ),
                        startPoint: .top,
                        endPoint: .bottom
                    )
                )
                .frame(width: fadeOverlayDiameter, height: fadeOverlayDiameter)
                .allowsHitTesting(false)
                .animation(.easeOut(duration: 0.12), value: appearance.fadePreviewActive)
        }
    }

    private var fadeOverlayDiameter: CGFloat {
        min(lensSize.width, lensSize.height) * circleHUDScale
    }

    private var fadeTintColor: Color {
        appearance.backgroundColor
    }

    private var fadeTintEdgeOpacity: Double {
        appearance.fadePreviewActive ? 0.55 : 0.30
    }

    private var fadeTintMidOpacity: Double {
        appearance.fadePreviewActive ? 0.28 : 0.12
    }

    private func fadeGradientStops(
        topEdge: Color,
        topMid: Color,
        center: Color,
        bottomMid: Color,
        bottomEdge: Color
    ) -> [Gradient.Stop] {
        // Each edge has a "knee" at 40% of its slider depth so the edge stays
        // strongest near the boundary, then both ends taper into the middle.
        let top = max(0, min(0.9, appearance.topFadeDepth))
        let bottom = max(0, min(0.9, appearance.bottomFadeDepth))
        let topKnee = top * 0.4
        let bottomKnee = 1 - bottom * 0.4
        let topOpaqueStop = min(top, 1 - bottom)
        let bottomStart = max(top, 1 - bottom)

        return [
            .init(color: topEdge, location: 0),
            .init(color: topMid, location: topKnee),
            .init(color: center, location: topOpaqueStop),
            .init(color: center, location: bottomStart),
            .init(color: bottomMid, location: bottomKnee),
            .init(color: bottomEdge, location: 1)
        ]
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
            width: min(600, maxLensSize.width),
            height: min(800, maxLensSize.height)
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

private struct ScriptScroller: View {
    @EnvironmentObject private var library: ScriptLibrary
    @EnvironmentObject private var appearance: Appearance
    let offset: CGFloat
    let lensSize: CGSize

    var body: some View {
        let contentWidth = max(80, lensSize.width - 48)
        let startY = lensSize.height

        ZStack(alignment: .top) {
            VStack(spacing: 0) {
                MarkdownScriptView(
                    lines: library.renderedLines,
                    contentWidth: contentWidth,
                    lensHeight: lensSize.height
                )
                    .offset(x: alignmentCompensation)
                    .opacity(library.script.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty ? 0.45 : 1)

                Color.clear
                    .frame(height: lensSize.height * 1.2)
            }
            .frame(width: lensSize.width, alignment: .top)
            .offset(y: startY - offset)
        }
        .frame(width: lensSize.width, height: lensSize.height)
        .coordinateSpace(name: "lensViewport")
        .clipped()
        .accessibilityHidden(true)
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
    let lensHeight: CGFloat

    var body: some View {
        VStack(alignment: appearance.textAlignment.horizontalAlignment, spacing: appearance.lineSpacing) {
            ForEach(lines) { line in
                lineView(line)
                    .cinematicLensPerspective(lensHeight: lensHeight)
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
            Text(line.content)
                .font(headingFont(level: level))
                .foregroundStyle(appearance.textColor)
                .multilineTextAlignment(appearance.textAlignment.textAlignment)
                .frame(width: contentWidth, alignment: appearance.textAlignment.frameAlignment)
                .fixedSize(horizontal: false, vertical: true)
        case .listItem:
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
        case .paragraph:
            Text(line.content)
                .font(appearance.promptFont)
                .foregroundStyle(appearance.textColor)
                .multilineTextAlignment(appearance.textAlignment.textAlignment)
                .frame(width: contentWidth, alignment: appearance.textAlignment.frameAlignment)
                .fixedSize(horizontal: false, vertical: true)
        case .blockquote:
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
        case .separator:
            Rectangle()
                .fill(appearance.textColor.opacity(0.4))
                .frame(width: contentWidth * 0.6, height: 1)
                .padding(.vertical, max(4, appearance.fontSize * 0.4))
                .frame(width: contentWidth, alignment: .center)
        case .cue(let seconds):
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

private extension View {
    func cinematicLensPerspective(lensHeight: CGFloat) -> some View {
        visualEffect { content, proxy in
            content
                .scaleEffect(
                    x: LensPerspective.horizontalScale(frame: proxy.frame(in: .named("lensViewport")), lensHeight: lensHeight),
                    y: LensPerspective.verticalScale(frame: proxy.frame(in: .named("lensViewport")), lensHeight: lensHeight),
                    anchor: .center
                )
                .rotation3DEffect(
                    .degrees(LensPerspective.rotation(frame: proxy.frame(in: .named("lensViewport")), lensHeight: lensHeight)),
                    axis: (x: 1, y: 0, z: 0),
                    anchor: .center,
                    perspective: 0.55
                )
                .opacity(LensPerspective.opacity(frame: proxy.frame(in: .named("lensViewport")), lensHeight: lensHeight))
        }
    }
}

private enum LensPerspective {
    static func rotation(frame: CGRect, lensHeight: CGFloat) -> Double {
        -Double(normalizedY(frame: frame, lensHeight: lensHeight) * edgeAmount(frame: frame, lensHeight: lensHeight) * 38)
    }

    static func horizontalScale(frame: CGRect, lensHeight: CGFloat) -> CGFloat {
        1 - edgeAmount(frame: frame, lensHeight: lensHeight) * 0.14
    }

    static func verticalScale(frame: CGRect, lensHeight: CGFloat) -> CGFloat {
        1 - edgeAmount(frame: frame, lensHeight: lensHeight) * 0.06
    }

    static func opacity(frame: CGRect, lensHeight: CGFloat) -> Double {
        Double(1 - edgeAmount(frame: frame, lensHeight: lensHeight) * 0.28)
    }

    private static func normalizedY(frame: CGRect, lensHeight: CGFloat) -> CGFloat {
        let centerY = max(1, lensHeight / 2)
        return (frame.midY - centerY) / centerY
    }

    private static func edgeAmount(frame: CGRect, lensHeight: CGFloat) -> CGFloat {
        let centerFlatZone: CGFloat = 0.24
        let distanceFromCenter = min(1, abs(normalizedY(frame: frame, lensHeight: lensHeight)))
        return max(0, min(1, (distanceFromCenter - centerFlatZone) / (1 - centerFlatZone)))
    }
}

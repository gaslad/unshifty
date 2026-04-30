import SwiftUI

/// Lens-edge control surface that replaces the bottom-left settings panel.
///
/// The four corners host icon clusters (mirror, lock, float, HUD) plus textual
/// readouts that expand into sliders on hover (speed, font size). The four
/// edges are draggable bands: top/bottom adjust fade depth, left scrubs
/// playback position, right adjusts speed with a live big-number readout.
///
/// Empty interior space is intentionally non-hit-testing so the viewport's
/// double-click-to-edit and HUD-ring resize gestures continue to work.
struct EdgeChromeOverlay: View {
    @EnvironmentObject private var appearance: Appearance
    @EnvironmentObject private var lens: LensSettings
    @EnvironmentObject private var playback: PlaybackEngine
    @EnvironmentObject private var chrome: ChromeVisibility
    @EnvironmentObject private var coachmarks: CoachmarksState
    @EnvironmentObject private var library: ScriptLibrary

    let lensSize: CGSize

    @State private var topFadeStart: Double?
    @State private var bottomFadeStart: Double?
    @State private var positionStart: CGFloat?
    @State private var speedStart: Double?
    @State private var hoveringBottomLeft = false
    @State private var hoveringBottomRight = false
    @State private var bandHintActive = false

    private let edgeThickness: CGFloat = 24
    private let cornerInset: CGFloat = 10

    var body: some View {
        ZStack {
            edgeBands
            corners
            if speedStart != nil {
                liveSpeedReadout
            }
        }
        .frame(width: lensSize.width, height: lensSize.height)
        .opacity(chrome.isVisible ? 1 : 0)
        .animation(.easeOut(duration: 0.22), value: chrome.isVisible)
        .allowsHitTesting(chrome.isVisible)
        .onContinuousHover { phase in
            if case .active = phase { chrome.register() }
        }
        .onChange(of: chrome.isVisible) { _, newValue in
            guard newValue else { return }
            bandHintActive = true
            Task {
                try? await Task.sleep(for: .seconds(2))
                bandHintActive = false
            }
        }
    }

    // MARK: Edge bands

    private var edgeBands: some View {
        ZStack {
            VStack(spacing: 0) {
                topFadeBand
                Spacer(minLength: 0)
                bottomFadeBand
            }

            HStack(spacing: 0) {
                positionScrubBand
                Spacer(minLength: 0)
                speedBand
            }
            .padding(.vertical, edgeThickness)
        }
    }

    private var topFadeBand: some View {
        Rectangle()
            .fill(Color.clear)
            .frame(height: edgeThickness)
            .overlay(alignment: .bottom) { horizontalHintLine }
            .contentShape(Rectangle())
            .gesture(topFadeDrag)
            .help("Drag down to widen the top fade.")
            .accessibilityLabel("Top fade depth")
    }

    private var bottomFadeBand: some View {
        Rectangle()
            .fill(Color.clear)
            .frame(height: edgeThickness)
            .overlay(alignment: .top) { horizontalHintLine }
            .contentShape(Rectangle())
            .gesture(bottomFadeDrag)
            .help("Drag up to widen the bottom fade.")
            .accessibilityLabel("Bottom fade depth")
    }

    private var positionScrubBand: some View {
        Rectangle()
            .fill(Color.clear)
            .frame(width: edgeThickness)
            .overlay(alignment: .trailing) { verticalHintLine }
            .contentShape(Rectangle())
            .gesture(positionDrag)
            .help("Drag from top to bottom to scrub the entire script.")
            .accessibilityLabel("Scrub playback position")
    }

    private var speedBand: some View {
        Rectangle()
            .fill(Color.clear)
            .frame(width: edgeThickness)
            .overlay(alignment: .leading) { verticalHintLine }
            .contentShape(Rectangle())
            .gesture(speedDrag)
            .help("Drag up to speed up. Drag down to slow down.")
            .accessibilityLabel("Playback speed")
    }

    @ViewBuilder
    private var horizontalHintLine: some View {
        if bandHintActive {
            Rectangle()
                .stroke(Color.secondary.opacity(0.40), style: StrokeStyle(lineWidth: 1, dash: [3, 4]))
                .frame(height: 1)
                .transition(.opacity)
        }
    }

    @ViewBuilder
    private var verticalHintLine: some View {
        if bandHintActive {
            Rectangle()
                .stroke(Color.secondary.opacity(0.40), style: StrokeStyle(lineWidth: 1, dash: [3, 4]))
                .frame(width: 1)
                .transition(.opacity)
        }
    }

    private var topFadeDrag: some Gesture {
        DragGesture(minimumDistance: 4, coordinateSpace: .local)
            .onChanged { value in
                guard !lens.lensLocked else { return }
                if topFadeStart == nil {
                    topFadeStart = appearance.topFadeDepth
                    if !appearance.fadeEnabled { appearance.fadeEnabled = true }
                }
                let start = topFadeStart ?? appearance.topFadeDepth
                let pixelsPerUnit = max(1, lensSize.height * 0.6)
                let next = start + Double(value.translation.height / pixelsPerUnit)
                appearance.topFadeDepth = max(0, min(0.9, next))
                chrome.register()
            }
            .onEnded { _ in topFadeStart = nil }
    }

    private var bottomFadeDrag: some Gesture {
        DragGesture(minimumDistance: 4, coordinateSpace: .local)
            .onChanged { value in
                guard !lens.lensLocked else { return }
                if bottomFadeStart == nil {
                    bottomFadeStart = appearance.bottomFadeDepth
                    if !appearance.fadeEnabled { appearance.fadeEnabled = true }
                }
                let start = bottomFadeStart ?? appearance.bottomFadeDepth
                let pixelsPerUnit = max(1, lensSize.height * 0.6)
                let next = start - Double(value.translation.height / pixelsPerUnit)
                appearance.bottomFadeDepth = max(0, min(0.9, next))
                chrome.register()
            }
            .onEnded { _ in bottomFadeStart = nil }
    }

    private var positionDrag: some Gesture {
        DragGesture(minimumDistance: 4, coordinateSpace: .local)
            .onChanged { value in
                guard !lens.lensLocked else { return }
                if positionStart == nil {
                    positionStart = playback.currentOffset(at: Date())
                }
                let start = positionStart ?? 0
                // Map the band's height to the full script length so a single
                // drag from top to bottom traverses the entire script. Without
                // this, long scripts can't be scrubbed in one gesture because
                // the cursor runs out of room.
                let totalHeight = appearance.totalContentHeight(in: library.renderedLines)
                let scale = EdgeChromeMath.positionScrubScale(
                    totalHeight: totalHeight,
                    lensHeight: lensSize.height
                )
                playback.setOffset(start + value.translation.height * scale)
                chrome.register()
            }
            .onEnded { _ in positionStart = nil }
    }

    private var speedDrag: some Gesture {
        DragGesture(minimumDistance: 4, coordinateSpace: .local)
            .onChanged { value in
                guard !lens.lensLocked else { return }
                if speedStart == nil { speedStart = playback.speed }
                let start = speedStart ?? playback.speed
                let pixelsPerUnit: CGFloat = 4
                let next = start - Double(value.translation.height / pixelsPerUnit)
                playback.setSpeed(next)
                chrome.register()
            }
            .onEnded { _ in speedStart = nil }
    }

    // MARK: Corners

    private var corners: some View {
        VStack(spacing: 0) {
            HStack(alignment: .top) {
                topLeftCluster
                Spacer(minLength: 0)
                topRightCluster
            }
            Spacer(minLength: 0)
            HStack(alignment: .bottom) {
                bottomLeftCluster
                Spacer(minLength: 0)
                if lensSize.width >= 380 {
                    transportCluster
                    Spacer(minLength: 0)
                }
                bottomRightCluster
            }
        }
        .padding(cornerInset)
    }

    private var topLeftCluster: some View {
        clusterChip {
            iconToggle(
                symbol: "arrow.left.and.right.righttriangle.left.righttriangle.right",
                isOn: lens.mirrorHorizontal,
                label: "Mirror horizontal"
            ) { lens.mirrorHorizontal.toggle() }

            iconToggle(
                symbol: "arrow.up.and.down.righttriangle.up.righttriangle.down",
                isOn: lens.mirrorVertical,
                label: "Mirror vertical"
            ) { lens.mirrorVertical.toggle() }

            iconToggle(
                symbol: lens.lensLocked ? "lock" : "lock.open",
                isOn: lens.lensLocked,
                label: "Lock lens"
            ) { lens.lensLocked.toggle() }
        }
    }

    private var topRightCluster: some View {
        clusterChip {
            iconToggle(
                symbol: "square.stack.3d.up",
                isOn: lens.overlayMode,
                label: "Float above other apps"
            ) { lens.overlayMode.toggle() }

            iconToggle(
                symbol: "circle.dotted",
                isOn: appearance.hudEnabled,
                label: "Progress circle"
            ) { appearance.hudEnabled.toggle() }

            iconToggle(
                symbol: "chart.bar.horizontal.page",
                isOn: appearance.progressBarEnabled,
                label: "Progress bar"
            ) { appearance.progressBarEnabled.toggle() }

            iconToggle(
                symbol: "questionmark.circle",
                isOn: false,
                label: "Show gesture hints"
            ) { coachmarks.show() }
        }
    }

    private var bottomLeftCluster: some View {
        HStack(spacing: 8) {
            speedReadout
            if hoveringBottomLeft {
                Slider(value: speedBinding, in: 0...220, step: 1)
                    .frame(width: 120)
                    .controlSize(.mini)
            }
        }
        .padding(.horizontal, 8)
        .padding(.vertical, 6)
        .background(.thinMaterial, in: RoundedRectangle(cornerRadius: 6, style: .continuous))
        .onHover { hovering in
            hoveringBottomLeft = hovering
            if hovering { chrome.register() }
        }
        .animation(.easeOut(duration: 0.15), value: hoveringBottomLeft)
        .help("Drag the right edge of the lens to scrub speed live.")
    }

    private var transportCluster: some View {
        clusterChip {
            iconButton(symbol: "backward.fill", label: "Back a page") {
                playback.nudge(by: -CGFloat(appearance.fontSize) * 8)
            }
            iconButton(symbol: "backward.end.fill", label: "Reset to start") {
                playback.resetScroll()
            }
            iconButton(
                symbol: playback.isPlaying ? "pause.fill" : "play.fill",
                label: playback.isPlaying ? "Pause" : "Play"
            ) {
                playback.togglePlayback()
            }
            iconButton(symbol: "forward.fill", label: "Forward a page") {
                playback.nudge(by: CGFloat(appearance.fontSize) * 8)
            }
        }
    }

    private var bottomRightCluster: some View {
        HStack(spacing: 8) {
            if hoveringBottomRight {
                Slider(value: $appearance.fontSize, in: 18...120, step: 1)
                    .frame(width: 120)
                    .controlSize(.mini)
            }
            fontSizeReadout
        }
        .padding(.horizontal, 8)
        .padding(.vertical, 6)
        .background(.thinMaterial, in: RoundedRectangle(cornerRadius: 6, style: .continuous))
        .onHover { hovering in
            hoveringBottomRight = hovering
            if hovering { chrome.register() }
        }
        .animation(.easeOut(duration: 0.15), value: hoveringBottomRight)
        .help("Pinch the script to resize the text live.")
    }

    private var speedReadout: some View {
        Text("\(Int(playback.speed)) pt/s · ~\(estimatedWPM) wpm")
            .font(.caption.monospacedDigit())
            .foregroundStyle(.secondary)
    }

    private var fontSizeReadout: some View {
        Text("\(Int(appearance.fontSize)) pt")
            .font(.caption.monospacedDigit())
            .foregroundStyle(.secondary)
    }

    @ViewBuilder
    private func clusterChip<Content: View>(@ViewBuilder _ content: () -> Content) -> some View {
        HStack(spacing: 4) {
            content()
        }
        .padding(.horizontal, 6)
        .padding(.vertical, 4)
        .background(.thinMaterial, in: RoundedRectangle(cornerRadius: 6, style: .continuous))
    }

    private func iconToggle(
        symbol: String,
        isOn: Bool,
        label: String,
        action: @escaping () -> Void
    ) -> some View {
        Button {
            action()
            chrome.register()
        } label: {
            Image(systemName: symbol)
                .symbolRenderingMode(.hierarchical)
                .foregroundStyle(isOn ? Color.accentColor : .secondary)
                .frame(width: 22, height: 22)
        }
        .buttonStyle(.plain)
        .help(label)
        .accessibilityLabel(label)
    }

    /// Action button (no on/off state). Used for the transport cluster where
    /// each tap fires an action rather than toggling state.
    private func iconButton(
        symbol: String,
        label: String,
        action: @escaping () -> Void
    ) -> some View {
        Button {
            action()
            chrome.register()
        } label: {
            Image(systemName: symbol)
                .symbolRenderingMode(.hierarchical)
                .foregroundStyle(Color.primary)
                .frame(width: 22, height: 22)
        }
        .buttonStyle(.plain)
        .help(label)
        .accessibilityLabel(label)
    }

    // MARK: Live speed readout (visible only while dragging the right edge)

    private var liveSpeedReadout: some View {
        Text("\(Int(playback.speed))")
            .font(.system(size: 80, weight: .bold, design: .rounded))
            .monospacedDigit()
            .foregroundStyle(.primary)
            .padding(24)
            .background(.thinMaterial, in: RoundedRectangle(cornerRadius: 16, style: .continuous))
            .allowsHitTesting(false)
            .transition(.opacity)
    }

    // MARK: Bindings + helpers

    private var speedBinding: Binding<Double> {
        Binding(
            get: { playback.speed },
            set: { playback.setSpeed($0) }
        )
    }

    private var estimatedWPM: Int {
        let avgWordWidth = 5.5 * 0.55 * appearance.fontSize
        let lineHeight = 1.2 * appearance.fontSize
        let contentWidth = max(80, lens.lensWidth - 48)
        guard avgWordWidth > 0, lineHeight > 0 else { return 0 }
        let wordsPerLine = contentWidth / avgWordWidth
        let linesPerMinute = playback.speed * 60 / lineHeight
        return Int(wordsPerLine * linesPerMinute)
    }
}

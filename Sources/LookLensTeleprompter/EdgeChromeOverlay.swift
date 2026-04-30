import SwiftUI

/// Lens-edge control surface that keeps its controls orbiting just outside the
/// reading circle so the text area stays clear even as the lens shrinks.
///
/// The outer ring hosts floating icon controls plus textual readouts that
/// expand into sliders on hover (speed, font size). The four edges are
/// draggable bands: top/bottom adjust fade depth, left scrubs playback
/// position, right adjusts speed with a live big-number readout.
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
    @State private var bandHintActive = false

    private let edgeThickness: CGFloat = 24
    private let orbitalButtonDiameter: CGFloat = 30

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
                appearance.fadePreviewActive = true
                let start = topFadeStart ?? appearance.topFadeDepth
                let pixelsPerUnit = max(1, lensSize.height * 0.6)
                let next = start + Double(value.translation.height / pixelsPerUnit)
                appearance.topFadeDepth = max(0, min(0.9, next))
                chrome.register()
            }
            .onEnded { _ in
                topFadeStart = nil
                appearance.fadePreviewActive = false
            }
    }

    private var bottomFadeDrag: some Gesture {
        DragGesture(minimumDistance: 4, coordinateSpace: .local)
            .onChanged { value in
                guard !lens.lensLocked else { return }
                if bottomFadeStart == nil {
                    bottomFadeStart = appearance.bottomFadeDepth
                    if !appearance.fadeEnabled { appearance.fadeEnabled = true }
                }
                appearance.fadePreviewActive = true
                let start = bottomFadeStart ?? appearance.bottomFadeDepth
                let pixelsPerUnit = max(1, lensSize.height * 0.6)
                let next = start - Double(value.translation.height / pixelsPerUnit)
                appearance.bottomFadeDepth = max(0, min(0.9, next))
                chrome.register()
            }
            .onEnded { _ in
                bottomFadeStart = nil
                appearance.fadePreviewActive = false
            }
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
        ZStack {
            ForEach(topOrbitalButtons) { button in
                orbitalButton(button)
            }

            bottomControlStack
                .position(bottomControlStackPosition)
        }
    }

    private var bottomControlStack: some View {
        VStack(spacing: 10) {
            HStack(spacing: 14) {
                speedCluster
                fontSizeCluster
            }

            HStack(spacing: 14) {
                transportChipButton(symbol: "backward.fill", label: "Back a page") {
                    playback.nudge(by: -CGFloat(appearance.fontSize) * 8)
                }
                transportChipButton(symbol: "backward.end.fill", label: "Reset to start") {
                    playback.resetScroll()
                }
                transportChipButton(
                    symbol: playback.isPlaying ? "pause.fill" : "play.fill",
                    label: playback.isPlaying ? "Pause" : "Play",
                    accent: playback.isPlaying
                ) {
                    playback.togglePlayback()
                }
                transportChipButton(symbol: "forward.fill", label: "Forward a page") {
                    playback.nudge(by: CGFloat(appearance.fontSize) * 8)
                }
            }
            .padding(.horizontal, 10)
            .padding(.vertical, 8)
            .background(.thinMaterial, in: RoundedRectangle(cornerRadius: 10, style: .continuous))
        }
    }

    private var speedCluster: some View {
        HStack(spacing: 8) {
            chipButton(symbol: "tortoise.fill", label: "Decrease speed") {
                adjustSpeed(by: -5)
            }
            speedReadout
            chipButton(symbol: "hare.fill", label: "Increase speed") {
                adjustSpeed(by: 5)
            }
        }
        .padding(.horizontal, 8)
        .padding(.vertical, 6)
        .background(.thinMaterial, in: RoundedRectangle(cornerRadius: 6, style: .continuous))
        .help("Use the turtle and rabbit buttons to adjust speed. You can still drag the right edge for live scrubbing.")
    }

    private var fontSizeCluster: some View {
        HStack(spacing: 8) {
            chipButton(symbol: "textformat.size.smaller", label: "Decrease font size") {
                adjustFontSize(by: -2)
            }
            fontSizeReadout
            chipButton(symbol: "textformat.size.larger", label: "Increase font size") {
                adjustFontSize(by: 2)
            }
        }
        .padding(.horizontal, 8)
        .padding(.vertical, 6)
        .background(.thinMaterial, in: RoundedRectangle(cornerRadius: 6, style: .continuous))
        .help("Use the size buttons to adjust the font. You can still pinch the script to resize it live.")
    }

    private var speedReadout: some View {
        Text("\(estimatedWPM) WPM")
            .font(.caption.monospacedDigit())
            .foregroundStyle(.secondary)
    }

    private var fontSizeReadout: some View {
        Text("\(Int(appearance.fontSize)) pt")
            .font(.caption.monospacedDigit())
            .foregroundStyle(.secondary)
    }

    private func orbitalButton(_ button: OrbitalButton) -> some View {
        Button {
            button.action()
            chrome.register()
        } label: {
            Image(systemName: button.symbol())
                .symbolRenderingMode(.hierarchical)
                .foregroundStyle(button.color())
                .frame(width: 22, height: 22)
                .padding(4)
                .background(.thinMaterial, in: Circle())
        }
        .buttonStyle(.plain)
        .help(button.label)
        .accessibilityLabel(button.label)
        .position(orbitalPosition(for: button.angle))
    }

    private func chipButton(symbol: String, label: String, action: @escaping () -> Void) -> some View {
        Button {
            action()
            chrome.register()
        } label: {
            Image(systemName: symbol)
                .symbolRenderingMode(.hierarchical)
                .foregroundStyle(.primary)
                .frame(width: 18, height: 18)
        }
        .buttonStyle(.plain)
        .help(label)
        .accessibilityLabel(label)
    }

    private func transportChipButton(
        symbol: String,
        label: String,
        accent: Bool = false,
        action: @escaping () -> Void
    ) -> some View {
        Button {
            action()
            chrome.register()
        } label: {
            Image(systemName: symbol)
                .symbolRenderingMode(.hierarchical)
                .foregroundStyle(accent ? Color.accentColor : .primary)
                .frame(width: 20, height: 20)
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

    private func adjustSpeed(by delta: Double) {
        playback.setSpeed(playback.speed + delta)
    }

    private func adjustFontSize(by delta: Double) {
        let next = max(18, min(120, appearance.fontSize + delta))
        appearance.fontSize = next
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

    private var topOrbitalButtons: [OrbitalButton] {
        [
            OrbitalButton(
                angle: -150,
                symbol: { "arrow.left.and.right.righttriangle.left.righttriangle.right" },
                color: { lens.mirrorHorizontal ? .accentColor : .secondary },
                label: "Mirror horizontal",
                action: { lens.mirrorHorizontal.toggle() }
            ),
            OrbitalButton(
                angle: -124,
                symbol: { "arrow.up.and.down.righttriangle.up.righttriangle.down" },
                color: { lens.mirrorVertical ? .accentColor : .secondary },
                label: "Mirror vertical",
                action: { lens.mirrorVertical.toggle() }
            ),
            OrbitalButton(
                angle: -98,
                symbol: { lens.lensLocked ? "lock" : "lock.open" },
                color: { lens.lensLocked ? .accentColor : .secondary },
                label: "Lock lens",
                action: { lens.lensLocked.toggle() }
            ),
            OrbitalButton(
                angle: -72,
                symbol: { "square.stack.3d.up" },
                color: { lens.overlayMode ? .accentColor : .secondary },
                label: "Float above other apps",
                action: { lens.overlayMode.toggle() }
            ),
            OrbitalButton(
                angle: -46,
                symbol: { "circle.dotted" },
                color: { appearance.hudEnabled ? .accentColor : .secondary },
                label: "Progress circle",
                action: { appearance.hudEnabled.toggle() }
            ),
            OrbitalButton(
                angle: -20,
                symbol: { "chart.bar.horizontal.page" },
                color: { appearance.progressBarEnabled ? .accentColor : .secondary },
                label: "Progress bar",
                action: { appearance.progressBarEnabled.toggle() }
            ),
            OrbitalButton(
                angle: 6,
                symbol: { "questionmark.circle" },
                color: { .secondary },
                label: "Show gesture hints",
                action: { coachmarks.show() }
            )
        ]
    }

    private func orbitalPosition(for angle: Double) -> CGPoint {
        let radians = angle * .pi / 180
        let radius = orbitRadius(for: angle)
        return CGPoint(
            x: (lensSize.width / 2) + cos(radians) * radius,
            y: (lensSize.height / 2) + sin(radians) * radius
        )
    }

    private func orbitRadius(for angle: Double) -> CGFloat {
        let radians = angle * .pi / 180
        let sideWeight = max(0, abs(cos(radians)) - 0.35) / 0.65
        let bottomWeight = max(0, sin(radians))
        let circleRadius = min(lensSize.width, lensSize.height) * 0.55
        let basePadding = max(26, 60 - min(lensSize.width, lensSize.height) * 0.06)

        return circleRadius
            + (orbitalButtonDiameter / 2)
            + basePadding
            + sideWeight * 16
            + bottomWeight * 20
    }

    private var bottomControlStackPosition: CGPoint {
        let circleRadius = min(lensSize.width, lensSize.height) * 0.55
        let verticalOffset = circleRadius + readoutBottomPadding

        return CGPoint(
            x: lensSize.width / 2,
            y: (lensSize.height / 2) + verticalOffset
        )
    }

    private var readoutBottomPadding: CGFloat {
        max(28, 56 - min(lensSize.width, lensSize.height) * 0.05)
    }
}

private extension EdgeChromeOverlay {
    struct OrbitalButton: Identifiable {
        let id = UUID()
        let angle: Double
        let symbol: () -> String
        let color: () -> Color
        let label: String
        let action: () -> Void
    }
}

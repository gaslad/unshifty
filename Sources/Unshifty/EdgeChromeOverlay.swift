import SwiftUI

/// Anchor-edge control surface in the "Night · On-air" style: every control is a
/// round tactile keycap. Utility buttons use the matte tone (black cap, red
/// icon); the play/pause hero uses the ember tone with a red glow when active.
///
/// Empty interior space is intentionally non-hit-testing so the viewport's
/// double-click-to-edit and HUD-ring resize gestures continue to work.
struct EdgeChromeOverlay: View {
    @EnvironmentObject private var appearance: Appearance
    @EnvironmentObject private var anchor: AnchorSettings
    @EnvironmentObject private var playback: PlaybackEngine
    @EnvironmentObject private var chrome: ChromeVisibility
    @EnvironmentObject private var library: ScriptLibrary
    @EnvironmentObject private var themeManager: ThemeManager
    @Environment(\.theme) private var theme

    let anchorSize: CGSize

    @State private var positionStart: CGFloat?
    @State private var liveReadoutDeadline: Date?
    @State private var showSpeedSlider = false
    @State private var showFontSlider = false
    @State private var showOpacitySlider = false
    @State private var showFontSizeInput = false

    private let edgeThickness: CGFloat = 24
    private let orbitalDiameter: CGFloat = 48
    /// HIG floors hit-targets at 44; the design handoff suggested 40 for demoted
    /// utilities, but 44 is the accessibility-correct minimum.
    private let demotedOrbitalDiameter: CGFloat = 44
    private let ringMenuGap: CGFloat = 12

    var body: some View {
        ZStack {
            positionScrubBand
            corners
            if let deadline = liveReadoutDeadline, Date() < deadline {
                liveAnchorReadout
            }
        }
        .frame(width: anchorSize.width, height: anchorSize.height)
        .opacity(chrome.isVisible ? 1 : 0)
        .animation(.easeOut(duration: 0.22), value: chrome.isVisible)
        .allowsHitTesting(chrome.isVisible)
        .onContinuousHover { phase in
            if case .active = phase { chrome.register() }
        }
        .task(id: liveReadoutDeadline) {
            guard liveReadoutDeadline != nil else { return }
            try? await Task.sleep(for: .seconds(0.6))
            liveReadoutDeadline = nil
        }
    }

    private var positionScrubBand: some View {
        HStack(spacing: 0) {
            Rectangle()
                .fill(Color.clear)
                .frame(width: edgeThickness)
                .contentShape(Rectangle())
                .gesture(positionDrag)
                .help("Drag from top to bottom to scrub the entire script.")
                .accessibilityLabel("Scrub playback position")
            Spacer(minLength: 0)
        }
        .padding(.vertical, edgeThickness)
    }

    private var positionDrag: some Gesture {
        DragGesture(minimumDistance: 4, coordinateSpace: .local)
            .onChanged { value in
                guard !anchor.anchorLocked else { return }
                if positionStart == nil {
                    positionStart = playback.currentOffset(at: Date())
                }
                let start = positionStart ?? 0
                let totalHeight = appearance.wrappedContentHeight(
                    in: library.renderedLines,
                    contentWidth: max(80, anchorSize.width - 48)
                )
                let scale = EdgeChromeMath.positionScrubScale(
                    totalHeight: totalHeight,
                    anchorHeight: anchorSize.height
                )
                playback.setOffset(start + value.translation.height * scale)
                chrome.register()
            }
            .onEnded { _ in positionStart = nil }
    }

    // MARK: - Corners

    private var corners: some View {
        ZStack {
            // ⌒-shape: all buttons in the bottom hemisphere only.
            // Symmetric arc: demoted pair at ±20°, main pairs at ±45°, transport at 90°.
            // This places Lock/Float at the same y, Speed/Font at the same y — three
            // clean horizontal rows with ~33pt breathing room between each.

            // Far-left utility — theme cycler (demoted, ~y=center)
            themeButton.position(orbitalPosition(for: 180))

            // Far-right utility — background opacity cycler (demoted, ~y=center)
            opacityButton.position(orbitalPosition(for: 0))

            // Lower-left flanking — lock (demoted, ~y=183 relative to frame)
            lockButton.position(orbitalPosition(for: 160))

            // Lower-right flanking — float (demoted, ~y=183)
            floatButton.position(orbitalPosition(for: 20))

            // Lower-left — speed tortoise/rabbit pair (~y=262)
            speedPairButton.position(orbitalPosition(for: 135))

            // Lower-right — font segmented pair (~y=262)
            fontPairButton.position(orbitalPosition(for: 45))

            // Bottom — transport cluster with ember play hero (~y=294)
            transportCluster.position(bottomControlStackPosition)
        }
    }

    // MARK: - Bottom-arc utility buttons (demoted)

    /// Theme cycler — taps step through `Theme.allPresets` in display order
    /// (3 dark, then 3 light). Faster than opening Preferences (Cmd+,) when the
    /// user just wants to compare looks.
    private var themeButton: some View {
        KeycapBtn(
            symbol: "paintpalette",
            variant: .round,
            size: demotedOrbitalDiameter,
            demoted: true,
            iconTint: theme.textOnInk,
            glowTint: theme.primary
        ) {
            cycleTheme()
            chrome.register()
        }
        .overlay {
            RightClickActionView {
                AppWindowActions.openSettings()
                chrome.register()
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity)
        }
        .help("Cycle theme — \(theme.displayName). Right-click to open Settings.")
        .accessibilityLabel("Cycle theme. Current: \(theme.displayName)")
    }

    private var opacityButton: some View {
        KeycapBtn(
            symbol: "circle.lefthalf.filled",
            variant: .round,
            size: demotedOrbitalDiameter,
            demoted: true,
            iconTint: theme.textOnInk,
            glowTint: theme.primary
        ) {
            cycleBackgroundOpacity()
            chrome.register()
        }
        .overlay {
            RightClickPopoverView(
                isPresented: $showOpacitySlider,
                horizontalGap: ringMenuGap,
                preferredSize: CGSize(width: 214, height: 136)
            ) {
                ThemedControlPopover {
                    KeycapSliderPopover(
                        value: Binding(
                            get: { appearance.backgroundOpacity },
                            set: { appearance.backgroundOpacity = max(0.2, min(1.0, $0)) }
                        ),
                        range: 0.2...1.0,
                        step: 0.01,
                        displayLabel: { "\(Int(($0 * 100).rounded()))%" },
                        lowLabel: "more transparent",
                        highLabel: "solid",
                        onActivity: { chrome.register() }
                    )
                }
                .environment(\.theme, theme)
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity)
        }
        .help("Cycle background opacity — \(opacityPercentLabel)")
        .accessibilityLabel("Cycle background opacity. Current: \(opacityPercentLabel)")
    }

    private func cycleTheme() {
        let order = Theme.allPresets.map(\.id)
        guard let i = order.firstIndex(of: themeManager.preset) else {
            themeManager.preset = order.first ?? .toxicDark
            return
        }
        themeManager.preset = order[(i + 1) % order.count]
    }

    private var opacityPercentLabel: String {
        "\(Int((appearance.backgroundOpacity * 100).rounded()))%"
    }

    /// Steps opacity in 10% increments with a 20% floor to keep text readable
    /// against bright desktop backgrounds.
    private func cycleBackgroundOpacity() {
        let minimum: Double = 0.2
        let currentTenths = Int((appearance.backgroundOpacity * 10).rounded())
        let next = Double(currentTenths - 1) / 10
        appearance.backgroundOpacity = next < minimum ? 1.0 : max(minimum, next)
    }

    private var lockButton: some View {
        KeycapBtn(
            symbol: anchor.anchorLocked ? "lock" : "lock.open",
            variant: .round,
            size: demotedOrbitalDiameter,
            isActive: anchor.anchorLocked,
            demoted: true,
            iconTint: theme.textOnInk,
            glowTint: theme.primary
        ) {
            anchor.anchorLocked.toggle()
            chrome.register()
        }
        .help("Lock Anchor")
        .accessibilityLabel(anchor.anchorLocked ? "Unlock anchor" : "Lock anchor")
    }

    private var floatButton: some View {
        KeycapBtn(
            symbol: "square.stack.3d.up",
            variant: .round,
            size: demotedOrbitalDiameter,
            isActive: anchor.overlayMode,
            demoted: true,
            iconTint: theme.textOnInk,
            glowTint: theme.primary
        ) {
            anchor.overlayMode.toggle()
            chrome.register()
        }
        .help("Float above other apps")
        .accessibilityLabel("Float above other apps")
    }

    // MARK: - Speed tortoise/rabbit pair

    /// Tap = ±11 WPM (5% of the 0–220 range). Long-press = slider popover.
    private var speedPairButton: some View {
        KeycapSegmentedPair(
            size: orbitalDiameter,
            leftSymbol: "tortoise",
            rightSymbol: "hare",
            leftLabel: "Decrease speed",
            rightLabel: "Increase speed",
            leftAction: { adjustSpeed(by: -11); chrome.register() },
            rightAction: { adjustSpeed(by: 11); chrome.register() },
            leftLongPress: { openSpeedSlider() },
            rightLongPress: { openSpeedSlider() },
            iconTint: theme.textOnInk
        )
        .popover(isPresented: $showSpeedSlider) {
            KeycapSliderPopover(
                value: Binding(
                    get: { playback.speed },
                    set: { playback.setSpeed($0) }
                ),
                range: 0...220,
                step: 1,
                displayLabel: { "\(Int(($0 / 220 * 100).rounded()))%" },
                lowLabel: "slow",
                highLabel: "fast",
                onActivity: { chrome.register() }
            )
        }
    }

    private func openSpeedSlider() {
        showSpeedSlider = true
        chrome.register()
    }

    private func adjustSpeed(by delta: Double) {
        playback.setSpeed(max(0, min(220, playback.speed + delta)))
    }

    private var fontPairButton: some View {
        KeycapSegmentedPair(
            size: orbitalDiameter,
            leftSymbol: "textformat.size.smaller",
            rightSymbol: "textformat.size.larger",
            leftLabel: "Decrease font size",
            rightLabel: "Increase font size",
            leftAction: { adjustFontSize(by: -2) },
            rightAction: { adjustFontSize(by: 2) },
            leftLongPress: { openFontSlider() },
            rightLongPress: { openFontSlider() },
            iconTint: theme.textOnInk
        )
        .popover(isPresented: $showFontSlider) {
            KeycapSliderPopover(
                value: Binding(
                    get: { appearance.fontSize },
                    set: { appearance.fontSize = max(18, min(120, $0)) }
                ),
                range: 18...120,
                step: 1,
                displayLabel: { "\(Int($0.rounded()))pt" },
                lowLabel: "small",
                highLabel: "large",
                onActivity: { chrome.register() }
            )
        }
        .overlay {
            RightClickPopoverView(
                isPresented: $showFontSizeInput,
                horizontalGap: ringMenuGap,
                preferredSize: CGSize(width: 194, height: 124)
            ) {
                ThemedControlPopover {
                    FontSizeInputPopover(
                        fontSize: Binding(
                            get: { appearance.fontSize },
                            set: {
                                appearance.fontSize = max(18, min(120, $0))
                                liveReadoutDeadline = Date().addingTimeInterval(0.6)
                                chrome.register()
                            }
                        )
                    )
                }
                .environment(\.theme, theme)
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity)
        }
    }

    private func openFontSlider() {
        showFontSlider = true
        chrome.register()
    }

    // MARK: - Transport cluster

    private var transportCluster: some View {
        HStack(spacing: 18) {
            KeycapBtn(
                symbol: "arrow.uturn.backward",
                variant: .round,
                size: 57,
                iconTint: theme.textOnInk,
                glowTint: theme.primary
            ) {
                playback.resetScroll(armsCountdown: true)
                chrome.register()
            }
            .help("Reset to start")
            .accessibilityLabel("Reset to start")

            KeycapBtn(
                symbol: playback.isPlaying ? "pause.fill" : "play.fill",
                tone: .ember,
                variant: .round,
                size: 84,
                isActive: playback.isPlaying
            ) {
                playback.togglePlayback()
                chrome.register()
            }
            .help(playback.isPlaying ? "Pause" : "Play")
            .accessibilityLabel(playback.isPlaying ? "Pause" : "Play")
        }
    }

    // MARK: - Live readout

    /// Brief font-size confirmation that flashes in the anchor center after a
    /// font ± tap. Speed has its own popover and doesn't need this.
    private var liveAnchorReadout: some View {
        VStack(spacing: 0) {
            Text("\(Int(appearance.fontSize))")
                .font(.system(size: 80, weight: .bold, design: .rounded))
                .monospacedDigit()
            Text("pt")
                .font(.system(size: 18, weight: .semibold, design: .rounded))
                .foregroundStyle(.secondary)
        }
        .foregroundStyle(.primary)
        .padding(24)
        .background(.thinMaterial, in: RoundedRectangle(cornerRadius: 16, style: .continuous))
        .allowsHitTesting(false)
        .transition(.opacity)
    }

    // MARK: - Helpers

    private func adjustFontSize(by delta: Double) {
        let next = max(18, min(120, appearance.fontSize + delta))
        appearance.fontSize = next
        liveReadoutDeadline = Date().addingTimeInterval(0.6)
        chrome.register()
    }

    private func orbitalPosition(for angle: Double) -> CGPoint {
        let radians = angle * .pi / 180
        let radius = orbitRadius(for: angle)
        return CGPoint(
            x: (anchorSize.width / 2) + cos(radians) * radius,
            y: (anchorSize.height / 2) + sin(radians) * radius
        )
    }

    private func orbitRadius(for angle: Double) -> CGFloat {
        let radians = angle * .pi / 180
        let sideWeight = max(0, abs(cos(radians)) - 0.35) / 0.65
        let bottomWeight = max(0, sin(radians))
        let circleRadius = min(anchorSize.width, anchorSize.height) * 0.55
        let basePadding = max(26, 60 - min(anchorSize.width, anchorSize.height) * 0.06)

        return circleRadius
            + (orbitalDiameter / 2)
            + basePadding
            + sideWeight * 16
            + bottomWeight * 20
    }

    private var bottomControlStackPosition: CGPoint {
        let circleRadius = min(anchorSize.width, anchorSize.height) * 0.55
        let verticalOffset = circleRadius + readoutBottomPadding

        return CGPoint(
            x: anchorSize.width / 2,
            y: (anchorSize.height / 2) + verticalOffset
        )
    }

    private var readoutBottomPadding: CGFloat {
        max(46, 74 - min(anchorSize.width, anchorSize.height) * 0.05)
    }
}

private struct ThemedControlPopover<Content: View>: View {
    @Environment(\.theme) private var theme
    @ViewBuilder var content: () -> Content

    var body: some View {
        content()
            .tint(theme.primary)
            .foregroundStyle(theme.textOnPaper)
            .background(
                RoundedRectangle(cornerRadius: 8, style: .continuous)
                    .fill(theme.paper)
            )
            .overlay {
                RoundedRectangle(cornerRadius: 8, style: .continuous)
                    .stroke(theme.borderStrong, lineWidth: 1)
            }
    }
}

private struct FontSizeInputPopover: View {
    @Binding var fontSize: Double
    @State private var draft: String = ""
    @FocusState private var isFocused: Bool

    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            Text("Font size")
                .font(.system(size: 12, weight: .semibold))
                .foregroundStyle(.secondary)

            HStack(spacing: 8) {
                TextField("42", text: $draft)
                    .textFieldStyle(.roundedBorder)
                    .frame(width: 72)
                    .monospacedDigit()
                    .focused($isFocused)
                    .onSubmit { commitDraft() }

                Text("pt")
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }

            Stepper("Adjust font size", value: $fontSize, in: 18...120, step: 1)
                .labelsHidden()
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 12)
        .frame(width: 170, alignment: .leading)
        .onAppear {
            draft = "\(Int(fontSize.rounded()))"
            DispatchQueue.main.async { isFocused = true }
        }
        .onChange(of: fontSize) { _, newValue in
            let rounded = "\(Int(newValue.rounded()))"
            if draft != rounded {
                draft = rounded
            }
        }
        .onChange(of: draft) {
            applyDraftIfComplete()
        }
    }

    private func commitDraft() {
        let digits = draft.filter { $0.isNumber }
        guard !digits.isEmpty, let value = Double(digits) else { return }
        let clamped = max(18, min(120, value))
        if abs(fontSize - clamped) > 0.001 {
            fontSize = clamped
        }
        let normalized = "\(Int(clamped.rounded()))"
        if draft != normalized {
            draft = normalized
        }
    }

    private func applyDraftIfComplete() {
        let digits = draft.filter { $0.isNumber }
        guard let value = Double(digits), (18...120).contains(value) else { return }
        if abs(fontSize - value) > 0.001 {
            fontSize = value
        }
    }
}

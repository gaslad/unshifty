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
    @EnvironmentObject private var coachmarks: CoachmarksState
    @EnvironmentObject private var library: ScriptLibrary

    let anchorSize: CGSize

    @State private var positionStart: CGFloat?
    @State private var liveReadoutDeadline: Date?
    @State private var liveReadoutKind: LiveReadoutKind = .speed
    @State private var showSpeedSlider = false

    private enum LiveReadoutKind { case speed, font }

    private let edgeThickness: CGFloat = 24
    private let orbitalDiameter: CGFloat = 48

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
            // Top arc — utility orbitals (evenly spaced across upper half)
            mirrorHButton.position(orbitalPosition(for: -150))
            mirrorVButton.position(orbitalPosition(for: -120))
            lockButton.position(orbitalPosition(for: -90))
            floatButton.position(orbitalPosition(for: -60))
            hintsButton.position(orbitalPosition(for: -30))

            // Lower-left — speed
            speedButton.position(orbitalPosition(for: 150))

            // Lower-right — font rockers, sized so plus reads as a fine adjustment
            fontMinusButton.position(orbitalPosition(for: 32))
            fontPlusButton.position(orbitalPosition(for: 52))

            // Bottom — transport cluster with ember play hero
            transportCluster.position(bottomControlStackPosition)
        }
    }

    // MARK: - Top orbitals

    private var mirrorHButton: some View {
        KeycapBtn(
            symbol: "arrow.left.and.right.righttriangle.left.righttriangle.right",
            variant: .round,
            size: orbitalDiameter,
            isActive: anchor.mirrorHorizontal
        ) {
            anchor.mirrorHorizontal.toggle()
            chrome.register()
        }
        .help("Mirror horizontal")
    }

    private var mirrorVButton: some View {
        KeycapBtn(
            symbol: "arrow.up.and.down.righttriangle.up.righttriangle.down",
            variant: .round,
            size: orbitalDiameter,
            isActive: anchor.mirrorVertical
        ) {
            anchor.mirrorVertical.toggle()
            chrome.register()
        }
        .help("Mirror vertical")
    }

    private var lockButton: some View {
        KeycapBtn(
            symbol: anchor.anchorLocked ? "lock" : "lock.open",
            variant: .round,
            size: orbitalDiameter,
            isActive: anchor.anchorLocked
        ) {
            anchor.anchorLocked.toggle()
            chrome.register()
        }
        .help("Lock Anchor")
    }

    private var floatButton: some View {
        KeycapBtn(
            symbol: "square.stack.3d.up",
            variant: .round,
            size: orbitalDiameter,
            isActive: anchor.overlayMode
        ) {
            anchor.overlayMode.toggle()
            chrome.register()
        }
        .help("Float above other apps")
    }

    private var hintsButton: some View {
        KeycapBtn(
            symbol: "questionmark.circle",
            variant: .round,
            size: orbitalDiameter,
            isActive: coachmarks.visible
        ) {
            coachmarks.show()
            chrome.register()
        }
        .help("Show gesture hints")
    }

    // MARK: - Right side

    private var speedButton: some View {
        KeycapBtn(
            symbol: "gauge.with.dots.needle.50percent",
            variant: .round,
            size: orbitalDiameter + 6,
            isActive: showSpeedSlider,
            onLongPress: {
                showSpeedSlider = true
                chrome.register()
            },
            action: {
                flashReadout(.speed)
                chrome.register()
            }
        )
        .help("Speed (\(Int((playback.speed / 220 * 100).rounded()))%) — hold to adjust")
        .popover(isPresented: $showSpeedSlider) {
            SpeedSliderPopover(
                speed: Binding(
                    get: { playback.speed },
                    set: { playback.setSpeed($0) }
                ),
                maxSpeed: 220,
                onActivity: {
                    flashReadout(.speed)
                    chrome.register()
                }
            )
        }
    }

    private var fontMinusButton: some View {
        KeycapBtn(
            symbol: "textformat.size.smaller",
            variant: .round,
            size: orbitalDiameter
        ) {
            adjustFontSize(by: -2)
        }
        .help("Decrease font size")
    }

    private var fontPlusButton: some View {
        KeycapBtn(
            symbol: "textformat.size.larger",
            variant: .round,
            size: orbitalDiameter * 0.7
        ) {
            adjustFontSize(by: 2)
        }
        .help("Increase font size")
    }

    // MARK: - Transport cluster

    private var transportCluster: some View {
        HStack(spacing: 18) {
            KeycapBtn(symbol: "arrow.uturn.backward", variant: .round, size: 57) {
                playback.resetScroll(armsCountdown: true)
                chrome.register()
            }
            .help("Reset to start")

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
        }
    }

    // MARK: - Live readout

    private var liveAnchorReadout: some View {
        let value: Int
        let unit: String
        switch liveReadoutKind {
        case .speed:
            value = Int((playback.speed / 220 * 100).rounded())
            unit = "%"
        case .font:
            value = Int(appearance.fontSize)
            unit = "pt"
        }
        return VStack(spacing: 0) {
            Text("\(value)")
                .font(.system(size: 80, weight: .bold, design: .rounded))
                .monospacedDigit()
            Text(unit)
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
        flashReadout(.font)
    }

    private func flashReadout(_ kind: LiveReadoutKind) {
        liveReadoutKind = kind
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

// MARK: - Speed slider popover

private struct SpeedSliderPopover: View {
    @Binding var speed: Double
    let maxSpeed: Double
    let onActivity: () -> Void

    private var percent: Double {
        (speed / maxSpeed * 100).clamped(to: 0...100)
    }

    var body: some View {
        VStack(spacing: 10) {
            Text("\(Int(percent.rounded()))%")
                .font(.system(size: 32, weight: .bold, design: .rounded))
                .monospacedDigit()
                .foregroundStyle(.primary)
                .frame(minWidth: 72)

            Slider(
                value: Binding(
                    get: { percent },
                    set: {
                        speed = ($0 / 100 * maxSpeed).clamped(to: 0...maxSpeed)
                        onActivity()
                    }
                ),
                in: 0...100,
                step: 1
            )
            .frame(width: 150)

            HStack {
                Text("slow").font(.caption2).foregroundStyle(.tertiary)
                Spacer()
                Text("fast").font(.caption2).foregroundStyle(.tertiary)
            }
            .frame(width: 150)
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 12)
    }
}

private extension Double {
    func clamped(to range: ClosedRange<Double>) -> Double {
        max(range.lowerBound, min(range.upperBound, self))
    }
}

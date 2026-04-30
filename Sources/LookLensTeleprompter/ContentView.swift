import SwiftUI
import UniformTypeIdentifiers

struct ContentView: View {
    @EnvironmentObject private var appearance: Appearance
    @EnvironmentObject private var lens: LensSettings
    @EnvironmentObject private var library: ScriptLibrary
    @EnvironmentObject private var playback: PlaybackEngine
    @EnvironmentObject private var chrome: ChromeVisibility
    @EnvironmentObject private var coachmarks: CoachmarksState

    var body: some View {
        GeometryReader { proxy in
            let lensLimits = LensLimits.availableSize(in: proxy.size)
            let lensSize = CGSize(
                width: min(max(lens.lensWidth, 220), lensLimits.width),
                height: min(max(lens.lensHeight, 100), lensLimits.height)
            )

            ZStack {
                appearance.backgroundColor
                    .opacity(appearance.backgroundOpacity)
                    .ignoresSafeArea()

                TeleprompterViewport(
                    lensSize: lensSize,
                    maxLensSize: CGSize(width: lensLimits.width, height: lensLimits.height)
                )
                .position(x: proxy.size.width / 2, y: proxy.size.height / 2)

                if !library.isInlineEditing {
                    EdgeChromeOverlay(lensSize: lensSize)
                        .frame(width: lensSize.width, height: lensSize.height)
                        .position(x: proxy.size.width / 2, y: proxy.size.height / 2)
                }

                if library.isInlineEditing {
                    VStack {
                        Text(library.scriptTitle.isEmpty ? "Untitled Script" : library.scriptTitle)
                            .font(.system(size: appearance.fontSize, weight: .bold, design: appearance.fontDesign.design))
                            .foregroundStyle(appearance.textColor)
                            .lineLimit(1)
                            .padding(.horizontal, 24)
                            .padding(.top, 18)

                        Spacer()
                    }
                }

                if appearance.progressBarEnabled && playback.isPlaying && !library.isInlineEditing {
                    VStack {
                        Spacer()

                        TimelineView(.animation) { context in
                            bottomProgressBar(
                                progress: appearance.playbackProgress(
                                    in: library.renderedLines,
                                    lensHeight: lensSize.height,
                                    currentOffset: playback.currentOffset(at: context.date),
                                    resetOffset: playback.currentResetOffset
                                ),
                                width: lensSize.width
                            )
                        }
                        .padding(.bottom, 24)
                    }
                    .allowsHitTesting(false)
                }

                if coachmarks.visible {
                    FirstRunCoachmarks()
                }
            }
            .animation(.easeOut(duration: 0.22), value: coachmarks.visible)
            .background(
                KeyboardEventMonitor { event in
                    handleKeyEvent(event)
                }
            )
            .background(
                ScrollWheelMonitor { event in
                    handleScrollEvent(event)
                }
            )
            .onDrop(of: [.fileURL], isTargeted: nil) { providers in
                handleDrop(providers: providers)
            }
        }
    }

    /// Fallback handler for keys SwiftUI's `keyboardShortcut` misses on macOS.
    /// We currently catch unmodified Space (toggle play/pause); other shortcuts
    /// still come from `TeleprompterCommands` so they show in the menu bar.
    private func handleKeyEvent(_ event: NSEvent) -> Bool {
        guard !currentResponderIsTextEditing() else { return false }

        let modifiers = event.modifierFlags.intersection([.command, .option, .control, .shift])
        guard modifiers.isEmpty else { return false }

        if event.charactersIgnoringModifiers == " " {
            playback.togglePlayback()
            return true
        }

        return false
    }

    /// Plain scroll over the lens scrubs playback position — the natural Mac
    /// gesture for traversing a long document. Cmd+scroll adjusts speed.
    private func handleScrollEvent(_ event: NSEvent) -> Bool {
        guard !currentResponderIsTextEditing() else { return false }

        let raw = event.scrollingDeltaY
        guard raw != 0 else { return false }

        if event.modifierFlags.contains(.command) {
            // Trackpads emit fine-grained deltas in points; mouse wheels emit
            // larger line-quantised deltas. The same pixelsPerUnit feels right
            // for both because trackpad events arrive in rapid succession.
            let pixelsPerUnit: Double = 4
            playback.adjustSpeed(by: Double(raw) / pixelsPerUnit)
        } else {
            // Two-finger swipe / wheel scroll moves the script position. Sign
            // matches a normal scroll view: fingers up (positive deltaY) →
            // offset increases → script advances; fingers down → rewinds.
            let current = playback.currentOffset(at: Date())
            playback.setOffset(current + raw)
        }

        chrome.register()
        return true
    }

    private func handleDrop(providers: [NSItemProvider]) -> Bool {
        guard let provider = providers.first else { return false }

        provider.loadItem(forTypeIdentifier: UTType.fileURL.identifier, options: nil) { item, _ in
            guard let data = item as? Data,
                  let url = URL(dataRepresentation: data, relativeTo: nil) else { return }
            DispatchQueue.main.async {
                _ = library.importMarkdown(from: url)
            }
        }
        return true
    }

    @ViewBuilder
    private func bottomProgressBar(progress: Double, width: CGFloat) -> some View {
        let clampedProgress = max(0, min(1, progress))
        let lineWidth: CGFloat = 4

        Path { path in
            path.move(to: CGPoint(x: 0, y: lineWidth / 2))
            path.addLine(to: CGPoint(x: width * clampedProgress, y: lineWidth / 2))
        }
        .stroke(.red, style: StrokeStyle(lineWidth: lineWidth, lineCap: .round))
        .shadow(color: .red.opacity(0.70), radius: 4, x: 0, y: 0)
        .frame(width: width, height: lineWidth)
        .opacity(clampedProgress > 0 ? 1 : 0)
        .animation(.linear(duration: 0.12), value: clampedProgress)
    }
}

struct LensLimits {
    let width: CGFloat
    let height: CGFloat

    static let maxWindowFraction: CGFloat = 0.85
    private static let horizontalChromeReserve: CGFloat = 110
    private static let verticalChromeReserve: CGFloat = 110

    static func availableSize(in windowSize: CGSize) -> LensLimits {
        LensLimits(
            width: cappedDimension(
                windowSize.width,
                minimum: 260,
                chromeReserve: horizontalChromeReserve
            ),
            height: cappedDimension(
                windowSize.height,
                minimum: 120,
                chromeReserve: verticalChromeReserve
            )
        )
    }

    private static func cappedDimension(
        _ windowDimension: CGFloat,
        minimum: CGFloat,
        chromeReserve: CGFloat
    ) -> CGFloat {
        let fractionCap = windowDimension * maxWindowFraction
        let chromeSafeCap = windowDimension - chromeReserve * 2
        return max(minimum, min(fractionCap, chromeSafeCap))
    }
}

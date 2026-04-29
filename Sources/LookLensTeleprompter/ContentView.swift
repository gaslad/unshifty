import SwiftUI
import UniformTypeIdentifiers

struct ContentView: View {
    @EnvironmentObject private var appearance: Appearance
    @EnvironmentObject private var lens: LensSettings
    @EnvironmentObject private var library: ScriptLibrary
    @EnvironmentObject private var playback: PlaybackEngine
    @EnvironmentObject private var chrome: ChromeVisibility

    var body: some View {
        GeometryReader { proxy in
            let lensLimits = LensLimits(
                width: max(260, proxy.size.width - 120),
                height: max(120, proxy.size.height - 140)
            )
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

                controlsLayer(
                    lensLimits: lensLimits,
                    maxPanelHeight: max(280, proxy.size.height - 48)
                )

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
            }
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

    /// Cmd+scroll over the lens window adjusts playback speed. Plain scroll is
    /// intentionally left alone so future direct-manipulation features (e.g.
    /// position scrub) can claim it without breaking expectations.
    private func handleScrollEvent(_ event: NSEvent) -> Bool {
        guard event.modifierFlags.contains(.command) else { return false }
        guard !currentResponderIsTextEditing() else { return false }

        let raw = event.scrollingDeltaY
        guard raw != 0 else { return false }
        // Trackpads emit fine-grained deltas in points; mouse wheels emit
        // larger line-quantised deltas. The same pixelsPerUnit feels right for
        // both because trackpad events arrive in rapid succession.
        let pixelsPerUnit: Double = 4
        playback.adjustSpeed(by: Double(raw) / pixelsPerUnit)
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
    private func controlsLayer(lensLimits: LensLimits, maxPanelHeight: CGFloat) -> some View {
        VStack {
            Spacer()

            HStack(alignment: .bottom) {
                if lens.controlsVisible {
                    ControlOverlay(
                        maxLensSize: CGSize(width: lensLimits.width, height: lensLimits.height),
                        maxPanelHeight: maxPanelHeight
                    )
                } else {
                    Button {
                        lens.controlsVisible = true
                    } label: {
                        Label("Controls", systemImage: "slider.horizontal.3")
                    }
                    .buttonStyle(.borderedProminent)
                }

                Spacer()
            }
        }
        .padding(24)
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
}

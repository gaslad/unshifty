import AppKit
import SwiftUI
import UniformTypeIdentifiers

struct ContentView: View {
    @EnvironmentObject private var appearance: Appearance
    @EnvironmentObject private var anchor: AnchorSettings
    @EnvironmentObject private var library: ScriptLibrary
    @EnvironmentObject private var playback: PlaybackEngine
    @EnvironmentObject private var chrome: ChromeVisibility
    @EnvironmentObject private var coachmarks: CoachmarksState
    @EnvironmentObject private var license: LicenseManager
    @Environment(\.theme) private var theme
    @State private var timelineContextFraction: Double = 0

    var body: some View {
        GeometryReader { proxy in
            let anchorLimits = AnchorLimits.availableSize(in: proxy.size)
            let anchorSize = CGSize(
                width: min(max(anchor.anchorWidth, 220), anchorLimits.width),
                height: min(max(anchor.anchorHeight, 100), anchorLimits.height)
            )
            let anchorCenter = anchor.anchorCenter(in: proxy.size, anchorSize: anchorSize)

            ZStack {
                appearance.backgroundColor
                    .opacity(appearance.backgroundOpacity)
                    .ignoresSafeArea()
                    .onTapGesture(count: 2) {
                        anchor.overlayMode.toggle()
                    }
                    .contextMenu {
                        pageBackgroundContextMenu
                    }

                TeleprompterViewport(
                    anchorSize: anchorSize,
                    maxAnchorSize: CGSize(width: anchorLimits.width, height: anchorLimits.height),
                    windowSize: proxy.size
                )
                .position(anchorCenter)

                if !library.isInlineEditing {
                    EdgeChromeOverlay(anchorSize: anchorSize)
                        .frame(width: anchorSize.width, height: anchorSize.height)
                        .position(anchorCenter)
                }

                if library.scripts.isEmpty && !library.isInlineEditing {
                    emptyStateCard()
                        .position(anchorCenter)
                        .transition(.opacity)
                        .contextMenu {
                            pageBackgroundContextMenu
                        }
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

                if playback.isPlaying && !library.isInlineEditing {
                    VStack {
                        Spacer()

                        TimelineView(.animation) { context in
                            bottomProgressBar(
                                progress: appearance.playbackProgress(
                                    in: library.renderedLines,
                                    anchorHeight: anchorSize.height,
                                    currentOffset: playback.currentOffset(at: context.date),
                                    resetOffset: playback.currentResetOffset
                                ),
                                width: anchorSize.width
                            )
                            .contentShape(Rectangle())
                            .onContinuousHover { phase in
                                if case .active(let location) = phase {
                                    timelineContextFraction = min(1, max(0, Double(location.x / max(1, anchorSize.width))))
                                }
                            }
                            .contextMenu {
                                timelineContextMenu(
                                    currentProgress: appearance.playbackProgress(
                                        in: library.renderedLines,
                                        anchorHeight: anchorSize.height,
                                        currentOffset: playback.currentOffset(at: context.date),
                                        resetOffset: playback.currentResetOffset
                                    ),
                                    targetFraction: timelineContextFraction
                                )
                            }
                        }
                        .padding(.bottom, 24)
                    }
                }

                if coachmarks.visible {
                    FirstRunCoachmarks()
                }

                if license.isTrialExpired {
                    LicenseGateView()
                        .transition(.opacity)
                }
            }
            .animation(.easeOut(duration: 0.22), value: coachmarks.visible)
            .animation(.easeOut(duration: 0.22), value: library.scripts.isEmpty)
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
            .onChange(of: playback.isPlaying) { _, isPlaying in
                if isPlaying { license.recordFirstPlay() }
            }
            .onAppear {
                let firstLaunch = !UserDefaults.standard.bool(forKey: CoachmarksState.ackedKey)
                if firstLaunch && library.scripts.isEmpty {
                    library.loadDemoScript()
                }
            }
        }
    }

    @ViewBuilder
    private var pageBackgroundContextMenu: some View {
        Button {
            pasteScriptFromPasteboard()
        } label: {
            Label("Paste script", systemImage: "doc.on.clipboard")
        }
        .disabled(pasteboardScriptText == nil)

        Button {
            openImportPanel()
        } label: {
            Label("Import script…", systemImage: "square.and.arrow.down")
        }

        Button {
            library.createScript()
        } label: {
            Label("New script", systemImage: "plus")
        }
    }

    @ViewBuilder
    private func timelineContextMenu(currentProgress: Double, targetFraction: Double) -> some View {
        Text("Current: \(percentLabel(currentProgress))")
        Text("Here: \(percentLabel(targetFraction))")

        Divider()

        Button {
            playback.setProgress(targetFraction)
        } label: {
            Label("Jump to here", systemImage: "arrow.right.circle")
        }

        Button {
            playback.setProgress(targetFraction)
            if !playback.isPlaying {
                playback.togglePlayback()
            }
        } label: {
            Label(playback.isPlaying ? "Continue from here" : "Play from here", systemImage: "play.fill")
        }

        Menu {
            Button("Set start here") {
                playback.setLoopStart(playback.offset(forProgress: targetFraction))
            }

            Button("Set end here") {
                playback.setLoopEnd(playback.offset(forProgress: targetFraction))
            }

            if playback.hasLoopRange {
                Divider()
                Button("Clear loop") {
                    playback.clearLoop()
                }
            }
        } label: {
            Label("Loop section", systemImage: "repeat")
        }

        Button {
            playback.resetScroll()
        } label: {
            Label("Restart from beginning", systemImage: "backward.end.fill")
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
            let date = Date()
            if playback.hasReachedEnd(at: date) {
                playback.restartPlayback(at: date)
            } else {
                playback.togglePlayback(at: date)
            }
            return true
        }

        return false
    }

    /// Plain scroll over the anchor scrubs playback position — the natural Mac
    /// gesture for traversing a long document. Cmd+scroll adjusts speed.
    private func handleScrollEvent(_ event: NSEvent) -> Bool {
        guard !currentResponderIsTextEditing() else { return false }
        guard !anchor.anchorLocked else { return true }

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
    private func emptyStateCard() -> some View {
        VStack(spacing: 24) {
            VStack(spacing: 6) {
                Image(systemName: "text.page")
                    .font(.system(size: 36))
                    .foregroundStyle(.secondary)
                Text("No Scripts Yet")
                    .font(.title2.weight(.semibold))
                    .foregroundStyle(.primary)
            }

            VStack(spacing: 12) {
                emptyStateButton(symbol: "plus", label: "New Script", shortcut: "N") {
                    library.createScript()
                }
                emptyStateButton(symbol: "folder", label: "Open Markdown\u{2026}", shortcut: "O") {
                    openImportPanel()
                }
                emptyStateButton(symbol: "doc.text.magnifyingglass", label: "Try a Demo Script", shortcut: nil) {
                    library.loadDemoScript()
                }
            }
        }
        .padding(32)
        .frame(width: 320)
        .background(.ultraThinMaterial, in: RoundedRectangle(cornerRadius: 16, style: .continuous))
    }

    @ViewBuilder
    private func emptyStateButton(symbol: String, label: String, shortcut: String?, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            HStack(spacing: 10) {
                Image(systemName: symbol)
                    .frame(width: 20, alignment: .center)
                Text(label)
                    .lineLimit(1)
                Spacer(minLength: 0)
                if let shortcut {
                    Text("\u{2318}\(shortcut)")
                        .font(.caption)
                        .foregroundStyle(.tertiary)
                }
            }
            .frame(maxWidth: .infinity)
            .padding(.horizontal, 16)
            .padding(.vertical, 10)
            .background(.white.opacity(0.06), in: RoundedRectangle(cornerRadius: 8, style: .continuous))
        }
        .buttonStyle(.plain)
        .foregroundStyle(.primary)
    }

    private func openImportPanel() {
        let panel = NSOpenPanel()
        panel.allowedContentTypes = [.plainText, UTType(filenameExtension: "md") ?? .text]
        panel.allowsMultipleSelection = false
        panel.canChooseDirectories = false

        if panel.runModal() == .OK, let url = panel.url {
            _ = library.importMarkdown(from: url)
        }
    }

    private var pasteboardScriptText: String? {
        guard let raw = NSPasteboard.general.string(forType: .string) else { return nil }
        let trimmed = raw.trimmingCharacters(in: .whitespacesAndNewlines)
        return trimmed.isEmpty ? nil : raw
    }

    private func pasteScriptFromPasteboard() {
        guard let text = pasteboardScriptText else { return }
        library.createScript(title: "Pasted Script", markdown: text)
    }

    private func percentLabel(_ progress: Double) -> String {
        "\(Int((min(1, max(0, progress)) * 100).rounded()))%"
    }

    @ViewBuilder
    private func bottomProgressBar(progress: Double, width: CGFloat) -> some View {
        let clampedProgress = max(0, min(1, progress))
        let lineWidth: CGFloat = 4

        ZStack(alignment: .leading) {
            Path { path in
                path.move(to: CGPoint(x: 0, y: lineWidth / 2))
                path.addLine(to: CGPoint(x: width, y: lineWidth / 2))
            }
            .stroke(theme.primary.opacity(0.18), style: StrokeStyle(lineWidth: lineWidth, lineCap: .round))

            Path { path in
                path.move(to: CGPoint(x: 0, y: lineWidth / 2))
                path.addLine(to: CGPoint(x: width * clampedProgress, y: lineWidth / 2))
            }
            .stroke(theme.primary, style: StrokeStyle(lineWidth: lineWidth, lineCap: .round))
            .shadow(color: theme.primaryGlow, radius: 4, x: 0, y: 0)
            .opacity(clampedProgress > 0 ? 1 : 0)
        }
        .frame(width: width, height: lineWidth)
        .animation(.linear(duration: 0.12), value: clampedProgress)
    }
}

struct AnchorLimits {
    let width: CGFloat
    let height: CGFloat

    static let maxWindowFraction: CGFloat = 0.85
    private static let horizontalChromeReserve: CGFloat = 110
    private static let verticalChromeReserve: CGFloat = 110

    static func availableSize(in windowSize: CGSize) -> AnchorLimits {
        AnchorLimits(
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

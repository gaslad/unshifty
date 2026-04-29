import SwiftUI

struct TeleprompterViewport: View {
    @EnvironmentObject private var appearance: Appearance
    @EnvironmentObject private var playback: PlaybackEngine
    @EnvironmentObject private var library: ScriptLibrary
    @EnvironmentObject private var lens: LensSettings
    @State private var chromeVisible = true
    @State private var lastPointerActivity = Date()
    /// Cached total height. Computed once when content/font changes; the HUD reads
    /// it 60–120 times per second so we don't want it inside the TimelineView body.
    @State private var cachedTotalHeight: CGFloat = 0
    let lensSize: CGSize
    let maxLensSize: CGSize

    var body: some View {
        ZStack {
            RoundedRectangle(cornerRadius: 8, style: .continuous)
                .fill(.black.opacity(0.16))
                .overlay {
                    RoundedRectangle(cornerRadius: 8, style: .continuous)
                        .stroke(appearance.textColor.opacity(chromeVisible ? 0.24 : 0), lineWidth: 1)
                }
                .animation(.easeOut(duration: 0.22), value: chromeVisible)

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
            .scaleEffect(
                x: lens.mirrorHorizontal ? -1 : 1,
                y: lens.mirrorVertical ? -1 : 1
            )

            TimelineView(.animation) { context in
                if let count = playback.countdownRemaining(at: context.date) {
                    countdownView(count: count)
                }
            }
            .allowsHitTesting(false)

            if appearance.hudEnabled {
                // 10 Hz is plenty for a progress bar + M:SS readout. Running
                // this at display rate (the .animation schedule) thrashes
                // SwiftUI's diff for no perceptible benefit and is what made
                // the HUD feel choppy under load.
                TimelineView(.periodic(from: .now, by: 0.1)) { context in
                    hudView(at: context.date)
                }
                .frame(width: lensSize.width, height: 22)
                .offset(y: -(lensSize.height / 2 + 18))
                .allowsHitTesting(false)
            }

            ForEach(resizeHandleAlignments, id: \.id) { handle in
                ResizeHandle(
                    alignment: handle.alignment,
                    horizontalMultiplier: handle.hMul,
                    verticalMultiplier: handle.vMul,
                    lensSize: lensSize,
                    maxLensSize: maxLensSize
                )
                .opacity((chromeVisible && !lens.lensLocked) ? 1 : 0)
                .allowsHitTesting(chromeVisible && !lens.lensLocked)
            }
        }
        .frame(width: lensSize.width, height: lensSize.height)
        .accessibilityLabel("Centered teleprompter reading box")
        .animation(.easeOut(duration: 0.22), value: chromeVisible)
        .onContinuousHover { phase in
            switch phase {
            case .active:
                registerPointerActivity()
            case .ended:
                break
            }
        }
        .task {
            while !Task.isCancelled {
                try? await Task.sleep(for: .seconds(1))

                guard Date().timeIntervalSince(lastPointerActivity) >= 5 else {
                    continue
                }

                chromeVisible = false
            }
        }
        .onAppear {
            cachedTotalHeight = appearance.totalContentHeight(in: library.renderedLines)
        }
        .onChange(of: library.renderedLines) {
            cachedTotalHeight = appearance.totalContentHeight(in: library.renderedLines)
        }
        .onChange(of: appearance.fontSize) {
            cachedTotalHeight = appearance.totalContentHeight(in: library.renderedLines)
        }
    }

    @ViewBuilder
    private func hudView(at date: Date) -> some View {
        let total = cachedTotalHeight
        let current = playback.currentOffset(at: date)
        let progress: Double = total > 0 ? min(1, max(0, Double(current) / Double(total))) : 0
        let elapsed = playback.speed > 0 ? Double(current) / playback.speed : 0
        let remaining = playback.speed > 0 ? max(0, Double(total - current) / playback.speed) : 0

        HStack(spacing: 10) {
            Text(formatTime(elapsed))
                .frame(width: 48, alignment: .trailing)

            ProgressView(value: progress)
                .progressViewStyle(.linear)
                .tint(appearance.textColor.opacity(0.85))

            Text("-\(formatTime(remaining))")
                .frame(width: 48, alignment: .leading)
        }
        .font(.system(size: 11, weight: .medium, design: .monospaced))
        .foregroundStyle(appearance.textColor.opacity(0.75))
        .padding(.horizontal, 10)
        .padding(.vertical, 4)
        .background(.black.opacity(0.35), in: Capsule())
    }

    private func formatTime(_ seconds: Double) -> String {
        let s = Int(max(0, seconds.rounded()))
        return String(format: "%d:%02d", s / 60, s % 60)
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
        lastPointerActivity = Date()
        chromeVisible = true
    }

    @ViewBuilder
    private var fadeMask: some View {
        if appearance.fadeEnabled {
            // Gradient stop math: each edge has two transition stops sandwiching
            // a "knee" at 40% of its depth (the original 0.08/0.92 values were
            // 40% of the original 0.20/0.80 fully-opaque stops).
            let top = max(0, min(0.45, appearance.topFadeDepth))
            let bottom = max(0, min(0.45, appearance.bottomFadeDepth))
            let topKnee = top * 0.4
            let bottomKnee = 1 - bottom * 0.4
            let bottomStart = 1 - bottom

            LinearGradient(
                stops: [
                    .init(color: .clear, location: 0),
                    .init(color: .black.opacity(0.35), location: topKnee),
                    .init(color: .black, location: top),
                    .init(color: .black, location: bottomStart),
                    .init(color: .black.opacity(0.35), location: bottomKnee),
                    .init(color: .clear, location: 1)
                ],
                startPoint: .top,
                endPoint: .bottom
            )
        } else {
            Rectangle().fill(.black)
        }
    }

    private struct HandleSpec: Identifiable {
        let id: String
        let alignment: Alignment
        let hMul: CGFloat
        let vMul: CGFloat
    }

    private var resizeHandleAlignments: [HandleSpec] {
        [
            .init(id: "tl", alignment: .topLeading, hMul: -1, vMul: -1),
            .init(id: "tr", alignment: .topTrailing, hMul: 1, vMul: -1),
            .init(id: "bl", alignment: .bottomLeading, hMul: -1, vMul: 1),
            .init(id: "br", alignment: .bottomTrailing, hMul: 1, vMul: 1)
        ]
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
                MarkdownScriptView(lines: library.renderedLines, contentWidth: contentWidth)
                    .opacity(library.script.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty ? 0.45 : 1)

                Color.clear
                    .frame(height: lensSize.height * 1.2)
            }
            .frame(width: lensSize.width, alignment: .top)
            .offset(y: startY - offset)
        }
        .frame(width: lensSize.width, height: lensSize.height)
        .clipped()
        .accessibilityHidden(true)
    }
}

private struct MarkdownScriptView: View {
    @EnvironmentObject private var appearance: Appearance
    let lines: [RenderedMarkdownLine]
    let contentWidth: CGFloat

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

private struct ResizeHandle: View {
    @EnvironmentObject private var lens: LensSettings
    @State private var dragStart: CGSize?

    let alignment: Alignment
    let horizontalMultiplier: CGFloat
    let verticalMultiplier: CGFloat
    let lensSize: CGSize
    let maxLensSize: CGSize

    var body: some View {
        Circle()
            .fill(.white.opacity(0.88))
            .frame(width: 10, height: 10)
            .overlay {
                Circle()
                    .stroke(.black.opacity(0.45), lineWidth: 1)
            }
            .padding(10)
            .gesture(
                DragGesture()
                    .onChanged { value in
                        let start = dragStart ?? lensSize
                        dragStart = start

                        let width = start.width + value.translation.width * horizontalMultiplier * 2
                        let height = start.height + value.translation.height * verticalMultiplier * 2

                        lens.resizeLens(width: width, height: height, maxSize: maxLensSize)
                    }
                    .onEnded { _ in
                        dragStart = nil
                    }
            )
            .frame(width: lensSize.width, height: lensSize.height, alignment: alignment)
    }
}

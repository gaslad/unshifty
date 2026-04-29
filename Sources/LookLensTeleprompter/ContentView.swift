import SwiftUI
import UniformTypeIdentifiers

struct ContentView: View {
    @EnvironmentObject private var appearance: Appearance
    @EnvironmentObject private var lens: LensSettings
    @EnvironmentObject private var library: ScriptLibrary
    @EnvironmentObject private var playback: PlaybackEngine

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

                controlsLayer(lensLimits: lensLimits)
            }
            .background(
                KeyboardEventMonitor { event in
                    handleKeyEvent(event)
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
    private func controlsLayer(lensLimits: LensLimits) -> some View {
        VStack {
            Spacer()

            HStack(alignment: .bottom) {
                if lens.controlsVisible {
                    ControlOverlay(maxLensSize: CGSize(width: lensLimits.width, height: lensLimits.height))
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
}

struct LensLimits {
    let width: CGFloat
    let height: CGFloat
}

import SwiftUI

extension View {
    /// Reader-focused right-click menu. Primary actions track playback state;
    /// slower appearance controls stay behind secondary groups.
    func anchorContextMenu(anchorSize: CGSize) -> some View {
        modifier(AnchorContextMenuModifier(anchorSize: anchorSize))
    }
}

private struct AnchorContextMenuModifier: ViewModifier {
    @EnvironmentObject private var appearance: Appearance
    @EnvironmentObject private var playback: PlaybackEngine
    @EnvironmentObject private var anchor: AnchorSettings
    @EnvironmentObject private var library: ScriptLibrary
    @Environment(\.openWindow) private var openWindow
    @State private var hoverLocation: CGPoint?

    let anchorSize: CGSize

    func body(content: Content) -> some View {
        content
            .onContinuousHover { phase in
                if case .active(let location) = phase {
                    hoverLocation = location
                }
            }
            .contextMenu {
                if library.selectedScriptID == nil {
                    emptyReaderMenu
                } else {
                    readerMenu
                }
            }
    }

    @ViewBuilder
    private var readerMenu: some View {
        if playback.hasReachedEnd() {
            Button {
                playback.restartPlayback()
            } label: {
                Label("Restart from beginning", systemImage: "backward.end.fill")
            }
        } else if playback.isPlaying {
            Button {
                playback.togglePlayback()
            } label: {
                Label("Pause here", systemImage: "pause.fill")
            }
        } else {
            Button {
                playFromContextPoint()
            } label: {
                Label("Play from here", systemImage: "play.fill")
            }
        }

        Button {
            playback.resetScroll()
        } label: {
            Label("Restart", systemImage: "arrow.counterclockwise")
        }

        Button {
            playback.setCheckpoint(contextTargetOffset)
        } label: {
            Label("Set checkpoint", systemImage: "bookmark")
        }

        if playback.hasCheckpoint {
            Button {
                playback.jumpToCheckpoint()
            } label: {
                Label("Jump to checkpoint", systemImage: "bookmark.fill")
            }
        }

        speedMenu

        Divider()

        Menu {
            cameraMenu
            textMenu
            backgroundMenu
            fadeMenu
            countdownMenu
        } label: {
            Label("Customize look", systemImage: "slider.horizontal.3")
        }

        Button {
            openScriptEditor()
        } label: {
            Label("Open script editor", systemImage: "pencil")
        }
    }

    @ViewBuilder
    private var emptyReaderMenu: some View {
        Button {
            library.createScript()
        } label: {
            Label("New script", systemImage: "plus")
        }
    }

    @ViewBuilder
    private var speedMenu: some View {
        Menu {
            Button("Slow down") {
                playback.adjustSpeed(by: -8)
            }

            Button("Speed up") {
                playback.adjustSpeed(by: 8)
            }

            Text("Current speed: \(Int(playback.speed)) pt/s")
        } label: {
            Label("Adjust speed", systemImage: "speedometer")
        }
    }

    @ViewBuilder
    private var cameraMenu: some View {
        Menu {
            Toggle("Mirror Horizontally", isOn: $anchor.mirrorHorizontal)
            Toggle("Mirror Vertically", isOn: $anchor.mirrorVertical)
        } label: {
            Label("Camera mirroring", systemImage: "camera.rotate")
        }
    }

    @ViewBuilder
    private var textMenu: some View {
        Menu {
            Menu {
                ForEach(AnchorColorPresets.text, id: \.id) { preset in
                    Button {
                        appearance.textColor = preset.color
                    } label: {
                        ColorPresetMenuLabel(title: preset.label, color: preset.color)
                    }
                }
            } label: {
                Label("Text color", systemImage: "paintpalette")
            }

            Picker("Alignment", selection: $appearance.textAlignment) {
                ForEach(PromptTextAlignment.allCases) { alignment in
                    Text(alignment.rawValue).tag(alignment)
                }
            }

            Picker("Font style", selection: $appearance.fontDesign) {
                ForEach(PromptFontDesign.allCases) { design in
                    Text(design.rawValue).tag(design)
                }
            }

            Picker("Font weight", selection: $appearance.fontWeight) {
                ForEach(PromptFontWeight.allCases) { weight in
                    Text(weight.rawValue).tag(weight)
                }
            }
        } label: {
            Label("Script text", systemImage: "textformat")
        }
    }

    @ViewBuilder
    private var backgroundMenu: some View {
        Menu {
            Menu {
                ForEach(AnchorColorPresets.background, id: \.id) { preset in
                    Button {
                        appearance.backgroundColor = preset.color
                    } label: {
                        ColorPresetMenuLabel(title: preset.label, color: preset.color)
                    }
                }
            } label: {
                Label("Background color", systemImage: "paintpalette")
            }

            Menu {
                Button("100%") { appearance.backgroundOpacity = 1.0 }
                Button("75%") { appearance.backgroundOpacity = 0.75 }
                Button("50%") { appearance.backgroundOpacity = 0.50 }
                Button("25%") { appearance.backgroundOpacity = 0.25 }
            } label: {
                Label("Background opacity", systemImage: "circle.lefthalf.filled")
            }
        } label: {
            Label("Reading background", systemImage: "rectangle.fill")
        }
    }

    @ViewBuilder
    private var fadeMenu: some View {
        Menu {
            Button("No edge fade") { appearance.fadeEnabled = false }
            Divider()
            Button("Light edge fade") {
                appearance.fadeEnabled = true
                appearance.fadeAmount = 0.10
            }
            Button("Standard edge fade") {
                appearance.fadeEnabled = true
                appearance.fadeAmount = 0.20
            }
            Button("Strong edge fade") {
                appearance.fadeEnabled = true
                appearance.fadeAmount = 0.40
            }
        } label: {
            Label("Edge fade", systemImage: "square.dashed")
        }
    }

    @ViewBuilder
    private var countdownMenu: some View {
        Menu {
            Button("No countdown") { playback.countdownEnabled = false }
            Divider()
            Button("1 second") {
                playback.countdownEnabled = true
                playback.countdownSeconds = 1
            }
            Button("3 seconds") {
                playback.countdownEnabled = true
                playback.countdownSeconds = 3
            }
            Button("5 seconds") {
                playback.countdownEnabled = true
                playback.countdownSeconds = 5
            }
            Button("10 seconds") {
                playback.countdownEnabled = true
                playback.countdownSeconds = 10
            }
        } label: {
            Label("Start countdown", systemImage: "timer")
        }
    }

    private var contextTargetOffset: CGFloat {
        let current = playback.currentOffset(at: Date())
        guard let hoverLocation else { return current }
        let target = current + hoverLocation.y - anchorSize.height / 2
        return playback.clampedReadableOffset(target)
    }

    private func playFromContextPoint() {
        playback.setOffset(contextTargetOffset)
        if !playback.isPlaying {
            playback.togglePlayback()
        }
    }

    private func openScriptEditor() {
        library.requestEditorOpenForSelectedScript()
        openWindow(id: "script-editor")
    }
}

enum AnchorColorPresets {
    struct Preset {
        let id: String
        let label: String
        let color: Color
    }

    static let text: [Preset] = Theme.allPresets.map { preset in
        Preset(
            id: "\(preset.id.rawValue)-text",
            label: "\(preset.displayName) text",
            color: preset.promptText
        )
    }

    static let background: [Preset] = Theme.allPresets.map { preset in
        Preset(
            id: "\(preset.id.rawValue)-background",
            label: "\(preset.displayName) background",
            color: preset.promptBackground
        )
    }
}

private struct ColorPresetMenuLabel: View {
    let title: String
    let color: Color

    var body: some View {
        Label {
            Text(title)
        } icon: {
            RoundedRectangle(cornerRadius: 3, style: .continuous)
                .fill(color)
                .frame(width: 14, height: 14)
                .overlay {
                    RoundedRectangle(cornerRadius: 3, style: .continuous)
                        .stroke(.primary.opacity(0.18), lineWidth: 0.5)
                }
        }
    }
}

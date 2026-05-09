import SwiftUI

extension View {
    /// Anchor-wide right-click contextual menu. Replaces the bottom-left settings
    /// panel as the home for set-once tertiary controls — colors, font design,
    /// weight, alignment, opacity, fade preset.
    func anchorContextMenu() -> some View {
        modifier(AnchorContextMenuModifier())
    }
}

private struct AnchorContextMenuModifier: ViewModifier {
    @EnvironmentObject private var appearance: Appearance
    @EnvironmentObject private var playback: PlaybackEngine
    @EnvironmentObject private var anchor: AnchorSettings

    func body(content: Content) -> some View {
        content.contextMenu {
            cameraMenu
            textMenu
            backgroundMenu
            fadeMenu
            countdownMenu
        }
    }

    @ViewBuilder
    private var cameraMenu: some View {
        Menu {
            Toggle("Mirror Horizontally", isOn: $anchor.mirrorHorizontal)
            Toggle("Mirror Vertically", isOn: $anchor.mirrorVertical)
        } label: {
            Label("Camera", systemImage: "camera.rotate")
        }
    }

    @ViewBuilder
    private var textMenu: some View {
        Menu {
            Menu {
                ForEach(AnchorColorPresets.text, id: \.label) { preset in
                    Button(preset.label) { appearance.textColor = preset.color }
                }
            } label: {
                Label("Color", systemImage: "paintpalette")
            }

            Picker("Alignment", selection: $appearance.textAlignment) {
                ForEach(PromptTextAlignment.allCases) { alignment in
                    Text(alignment.rawValue).tag(alignment)
                }
            }

            Picker("Font", selection: $appearance.fontDesign) {
                ForEach(PromptFontDesign.allCases) { design in
                    Text(design.rawValue).tag(design)
                }
            }

            Picker("Weight", selection: $appearance.fontWeight) {
                ForEach(PromptFontWeight.allCases) { weight in
                    Text(weight.rawValue).tag(weight)
                }
            }
        } label: {
            Label("Text", systemImage: "textformat")
        }
    }

    @ViewBuilder
    private var backgroundMenu: some View {
        Menu {
            Menu {
                ForEach(AnchorColorPresets.background, id: \.label) { preset in
                    Button(preset.label) { appearance.backgroundColor = preset.color }
                }
            } label: {
                Label("Color", systemImage: "paintpalette")
            }

            Menu {
                Button("100%") { appearance.backgroundOpacity = 1.0 }
                Button("75%") { appearance.backgroundOpacity = 0.75 }
                Button("50%") { appearance.backgroundOpacity = 0.50 }
                Button("25%") { appearance.backgroundOpacity = 0.25 }
            } label: {
                Label("Opacity", systemImage: "circle.lefthalf.filled")
            }
        } label: {
            Label("Background", systemImage: "rectangle.fill")
        }
    }

    @ViewBuilder
    private var fadeMenu: some View {
        Menu {
            Button("Off") { appearance.fadeEnabled = false }
            Divider()
            Button("Light") {
                appearance.fadeEnabled = true
                appearance.fadeAmount = 0.10
            }
            Button("Standard") {
                appearance.fadeEnabled = true
                appearance.fadeAmount = 0.20
            }
            Button("Heavy") {
                appearance.fadeEnabled = true
                appearance.fadeAmount = 0.40
            }
        } label: {
            Label("Fade", systemImage: "square.dashed")
        }
    }

    @ViewBuilder
    private var countdownMenu: some View {
        Menu {
            Button("Off") { playback.countdownEnabled = false }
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
            Label("Countdown", systemImage: "timer")
        }
    }
}

private enum AnchorColorPresets {
    struct Preset {
        let label: String
        let color: Color
    }

    static let text: [Preset] = [
        .init(label: "White", color: .white),
        .init(label: "Black", color: .black),
        .init(label: "Light Gray", color: Color(white: 0.85)),
        .init(label: "Yellow", color: Color(red: 1.0, green: 0.93, blue: 0.20)),
        .init(label: "Cyan", color: Color(red: 0.20, green: 0.85, blue: 1.0)),
        .init(label: "Green", color: Color(red: 0.30, green: 0.85, blue: 0.40)),
        .init(label: "Pink", color: Color(red: 1.0, green: 0.55, blue: 0.75)),
        .init(label: "Orange", color: Color(red: 1.0, green: 0.65, blue: 0.20))
    ]

    static let background: [Preset] = [
        .init(label: "Black", color: Color(red: 0.012, green: 0.014, blue: 0.018)),
        .init(label: "Dark Gray", color: Color(white: 0.12)),
        .init(label: "Dark Blue", color: Color(red: 0.05, green: 0.08, blue: 0.18)),
        .init(label: "Dark Green", color: Color(red: 0.04, green: 0.12, blue: 0.08)),
        .init(label: "Solarized", color: Color(red: 0.00, green: 0.17, blue: 0.21)),
        .init(label: "Cream", color: Color(red: 0.96, green: 0.93, blue: 0.85)),
        .init(label: "White", color: .white)
    ]
}

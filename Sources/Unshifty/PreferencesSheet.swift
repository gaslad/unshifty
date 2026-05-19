import SwiftUI

/// Native Cmd+, settings for persisted app, reading, and integration controls.
struct PreferencesSheet: View {
    @EnvironmentObject private var appearance: Appearance
    @EnvironmentObject private var playback: PlaybackEngine
    @EnvironmentObject private var anchor: AnchorSettings
    @EnvironmentObject private var globalHotkeys: GlobalHotkeyManager
    @EnvironmentObject private var menuBar: MenuBarController
    @EnvironmentObject private var remote: RemoteControlManager
    @Environment(\.theme) private var theme
    @State private var selectedTab: PreferencesTab = .appearance

    var body: some View {
        TabView(selection: $selectedTab) {
            appearanceSettings
                .tabItem { Label("Appearance", systemImage: "paintpalette") }
                .tag(PreferencesTab.appearance)

            readingSettings
                .tabItem { Label("Reading", systemImage: "speedometer") }
                .tag(PreferencesTab.reading)

            anchorSettings
                .tabItem { Label("Anchor", systemImage: "circle.dashed") }
                .tag(PreferencesTab.anchor)

            controlsSettings
                .tabItem { Label("Controls", systemImage: "keyboard") }
                .tag(PreferencesTab.controls)

            remoteSettings
                .tabItem { Label("Remote", systemImage: "gamecontroller") }
                .tag(PreferencesTab.remote)
        }
        .frame(width: 560, height: 640)
        .onAppear { selectedTab = .appearance }
    }

    private var appearanceSettings: some View {
        PreferencesTabForm {
            Section("Theme") {
                ThemePickerView()
            }

            Section("Script Text") {
                SettingsSliderRow(
                    title: "Text Size",
                    value: Binding(
                        get: { appearance.fontSize },
                        set: { appearance.fontSize = clamped($0, to: 18...120) }
                    ),
                    range: 18...120,
                    step: 1,
                    valueLabel: { "\(Int($0.rounded())) pt" }
                )

                ColorPicker("Text Color", selection: $appearance.textColor, supportsOpacity: false)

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
            }

            Section("Reading Surface") {
                ColorPicker("Background Color", selection: $appearance.backgroundColor, supportsOpacity: false)

                SettingsSliderRow(
                    title: "Background Opacity",
                    value: Binding(
                        get: { appearance.backgroundOpacity },
                        set: { appearance.backgroundOpacity = clamped($0, to: 0.2...1.0) }
                    ),
                    range: 0.2...1.0,
                    step: 0.05,
                    valueLabel: { "\(Int(($0 * 100).rounded()))%" }
                )

                Button("Reset Colors to Theme") {
                    appearance.backgroundColor = theme.promptBackground
                    appearance.textColor = theme.promptText
                }
            }
        }
    }

    private var readingSettings: some View {
        PreferencesTabForm {
            Section("Playback") {
                SettingsSliderRow(
                    title: "Speed",
                    value: Binding(
                        get: { playback.speed },
                        set: { playback.setSpeed($0) }
                    ),
                    range: 0...220,
                    step: 1,
                    valueLabel: { "\(Int(($0 / 220 * 100).rounded()))%" }
                )

                Toggle(isOn: $appearance.progressBarEnabled) {
                    Label("Progress Bar", systemImage: "timeline.selection")
                }
            }

            Section("Start Countdown") {
                Toggle("Countdown Before Full Rewind", isOn: $playback.countdownEnabled)

                Stepper(
                    "Seconds: \(playback.countdownSeconds)",
                    value: $playback.countdownSeconds,
                    in: 1...10
                )
                .disabled(!playback.countdownEnabled)
            }

            Section("Edge Fade") {
                Toggle("Fade Edges", isOn: $appearance.fadeEnabled)

                SettingsSliderRow(
                    title: "Fade Amount",
                    value: Binding(
                        get: { appearance.fadeAmount },
                        set: { appearance.fadeAmount = clamped($0, to: 0...0.4) }
                    ),
                    range: 0...0.4,
                    step: 0.01,
                    valueLabel: { "\(Int(($0 / 0.4 * 100).rounded()))%" }
                )
                .disabled(!appearance.fadeEnabled)
            }
        }
    }

    private var anchorSettings: some View {
        PreferencesTabForm {
            Section {
                SettingsSliderRow(
                    title: "Anchor Size",
                    value: Binding(
                        get: { min(anchor.anchorWidth, anchor.anchorHeight) },
                        set: {
                            let size = clamped($0, to: 220...900)
                            anchor.anchorWidth = size
                            anchor.anchorHeight = size
                        }
                    ),
                    range: 220...900,
                    step: 1,
                    valueLabel: { "\(Int($0.rounded())) pt" }
                )
            } header: {
                Text("Size")
            } footer: {
                Text("Width and height move together so the Anchor stays circular.")
            }

            Section("Behavior") {
                Toggle(isOn: $anchor.anchorLocked) {
                    Label("Lock Anchor", systemImage: anchor.anchorLocked ? "lock" : "lock.open")
                }

                Toggle(isOn: $anchor.overlayMode) {
                    Label("Float Above Other Apps", systemImage: "square.stack.3d.up")
                }

                Toggle(isOn: $appearance.anchorRingEnabled) {
                    Label("Show Anchor Ring", systemImage: "circle")
                }
            }

            Section("Mirror") {
                Toggle("Mirror Horizontally", isOn: $anchor.mirrorHorizontal)
                Toggle("Mirror Vertically", isOn: $anchor.mirrorVertical)
            }

            Section("Position") {
                Button("Reset Anchor to Center") {
                    anchor.anchorCenterXRatio = 0.5
                    anchor.anchorCenterYRatio = 0.5
                }
            }
        }
    }

    private var controlsSettings: some View {
        PreferencesTabForm {
            Section {
                Toggle(isOn: $globalHotkeys.enabled) {
                    Label("Global Hotkeys", systemImage: "keyboard")
                }
            } header: {
                Text("Keyboard")
            } footer: {
                Text("⌘⌥Space toggles play/pause and ⌘⌥R resets scroll, even when Unshifty is in the background.")
            }

            Section {
                Toggle(isOn: $menuBar.enabled) {
                    Label("Menu Bar Item", systemImage: "menubar.rectangle")
                }
            } header: {
                Text("Menu Bar")
            } footer: {
                Text("Adds a small icon to the macOS menu bar with quick play/pause, reset, and speed controls.")
            }
        }
    }

    private var remoteSettings: some View {
        PreferencesTabForm {
            Section {
                Toggle(isOn: $remote.enabled) {
                    Label(remoteToggleLabel, systemImage: "gamecontroller")
                }
            } header: {
                Text("Game Controller")
            } footer: {
                Text("Bluetooth/USB game-controller support. A = play/pause, B = reset, D-pad = nudge.")
            }
        }
    }

    private var remoteToggleLabel: String {
        if remote.enabled, let name = remote.connectedControllerName {
            return "Game Controller — \(name)"
        }
        return "Game Controller"
    }
}

private enum PreferencesTab: Hashable {
    case appearance
    case reading
    case anchor
    case controls
    case remote
}

private struct PreferencesTabForm<Content: View>: View {
    private let content: Content

    init(@ViewBuilder content: () -> Content) {
        self.content = content()
    }

    var body: some View {
        Form {
            content
        }
        .formStyle(.grouped)
    }
}

private struct SettingsSliderRow: View {
    let title: String
    @Binding var value: Double
    let range: ClosedRange<Double>
    let step: Double
    let valueLabel: (Double) -> String

    var body: some View {
        VStack(alignment: .leading, spacing: 6) {
            HStack {
                Text(title)
                Spacer()
                Text(valueLabel(value))
                    .foregroundStyle(.secondary)
                    .monospacedDigit()
            }

            Slider(value: $value, in: range, step: step)
        }
        .padding(.vertical, 2)
    }
}

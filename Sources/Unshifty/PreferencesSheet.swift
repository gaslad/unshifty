import SwiftUI

/// Minimal Cmd+, settings. Houses theme and system integrations that do not
/// have a natural direct-manipulation home; the Anchor owns the rest.
struct PreferencesSheet: View {
    @EnvironmentObject private var globalHotkeys: GlobalHotkeyManager
    @EnvironmentObject private var menuBar: MenuBarController
    @EnvironmentObject private var remote: RemoteControlManager
    @State private var selectedTab: PreferencesTab = .appearance

    var body: some View {
        TabView(selection: $selectedTab) {
            appearanceSettings
                .tabItem { Label("Appearance", systemImage: "paintpalette") }
                .tag(PreferencesTab.appearance)

            controlsSettings
                .tabItem { Label("Controls", systemImage: "keyboard") }
                .tag(PreferencesTab.controls)

            remoteSettings
                .tabItem { Label("Remote", systemImage: "gamecontroller") }
                .tag(PreferencesTab.remote)
        }
        .frame(width: 520, height: 560)
        .onAppear { selectedTab = .appearance }
    }

    private var appearanceSettings: some View {
        PreferencesTabForm {
            Section("Theme") {
                ThemePickerView()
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

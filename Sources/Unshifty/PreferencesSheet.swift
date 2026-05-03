import SwiftUI

/// Minimal Cmd+, preferences. Only houses system integrations that genuinely
/// don't have a natural direct-manipulation home — the anchor itself owns
/// everything else (color, fade, alignment, mirror, anchor size, speed, etc.).
struct PreferencesSheet: View {
    @EnvironmentObject private var globalHotkeys: GlobalHotkeyManager
    @EnvironmentObject private var menuBar: MenuBarController
    @EnvironmentObject private var remote: RemoteControlManager

    var body: some View {
        Form {
            Section {
                Toggle(isOn: $globalHotkeys.enabled) {
                    Label("Global Hotkeys", systemImage: "keyboard")
                }
            } footer: {
                Text("⌘⌥Space toggles play/pause and ⌘⌥R resets scroll, even when Unshifty is in the background.")
            }

            Section {
                Toggle(isOn: $menuBar.enabled) {
                    Label("Menu Bar Item", systemImage: "menubar.rectangle")
                }
            } footer: {
                Text("Adds a small icon to the macOS menu bar with quick play/pause, reset, and speed controls.")
            }

            Section {
                Toggle(isOn: $remote.enabled) {
                    Label(remoteToggleLabel, systemImage: "gamecontroller")
                }
            } footer: {
                Text("Bluetooth/USB game-controller support. A = play/pause, B = reset, D-pad = nudge.")
            }
        }
        .formStyle(.grouped)
        .frame(width: 420, height: 360)
    }

    private var remoteToggleLabel: String {
        if remote.enabled, let name = remote.connectedControllerName {
            return "Game Controller — \(name)"
        }
        return "Game Controller"
    }
}

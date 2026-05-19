import SwiftUI

@main
struct UnshiftyApp: App {
    @StateObject private var library = ScriptLibrary()
    @StateObject private var playback = PlaybackEngine()
    @StateObject private var appearance = Appearance()
    @StateObject private var anchor = AnchorSettings()
    @StateObject private var chrome = ChromeVisibility()
    @StateObject private var coachmarks = CoachmarksState()
    @StateObject private var globalHotkeys = GlobalHotkeyManager()
    @StateObject private var menuBar = MenuBarController()
    @StateObject private var remote = RemoteControlManager()
    @StateObject private var themeManager = ThemeManager()
    @StateObject private var license = LicenseManager()

    var body: some Scene {
        WindowGroup("Unshifty", id: "teleprompter") {
            ContentView()
                .environmentObject(library)
                .environmentObject(playback)
                .environmentObject(appearance)
                .environmentObject(anchor)
                .environmentObject(chrome)
                .environmentObject(coachmarks)
                .environmentObject(globalHotkeys)
                .environmentObject(menuBar)
                .environmentObject(remote)
                .environmentObject(themeManager)
                .environmentObject(license)
                .environment(\.theme, themeManager.theme)
                .frame(minWidth: 900, minHeight: 600)
                .background(WindowConfigurator(
                    overlayMode: anchor.overlayMode,
                    clickThrough: anchor.clickThroughActive
                ))
                .onAppear {
                    library.onSelectionChange = { [weak playback] in
                        playback?.resetScroll()
                    }
                    globalHotkeys.onPlayPause = { [weak playback] in
                        playback?.togglePlayback()
                    }
                    globalHotkeys.onReset = { [weak playback] in
                        playback?.resetScroll()
                    }
                    menuBar.bind(playback: playback)
                    remote.onPlayPause = { [weak playback] in
                        playback?.togglePlayback()
                    }
                    remote.onReset = { [weak playback] in
                        playback?.resetScroll()
                    }
                    remote.onNudgeForward = { [weak playback, weak appearance] in
                        let step = CGFloat(appearance?.fontSize ?? 42) * 1.4
                        playback?.nudge(by: step)
                    }
                    remote.onNudgeBack = { [weak playback, weak appearance] in
                        let step = CGFloat(appearance?.fontSize ?? 42) * 1.4
                        playback?.nudge(by: -step)
                    }
                    themeManager.onPresetChanged = { [weak appearance] theme in
                        // A theme switch is a deliberate "fresh start" — reset the
                        // prompter surface to the new theme's defaults. Per-anchor
                        // overrides (set after the switch) still persist via the
                        // existing AnchorContextMenu picker.
                        appearance?.backgroundColor = theme.promptBackground
                        appearance?.textColor = theme.promptText
                    }

                    // Persisted toggles deferred their side effects until the
                    // callbacks above were wired. Activate them now.
                    globalHotkeys.restoreIfEnabled()
                    menuBar.restoreIfEnabled()
                    remote.restoreIfEnabled()
                }
        }
        .windowStyle(.hiddenTitleBar)
        .commands {
            TeleprompterCommands(
                library: library,
                playback: playback,
                appearance: appearance,
                anchor: anchor,
                coachmarks: coachmarks
            )
        }

        Window("Scripts", id: "script-editor") {
            ScriptEditorView()
                .environmentObject(library)
                .frame(minWidth: 840, minHeight: 620)
        }
        .defaultSize(width: 880, height: 680)
        .windowToolbarStyle(.unified)

        Settings {
            PreferencesSheet()
                .environmentObject(appearance)
                .environmentObject(playback)
                .environmentObject(anchor)
                .environmentObject(globalHotkeys)
                .environmentObject(menuBar)
                .environmentObject(remote)
                .environmentObject(themeManager)
                .environment(\.theme, themeManager.theme)
        }
    }
}

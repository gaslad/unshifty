import SwiftUI

@main
struct LookLensTeleprompterApp: App {
    @StateObject private var library = ScriptLibrary()
    @StateObject private var playback = PlaybackEngine()
    @StateObject private var appearance = Appearance()
    @StateObject private var lens = LensSettings()
    @StateObject private var globalHotkeys = GlobalHotkeyManager()
    @StateObject private var menuBar = MenuBarController()
    @StateObject private var remote = RemoteControlManager()

    var body: some Scene {
        WindowGroup("LookLens Teleprompter", id: "teleprompter") {
            ContentView()
                .environmentObject(library)
                .environmentObject(playback)
                .environmentObject(appearance)
                .environmentObject(lens)
                .environmentObject(globalHotkeys)
                .environmentObject(menuBar)
                .environmentObject(remote)
                .frame(minWidth: 900, minHeight: 600)
                .background(WindowConfigurator(
                    overlayMode: lens.overlayMode,
                    clickThrough: lens.clickThroughActive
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
                    menuBar.bind(playback: playback, lens: lens)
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
                lens: lens
            )
        }

        WindowGroup("Scripts", id: "script-editor") {
            ScriptEditorView()
                .environmentObject(library)
                .frame(minWidth: 720, minHeight: 480)
        }
        .defaultSize(width: 920, height: 580)
        .windowToolbarStyle(.unified)
    }
}

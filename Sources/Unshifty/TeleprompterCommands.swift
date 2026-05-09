import AppKit
import SwiftUI
import UniformTypeIdentifiers

struct TeleprompterCommands: Commands {
    @ObservedObject var library: ScriptLibrary
    @ObservedObject var playback: PlaybackEngine
    @ObservedObject var appearance: Appearance
    @ObservedObject var anchor: AnchorSettings
    @ObservedObject var coachmarks: CoachmarksState

    var body: some Commands {
        CommandGroup(replacing: .appInfo) {
            Button("About Unshifty") {
                NSApplication.shared.orderFrontStandardAboutPanel(options: [
                    .applicationVersion: BuildInfo.version,
                    .version: ""
                ])
            }
        }

        CommandGroup(replacing: .newItem) {
            Button("New Script") {
                library.createScript()
            }
            .keyboardShortcut("n", modifiers: [.command])

            Button("Open Script…") {
                openImportPanel()
            }
            .keyboardShortcut("o", modifiers: [.command])

            Divider()

            OpenScriptEditorButton(library: library)

            Divider()

            Button("Save Script") {
                library.saveCurrentScript()
            }
            .keyboardShortcut("s", modifiers: [.command])
        }

        CommandMenu("Teleprompter") {
            // Note: the visible space-bar binding is delivered via
            // `KeyboardEventMonitor` in ContentView. SwiftUI's `keyboardShortcut`
            // does not reliably fire for an unmodified Space on macOS, but we
            // expose ⌘P here so the menu still has a discoverable shortcut.
            Button(playback.isPlaying ? "Pause" : "Play") {
                playback.togglePlayback()
            }
            .keyboardShortcut("p", modifiers: [.command])

            Divider()

            Button("Slower") {
                playback.adjustSpeed(by: -8)
            }
            .keyboardShortcut("[", modifiers: [])

            Button("Faster") {
                playback.adjustSpeed(by: 8)
            }
            .keyboardShortcut("]", modifiers: [])

            Divider()

            Button("Smaller Text") {
                appearance.adjustFontSize(by: -3)
            }
            .keyboardShortcut("-", modifiers: [.command])

            Button("Larger Text") {
                appearance.adjustFontSize(by: 3)
            }
            .keyboardShortcut("+", modifiers: [.command])

            Divider()

            Button("Toggle Fade") {
                appearance.fadeEnabled.toggle()
            }
            .keyboardShortcut("f", modifiers: [])

            Button("Reset Scroll") {
                playback.resetScroll()
            }
            .keyboardShortcut("r", modifiers: [.command])

            Divider()

            Button("Mirror Horizontally") {
                anchor.mirrorHorizontal.toggle()
            }
            .keyboardShortcut("m", modifiers: [])

            Button("Mirror Vertically") {
                anchor.mirrorVertical.toggle()
            }
            .keyboardShortcut("m", modifiers: [.shift])

            Button("Toggle Overlay Window") {
                anchor.overlayMode.toggle()
            }
            .keyboardShortcut("o", modifiers: [.shift])

            Divider()

            Button("Nudge Forward") {
                playback.nudge(by: CGFloat(appearance.fontSize) * 1.4)
            }
            .keyboardShortcut(.downArrow, modifiers: [])

            Button("Nudge Back") {
                playback.nudge(by: -CGFloat(appearance.fontSize) * 1.4)
            }
            .keyboardShortcut(.upArrow, modifiers: [])

            Button("Page Forward") {
                playback.nudge(by: CGFloat(appearance.fontSize) * 8)
            }
            .keyboardShortcut(.pageDown, modifiers: [])

            Button("Page Back") {
                playback.nudge(by: -CGFloat(appearance.fontSize) * 8)
            }
            .keyboardShortcut(.pageUp, modifiers: [])

            Divider()

            Button("Next Heading") {
                jumpToHeading(direction: .forward)
            }
            .keyboardShortcut(.downArrow, modifiers: [.shift])

            Button("Previous Heading") {
                jumpToHeading(direction: .backward)
            }
            .keyboardShortcut(.upArrow, modifiers: [.shift])

            Divider()

            Menu("Switch Script") {
                if library.scripts.isEmpty {
                    Text("No scripts")
                } else {
                    let visibleScripts = Array(library.scripts.prefix(9))
                    let shortcuts: [KeyEquivalent] = ["1", "2", "3", "4", "5", "6", "7", "8", "9"]
                    ForEach(Array(visibleScripts.enumerated()), id: \.element.id) { index, script in
                        Button(script.title) {
                            library.selectScript(script.id)
                        }
                        .keyboardShortcut(shortcuts[index], modifiers: [.command])
                    }
                }
            }
        }

        CommandGroup(after: .windowArrangement) {
            Menu("Move to Display") {
                ForEach(Array(NSScreen.screens.enumerated()), id: \.offset) { index, screen in
                    Button(displayLabel(index: index, screen: screen)) {
                        moveTeleprompterWindow(to: screen)
                    }
                }
            }
        }

        CommandGroup(after: .help) {
            Button("Show Gesture Hints") {
                coachmarks.show()
            }
        }
    }

    private enum NavDirection { case forward, backward }

    private func jumpToHeading(direction: NavDirection) {
        let positions = appearance.headingOffsets(in: library.renderedLines)
        guard !positions.isEmpty else { return }
        let current = playback.currentOffset(at: Date())

        switch direction {
        case .forward:
            if let next = positions.first(where: { $0 > current + 4 }) {
                playback.setOffset(next)
            }
        case .backward:
            if let prev = positions.last(where: { $0 < current - 4 }) {
                playback.setOffset(prev)
            } else {
                playback.setOffset(0)
            }
        }
    }

    private func displayLabel(index: Int, screen: NSScreen) -> String {
        let name = screen.localizedName.isEmpty ? "Display \(index + 1)" : screen.localizedName
        return "\(name) — \(Int(screen.frame.width))×\(Int(screen.frame.height))"
    }

    private func moveTeleprompterWindow(to screen: NSScreen) {
        guard let window = NSApp.windows.first(where: { $0.identifier?.rawValue == "teleprompter" })
            ?? NSApp.windows.first(where: { $0.title == "Unshifty" }) else { return }

        let wasFullScreen = window.styleMask.contains(.fullScreen)

        if wasFullScreen {
            // Capture the token returned by addObserver so the closure can remove
            // exactly its own registration. The previous implementation passed
            // `self` (a struct) to removeObserver, which silently no-op'd and
            // leaked one observer per "Move to Display" call.
            //
            // The holder is a class so the @Sendable closure can read the token
            // that's assigned after the closure is created. All access happens on
            // the main queue, so the unchecked Sendable conformance is safe.
            let holder = NotificationTokenHolder()
            holder.token = NotificationCenter.default.addObserver(
                forName: NSWindow.didExitFullScreenNotification,
                object: window,
                queue: .main
            ) { _ in
                if let token = holder.token {
                    NotificationCenter.default.removeObserver(token)
                }
                window.setFrame(screen.frame, display: true, animate: false)
                window.toggleFullScreen(nil)
            }
            window.toggleFullScreen(nil)
        } else {
            window.setFrame(screen.frame, display: true, animate: false)
        }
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
}

private struct OpenScriptEditorButton: View {
    @ObservedObject var library: ScriptLibrary
    @Environment(\.openWindow) private var openWindow

    var body: some View {
        Button("Open Scripts…") {
            library.requestEditorOpenForSelectedScript()
            openWindow(id: "script-editor")
        }
        .keyboardShortcut("e", modifiers: [.command])
    }
}

/// Holds an addObserver token so the observer's own block can read it. The class
/// box exists to satisfy `@Sendable` capture rules — the value is set on the same
/// thread that creates the holder and read on the .main queue, so the unchecked
/// Sendable conformance is correct in this single-writer-then-single-reader use.
final class NotificationTokenHolder: @unchecked Sendable {
    var token: NSObjectProtocol?
}

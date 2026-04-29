import AppKit
import Combine
import SwiftUI

/// Optional NSStatusItem in the menu bar. When enabled, gives the user a
/// system-wide handle on the most common controls (play/pause, reset, speed,
/// show controls) without needing to focus the prompter window. The icon
/// reflects play state so the user can see at a glance whether the prompter is
/// rolling.
@MainActor
final class MenuBarController: NSObject, ObservableObject {
    @Published var enabled: Bool {
        didSet {
            guard oldValue != enabled else { return }
            Persistence.write(enabled, forKey: Self.enabledKey)
            if enabled { install() } else { uninstall() }
        }
    }

    private weak var playback: PlaybackEngine?
    private weak var lens: LensSettings?

    private var statusItem: NSStatusItem?
    private var playbackCancellables: Set<AnyCancellable> = []

    private static let enabledKey = "menuBar.enabled"

    override init() {
        // Load preference but defer install — callers bind() the playback /
        // lens references in .onAppear, so installing here would create a menu
        // that can't dispatch yet. `restoreIfEnabled()` flips the switch once
        // wiring is complete.
        self.enabled = Persistence.read(Self.enabledKey, default: false)
        super.init()
    }

    func bind(playback: PlaybackEngine, lens: LensSettings) {
        self.playback = playback
        self.lens = lens

        if enabled {
            // Re-subscribe to the new playback's publishers if we re-bind after
            // the status item is already showing.
            subscribeToPlaybackPublishers()
        }
    }

    /// Honors a previously-saved enabled state once `bind()` has been called.
    func restoreIfEnabled() {
        if enabled, statusItem == nil {
            install()
        }
    }

    private func install() {
        let item = NSStatusBar.system.statusItem(withLength: NSStatusItem.variableLength)
        applyIcon(to: item, isPlaying: playback?.isPlaying ?? false)

        let menu = NSMenu()
        menu.delegate = self
        item.menu = menu
        statusItem = item

        subscribeToPlaybackPublishers()
    }

    private func uninstall() {
        playbackCancellables.removeAll()

        if let item = statusItem {
            NSStatusBar.system.removeStatusItem(item)
            statusItem = nil
        }
    }

    private func subscribeToPlaybackPublishers() {
        playbackCancellables.removeAll()

        guard let playback else { return }

        playback.$isPlaying
            .receive(on: RunLoop.main)
            .sink { [weak self] isPlaying in
                guard let self, let item = self.statusItem else { return }
                self.applyIcon(to: item, isPlaying: isPlaying)
            }
            .store(in: &playbackCancellables)
    }

    /// Configures the status-item button. Falls back to a literal title glyph if
    /// the SF Symbol can't be resolved (an unconfigured `variableLength` status
    /// item with a nil image renders zero-width and looks like the toggle did
    /// nothing — that's the bug we're guarding against).
    private func applyIcon(to item: NSStatusItem, isPlaying: Bool) {
        guard let button = item.button else { return }

        let symbolName = isPlaying ? "pause.fill" : "play.fill"
        let config = NSImage.SymbolConfiguration(pointSize: 13, weight: .medium)

        if let image = NSImage(systemSymbolName: symbolName, accessibilityDescription: "LookLens Teleprompter")?
            .withSymbolConfiguration(config) {
            image.isTemplate = true
            button.image = image
            button.title = ""
            button.imagePosition = .imageOnly
        } else {
            button.image = nil
            button.title = isPlaying ? "▌▌" : "▶"
        }
    }

    @objc private func handlePlayPause() { playback?.togglePlayback() }
    @objc private func handleReset() { playback?.resetScroll() }
    @objc private func handleSlower() { playback?.adjustSpeed(by: -8) }
    @objc private func handleFaster() { playback?.adjustSpeed(by: 8) }

    @objc private func handleShowControls() {
        lens?.controlsVisible = true
        NSApp.activate(ignoringOtherApps: true)
    }
}

extension MenuBarController: NSMenuDelegate {
    nonisolated func menuNeedsUpdate(_ menu: NSMenu) {
        // NSMenu callbacks are delivered on main, but the protocol is non-isolated.
        // Hop explicitly so the rebuild lives on @MainActor.
        MainActor.assumeIsolated {
            rebuildMenu(menu)
        }
    }

    private func rebuildMenu(_ menu: NSMenu) {
        menu.removeAllItems()
        guard let playback else { return }

        let playPauseItem = NSMenuItem(
            title: playback.isPlaying ? "Pause" : "Play",
            action: #selector(handlePlayPause),
            keyEquivalent: ""
        )
        playPauseItem.target = self
        menu.addItem(playPauseItem)

        let resetItem = NSMenuItem(title: "Reset", action: #selector(handleReset), keyEquivalent: "")
        resetItem.target = self
        menu.addItem(resetItem)

        menu.addItem(.separator())

        let slowerItem = NSMenuItem(title: "Slower", action: #selector(handleSlower), keyEquivalent: "")
        slowerItem.target = self
        menu.addItem(slowerItem)

        let fasterItem = NSMenuItem(title: "Faster", action: #selector(handleFaster), keyEquivalent: "")
        fasterItem.target = self
        menu.addItem(fasterItem)

        let speedItem = NSMenuItem(
            title: "Speed: \(Int(playback.speed)) pt/s",
            action: nil,
            keyEquivalent: ""
        )
        speedItem.isEnabled = false
        menu.addItem(speedItem)

        menu.addItem(.separator())

        let showItem = NSMenuItem(
            title: "Show Controls & Bring Forward",
            action: #selector(handleShowControls),
            keyEquivalent: ""
        )
        showItem.target = self
        menu.addItem(showItem)

        menu.addItem(.separator())

        let quitItem = NSMenuItem(
            title: "Quit LookLens Teleprompter",
            action: #selector(NSApplication.terminate(_:)),
            keyEquivalent: "q"
        )
        menu.addItem(quitItem)
    }
}

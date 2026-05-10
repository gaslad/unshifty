import Combine
import SwiftUI

/// Owns the active `ThemePresetID`, persists it via the existing `Persistence`
/// helpers, and notifies `Appearance` when the user picks a different preset
/// so the prompter background/text reset to the new theme's defaults.
@MainActor
final class ThemeManager: ObservableObject {
    @Published var preset: ThemePresetID = .toxicDark

    /// Fired when the user picks a new preset. `UnshiftyApp` wires this to
    /// reset `Appearance.backgroundColor` / `textColor` to the new theme's
    /// prompter surface — so a theme switch re-skins the prompter too.
    var onPresetChanged: ((Theme) -> Void)?

    var theme: Theme { Theme.preset(preset) }

    private var cancellables = Set<AnyCancellable>()

    init() {
        load()
        bind()
    }

    private func load() {
        preset = Persistence.readEnum(Keys.preset, default: preset)
    }

    private func bind() {
        // dropFirst() so we don't immediately re-save the value we just loaded.
        $preset
            .dropFirst()
            .sink { [weak self] newValue in
                Persistence.writeEnum(newValue, forKey: Keys.preset)
                self?.onPresetChanged?(Theme.preset(newValue))
            }
            .store(in: &cancellables)
    }

    private enum Keys {
        static let preset = "appearance.themePreset"
    }
}

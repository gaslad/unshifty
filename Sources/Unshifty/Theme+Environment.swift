import SwiftUI

/// SwiftUI environment key exposing the active `Theme` as `\.theme`.
///
/// Two propagation paths coexist by design:
/// - `\.theme` (this file) is the value-type read path for view code:
///   `@Environment(\.theme) var theme` → `theme.primary`, `theme.ink`, etc.
/// - `ThemeManager` is the reference-type write path the picker UI binds to.
///
/// `UnshiftyApp` injects `ThemeManager` via `.environmentObject` and re-injects
/// `\.theme` from `themeManager.theme` on every render, so a preset change
/// fans out through the value-type read path automatically.
private struct ThemeKey: EnvironmentKey {
    static let defaultValue: Theme = .default
}

extension EnvironmentValues {
    var theme: Theme {
        get { self[ThemeKey.self] }
        set { self[ThemeKey.self] = newValue }
    }
}

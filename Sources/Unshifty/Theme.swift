import SwiftUI

/// Stable identifier for a theme preset. The raw value matches the YAML
/// filename in `brand/themes/<id>.yaml` and is used as the `appearance.themePreset`
/// UserDefaults value.
enum ThemePresetID: String, CaseIterable, Identifiable {
    case toxicDark = "toxic_dark"
    case toxicLight = "toxic_light"
    case forestDark = "forest_dark"
    case cobaltDark = "cobalt_dark"
    case vaporLight = "vapor_light"
    case monoLight = "mono_light"
    case cherryCola = "cherry_cola"
    case cosmosMarble = "cosmos_marble"
    case candyBlush = "candy_blush"
    case boringBlack = "boring_black"
    case boringGrey = "boring_grey"
    case boringWhite = "boring_white"

    var id: String { rawValue }
}

/// Mood drives shell composition. The prompter surface is independent — see
/// `Theme.promptBackground` / `Theme.promptText`.
enum ThemeMood: String {
    case dark
    case light
}

/// A resolved set of brand color tokens plus prompter surface choice. The
/// derived tokens (`textOnInk`, `textOnPaper`, mutes, semantic, borders,
/// overlay) are computed properties on `Theme` from the brand tokens by the
/// same rule the default uses — never hand-authored per preset.
struct Theme: Equatable {
    let id: ThemePresetID
    let displayName: String
    let mood: ThemeMood

    // Brand tokens (the only values a preset overrides).
    let ink: Color
    let inkDeep: Color
    let paper: Color
    let paperMist: Color
    let primary: Color
    let primaryHover: Color
    let primaryPressed: Color
    let primaryGlow: Color
    let secondary: Color
    let garnet: Color

    // Prompter surface (per-preset choice — `ink` or `paper`).
    let promptBackground: Color
    let promptText: Color

    // ---- Derived tokens (rule-driven, identical across presets) ----

    var textOnInk: Color { paper }
    var textOnPaper: Color { ink }
    var textOnInkMuted: Color { paper.opacity(0.70) }
    var textOnPaperMuted: Color { ink.opacity(0.60) }

    var borderSubtle: Color { ink.opacity(0.08) }
    var borderStrong: Color { ink.opacity(0.20) }
    var borderOnDark: Color { paper.opacity(0.12) }
    var surfaceOverlay: Color { ink.opacity(0.80) }

    // Semantic — fixed across presets per DESIGN.md.
    var success: Color { Color(.sRGB, red: 0x4F / 255.0, green: 0x8A / 255.0, blue: 0x6B / 255.0, opacity: 1) }
    var warning: Color { Color(.sRGB, red: 0xD4 / 255.0, green: 0x9A / 255.0, blue: 0x2E / 255.0, opacity: 1) }
    var error: Color { garnet }
    var info: Color { secondary }
}

extension Theme {
    /// The default preset. `toxic_dark` is the brand default — marketing,
    /// App Store screenshots, and first-run launch all use this.
    static var `default`: Theme { ThemePresets.toxicDark }

    /// Locked presets in display order.
    static var allPresets: [Theme] {
        [
            ThemePresets.toxicDark,
            ThemePresets.forestDark,
            ThemePresets.cobaltDark,
            ThemePresets.toxicLight,
            ThemePresets.vaporLight,
            ThemePresets.monoLight,
            ThemePresets.cherryCola,
            ThemePresets.cosmosMarble,
            ThemePresets.candyBlush,
            ThemePresets.boringBlack,
            ThemePresets.boringGrey,
            ThemePresets.boringWhite
        ]
    }

    /// Lookup by identifier. Falls back to default for unknown ids (e.g., a
    /// stale UserDefaults value left over from a removed preset).
    static func preset(_ id: ThemePresetID) -> Theme {
        switch id {
        case .toxicDark:  return ThemePresets.toxicDark
        case .toxicLight: return ThemePresets.toxicLight
        case .forestDark: return ThemePresets.forestDark
        case .cobaltDark: return ThemePresets.cobaltDark
        case .vaporLight: return ThemePresets.vaporLight
        case .monoLight:  return ThemePresets.monoLight
        case .cherryCola: return ThemePresets.cherryCola
        case .cosmosMarble: return ThemePresets.cosmosMarble
        case .candyBlush: return ThemePresets.candyBlush
        case .boringBlack: return ThemePresets.boringBlack
        case .boringGrey: return ThemePresets.boringGrey
        case .boringWhite: return ThemePresets.boringWhite
        }
    }
}

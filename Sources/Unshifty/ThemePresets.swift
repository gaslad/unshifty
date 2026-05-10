import SwiftUI

/// The six locked presets, hand-mirrored from `brand/themes/*.yaml`. The YAML
/// files are the canonical spec; this file mirrors them. Round-trip tests in
/// `ThemeTests.swift` enforce that the two stay in sync.
///
/// `Color(.sRGB, …)` is the only place hex values are permitted in source —
/// these are token *definitions*, not *call sites*.
enum ThemePresets {

    // MARK: Helpers

    /// Decodes a 6-digit hex (e.g. "FF6037") to an sRGB `Color` at full alpha.
    private static func hex(_ hex: String) -> Color {
        let value = UInt32(hex, radix: 16) ?? 0
        let r = Double((value >> 16) & 0xFF) / 255.0
        let g = Double((value >> 8) & 0xFF) / 255.0
        let b = Double(value & 0xFF) / 255.0
        return Color(.sRGB, red: r, green: g, blue: b, opacity: 1)
    }

    /// Decodes an 8-digit hex with alpha (e.g. "FF603766") to an sRGB `Color`.
    private static func hex8(_ hex: String) -> Color {
        let value = UInt32(hex, radix: 16) ?? 0
        let r = Double((value >> 24) & 0xFF) / 255.0
        let g = Double((value >> 16) & 0xFF) / 255.0
        let b = Double((value >> 8) & 0xFF) / 255.0
        let a = Double(value & 0xFF) / 255.0
        return Color(.sRGB, red: r, green: g, blue: b, opacity: a)
    }

    // MARK: Presets

    static let toxicDark = Theme(
        id: .toxicDark,
        displayName: "Toxic Dark",
        mood: .dark,
        ink: hex("3C0016"),                 // Burgundy Brown reference background
        inkDeep: hex("26000E"),
        paper: hex("FFF1EF"),
        paperMist: hex("FFDAD6"),
        primary: hex("FF2A27"),             // Bright reference red, adjusted for AA contrast
        primaryHover: hex("FF4A42"),
        primaryPressed: hex("E0181E"),
        primaryGlow: hex8("FF2A2766"),
        secondary: hex("FF6B61"),
        garnet: hex("7A0820"),
        promptBackground: hex("3C0016"),    // ink
        promptText: hex("FF2A27")           // primary — bright red on burgundy brown, AA (4.66:1) night-mode
    )

    static let toxicLight = Theme(
        id: .toxicLight,
        displayName: "Toxic Light",
        mood: .light,
        ink: hex("351E1C"),
        inkDeep: hex("1A0E0D"),
        paper: hex("F5F4ED"),
        paperMist: hex("ECECDC"),
        primary: hex("FF6037"),
        primaryHover: hex("FF7A55"),
        primaryPressed: hex("E04A24"),
        primaryGlow: hex8("FF603766"),
        secondary: hex("A0C9CB"),
        garnet: hex("733635"),
        promptBackground: hex("351E1C"),    // ink
        promptText: hex("F5F4ED")           // text-on-ink
    )

    static let forestDark = Theme(
        id: .forestDark,
        displayName: "Forest Dark",
        mood: .dark,
        ink: hex("2C461F"),                 // Irish Moss reference green
        inkDeep: hex("1B2D13"),
        paper: hex("F4FFFC"),
        paperMist: hex("DDEDE9"),
        primary: hex("95B1AD"),             // reference blue-gray text, lifted for AA contrast
        primaryHover: hex("ABC8C4"),
        primaryPressed: hex("7F9996"),
        primaryGlow: hex8("95B1AD66"),
        secondary: hex("9CB8B4"),
        garnet: hex("1F3517"),
        promptBackground: hex("2C461F"),    // ink
        promptText: hex("95B1AD")           // primary — blue-gray on Irish Moss, AA (4.58:1)
    )

    static let cobaltDark = Theme(
        id: .cobaltDark,
        displayName: "Tokyo Night",
        mood: .dark,
        ink: hex("330414"),                 // Reference dark, lowered slightly for AA with Bright Red Plus
        inkDeep: hex("1F000C"),
        paper: hex("FFF1EF"),
        paperMist: hex("FFDAD6"),
        primary: hex("F92424"),             // Bright Red Plus
        primaryHover: hex("FF423A"),
        primaryPressed: hex("D7191D"),
        primaryGlow: hex8("F9242466"),
        secondary: hex("FF6257"),
        garnet: hex("7A0820"),
        promptBackground: hex("F92424"),    // primary — Bright Red Plus reference background
        promptText: hex("330414")           // text-on-paper — dark ink on red, AA (4.54:1)
    )

    static let vaporLight = Theme(
        id: .vaporLight,
        displayName: "Vapor Light",
        mood: .light,
        ink: hex("351E1C"),
        inkDeep: hex("1A0E0D"),
        paper: hex("F5F4ED"),
        paperMist: hex("ECECDC"),
        primary: hex("469FA4"),             // Aqua Mist deep — teal derived from secondary
        primaryHover: hex("53B0B6"),
        primaryPressed: hex("3B878B"),
        primaryGlow: hex8("469FA466"),
        secondary: hex("A0C9CB"),
        garnet: hex("733635"),
        promptBackground: hex("F5F4ED"),    // paper
        promptText: hex("351E1C")           // text-on-paper (= ink)
    )

    static let monoLight = Theme(
        id: .monoLight,
        displayName: "Mono Light",
        mood: .light,
        ink: hex("351E1C"),
        inkDeep: hex("1A0E0D"),
        paper: hex("F5F4ED"),
        paperMist: hex("ECECDC"),
        primary: hex("D27A79"),             // Garnet light — warm rose derived from garnet
        primaryHover: hex("DA9190"),
        primaryPressed: hex("C95F5E"),
        primaryGlow: hex8("D27A7966"),
        secondary: hex("ECECDC"),           // Amazon Mist — near-neutral for minimal character
        garnet: hex("733635"),
        promptBackground: hex("F5F4ED"),    // paper
        promptText: hex("351E1C")           // text-on-paper (= ink)
    )
}

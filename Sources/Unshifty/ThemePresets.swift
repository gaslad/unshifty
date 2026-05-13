import SwiftUI

/// The locked presets, hand-mirrored from `brand/themes/*.yaml`. The YAML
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
        ink: hex("351E1C"),                 // Black Kite — brand dark, matches website ink
        inkDeep: hex("1A0E0D"),
        paper: hex("F5F4ED"),               // Morning Snow — brand light
        paperMist: hex("ECECDC"),           // Amazon Mist
        primary: hex("FF6037"),             // Toxic Orange — Anchor ring + brand primary
        primaryHover: hex("FF7A55"),
        primaryPressed: hex("E04A24"),
        primaryGlow: hex8("FF603766"),
        secondary: hex("A0C9CB"),           // Aqua Mist
        garnet: hex("733635"),
        promptBackground: hex("351E1C"),    // ink — Black Kite
        promptText: hex("F5F4ED")           // text-on-ink (= paper) — Morning Snow on Black Kite, AAA
    )

    static let toxicLight = Theme(
        id: .toxicLight,
        displayName: "Toxic Light",
        mood: .light,
        ink: hex("130202"),
        inkDeep: hex("090101"),
        paper: hex("EFE6DE"),               // Cream Vanilla reference background
        paperMist: hex("E4D8CF"),
        primary: hex("8E1B12"),             // sampled dark red text
        primaryHover: hex("A42A20"),
        primaryPressed: hex("74120C"),
        primaryGlow: hex8("8E1B1266"),
        secondary: hex("C77B70"),
        garnet: hex("6F140D"),
        promptBackground: hex("EFE6DE"),    // paper
        promptText: hex("8E1B12")           // primary — dark red on Cream Vanilla, AAA (7.36:1)
    )

    static let forestDark = Theme(
        id: .forestDark,
        displayName: "Forest Dark",
        mood: .dark,
        ink: hex("013220"),                 // Forest Night reference green
        inkDeep: hex("001F14"),
        paper: hex("F8FFFC"),
        paperMist: hex("DDEDE9"),
        primary: hex("FF5E5B"),             // Coral Red
        primaryHover: hex("FF7772"),
        primaryPressed: hex("E24745"),
        primaryGlow: hex8("FF5E5B66"),
        secondary: hex("FF8A84"),
        garnet: hex("01402A"),
        promptBackground: hex("013220"),    // ink
        promptText: hex("FF5E5B")           // primary — Coral Red on Forest Night, AA (4.74:1)
    )

    static let cobaltDark = Theme(
        id: .cobaltDark,
        displayName: "Tokyo Night",
        mood: .dark,
        ink: hex("100101"),                 // Void reference black
        inkDeep: hex("050000"),
        paper: hex("FFF1EF"),
        paperMist: hex("FFDAD6"),
        primary: hex("FF0033"),             // Void reference red text
        primaryHover: hex("FF2A4D"),
        primaryPressed: hex("D9002A"),
        primaryGlow: hex8("FF003366"),
        secondary: hex("FF4C63"),
        garnet: hex("7A001C"),
        promptBackground: hex("100101"),    // ink — Void black reference background
        promptText: hex("FF0033")           // primary — red on Void black, AA (5.16:1)
    )

    static let vaporLight = Theme(
        id: .vaporLight,
        displayName: "Vapor Light",
        mood: .light,
        ink: hex("29207F"),                 // Deep blue reference text
        inkDeep: hex("171052"),
        paper: hex("F7F7FF"),               // Ghost White reference background
        paperMist: hex("ECECFA"),
        primary: hex("918CF6"),
        primaryHover: hex("A29DFF"),
        primaryPressed: hex("756DE0"),
        primaryGlow: hex8("918CF666"),
        secondary: hex("A4A0F5"),
        garnet: hex("342070"),
        promptBackground: hex("F7F7FF"),    // paper
        promptText: hex("29207F")           // text-on-paper (= ink) — deep blue on Ghost White, AAA (12.26:1)
    )

    static let monoLight = Theme(
        id: .monoLight,
        displayName: "Berry Light",
        mood: .light,
        ink: hex("120D10"),                 // Near-black reference text
        inkDeep: hex("070405"),
        paper: hex("E7B7C2"),               // Berry reference background
        paperMist: hex("DCA8B5"),
        primary: hex("B9667F"),
        primaryHover: hex("CA7C94"),
        primaryPressed: hex("9C4E68"),
        primaryGlow: hex8("B9667F66"),
        secondary: hex("D78CA0"),
        garnet: hex("4C102B"),
        promptBackground: hex("E7B7C2"),    // paper
        promptText: hex("120D10")           // text-on-paper (= ink) — near-black on Berry, AAA (10.96:1)
    )

    static let cherryCola = Theme(
        id: .cherryCola,
        displayName: "Cherry Cola",
        mood: .dark,
        ink: hex("9A0002"),                 // Cherry Cola reference red
        inkDeep: hex("5E0001"),
        paper: hex("F5F4ED"),
        paperMist: hex("EADDD6"),
        primary: hex("EEE6DF"),             // Cream reference text
        primaryHover: hex("FFF1EA"),
        primaryPressed: hex("D8C5BD"),
        primaryGlow: hex8("EEE6DF66"),
        secondary: hex("F5C4BC"),
        garnet: hex("5E0001"),
        promptBackground: hex("9A0002"),    // ink
        promptText: hex("EEE6DF")           // primary — cream on Cherry Cola, AAA (7.17:1)
    )

    static let cosmosMarble = Theme(
        id: .cosmosMarble,
        displayName: "Cosmos Marble",
        mood: .light,
        ink: hex("631716"),                 // Dark red reference text
        inkDeep: hex("3B0B0B"),
        paper: hex("F6FAFC"),
        paperMist: hex("D7E8F0"),
        primary: hex("74A5BE"),             // Cosmos Marble reference blue
        primaryHover: hex("8CB7CD"),
        primaryPressed: hex("5F8FAA"),
        primaryGlow: hex8("74A5BE66"),
        secondary: hex("A8C9D8"),
        garnet: hex("4E0F0E"),
        promptBackground: hex("74A5BE"),    // primary
        promptText: hex("631716")           // text-on-paper (= ink) — dark red on Cosmos Marble, AA (4.73:1)
    )

    static let candyBlush = Theme(
        id: .candyBlush,
        displayName: "Candy Blush",
        mood: .light,
        ink: hex("120D10"),
        inkDeep: hex("070405"),
        paper: hex("ED7ABD"),               // Pink reference background
        paperMist: hex("F2A4CC"),
        primary: hex("FFE7C0"),             // Candy Blush reference text
        primaryHover: hex("FFF0D6"),
        primaryPressed: hex("EED2A8"),
        primaryGlow: hex8("FFE7C066"),
        secondary: hex("F2A4CC"),
        garnet: hex("4A1034"),
        promptBackground: hex("ED7ABD"),    // paper — reference pink
        promptText: hex("FFE7C0")           // primary — Candy Blush yellow on pink, visual match
    )

    static let boringBlack = Theme(
        id: .boringBlack,
        displayName: "Boring Black",
        mood: .dark,
        ink: hex("0A0A0A"),
        inkDeep: hex("000000"),
        paper: hex("F2F2F2"),
        paperMist: hex("D9D9D9"),
        primary: hex("808080"),
        primaryHover: hex("969696"),
        primaryPressed: hex("6B6B6B"),
        primaryGlow: hex8("80808066"),
        secondary: hex("B3B3B3"),
        garnet: hex("3A3A3A"),
        promptBackground: hex("0A0A0A"),    // ink
        promptText: hex("F2F2F2")           // text-on-ink — practical max readability
    )

    static let boringGrey = Theme(
        id: .boringGrey,
        displayName: "Boring Grey",
        mood: .light,
        ink: hex("111111"),
        inkDeep: hex("060606"),
        paper: hex("DDDDDD"),
        paperMist: hex("C8C8C8"),
        primary: hex("7C7C7C"),
        primaryHover: hex("909090"),
        primaryPressed: hex("676767"),
        primaryGlow: hex8("7C7C7C66"),
        secondary: hex("A0A0A0"),
        garnet: hex("4A4A4A"),
        promptBackground: hex("DDDDDD"),    // paper
        promptText: hex("111111")           // text-on-paper
    )

    static let boringWhite = Theme(
        id: .boringWhite,
        displayName: "Boring White",
        mood: .light,
        ink: hex("111111"),
        inkDeep: hex("050505"),
        paper: hex("FFFFFF"),
        paperMist: hex("EEEEEE"),
        primary: hex("808080"),
        primaryHover: hex("969696"),
        primaryPressed: hex("6B6B6B"),
        primaryGlow: hex8("80808066"),
        secondary: hex("A6A6A6"),
        garnet: hex("4D4D4D"),
        promptBackground: hex("FFFFFF"),    // paper
        promptText: hex("111111")           // text-on-paper
    )
}

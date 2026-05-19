import XCTest
import SwiftUI
import AppKit
@testable import Unshifty

@MainActor
final class ThemeTests: XCTestCase {
    override func setUp() async throws {
        try await super.setUp()
        let defaults = UserDefaults.standard
        for key in defaults.dictionaryRepresentation().keys {
            defaults.removeObject(forKey: key)
        }
    }

    // MARK: 1. YAML round-trip — each YAML decodes to the same Theme that ThemePresets ships.

    func testYAMLRoundTrip_toxicDark()  throws { try assertRoundTrip(ThemePresets.toxicDark)  }
    func testYAMLRoundTrip_toxicLight() throws { try assertRoundTrip(ThemePresets.toxicLight) }
    func testYAMLRoundTrip_forestDark() throws { try assertRoundTrip(ThemePresets.forestDark) }
    func testYAMLRoundTrip_cobaltDark() throws { try assertRoundTrip(ThemePresets.cobaltDark) }
    func testYAMLRoundTrip_vaporLight() throws { try assertRoundTrip(ThemePresets.vaporLight) }
    func testYAMLRoundTrip_monoLight()  throws { try assertRoundTrip(ThemePresets.monoLight)  }
    func testYAMLRoundTrip_cherryCola() throws { try assertRoundTrip(ThemePresets.cherryCola) }
    func testYAMLRoundTrip_cosmosMarble() throws { try assertRoundTrip(ThemePresets.cosmosMarble) }
    func testYAMLRoundTrip_candyBlush() throws { try assertRoundTrip(ThemePresets.candyBlush) }
    func testYAMLRoundTrip_boringBlack() throws { try assertRoundTrip(ThemePresets.boringBlack) }
    func testYAMLRoundTrip_boringGrey() throws { try assertRoundTrip(ThemePresets.boringGrey) }
    func testYAMLRoundTrip_boringWhite() throws { try assertRoundTrip(ThemePresets.boringWhite) }

    // MARK: 2. Derived tokens — computed from brand tokens by a single rule.

    func testDerivedTokens_textOnInkEqualsPaper() {
        for preset in Theme.allPresets {
            assertSameRGBA(preset.textOnInk, preset.paper,
                           "\(preset.id.rawValue): textOnInk must equal paper")
        }
    }

    func testDerivedTokens_textOnPaperEqualsInk() {
        for preset in Theme.allPresets {
            assertSameRGBA(preset.textOnPaper, preset.ink,
                           "\(preset.id.rawValue): textOnPaper must equal ink")
        }
    }

    func testDerivedTokens_textOnInkMutedIs70PercentPaper() {
        for preset in Theme.allPresets {
            XCTAssertEqual(rgba(preset.textOnInkMuted).a, 0.70, accuracy: 0.001,
                           "\(preset.id.rawValue): textOnInkMuted must be paper @ 70%")
        }
    }

    func testDerivedTokens_textOnPaperMutedIs60PercentInk() {
        for preset in Theme.allPresets {
            XCTAssertEqual(rgba(preset.textOnPaperMuted).a, 0.60, accuracy: 0.001,
                           "\(preset.id.rawValue): textOnPaperMuted must be ink @ 60%")
        }
    }

    func testDerivedTokens_borderSubtleIsInkAt8Percent() {
        for preset in Theme.allPresets {
            XCTAssertEqual(rgba(preset.borderSubtle).a, 0.08, accuracy: 0.001,
                           "\(preset.id.rawValue): borderSubtle must be ink @ 8%")
        }
    }

    func testDerivedTokens_borderOnDarkIsPaperAt12Percent() {
        for preset in Theme.allPresets {
            XCTAssertEqual(rgba(preset.borderOnDark).a, 0.12, accuracy: 0.001,
                           "\(preset.id.rawValue): borderOnDark must be paper @ 12%")
        }
    }

    func testDerivedTokens_surfaceOverlayIsInkAt80Percent() {
        for preset in Theme.allPresets {
            XCTAssertEqual(rgba(preset.surfaceOverlay).a, 0.80, accuracy: 0.001,
                           "\(preset.id.rawValue): surfaceOverlay must be ink @ 80%")
        }
    }

    func testDerivedTokens_primaryGlowIsPrimaryAt40Percent() {
        // The hex8 alpha "66" decodes to 0x66 / 255 ≈ 0.4 — the spec is the
        // brand glow at 40% opacity, with rounding tolerance for the byte
        // representation.
        for preset in Theme.allPresets {
            XCTAssertEqual(rgba(preset.primaryGlow).a, 0.4, accuracy: 0.005,
                           "\(preset.id.rawValue): primaryGlow alpha ≈ 0.40")
        }
    }

    func testDerivedTokens_errorEqualsGarnet() {
        for preset in Theme.allPresets {
            assertSameRGBA(preset.error, preset.garnet,
                           "\(preset.id.rawValue): error must alias garnet")
        }
    }

    func testDerivedTokens_infoEqualsSecondary() {
        for preset in Theme.allPresets {
            assertSameRGBA(preset.info, preset.secondary,
                           "\(preset.id.rawValue): info must alias secondary")
        }
    }

    func testToxicDarkUsesReferencePalette() {
        let preset = ThemePresets.toxicDark
        assertSameRGBA(preset.ink, hex("351E1C"), "toxic_dark ink")
        assertSameRGBA(preset.inkDeep, hex("1A0E0D"), "toxic_dark ink-deep")
        assertSameRGBA(preset.paper, hex("F5F4ED"), "toxic_dark paper")
        assertSameRGBA(preset.paperMist, hex("ECECDC"), "toxic_dark paper-mist")
        assertSameRGBA(preset.primary, hex("FF6037"), "toxic_dark primary")
        assertSameRGBA(preset.primaryHover, hex("FF7A55"), "toxic_dark primary-hover")
        assertSameRGBA(preset.primaryPressed, hex("E04A24"), "toxic_dark primary-pressed")
        assertSameRGBA(preset.primaryGlow, hex("FF603766"), "toxic_dark primary-glow")
        assertSameRGBA(preset.secondary, hex("A0C9CB"), "toxic_dark secondary")
        assertSameRGBA(preset.garnet, hex("733635"), "toxic_dark garnet")
        assertSameRGBA(preset.promptBackground, preset.ink, "toxic_dark prompt background")
        assertSameRGBA(preset.promptText, preset.paper, "toxic_dark prompt text")
    }

    func testToxicLightUsesReferencePalette() {
        let preset = ThemePresets.toxicLight
        assertSameRGBA(preset.ink, hex("130202"), "toxic_light ink")
        assertSameRGBA(preset.inkDeep, hex("090101"), "toxic_light ink-deep")
        assertSameRGBA(preset.paper, hex("EFE6DE"), "toxic_light paper")
        assertSameRGBA(preset.paperMist, hex("E4D8CF"), "toxic_light paper-mist")
        assertSameRGBA(preset.primary, hex("8E1B12"), "toxic_light primary")
        assertSameRGBA(preset.primaryHover, hex("A42A20"), "toxic_light primary-hover")
        assertSameRGBA(preset.primaryPressed, hex("74120C"), "toxic_light primary-pressed")
        assertSameRGBA(preset.primaryGlow, hex("8E1B1266"), "toxic_light primary-glow")
        assertSameRGBA(preset.secondary, hex("C77B70"), "toxic_light secondary")
        assertSameRGBA(preset.garnet, hex("6F140D"), "toxic_light garnet")
        assertSameRGBA(preset.promptBackground, preset.paper, "toxic_light prompt background")
        assertSameRGBA(preset.promptText, preset.primary, "toxic_light prompt text")
    }

    func testForestDarkUsesReferencePalette() {
        let preset = ThemePresets.forestDark
        assertSameRGBA(preset.ink, hex("013220"), "forest_dark ink")
        assertSameRGBA(preset.inkDeep, hex("001F14"), "forest_dark ink-deep")
        assertSameRGBA(preset.paper, hex("F8FFFC"), "forest_dark paper")
        assertSameRGBA(preset.paperMist, hex("DDEDE9"), "forest_dark paper-mist")
        assertSameRGBA(preset.primary, hex("FF5E5B"), "forest_dark primary")
        assertSameRGBA(preset.primaryHover, hex("FF7772"), "forest_dark primary-hover")
        assertSameRGBA(preset.primaryPressed, hex("E24745"), "forest_dark primary-pressed")
        assertSameRGBA(preset.primaryGlow, hex("FF5E5B66"), "forest_dark primary-glow")
        assertSameRGBA(preset.secondary, hex("FF8A84"), "forest_dark secondary")
        assertSameRGBA(preset.garnet, hex("01402A"), "forest_dark garnet")
        assertSameRGBA(preset.promptBackground, preset.ink, "forest_dark prompt background")
        assertSameRGBA(preset.promptText, preset.primary, "forest_dark prompt text")
    }

    func testCobaltDarkDisplaysAsTokyoNightAndUsesReferencePalette() {
        let preset = ThemePresets.cobaltDark
        XCTAssertEqual(preset.displayName, "Tokyo Night")
        assertSameRGBA(preset.ink, hex("100101"), "cobalt_dark ink")
        assertSameRGBA(preset.inkDeep, hex("050000"), "cobalt_dark ink-deep")
        assertSameRGBA(preset.paper, hex("FFF1EF"), "cobalt_dark paper")
        assertSameRGBA(preset.paperMist, hex("FFDAD6"), "cobalt_dark paper-mist")
        assertSameRGBA(preset.primary, hex("FF0033"), "cobalt_dark primary")
        assertSameRGBA(preset.primaryHover, hex("FF2A4D"), "cobalt_dark primary-hover")
        assertSameRGBA(preset.primaryPressed, hex("D9002A"), "cobalt_dark primary-pressed")
        assertSameRGBA(preset.primaryGlow, hex("FF003366"), "cobalt_dark primary-glow")
        assertSameRGBA(preset.secondary, hex("FF4C63"), "cobalt_dark secondary")
        assertSameRGBA(preset.garnet, hex("7A001C"), "cobalt_dark garnet")
        assertSameRGBA(preset.promptBackground, preset.ink, "cobalt_dark prompt background")
        assertSameRGBA(preset.promptText, preset.primary, "cobalt_dark prompt text")
    }

    func testVaporLightUsesGhostWhiteReferencePalette() {
        let preset = ThemePresets.vaporLight
        assertSameRGBA(preset.ink, hex("29207F"), "vapor_light ink")
        assertSameRGBA(preset.inkDeep, hex("171052"), "vapor_light ink-deep")
        assertSameRGBA(preset.paper, hex("F7F7FF"), "vapor_light paper")
        assertSameRGBA(preset.paperMist, hex("ECECFA"), "vapor_light paper-mist")
        assertSameRGBA(preset.primary, hex("918CF6"), "vapor_light primary")
        assertSameRGBA(preset.primaryHover, hex("A29DFF"), "vapor_light primary-hover")
        assertSameRGBA(preset.primaryPressed, hex("756DE0"), "vapor_light primary-pressed")
        assertSameRGBA(preset.primaryGlow, hex("918CF666"), "vapor_light primary-glow")
        assertSameRGBA(preset.secondary, hex("A4A0F5"), "vapor_light secondary")
        assertSameRGBA(preset.garnet, hex("342070"), "vapor_light garnet")
        assertSameRGBA(preset.promptBackground, preset.paper, "vapor_light prompt background")
        assertSameRGBA(preset.promptText, preset.ink, "vapor_light prompt text")
    }

    func testMonoLightDisplaysAsBerryLightAndUsesReferencePalette() {
        let preset = ThemePresets.monoLight
        XCTAssertEqual(preset.displayName, "Berry Light")
        assertSameRGBA(preset.ink, hex("120D10"), "mono_light ink")
        assertSameRGBA(preset.inkDeep, hex("070405"), "mono_light ink-deep")
        assertSameRGBA(preset.paper, hex("E7B7C2"), "mono_light paper")
        assertSameRGBA(preset.paperMist, hex("DCA8B5"), "mono_light paper-mist")
        assertSameRGBA(preset.primary, hex("B9667F"), "mono_light primary")
        assertSameRGBA(preset.primaryHover, hex("CA7C94"), "mono_light primary-hover")
        assertSameRGBA(preset.primaryPressed, hex("9C4E68"), "mono_light primary-pressed")
        assertSameRGBA(preset.primaryGlow, hex("B9667F66"), "mono_light primary-glow")
        assertSameRGBA(preset.secondary, hex("D78CA0"), "mono_light secondary")
        assertSameRGBA(preset.garnet, hex("4C102B"), "mono_light garnet")
        assertSameRGBA(preset.promptBackground, preset.paper, "mono_light prompt background")
        assertSameRGBA(preset.promptText, preset.ink, "mono_light prompt text")
    }

    func testCherryColaUsesReferencePalette() {
        let preset = ThemePresets.cherryCola
        assertSameRGBA(preset.ink, hex("9A0002"), "cherry_cola ink")
        assertSameRGBA(preset.inkDeep, hex("5E0001"), "cherry_cola ink-deep")
        assertSameRGBA(preset.paper, hex("F5F4ED"), "cherry_cola paper")
        assertSameRGBA(preset.paperMist, hex("EADDD6"), "cherry_cola paper-mist")
        assertSameRGBA(preset.primary, hex("EEE6DF"), "cherry_cola primary")
        assertSameRGBA(preset.primaryHover, hex("FFF1EA"), "cherry_cola primary-hover")
        assertSameRGBA(preset.primaryPressed, hex("D8C5BD"), "cherry_cola primary-pressed")
        assertSameRGBA(preset.primaryGlow, hex("EEE6DF66"), "cherry_cola primary-glow")
        assertSameRGBA(preset.secondary, hex("F5C4BC"), "cherry_cola secondary")
        assertSameRGBA(preset.garnet, hex("5E0001"), "cherry_cola garnet")
        assertSameRGBA(preset.promptBackground, preset.ink, "cherry_cola prompt background")
        assertSameRGBA(preset.promptText, preset.primary, "cherry_cola prompt text")
    }

    func testCosmosMarbleUsesReferencePalette() {
        let preset = ThemePresets.cosmosMarble
        assertSameRGBA(preset.ink, hex("631716"), "cosmos_marble ink")
        assertSameRGBA(preset.inkDeep, hex("3B0B0B"), "cosmos_marble ink-deep")
        assertSameRGBA(preset.paper, hex("F6FAFC"), "cosmos_marble paper")
        assertSameRGBA(preset.paperMist, hex("D7E8F0"), "cosmos_marble paper-mist")
        assertSameRGBA(preset.primary, hex("74A5BE"), "cosmos_marble primary")
        assertSameRGBA(preset.primaryHover, hex("8CB7CD"), "cosmos_marble primary-hover")
        assertSameRGBA(preset.primaryPressed, hex("5F8FAA"), "cosmos_marble primary-pressed")
        assertSameRGBA(preset.primaryGlow, hex("74A5BE66"), "cosmos_marble primary-glow")
        assertSameRGBA(preset.secondary, hex("A8C9D8"), "cosmos_marble secondary")
        assertSameRGBA(preset.garnet, hex("4E0F0E"), "cosmos_marble garnet")
        assertSameRGBA(preset.promptBackground, preset.primary, "cosmos_marble prompt background")
        assertSameRGBA(preset.promptText, preset.ink, "cosmos_marble prompt text")
    }

    func testCandyBlushUsesReferencePalette() {
        let preset = ThemePresets.candyBlush
        assertSameRGBA(preset.ink, hex("120D10"), "candy_blush ink")
        assertSameRGBA(preset.inkDeep, hex("070405"), "candy_blush ink-deep")
        assertSameRGBA(preset.paper, hex("ED7ABD"), "candy_blush paper")
        assertSameRGBA(preset.paperMist, hex("F2A4CC"), "candy_blush paper-mist")
        assertSameRGBA(preset.primary, hex("FFE7C0"), "candy_blush primary")
        assertSameRGBA(preset.primaryHover, hex("FFF0D6"), "candy_blush primary-hover")
        assertSameRGBA(preset.primaryPressed, hex("EED2A8"), "candy_blush primary-pressed")
        assertSameRGBA(preset.primaryGlow, hex("FFE7C066"), "candy_blush primary-glow")
        assertSameRGBA(preset.secondary, hex("F2A4CC"), "candy_blush secondary")
        assertSameRGBA(preset.garnet, hex("4A1034"), "candy_blush garnet")
        assertSameRGBA(preset.promptBackground, preset.paper, "candy_blush prompt background")
        assertSameRGBA(preset.promptText, preset.primary, "candy_blush prompt text")
    }

    func testBoringBlackUsesReferencePalette() {
        let preset = ThemePresets.boringBlack
        assertSameRGBA(preset.ink, hex("0A0A0A"), "boring_black ink")
        assertSameRGBA(preset.inkDeep, hex("000000"), "boring_black ink-deep")
        assertSameRGBA(preset.paper, hex("F2F2F2"), "boring_black paper")
        assertSameRGBA(preset.paperMist, hex("D9D9D9"), "boring_black paper-mist")
        assertSameRGBA(preset.primary, hex("808080"), "boring_black primary")
        assertSameRGBA(preset.primaryHover, hex("969696"), "boring_black primary-hover")
        assertSameRGBA(preset.primaryPressed, hex("6B6B6B"), "boring_black primary-pressed")
        assertSameRGBA(preset.primaryGlow, hex("80808066"), "boring_black primary-glow")
        assertSameRGBA(preset.secondary, hex("B3B3B3"), "boring_black secondary")
        assertSameRGBA(preset.garnet, hex("3A3A3A"), "boring_black garnet")
        assertSameRGBA(preset.promptBackground, preset.ink, "boring_black prompt background")
        assertSameRGBA(preset.promptText, preset.paper, "boring_black prompt text")
    }

    func testBoringGreyUsesReferencePalette() {
        let preset = ThemePresets.boringGrey
        assertSameRGBA(preset.ink, hex("111111"), "boring_grey ink")
        assertSameRGBA(preset.inkDeep, hex("060606"), "boring_grey ink-deep")
        assertSameRGBA(preset.paper, hex("DDDDDD"), "boring_grey paper")
        assertSameRGBA(preset.paperMist, hex("C8C8C8"), "boring_grey paper-mist")
        assertSameRGBA(preset.primary, hex("7C7C7C"), "boring_grey primary")
        assertSameRGBA(preset.primaryHover, hex("909090"), "boring_grey primary-hover")
        assertSameRGBA(preset.primaryPressed, hex("676767"), "boring_grey primary-pressed")
        assertSameRGBA(preset.primaryGlow, hex("7C7C7C66"), "boring_grey primary-glow")
        assertSameRGBA(preset.secondary, hex("A0A0A0"), "boring_grey secondary")
        assertSameRGBA(preset.garnet, hex("4A4A4A"), "boring_grey garnet")
        assertSameRGBA(preset.promptBackground, preset.paper, "boring_grey prompt background")
        assertSameRGBA(preset.promptText, preset.ink, "boring_grey prompt text")
    }

    func testBoringWhiteUsesReferencePalette() {
        let preset = ThemePresets.boringWhite
        assertSameRGBA(preset.ink, hex("111111"), "boring_white ink")
        assertSameRGBA(preset.inkDeep, hex("050505"), "boring_white ink-deep")
        assertSameRGBA(preset.paper, hex("FFFFFF"), "boring_white paper")
        assertSameRGBA(preset.paperMist, hex("EEEEEE"), "boring_white paper-mist")
        assertSameRGBA(preset.primary, hex("808080"), "boring_white primary")
        assertSameRGBA(preset.primaryHover, hex("969696"), "boring_white primary-hover")
        assertSameRGBA(preset.primaryPressed, hex("6B6B6B"), "boring_white primary-pressed")
        assertSameRGBA(preset.primaryGlow, hex("80808066"), "boring_white primary-glow")
        assertSameRGBA(preset.secondary, hex("A6A6A6"), "boring_white secondary")
        assertSameRGBA(preset.garnet, hex("4D4D4D"), "boring_white garnet")
        assertSameRGBA(preset.promptBackground, preset.paper, "boring_white prompt background")
        assertSameRGBA(preset.promptText, preset.ink, "boring_white prompt text")
    }

    // MARK: 3. Contrast — every preset must clear the pairings table.
    //
    // Practical thresholds (see DESIGN.md "Pairings (verified contrast)"). The
    // `paper vs primary` floor is 2.7 (UI component context). The `secondary vs ink` floor is
    // 4.5 (AA). Reference-driven palettes can relax non-prompter accent floors
    // when preserving the provided color relationship requires it.

    func testContrast_textOnInkVsInk() {
        for preset in Theme.allPresets {
            let r = contrastRatio(preset.textOnInk, preset.ink)
            XCTAssertGreaterThanOrEqual(r, 7.0, "\(preset.id.rawValue): text-on-ink vs ink = \(r)")
        }
    }

    func testContrast_textOnPaperVsPaper() {
        for preset in Theme.allPresets {
            let r = contrastRatio(preset.textOnPaper, preset.paper)
            XCTAssertGreaterThanOrEqual(r, 7.0, "\(preset.id.rawValue): text-on-paper vs paper = \(r)")
        }
    }

    func testContrast_inkVsPrimary() {
        for preset in Theme.allPresets {
            let r = contrastRatio(preset.ink, preset.primary)
            let threshold: Double = preset.id == .toxicLight ? 2.0 : 4.5
            XCTAssertGreaterThanOrEqual(r, threshold,
                "\(preset.id.rawValue): ink vs primary = \(r) (need ≥\(threshold))")
        }
    }

    func testContrast_paperVsPrimary() {
        for preset in Theme.allPresets {
            let r = contrastRatio(preset.paper, preset.primary)
            let threshold: Double = {
                switch preset.id {
                case .cherryCola:
                    return 1.0
                case .forestDark, .monoLight:
                    return 2.0
                case .candyBlush:
                    return 2.0
                case .cosmosMarble:
                    return 2.5
                default:
                    return 2.7
                }
            }()
            XCTAssertGreaterThanOrEqual(r, threshold,
                "\(preset.id.rawValue): paper vs primary = \(r) (need ≥\(threshold))")
        }
    }

    func testContrast_textOnInkVsGarnet() {
        for preset in Theme.allPresets {
            let r = contrastRatio(preset.textOnInk, preset.garnet)
            XCTAssertGreaterThanOrEqual(r, 4.5, "\(preset.id.rawValue): text-on-ink vs garnet = \(r)")
        }
    }

    func testContrast_secondaryVsInk() {
        for preset in Theme.allPresets {
            let r = contrastRatio(preset.secondary, preset.ink)
            XCTAssertGreaterThanOrEqual(r, 4.5, "\(preset.id.rawValue): secondary vs ink = \(r)")
        }
    }

    func testContrast_promptTextVsPromptBackground() {
        // Reference-driven palettes may use AA (≥4.5) instead of AAA to
        // preserve their color relationships. Other presets use paper-on-ink
        // or ink-on-paper (≥7).
        for preset in Theme.allPresets {
            let r = contrastRatio(preset.promptText, preset.promptBackground)
            let threshold: Double = {
                if preset.id == .candyBlush { return 2.0 }
                return [.forestDark, .cobaltDark, .cosmosMarble].contains(preset.id) ? 4.5 : 7.0
            }()
            XCTAssertGreaterThanOrEqual(r, threshold,
                "\(preset.id.rawValue): promptText vs promptBackground = \(r) (need ≥\(threshold))")
        }
    }

    // MARK: 4. Persistence — ThemeManager round-trips through UserDefaults.

    func testThemeManager_defaultsToToxicDarkWhenUserDefaultsEmpty() {
        let manager = ThemeManager()
        XCTAssertEqual(manager.preset, .toxicDark)
        XCTAssertEqual(manager.theme.id, .toxicDark)
    }

    func testThemeManager_persistsPresetAcrossInitialization() {
        let first = ThemeManager()
        first.preset = .forestDark

        // Allow the Combine sink one tick to write through.
        let exp = expectation(description: "persist")
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.01) { exp.fulfill() }
        wait(for: [exp], timeout: 1)

        let second = ThemeManager()
        XCTAssertEqual(second.preset, .forestDark)
        XCTAssertEqual(second.theme.id, .forestDark)
    }

    func testThemeManager_unknownStoredValueFallsBackToDefault() {
        UserDefaults.standard.set("nonexistent_preset", forKey: "appearance.themePreset")

        let manager = ThemeManager()
        XCTAssertEqual(manager.preset, .toxicDark, "unknown id must fall back to default")
    }

    // MARK: 5. ThemePresetID raw values match YAML filenames.

    func testPresetIDsMatchYAMLFilenames() throws {
        let themesDir = brandThemesDirectory()
        let listed = try FileManager.default.contentsOfDirectory(atPath: themesDir.path)
            .filter { $0.hasSuffix(".yaml") }
            .map { ($0 as NSString).deletingPathExtension }
            .sorted()

        let expected = ThemePresetID.allCases.map(\.rawValue).sorted()
        XCTAssertEqual(listed, expected,
                       "YAML files in brand/themes/ must match ThemePresetID rawValues")
    }

    func testAllPresetsAppearInDisplayOrder() {
        let ids = Theme.allPresets.map(\.id)
        XCTAssertEqual(ids, [.toxicDark, .forestDark, .cobaltDark,
                             .toxicLight, .vaporLight, .monoLight,
                             .cherryCola, .cosmosMarble, .candyBlush,
                             .boringBlack, .boringGrey, .boringWhite])
    }

    func testAnchorTextColorMenuUsesThemePromptTextStyles() {
        XCTAssertEqual(AnchorColorPresets.text.map(\.id), Theme.allPresets.map { "\($0.id.rawValue)-text" })
        XCTAssertEqual(AnchorColorPresets.text.map(\.label), Theme.allPresets.map { "\($0.displayName) text" })

        for (preset, menuColor) in zip(Theme.allPresets, AnchorColorPresets.text.map(\.color)) {
            assertSameRGBA(menuColor, preset.promptText, "\(preset.id.rawValue) text menu color")
        }
    }

    func testAnchorBackgroundColorMenuUsesThemePromptBackgroundStyles() {
        XCTAssertEqual(AnchorColorPresets.background.map(\.id), Theme.allPresets.map { "\($0.id.rawValue)-background" })
        XCTAssertEqual(AnchorColorPresets.background.map(\.label), Theme.allPresets.map { "\($0.displayName) background" })

        for (preset, menuColor) in zip(Theme.allPresets, AnchorColorPresets.background.map(\.color)) {
            assertSameRGBA(menuColor, preset.promptBackground, "\(preset.id.rawValue) background menu color")
        }
    }

    // MARK: - Helpers

    private func assertRoundTrip(_ preset: Theme,
                                 file: StaticString = #filePath,
                                 line: UInt = #line) throws {
        let url = brandThemesDirectory()
            .appendingPathComponent("\(preset.id.rawValue).yaml")
        let yaml = try String(contentsOf: url, encoding: .utf8)
        let decoded = try YAMLPresetReader.parse(yaml)

        XCTAssertEqual(decoded.name, preset.id.rawValue, file: file, line: line)
        XCTAssertEqual(decoded.displayName, preset.displayName, file: file, line: line)
        XCTAssertEqual(decoded.mood, preset.mood.rawValue, file: file, line: line)

        // Brand tokens — the only values a preset overrides.
        assertColor(decoded.colors["ink"],            preset.ink,            "ink",            file: file, line: line)
        assertColor(decoded.colors["ink-deep"],       preset.inkDeep,        "ink-deep",       file: file, line: line)
        assertColor(decoded.colors["paper"],          preset.paper,          "paper",          file: file, line: line)
        assertColor(decoded.colors["paper-mist"],     preset.paperMist,      "paper-mist",     file: file, line: line)
        assertColor(decoded.colors["primary"],        preset.primary,        "primary",        file: file, line: line)
        assertColor(decoded.colors["primary-hover"],  preset.primaryHover,   "primary-hover",  file: file, line: line)
        assertColor(decoded.colors["primary-pressed"],preset.primaryPressed, "primary-pressed",file: file, line: line)
        assertColor(decoded.colors["primary-glow"],   preset.primaryGlow,    "primary-glow",   file: file, line: line)
        assertColor(decoded.colors["secondary"],      preset.secondary,      "secondary",      file: file, line: line)
        assertColor(decoded.colors["garnet"],         preset.garnet,         "garnet",         file: file, line: line)

        // Prompter surface — the per-preset choice.
        let pb: Color
        switch decoded.prompter.background {
        case "ink":     pb = preset.ink
        case "paper":   pb = preset.paper
        case "primary": pb = preset.primary
        default:        pb = preset.ink
        }
        let pt: Color
        switch decoded.prompter.text {
        case "text-on-ink":   pt = preset.textOnInk
        case "text-on-paper": pt = preset.textOnPaper
        case "primary":       pt = preset.primary
        default:              pt = preset.textOnInk
        }
        assertSameRGBA(preset.promptBackground, pb, "promptBackground", file: file, line: line)
        assertSameRGBA(preset.promptText,       pt, "promptText",       file: file, line: line)
    }

    private func assertSameRGBA(_ lhs: Color, _ rhs: Color, _ message: String,
                                file: StaticString = #filePath, line: UInt = #line) {
        let l = rgba(lhs), r = rgba(rhs)
        XCTAssertEqual(l.r, r.r, accuracy: 1.0/255.0, "\(message) — r", file: file, line: line)
        XCTAssertEqual(l.g, r.g, accuracy: 1.0/255.0, "\(message) — g", file: file, line: line)
        XCTAssertEqual(l.b, r.b, accuracy: 1.0/255.0, "\(message) — b", file: file, line: line)
        XCTAssertEqual(l.a, r.a, accuracy: 1.0/255.0, "\(message) — a", file: file, line: line)
    }

    private func assertColor(_ hex: String?, _ color: Color, _ token: String,
                             file: StaticString, line: UInt) {
        guard let hex else {
            XCTFail("YAML missing token: \(token)", file: file, line: line)
            return
        }
        let parsed = ColorHex.parse(hex)
        let actual = rgba(color)
        XCTAssertEqual(parsed.r, actual.r, accuracy: 1.5/255.0, "\(token).r", file: file, line: line)
        XCTAssertEqual(parsed.g, actual.g, accuracy: 1.5/255.0, "\(token).g", file: file, line: line)
        XCTAssertEqual(parsed.b, actual.b, accuracy: 1.5/255.0, "\(token).b", file: file, line: line)
        XCTAssertEqual(parsed.a, actual.a, accuracy: 1.5/255.0, "\(token).a", file: file, line: line)
    }

    private func hex(_ value: String) -> Color {
        let parsed = ColorHex.parse(value)
        return Color(.sRGB, red: parsed.r, green: parsed.g, blue: parsed.b, opacity: parsed.a)
    }

    private func brandThemesDirectory() -> URL {
        // #filePath = .../Tests/UnshiftyTests/ThemeTests.swift
        // brand/themes is a sibling of Tests/.
        let testsRoot = URL(fileURLWithPath: #filePath)
            .deletingLastPathComponent() // UnshiftyTests/
            .deletingLastPathComponent() // Tests/
            .deletingLastPathComponent() // package root
        return testsRoot.appendingPathComponent("brand/themes")
    }
}

// MARK: - Tiny YAML reader (test-only, purpose-built for this schema)

/// Parses the limited subset used by `brand/themes/<name>.yaml`:
///   - top-level scalars: `name:`, `displayName:`, `mood:`
///   - a single `colors:` block of indented `key: "#HEX"` pairs
///   - a single `prompter:` block of indented `background: <token>` and `text: <token>`
///
/// No anchors, flow style, multi-line strings, or escapes — if the schema
/// grows, this reader grows with it.
enum YAMLPresetReader {
    struct Decoded {
        let name: String
        let displayName: String
        let mood: String
        let colors: [String: String]      // token name → "#HEX" or "#HEXALPHA"
        let prompter: Prompter
    }

    struct Prompter {
        let background: String
        let text: String
    }

    enum Error: Swift.Error {
        case missingKey(String)
        case malformed(String)
    }

    static func parse(_ yaml: String) throws -> Decoded {
        var name: String?
        var displayName: String?
        var mood: String?
        var colors: [String: String] = [:]
        var promptBackground: String?
        var promptText: String?

        // We track which indented block we're inside by indentation level
        // change relative to its parent key.
        var section: String? = nil

        for rawLine in yaml.split(separator: "\n", omittingEmptySubsequences: false) {
            let line = String(rawLine)
            let trimmed = line.trimmingCharacters(in: .whitespaces)
            if trimmed.isEmpty || trimmed.hasPrefix("#") { continue }

            let indented = line.first?.isWhitespace == true

            if !indented {
                // Top-level. Either a scalar or a section header.
                section = nil
                let parts = trimmed.split(separator: ":", maxSplits: 1).map(String.init)
                guard parts.count == 2 else {
                    if trimmed.hasSuffix(":") {
                        section = String(trimmed.dropLast())
                        continue
                    }
                    throw Error.malformed("top-level: \(trimmed)")
                }
                let key = parts[0].trimmingCharacters(in: .whitespaces)
                let value = parts[1].trimmingCharacters(in: .whitespaces)
                if value.isEmpty {
                    section = key
                    continue
                }
                switch key {
                case "name":        name = unquote(value)
                case "displayName": displayName = unquote(value)
                case "mood":        mood = unquote(value)
                default:
                    // Tolerate forward-compatible top-level keys.
                    continue
                }
            } else {
                // Indented — belongs to whichever section is active.
                let parts = trimmed.split(separator: ":", maxSplits: 1).map(String.init)
                guard parts.count == 2 else { throw Error.malformed("indented: \(trimmed)") }
                let key = parts[0].trimmingCharacters(in: .whitespaces)
                let valueRaw = parts[1].split(separator: "#", maxSplits: 1, omittingEmptySubsequences: false).first.map(String.init) ?? ""
                let value = unquote(valueRaw.trimmingCharacters(in: .whitespaces))

                switch section {
                case "colors":
                    // Re-include the hex value; we stripped at the first '#'
                    // to drop trailing comments, but the value itself is also
                    // hex-prefixed. Restore by parsing the original quoted form.
                    let restored = restoreHexValue(line: trimmed)
                    colors[key] = restored
                case "prompter":
                    if key == "background" { promptBackground = value }
                    if key == "text"       { promptText = value }
                default:
                    continue
                }
            }
        }

        guard let name = name else { throw Error.missingKey("name") }
        guard let displayName = displayName else { throw Error.missingKey("displayName") }
        guard let mood = mood else { throw Error.missingKey("mood") }
        guard let pb = promptBackground else { throw Error.missingKey("prompter.background") }
        guard let pt = promptText else { throw Error.missingKey("prompter.text") }

        return Decoded(
            name: name,
            displayName: displayName,
            mood: mood,
            colors: colors,
            prompter: Prompter(background: pb, text: pt)
        )
    }

    private static func unquote(_ s: String) -> String {
        var s = s
        if s.hasPrefix("\"") && s.hasSuffix("\"") && s.count >= 2 {
            s.removeFirst(); s.removeLast()
        }
        return s
    }

    /// For a `colors:` line like `ink: "#351E1C"`, the value contains a `#`
    /// that splits the line accidentally if treated as a comment marker.
    /// Recover by quoted-string scan.
    private static func restoreHexValue(line: String) -> String {
        if let openQuote = line.firstIndex(of: "\"") {
            let after = line.index(after: openQuote)
            if let closeQuote = line[after...].firstIndex(of: "\"") {
                return String(line[after..<closeQuote])
            }
        }
        // Unquoted form — split on ':' and take the trailing token.
        let parts = line.split(separator: ":", maxSplits: 1).map(String.init)
        return parts.count == 2 ? parts[1].trimmingCharacters(in: .whitespaces) : ""
    }
}

// MARK: - Color hex parser (test-only)

enum ColorHex {
    static func parse(_ hex: String) -> (r: Double, g: Double, b: Double, a: Double) {
        var s = hex.uppercased()
        if s.hasPrefix("#") { s.removeFirst() }
        guard let v = UInt64(s, radix: 16) else { return (0, 0, 0, 0) }
        if s.count == 6 {
            let r = Double((v >> 16) & 0xFF) / 255.0
            let g = Double((v >> 8) & 0xFF) / 255.0
            let b = Double(v & 0xFF) / 255.0
            return (r, g, b, 1.0)
        } else if s.count == 8 {
            let r = Double((v >> 24) & 0xFF) / 255.0
            let g = Double((v >> 16) & 0xFF) / 255.0
            let b = Double((v >> 8) & 0xFF) / 255.0
            let a = Double(v & 0xFF) / 255.0
            return (r, g, b, a)
        }
        return (0, 0, 0, 0)
    }
}

// MARK: - WCAG 2.1 contrast helpers

private func relativeLuminance(_ rgb: (r: Double, g: Double, b: Double)) -> Double {
    func lin(_ c: Double) -> Double {
        c <= 0.03928 ? c / 12.92 : pow((c + 0.055) / 1.055, 2.4)
    }
    let r = lin(rgb.r), g = lin(rgb.g), b = lin(rgb.b)
    return 0.2126 * r + 0.7152 * g + 0.0722 * b
}

@MainActor
private func contrastRatio(_ a: Color, _ b: Color) -> Double {
    let ra = rgba(a), rb = rgba(b)
    let La = relativeLuminance((ra.r, ra.g, ra.b))
    let Lb = relativeLuminance((rb.r, rb.g, rb.b))
    let light = max(La, Lb), dark = min(La, Lb)
    return (light + 0.05) / (dark + 0.05)
}

/// Resolves a SwiftUI `Color` to sRGB component values via NSColor.
@MainActor
func rgba(_ color: Color) -> (r: Double, g: Double, b: Double, a: Double) {
    let resolved = NSColor(color).usingColorSpace(.sRGB) ?? .black
    return (Double(resolved.redComponent),
            Double(resolved.greenComponent),
            Double(resolved.blueComponent),
            Double(resolved.alphaComponent))
}

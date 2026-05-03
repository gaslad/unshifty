import AppKit
import SwiftUI

/// Tiny `UserDefaults` helpers. The stores call `Persistence.read…` once during
/// init and bind a Combine sink for each @Published property so that mutations
/// from the UI write through automatically. Keep keys here so they're greppable
/// from one place.
enum Persistence {
    private static let defaults = UserDefaults.standard

    static func read<T>(_ key: String, default defaultValue: T) -> T {
        defaults.object(forKey: key) as? T ?? defaultValue
    }

    static func write<T>(_ value: T, forKey key: String) {
        defaults.set(value, forKey: key)
    }

    /// Reads a raw-value-encoded enum. Returns the default if the key is missing
    /// or the stored string no longer corresponds to a case (forward-compatible
    /// when an enum case is removed).
    static func readEnum<T: RawRepresentable>(_ key: String, default defaultValue: T) -> T
    where T.RawValue == String {
        guard let raw = defaults.string(forKey: key),
              let value = T(rawValue: raw)
        else { return defaultValue }
        return value
    }

    static func writeEnum<T: RawRepresentable>(_ value: T, forKey key: String)
    where T.RawValue == String {
        defaults.set(value.rawValue, forKey: key)
    }

    /// Stores `Color` as a `[r, g, b, a]` array of sRGB doubles. We encode via
    /// `NSColor` so SwiftUI's resolver-bound colors (system materials, etc.) are
    /// flattened to concrete components rather than failing to round-trip.
    static func readColor(_ key: String, default defaultValue: Color) -> Color {
        guard let array = defaults.array(forKey: key) as? [Double],
              array.count == 4
        else { return defaultValue }
        return Color(.sRGB, red: array[0], green: array[1], blue: array[2], opacity: array[3])
    }

    static func writeColor(_ color: Color, forKey key: String) {
        let resolved = NSColor(color).usingColorSpace(.sRGB) ?? NSColor.black
        defaults.set(
            [
                Double(resolved.redComponent),
                Double(resolved.greenComponent),
                Double(resolved.blueComponent),
                Double(resolved.alphaComponent)
            ],
            forKey: key
        )
    }
}

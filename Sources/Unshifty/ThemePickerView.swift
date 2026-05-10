import SwiftUI

/// 2×3 swatch grid in Preferences → Theme. Row 1 = dark presets, row 2 = light.
/// Each cell shows three swatch chips (ink, primary, paper) plus the preset's
/// display name and mood pill. Selected cell carries a 2px primary ring.
struct ThemePickerView: View {
    @EnvironmentObject private var themeManager: ThemeManager
    @Environment(\.theme) private var theme

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            LazyVGrid(columns: [GridItem(.flexible(), spacing: 12),
                                GridItem(.flexible(), spacing: 12),
                                GridItem(.flexible(), spacing: 12)],
                      spacing: 12) {
                ForEach(Theme.allPresets, id: \.id) { preset in
                    ThemePickerCell(
                        preset: preset,
                        isSelected: preset.id == themeManager.preset,
                        ringColor: theme.primary
                    )
                    .contentShape(Rectangle())
                    .onTapGesture { themeManager.preset = preset.id }
                }
            }

            Text("Picking a theme resets the prompter to that theme's defaults.")
                .font(.caption)
                .foregroundStyle(.secondary)
        }
    }
}

private struct ThemePickerCell: View {
    let preset: Theme
    let isSelected: Bool
    let ringColor: Color

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack(spacing: 4) {
                swatch(preset.ink)
                swatch(preset.primary)
                swatch(preset.paper)
            }
            Text(preset.displayName)
                .font(.system(size: 13, weight: .medium))
                .lineLimit(1)
            moodPill
        }
        .padding(10)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(
            RoundedRectangle(cornerRadius: 8, style: .continuous)
                .fill(Color(NSColor.controlBackgroundColor))
        )
        .overlay(
            RoundedRectangle(cornerRadius: 8, style: .continuous)
                .strokeBorder(isSelected ? ringColor : Color.clear, lineWidth: 2)
        )
    }

    private func swatch(_ color: Color) -> some View {
        RoundedRectangle(cornerRadius: 3, style: .continuous)
            .fill(color)
            .frame(width: 16, height: 16)
            .overlay(
                RoundedRectangle(cornerRadius: 3, style: .continuous)
                    .strokeBorder(Color.black.opacity(0.10), lineWidth: 0.5)
            )
    }

    @ViewBuilder
    private var moodPill: some View {
        let label = preset.mood == .dark ? "Dark" : "Light"
        Text(label)
            .font(.system(size: 10, weight: .semibold))
            .padding(.horizontal, 6)
            .padding(.vertical, 2)
            .background(
                Capsule().fill(
                    preset.mood == .dark
                        ? Color.primary.opacity(0.10)
                        : Color.clear
                )
            )
            .overlay(
                Capsule().strokeBorder(
                    preset.mood == .dark ? Color.clear : Color.primary.opacity(0.25),
                    lineWidth: 0.5
                )
            )
            .foregroundStyle(.secondary)
    }
}

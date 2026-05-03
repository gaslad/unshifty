import SwiftUI

/// A row in the Scripts sidebar. Shows the title, an "Active" pill when this is
/// the script currently loaded into playback, a snippet of body text, and a
/// relative-time stamp. Hovering reveals quick-action icons (Duplicate / Export
/// / Delete) consistent with the panel-wide hover-reveal pattern.
struct ScriptListRow: View {
    let script: PromptScript
    let isActive: Bool
    let onDuplicate: () -> Void
    let onExport: () -> Void
    let onDelete: () -> Void

    @State private var isHovering = false

    var body: some View {
        HStack(alignment: .top, spacing: 8) {
            RoundedRectangle(cornerRadius: 1.5, style: .continuous)
                .fill(isActive ? Color.accentColor : Color.clear)
                .frame(width: 3)

            VStack(alignment: .leading, spacing: 4) {
                HStack(spacing: 6) {
                    Text(script.title)
                        .font(.system(size: 14, weight: .semibold))
                        .foregroundStyle(.primary)
                        .lineLimit(1)
                        .truncationMode(.tail)

                    if isActive {
                        Text("Active")
                            .font(.system(size: 9, weight: .semibold))
                            .foregroundStyle(.white)
                            .padding(.horizontal, 6)
                            .padding(.vertical, 2)
                            .background(Color.accentColor, in: Capsule())
                            .accessibilityLabel("Active in teleprompter")
                    }

                    Spacer(minLength: 4)

                    Text(script.updatedAt, format: .relative(presentation: .numeric))
                        .font(.caption2)
                        .foregroundStyle(.tertiary)
                        .opacity(isHovering ? 0 : 1)
                        .lineLimit(1)
                }

                Text(snippet)
                    .font(.system(size: 12))
                    .foregroundStyle(.secondary)
                    .lineLimit(1)
                    .truncationMode(.tail)
            }

            HStack(spacing: 4) {
                Button(action: onDuplicate) {
                    Image(systemName: "doc.on.doc")
                }
                .buttonStyle(.borderless)
                .help("Duplicate")

                Button(action: onExport) {
                    Image(systemName: "square.and.arrow.up")
                }
                .buttonStyle(.borderless)
                .help("Export")

                Button(action: onDelete) {
                    Image(systemName: "trash")
                }
                .buttonStyle(.borderless)
                .foregroundStyle(.red)
                .help("Delete")
            }
            .opacity(isHovering ? 1 : 0)
            .padding(.top, 2)
        }
        .padding(.vertical, 6)
        .padding(.horizontal, 4)
        .contentShape(Rectangle())
        .onHover { isHovering = $0 }
        .animation(.easeOut(duration: 0.15), value: isHovering)
    }

    private var snippet: String {
        let stripped = ScriptLibrary.markdownPreview(script.markdown, limit: 80)
        return stripped.isEmpty ? "Empty script" : stripped
    }
}

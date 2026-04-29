import SwiftUI

/// A control row whose icon stays put and whose value/`+`/`-` accelerators fade
/// in on pointer hover. Lets the panel stay visually quiet at rest while keeping
/// every fine-grained input one motion away.
struct HoverRevealRow<Content: View>: View {
    let icon: String
    let accessibilityLabel: String
    let value: String?
    let onDecrement: (() -> Void)?
    let onIncrement: (() -> Void)?
    @ViewBuilder let content: () -> Content

    @State private var isHovering = false

    init(
        icon: String,
        accessibilityLabel: String,
        value: String? = nil,
        onDecrement: (() -> Void)? = nil,
        onIncrement: (() -> Void)? = nil,
        @ViewBuilder content: @escaping () -> Content
    ) {
        self.icon = icon
        self.accessibilityLabel = accessibilityLabel
        self.value = value
        self.onDecrement = onDecrement
        self.onIncrement = onIncrement
        self.content = content
    }

    var body: some View {
        HStack(spacing: 8) {
            Image(systemName: icon)
                .symbolRenderingMode(.hierarchical)
                .foregroundStyle(.secondary)
                .frame(width: 22, height: 22, alignment: .center)
                .help(accessibilityLabel)
                .accessibilityLabel(accessibilityLabel)

            if onDecrement != nil || onIncrement != nil {
                Button {
                    onDecrement?()
                } label: {
                    Image(systemName: "minus")
                }
                .buttonStyle(.borderless)
                .opacity(isHovering ? 1 : 0)
                .disabled(onDecrement == nil)
                .accessibilityLabel("Decrease \(accessibilityLabel)")
            }

            content()
                .frame(maxWidth: .infinity)

            if onDecrement != nil || onIncrement != nil {
                Button {
                    onIncrement?()
                } label: {
                    Image(systemName: "plus")
                }
                .buttonStyle(.borderless)
                .opacity(isHovering ? 1 : 0)
                .disabled(onIncrement == nil)
                .accessibilityLabel("Increase \(accessibilityLabel)")
            }

            if let value {
                Text(value)
                    .font(.caption.monospacedDigit())
                    .foregroundStyle(.secondary)
                    .opacity(isHovering ? 1 : 0.55)
                    .frame(minWidth: 44, alignment: .trailing)
            }
        }
        .contentShape(Rectangle())
        .onHover { isHovering = $0 }
        .animation(.easeOut(duration: 0.15), value: isHovering)
    }
}

/// Toggle counterpart to `HoverRevealRow`. Keeps the label visible (a one-symbol
/// icon isn't enough context for a binary state like "Float Above Other Apps")
/// but dims it at rest so the panel reads as quiet rows of icons.
struct HoverRevealToggle: View {
    let icon: String
    let label: String
    @Binding var isOn: Bool
    let help: String?

    @State private var isHovering = false

    init(icon: String, label: String, isOn: Binding<Bool>, help: String? = nil) {
        self.icon = icon
        self.label = label
        self._isOn = isOn
        self.help = help
    }

    var body: some View {
        HStack(spacing: 8) {
            Image(systemName: icon)
                .symbolRenderingMode(.hierarchical)
                .foregroundStyle(.secondary)
                .frame(width: 22, height: 22, alignment: .center)
                .accessibilityHidden(true)

            Text(label)
                .font(.caption)
                .foregroundStyle(.secondary)
                .opacity(isHovering ? 1 : 0.75)

            Spacer(minLength: 4)

            Toggle("", isOn: $isOn)
                .labelsHidden()
                .controlSize(.small)
                .accessibilityLabel(label)
        }
        .contentShape(Rectangle())
        .onHover { isHovering = $0 }
        .animation(.easeOut(duration: 0.15), value: isHovering)
        .help(help ?? label)
    }
}

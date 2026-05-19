import SwiftUI

/// First-run hints overlay. Lists the gestures that aren't otherwise
/// discoverable from the anchor itself. One tap (or "Got it") dismisses.
struct FirstRunCoachmarks: View {
    @EnvironmentObject private var coachmarks: CoachmarksState

    private struct HintItem: Identifiable {
        let symbol: String
        let title: String
        let body: String
        var id: String { title }
    }

    private static let essentialHints = [
        HintItem(symbol: "play.fill", title: "Space = play / pause", body: "Tap Space to start and stop the scroll."),
        HintItem(symbol: "hand.draw", title: "Double-click the script", body: "Edit inline right where you tap."),
        HintItem(symbol: "cursorarrow.click.2", title: "Right-click in context", body: "The script, timeline, and empty canvas each show different quick actions."),
    ]

    private static let extraHints = [
        HintItem(symbol: "plus.magnifyingglass", title: "Pinch the text", body: "Resize the font live."),
        HintItem(symbol: "arrow.up.and.down", title: "Drag the soft top or bottom edge", body: "Adjust the fade depth on each side."),
        HintItem(symbol: "speedometer", title: "Drag the right edge — or Cmd+scroll", body: "Adjust playback speed live."),
        HintItem(symbol: "scroll", title: "Two-finger scroll on the script", body: "Scrub position the way you'd scroll any document."),
        HintItem(symbol: "rectangle.lefthalf.inset.filled", title: "Drag the left edge", body: "Scrub from start to end of the script in one gesture."),
    ]

    private var activeHints: [HintItem] {
        switch coachmarks.mode {
        case .firstRun: return Self.essentialHints
        case .full: return Self.essentialHints + Self.extraHints
        }
    }

    private var subtitle: String {
        switch coachmarks.mode {
        case .firstRun: return "Three gestures to get started:"
        case .full: return "The Anchor is the control surface. A few gestures:"
        }
    }

    var body: some View {
        ZStack {
            Color.black.opacity(0.55)
                .ignoresSafeArea()
                .contentShape(Rectangle())
                .onTapGesture { coachmarks.dismiss() }

            VStack(alignment: .leading, spacing: 18) {
                VStack(alignment: .leading, spacing: 4) {
                    Text("Unshifty").font(.title2.weight(.semibold))
                    Text(subtitle)
                        .font(.body)
                        .foregroundStyle(.secondary)
                }

                VStack(alignment: .leading, spacing: 14) {
                    ForEach(activeHints) { item in
                        hint(symbol: item.symbol, title: item.title, body: item.body)
                    }
                }

                HStack {
                    Spacer()
                    Button("Got it") { coachmarks.dismiss() }
                        .keyboardShortcut(.defaultAction)
                }
            }
            .padding(28)
            .frame(maxWidth: 520)
            .background(.regularMaterial, in: RoundedRectangle(cornerRadius: 16, style: .continuous))
            .padding(40)
        }
        .transition(.opacity)
    }

    private func hint(symbol: String, title: String, body: String) -> some View {
        HStack(alignment: .top, spacing: 12) {
            Image(systemName: symbol)
                .font(.title3)
                .symbolRenderingMode(.hierarchical)
                .frame(width: 26, alignment: .center)
                .foregroundStyle(.secondary)

            VStack(alignment: .leading, spacing: 2) {
                Text(title).font(.body.weight(.medium))
                Text(body).font(.caption).foregroundStyle(.secondary)
            }

            Spacer(minLength: 0)
        }
    }
}

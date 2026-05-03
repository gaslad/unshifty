import SwiftUI

/// First-run hints overlay. Lists the gestures that aren't otherwise
/// discoverable from the anchor itself. One tap (or "Got it") dismisses.
struct FirstRunCoachmarks: View {
    @EnvironmentObject private var coachmarks: CoachmarksState

    var body: some View {
        ZStack {
            Color.black.opacity(0.55)
                .ignoresSafeArea()
                .contentShape(Rectangle())
                .onTapGesture { coachmarks.dismiss() }

            VStack(alignment: .leading, spacing: 18) {
                VStack(alignment: .leading, spacing: 4) {
                    Text("Unshifty").font(.title2.weight(.semibold))
                    Text("The Anchor is the control surface. A few gestures:")
                        .font(.body)
                        .foregroundStyle(.secondary)
                }

                VStack(alignment: .leading, spacing: 14) {
                    hint(
                        symbol: "hand.draw",
                        title: "Double-click the script",
                        body: "Drop into inline editing right where you tap."
                    )
                    hint(
                        symbol: "plus.magnifyingglass",
                        title: "Pinch the text",
                        body: "Resize the font live."
                    )
                    hint(
                        symbol: "arrow.up.and.down",
                        title: "Drag the soft top or bottom edge",
                        body: "Adjust the fade depth on each side."
                    )
                    hint(
                        symbol: "speedometer",
                        title: "Drag the right edge — or Cmd+scroll",
                        body: "Adjust playback speed live."
                    )
                    hint(
                        symbol: "scroll",
                        title: "Two-finger scroll on the script",
                        body: "Scrub position the way you'd scroll any document."
                    )
                    hint(
                        symbol: "rectangle.lefthalf.inset.filled",
                        title: "Drag the left edge",
                        body: "Scrub from start to end of the script in one gesture."
                    )
                    hint(
                        symbol: "cursorarrow.click.2",
                        title: "Right-click anywhere",
                        body: "Colors, fonts, alignment, fade, countdown."
                    )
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

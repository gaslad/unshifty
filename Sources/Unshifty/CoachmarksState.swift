import Foundation
import SwiftUI

/// Drives the first-run coachmarks overlay. Shown automatically the very first
/// time the app launches; afterwards the user can re-open it from the `?`
/// affordance in the top-right corner of the anchor.
@MainActor
final class CoachmarksState: ObservableObject {
    @Published var visible = false

    /// Bump this version (v2, v3, ...) whenever FirstRunCoachmarks's hint
    /// list materially changes — users who already dismissed an older
    /// version will then see the refreshed hints exactly once.
    private static let ackedKey = "coachmark.shown.v1"

    init() {
        let acked = UserDefaults.standard.bool(forKey: Self.ackedKey)
        if !acked {
            // Defer one runloop so the view hierarchy is mounted before we
            // request the overlay — otherwise the transition runs against a
            // not-yet-laid-out window and looks janky.
            DispatchQueue.main.async { [weak self] in
                self?.visible = true
            }
        }
    }

    func dismiss() {
        visible = false
        UserDefaults.standard.set(true, forKey: Self.ackedKey)
    }

    func show() {
        visible = true
    }
}

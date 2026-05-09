import Foundation
import SwiftUI

/// Drives the first-run coachmarks overlay. Shown automatically the very first
/// time the app launches; afterwards the user can re-open it from the `?`
/// affordance in the top-right corner of the anchor.
@MainActor
final class CoachmarksState: ObservableObject {
    enum HintMode { case firstRun, full }

    @Published var visible = false
    @Published var mode: HintMode = .firstRun

    /// Bump this version (v2, v3, ...) whenever FirstRunCoachmarks's hint
    /// list materially changes — users who already dismissed an older
    /// version will then see the refreshed hints exactly once.
    static let ackedKey = "coachmark.shown.v1"

    init() {
        let acked = UserDefaults.standard.bool(forKey: Self.ackedKey)
        if !acked {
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
        mode = .full
        visible = true
    }
}

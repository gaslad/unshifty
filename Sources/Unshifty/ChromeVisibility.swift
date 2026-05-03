import Foundation
import SwiftUI

/// Single source of truth for "are the anchor controls currently visible?". Any
/// view that exposes hover-revealed affordances (the existing HUD ring, the new
/// EdgeChromeOverlay) reads `isVisible` and calls `register()` whenever the
/// pointer moves over it. After 5 seconds with no activity, the controls fade.
@MainActor
final class ChromeVisibility: ObservableObject {
    @Published private(set) var isVisible = true

    private var lastActivity = Date()
    private let idleTimeout: TimeInterval = 5
    private var monitorTask: Task<Void, Never>?

    init() {
        monitorTask = Task { @MainActor [weak self] in
            while !Task.isCancelled {
                try? await Task.sleep(for: .seconds(1))
                guard let self else { return }
                if Date().timeIntervalSince(self.lastActivity) >= self.idleTimeout, self.isVisible {
                    self.isVisible = false
                }
            }
        }
    }

    deinit {
        monitorTask?.cancel()
    }

    func register() {
        lastActivity = Date()
        if !isVisible {
            isVisible = true
        }
    }
}

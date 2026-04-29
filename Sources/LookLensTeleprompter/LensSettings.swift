import Combine
import SwiftUI

@MainActor
final class LensSettings: ObservableObject {
    @Published var lensWidth: Double = 220
    @Published var lensHeight: Double = 220
    /// Always reset to true on relaunch. The user expects controls visible when
    /// they bring the app back up — hiding controls is a per-take action.
    @Published var controlsVisible = true
    /// Also per-session. Persisting overlay mode makes the app relaunch as a
    /// screen-sized floating surface, which feels like the normal window is
    /// stuck and cannot be resized.
    @Published var overlayMode = false
    @Published var lensLocked = false
    @Published var mirrorHorizontal = false
    @Published var mirrorVertical = false

    private var cancellables = Set<AnyCancellable>()

    init() {
        load()
        bind()
    }

    var clickThroughActive: Bool {
        // Keep the visible "Controls" affordance clickable. If the whole window
        // ignores mouse events while controls are hidden, the user has to know
        // the H shortcut or use the menu bar to recover.
        false
    }

    func resizeLens(width: CGFloat, height: CGFloat, maxSize: CGSize) {
        guard !lensLocked else { return }
        lensWidth = clamped(Double(width), to: 220...Double(maxSize.width))
        lensHeight = clamped(Double(height), to: 100...Double(maxSize.height))
    }

    private func load() {
        lensWidth = Persistence.read(Keys.lensWidth, default: lensWidth)
        lensHeight = Persistence.read(Keys.lensHeight, default: lensHeight)
        lensLocked = Persistence.read(Keys.lensLocked, default: lensLocked)
        mirrorHorizontal = Persistence.read(Keys.mirrorHorizontal, default: mirrorHorizontal)
        mirrorVertical = Persistence.read(Keys.mirrorVertical, default: mirrorVertical)
    }

    private func bind() {
        $lensWidth.dropFirst().sink { Persistence.write($0, forKey: Keys.lensWidth) }.store(in: &cancellables)
        $lensHeight.dropFirst().sink { Persistence.write($0, forKey: Keys.lensHeight) }.store(in: &cancellables)
        $lensLocked.dropFirst().sink { Persistence.write($0, forKey: Keys.lensLocked) }.store(in: &cancellables)
        $mirrorHorizontal.dropFirst().sink { Persistence.write($0, forKey: Keys.mirrorHorizontal) }.store(in: &cancellables)
        $mirrorVertical.dropFirst().sink { Persistence.write($0, forKey: Keys.mirrorVertical) }.store(in: &cancellables)
    }

    private enum Keys {
        static let lensWidth = "lens.width"
        static let lensHeight = "lens.height"
        static let lensLocked = "lens.lensLocked"
        static let mirrorHorizontal = "lens.mirrorHorizontal"
        static let mirrorVertical = "lens.mirrorVertical"
    }
}

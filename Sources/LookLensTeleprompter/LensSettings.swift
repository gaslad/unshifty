import Combine
import SwiftUI

@MainActor
final class LensSettings: ObservableObject {
    @Published var lensWidth: Double = 520
    @Published var lensHeight: Double = 170
    /// Always reset to true on relaunch. The user expects controls visible when
    /// they bring the app back up — hiding controls is a per-take action.
    @Published var controlsVisible = true
    @Published var overlayMode = false
    @Published var clickThroughEnabled = true
    @Published var lensLocked = false
    @Published var mirrorHorizontal = false
    @Published var mirrorVertical = false

    private var cancellables = Set<AnyCancellable>()

    init() {
        load()
        bind()
    }

    var clickThroughActive: Bool {
        overlayMode && clickThroughEnabled && !controlsVisible
    }

    func resizeLens(width: CGFloat, height: CGFloat, maxSize: CGSize) {
        guard !lensLocked else { return }
        lensWidth = clamped(Double(width), to: 220...Double(maxSize.width))
        lensHeight = clamped(Double(height), to: 100...Double(maxSize.height))
    }

    private func load() {
        lensWidth = Persistence.read(Keys.lensWidth, default: lensWidth)
        lensHeight = Persistence.read(Keys.lensHeight, default: lensHeight)
        overlayMode = Persistence.read(Keys.overlayMode, default: overlayMode)
        clickThroughEnabled = Persistence.read(Keys.clickThroughEnabled, default: clickThroughEnabled)
        lensLocked = Persistence.read(Keys.lensLocked, default: lensLocked)
        mirrorHorizontal = Persistence.read(Keys.mirrorHorizontal, default: mirrorHorizontal)
        mirrorVertical = Persistence.read(Keys.mirrorVertical, default: mirrorVertical)
    }

    private func bind() {
        $lensWidth.dropFirst().sink { Persistence.write($0, forKey: Keys.lensWidth) }.store(in: &cancellables)
        $lensHeight.dropFirst().sink { Persistence.write($0, forKey: Keys.lensHeight) }.store(in: &cancellables)
        $overlayMode.dropFirst().sink { Persistence.write($0, forKey: Keys.overlayMode) }.store(in: &cancellables)
        $clickThroughEnabled.dropFirst().sink { Persistence.write($0, forKey: Keys.clickThroughEnabled) }.store(in: &cancellables)
        $lensLocked.dropFirst().sink { Persistence.write($0, forKey: Keys.lensLocked) }.store(in: &cancellables)
        $mirrorHorizontal.dropFirst().sink { Persistence.write($0, forKey: Keys.mirrorHorizontal) }.store(in: &cancellables)
        $mirrorVertical.dropFirst().sink { Persistence.write($0, forKey: Keys.mirrorVertical) }.store(in: &cancellables)
    }

    private enum Keys {
        static let lensWidth = "lens.width"
        static let lensHeight = "lens.height"
        static let overlayMode = "lens.overlayMode"
        static let clickThroughEnabled = "lens.clickThroughEnabled"
        static let lensLocked = "lens.lensLocked"
        static let mirrorHorizontal = "lens.mirrorHorizontal"
        static let mirrorVertical = "lens.mirrorVertical"
    }
}

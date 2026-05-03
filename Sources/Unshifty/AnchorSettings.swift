import Combine
import SwiftUI

@MainActor
final class AnchorSettings: ObservableObject {
    @Published var anchorWidth: Double = 220
    @Published var anchorHeight: Double = 220
    /// Per-session. Persisting overlay mode makes the app relaunch as a
    /// screen-sized floating surface, which feels like the normal window is
    /// stuck and cannot be resized.
    @Published var overlayMode = false
    @Published var anchorLocked = false
    @Published var mirrorHorizontal = false
    @Published var mirrorVertical = false

    private var cancellables = Set<AnyCancellable>()

    init() {
        load()
        bind()
    }

    var clickThroughActive: Bool {
        false
    }

    func resizeAnchor(width: CGFloat, height: CGFloat, maxSize: CGSize) {
        anchorWidth = clamped(Double(width), to: 220...Double(maxSize.width))
        anchorHeight = clamped(Double(height), to: 100...Double(maxSize.height))
    }

    private func load() {
        anchorWidth = Persistence.read(Keys.anchorWidth, default: anchorWidth)
        anchorHeight = Persistence.read(Keys.anchorHeight, default: anchorHeight)
        anchorLocked = Persistence.read(Keys.anchorLocked, default: anchorLocked)
        mirrorHorizontal = Persistence.read(Keys.mirrorHorizontal, default: mirrorHorizontal)
        mirrorVertical = Persistence.read(Keys.mirrorVertical, default: mirrorVertical)
    }

    private func bind() {
        $anchorWidth.dropFirst().sink { Persistence.write($0, forKey: Keys.anchorWidth) }.store(in: &cancellables)
        $anchorHeight.dropFirst().sink { Persistence.write($0, forKey: Keys.anchorHeight) }.store(in: &cancellables)
        $anchorLocked.dropFirst().sink { Persistence.write($0, forKey: Keys.anchorLocked) }.store(in: &cancellables)
        $mirrorHorizontal.dropFirst().sink { Persistence.write($0, forKey: Keys.mirrorHorizontal) }.store(in: &cancellables)
        $mirrorVertical.dropFirst().sink { Persistence.write($0, forKey: Keys.mirrorVertical) }.store(in: &cancellables)
    }

    private enum Keys {
        static let anchorWidth = "anchor.width"
        static let anchorHeight = "anchor.height"
        static let anchorLocked = "anchor.anchorLocked"
        static let mirrorHorizontal = "anchor.mirrorHorizontal"
        static let mirrorVertical = "anchor.mirrorVertical"
    }
}

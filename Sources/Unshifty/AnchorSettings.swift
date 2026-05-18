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
    @Published var anchorCenterXRatio: Double = 0.5
    @Published var anchorCenterYRatio: Double = 0.5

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

    func anchorCenter(in windowSize: CGSize, anchorSize: CGSize) -> CGPoint {
        let proposed = CGPoint(
            x: CGFloat(anchorCenterXRatio) * windowSize.width,
            y: CGFloat(anchorCenterYRatio) * windowSize.height
        )
        return AnchorPositioning.clampedCenter(proposed, in: windowSize, anchorSize: anchorSize)
    }

    func moveAnchorCenter(to proposedCenter: CGPoint, in windowSize: CGSize, anchorSize: CGSize) {
        guard windowSize.width > 0, windowSize.height > 0 else { return }
        let clampedCenter = AnchorPositioning.clampedCenter(
            proposedCenter,
            in: windowSize,
            anchorSize: anchorSize
        )
        anchorCenterXRatio = Double(clampedCenter.x / windowSize.width)
        anchorCenterYRatio = Double(clampedCenter.y / windowSize.height)
    }

    private func load() {
        anchorWidth = Persistence.read(Keys.anchorWidth, default: anchorWidth)
        anchorHeight = Persistence.read(Keys.anchorHeight, default: anchorHeight)
        anchorLocked = Persistence.read(Keys.anchorLocked, default: anchorLocked)
        mirrorHorizontal = Persistence.read(Keys.mirrorHorizontal, default: mirrorHorizontal)
        mirrorVertical = Persistence.read(Keys.mirrorVertical, default: mirrorVertical)
        anchorCenterXRatio = Persistence.read(Keys.anchorCenterXRatio, default: anchorCenterXRatio)
        anchorCenterYRatio = Persistence.read(Keys.anchorCenterYRatio, default: anchorCenterYRatio)
    }

    private func bind() {
        $anchorWidth.dropFirst().sink { Persistence.write($0, forKey: Keys.anchorWidth) }.store(in: &cancellables)
        $anchorHeight.dropFirst().sink { Persistence.write($0, forKey: Keys.anchorHeight) }.store(in: &cancellables)
        $anchorLocked.dropFirst().sink { Persistence.write($0, forKey: Keys.anchorLocked) }.store(in: &cancellables)
        $mirrorHorizontal.dropFirst().sink { Persistence.write($0, forKey: Keys.mirrorHorizontal) }.store(in: &cancellables)
        $mirrorVertical.dropFirst().sink { Persistence.write($0, forKey: Keys.mirrorVertical) }.store(in: &cancellables)
        $anchorCenterXRatio.dropFirst().sink { Persistence.write($0, forKey: Keys.anchorCenterXRatio) }.store(in: &cancellables)
        $anchorCenterYRatio.dropFirst().sink { Persistence.write($0, forKey: Keys.anchorCenterYRatio) }.store(in: &cancellables)
    }

    private enum Keys {
        static let anchorWidth = "anchor.width"
        static let anchorHeight = "anchor.height"
        static let anchorLocked = "anchor.anchorLocked"
        static let mirrorHorizontal = "anchor.mirrorHorizontal"
        static let mirrorVertical = "anchor.mirrorVertical"
        static let anchorCenterXRatio = "anchor.centerXRatio"
        static let anchorCenterYRatio = "anchor.centerYRatio"
    }
}

enum AnchorPositioning {
    static func clampedCenter(_ proposed: CGPoint, in windowSize: CGSize, anchorSize: CGSize) -> CGPoint {
        CGPoint(
            x: clampedAxisCenter(
                proposed.x,
                windowLength: windowSize.width,
                anchorLength: anchorSize.width
            ),
            y: clampedAxisCenter(
                proposed.y,
                windowLength: windowSize.height,
                anchorLength: anchorSize.height
            )
        )
    }

    private static func clampedAxisCenter(
        _ proposed: CGFloat,
        windowLength: CGFloat,
        anchorLength: CGFloat
    ) -> CGFloat {
        guard windowLength > 0 else { return 0 }
        let halfAnchor = min(max(0, anchorLength / 2), windowLength / 2)
        let lowerBound = halfAnchor
        let upperBound = windowLength - halfAnchor
        guard lowerBound <= upperBound else { return windowLength / 2 }
        return min(max(proposed, lowerBound), upperBound)
    }
}

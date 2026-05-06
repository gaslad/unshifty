import SwiftUI

struct LensFadeMaskStop: Equatable {
    let opacity: Double
    let location: CGFloat
}

struct LensFadeMask {
    private static let readableBandRatio: CGFloat = 0.20
    private static let edgeOpacity = 0.01

    static func stops() -> [LensFadeMaskStop] {
        let halfReadableBand = readableBandRatio / 2
        let readableStart = 0.5 - halfReadableBand
        let readableEnd = 0.5 + halfReadableBand

        return [
            LensFadeMaskStop(opacity: edgeOpacity, location: 0),
            LensFadeMaskStop(opacity: 1, location: readableStart),
            LensFadeMaskStop(opacity: 1, location: readableEnd),
            LensFadeMaskStop(opacity: edgeOpacity, location: 1)
        ]
    }
}

struct LensTextFadeMask: View {
    var body: some View {
        LinearGradient(
            stops: LensFadeMask.stops().map {
                Gradient.Stop(color: .black.opacity($0.opacity), location: $0.location)
            },
            startPoint: .top,
            endPoint: .bottom
        )
    }
}

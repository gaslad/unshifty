import SwiftUI

struct LensTextWarpValues: Equatable {
    let horizontalScale: CGFloat
    let verticalScale: CGFloat
    let rotationDegrees: Double
    let blurRadius: CGFloat
}

struct LensTextWarp {
    static let coordinateSpaceName = "LensTextWarpCoordinateSpace"

    private static let readableStart: CGFloat = 0.40
    private static let readableEnd: CGFloat = 0.60
    private static let maxHorizontalCompression: CGFloat = 0.02
    private static let maxVerticalCompression: CGFloat = 0.008
    private static let maxRotationDegrees = 0.0
    private static let maxBlurRadius: CGFloat = 0.0

    static func values(midYRatio: CGFloat) -> LensTextWarpValues {
        let clampedRatio = min(max(midYRatio, 0), 1)
        let edgeIntensity: CGFloat
        let direction: Double

        if clampedRatio < readableStart {
            edgeIntensity = smoothStep((readableStart - clampedRatio) / readableStart)
            direction = -1
        } else if clampedRatio > readableEnd {
            edgeIntensity = smoothStep((clampedRatio - readableEnd) / (1 - readableEnd))
            direction = 1
        } else {
            edgeIntensity = 0
            direction = 0
        }

        return LensTextWarpValues(
            horizontalScale: 1 - (maxHorizontalCompression * edgeIntensity),
            verticalScale: 1 - (maxVerticalCompression * edgeIntensity),
            rotationDegrees: maxRotationDegrees * Double(edgeIntensity) * direction,
            blurRadius: maxBlurRadius * edgeIntensity
        )
    }

    static func midYRatio(frame: CGRect, anchorHeight: CGFloat) -> CGFloat {
        anchorHeight > 0 ? frame.midY / anchorHeight : 0.5
    }

    static func values(frame: CGRect, anchorHeight: CGFloat) -> LensTextWarpValues {
        values(midYRatio: midYRatio(frame: frame, anchorHeight: anchorHeight))
    }

    private static func smoothStep(_ value: CGFloat) -> CGFloat {
        let x = min(max(value, 0), 1)
        return x * x * (3 - (2 * x))
    }
}

struct LensTextWarpModifier: ViewModifier {
    let anchorHeight: CGFloat

    func body(content: Content) -> some View {
        content.visualEffect { content, proxy in
            content
                .scaleEffect(
                    x: LensTextWarp.values(
                        frame: proxy.frame(in: .named(LensTextWarp.coordinateSpaceName)),
                        anchorHeight: anchorHeight
                    ).horizontalScale,
                    y: LensTextWarp.values(
                        frame: proxy.frame(in: .named(LensTextWarp.coordinateSpaceName)),
                        anchorHeight: anchorHeight
                    ).verticalScale,
                    anchor: .center
                )
                .rotation3DEffect(
                    .degrees(
                        LensTextWarp.values(
                            frame: proxy.frame(in: .named(LensTextWarp.coordinateSpaceName)),
                            anchorHeight: anchorHeight
                        ).rotationDegrees
                    ),
                    axis: (x: 1, y: 0, z: 0),
                    anchor: .center,
                    perspective: 0.35
                )
                .blur(
                    radius: LensTextWarp.values(
                        frame: proxy.frame(in: .named(LensTextWarp.coordinateSpaceName)),
                        anchorHeight: anchorHeight
                    ).blurRadius
                )
        }
    }
}

extension View {
    func lensTextWarp(anchorHeight: CGFloat) -> some View {
        modifier(LensTextWarpModifier(anchorHeight: anchorHeight))
    }
}

import SwiftUI

struct LensOpticEffectSettings: Equatable {
    let distortionPixels: Float
    let chromaticPixels: Float
    let maxSampleOffset: CGSize
}

struct LensOpticEffect {
    static func settings(for size: CGSize) -> LensOpticEffectSettings {
        let diameter = Float(min(size.width, size.height))
        let distortionPixels = max(0.75, diameter * 0.0045)
        let chromaticPixels = max(0.2, diameter * 0.0015)
        let sampleOffset = CGFloat(distortionPixels + chromaticPixels + 2)

        return LensOpticEffectSettings(
            distortionPixels: distortionPixels,
            chromaticPixels: chromaticPixels,
            maxSampleOffset: CGSize(width: sampleOffset, height: sampleOffset)
        )
    }
}

struct LensOpticEffectModifier: ViewModifier {
    let size: CGSize

    func body(content: Content) -> some View {
        let settings = LensOpticEffect.settings(for: size)

        content.layerEffect(
            ShaderLibrary.lensOpticDistortion(
                .float2(Float(size.width), Float(size.height)),
                .float(settings.distortionPixels),
                .float(settings.chromaticPixels)
            ),
            maxSampleOffset: settings.maxSampleOffset
        )
    }
}

extension View {
    func lensOpticEffect(size: CGSize) -> some View {
        modifier(LensOpticEffectModifier(size: size))
    }
}

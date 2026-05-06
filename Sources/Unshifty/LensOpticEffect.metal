#include <metal_stdlib>
#include <SwiftUI/SwiftUI_Metal.h>
using namespace metal;

[[ stitchable ]] half4 lensOpticDistortion(
    float2 position,
    SwiftUI::Layer layer,
    float2 size,
    float distortionPixels,
    float chromaticPixels
) {
    float2 center = size * 0.5;
    float2 fromCenter = position - center;
    float minSize = max(1.0, min(size.x, size.y));
    float2 normalized = fromCenter / minSize;
    float radius = length(normalized) * 2.0;
    float yRatio = clamp(position.y / max(1.0, size.y), 0.0, 1.0);
    float readableDistance = max(0.0, abs(yRatio - 0.5) - 0.10);
    float verticalEdge = smoothstep(0.0, 0.40, readableDistance);
    float edge = smoothstep(0.18, 1.0, radius) * verticalEdge;
    float2 direction = radius > 0.0001 ? normalize(fromCenter) : float2(0.0);

    // Slight barrel pull plus RGB channel separation toward the Anchor edge.
    float barrel = radius * radius * edge;
    float2 warpedPosition = position + direction * distortionPixels * barrel;
    float2 channelOffset = direction * chromaticPixels * edge;

    float2 minPosition = float2(0.0);
    float2 maxPosition = size - float2(1.0);
    float2 redPosition = clamp(warpedPosition + channelOffset, minPosition, maxPosition);
    float2 greenPosition = clamp(warpedPosition, minPosition, maxPosition);
    float2 bluePosition = clamp(warpedPosition - channelOffset, minPosition, maxPosition);

    half4 red = layer.sample(redPosition);
    half4 green = layer.sample(greenPosition);
    half4 blue = layer.sample(bluePosition);

    half alpha = max(max(red.a, green.a), blue.a);
    return half4(red.r, green.g, blue.b, alpha);
}

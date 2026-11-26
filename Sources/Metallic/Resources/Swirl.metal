//
// Copyright (c) Nathan Tannar
//

#include <TargetConditionals.h>

#if !TARGET_OS_WATCH

#include <metal_stdlib>
#include <SwiftUI/SwiftUI.h>

using namespace metal;

[[ stitchable ]]
half4 swirl(float2 position, SwiftUI::Layer layer, float2 size, float2 center, float angle, float radius)
{
    if (angle == 0.0) {
        return layer.sample(position);
    }

    float2 delta = position - center;
    float distance = length(delta);

    // Twist the most at the center and fall off smoothly to no rotation
    // at `radius`, so the edges of the swirl blend into the untouched
    // content around it.
    float falloff = saturate(1.0 - distance / max(radius, 1.0));
    float theta = angle * falloff * falloff;

    float s = sin(theta);
    float c = cos(theta);
    float2 rotated = float2(
        delta.x * c - delta.y * s,
        delta.x * s + delta.y * c
    );
    return layer.sample(center + rotated);
}

#endif

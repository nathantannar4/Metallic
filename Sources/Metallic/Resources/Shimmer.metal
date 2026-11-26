//
// Copyright (c) Nathan Tannar
//

#include <TargetConditionals.h>

#if !TARGET_OS_WATCH

#include <metal_stdlib>
#include <SwiftUI/SwiftUI.h>

using namespace metal;

[[ stitchable ]]
half4 shimmer(float2 position, half4 color, float2 size, float progress, float angle, float width, float intensity, half4 highlight)
{
    if (color.a <= 0.0) {
        return color;
    }

    // Project the position onto the sweep direction and normalize it so
    // that 0 is the first corner the band touches and 1 is the last,
    // regardless of the angle or the aspect ratio of the view.
    float2 direction = float2(cos(angle), sin(angle));
    float2 extent = size * direction;
    float lower = min(extent.x, 0.0) + min(extent.y, 0.0);
    float upper = max(extent.x, 0.0) + max(extent.y, 0.0);
    float t = (dot(position, direction) - lower) / max(upper - lower, 1.0);

    // Travel from fully off one side to fully off the other, so the band
    // is not visible at progress 0 or 1 and looping is seamless.
    float halfWidth = max(width, 0.001) * 0.5;
    float center = mix(-halfWidth, 1.0 + halfWidth, progress);
    float band = 1.0 - smoothstep(0.0, halfWidth, abs(t - center));
    band = band * band * (3.0 - 2.0 * band);

    // `color` is premultiplied, so the highlight is scaled by the view's
    // alpha to stay inside the existing shape.
    half amount = half(band * intensity) * highlight.a;
    half3 rgb = mix(color.rgb, highlight.rgb * color.a, amount);
    return half4(rgb, color.a);
}

#endif

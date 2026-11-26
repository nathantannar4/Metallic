//
// Copyright (c) Nathan Tannar
//

#include <TargetConditionals.h>

#if !TARGET_OS_WATCH

#include <metal_stdlib>
#include <SwiftUI/SwiftUI.h>

using namespace metal;

[[ stitchable ]]
half4 ripple(float2 position, SwiftUI::Layer layer, float2 size, float progress, float2 origin, float amplitude, float frequency, float decay)
{
    if (progress <= 0.0 || progress >= 1.0 || amplitude == 0.0) {
        return layer.sample(position);
    }

    float2 delta = position - origin;
    float distance = length(delta);
    float maxDistance = max(length(size), 1.0);

    // Local "time" since the wavefront passed this point. The front
    // expands outward from `origin`, so points further away start later.
    // The 1.5 factor lets the front reach the furthest corner with time
    // left over for the ripple to settle.
    float t = max(progress * 1.5 - distance / maxDistance, 0.0);

    // A damped sine wave. The `(1 - progress)` envelope guarantees that
    // the effect is exactly the identity at both ends of the animation.
    const float tau = 6.2831853;
    float amount = amplitude
        * sin(frequency * t * tau)
        * exp(-decay * t)
        * (1.0 - progress);

    float2 normal = distance > 0.0 ? delta / distance : float2(0.0);
    half4 color = layer.sample(position + normal * amount);

    // Lighten crests and darken troughs slightly to give the ripple some
    // depth. Scaled by alpha to keep the color premultiplied.
    half shade = half(0.25 * amount / amplitude);
    color.rgb = clamp(color.rgb + shade * color.a, half3(0.0), half3(color.a));
    return color;
}

#endif

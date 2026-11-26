//
// Copyright (c) Nathan Tannar
//

#include <TargetConditionals.h>

#if !TARGET_OS_WATCH

#include <metal_stdlib>
#include <SwiftUI/SwiftUI.h>

using namespace metal;

[[ stitchable ]]
float2 wave(float2 position, float phase, float2 amplitude, float wavelength)
{
    // Displace each axis by a sine wave travelling along the other axis.
    // `phase` is in cycles, so animating it from 0 to 1 loops seamlessly.
    const float tau = 6.2831853;
    float k = tau / max(wavelength, 1.0);
    float shift = phase * tau;

    float2 offset = float2(
        sin(position.y * k + shift) * amplitude.x,
        sin(position.x * k + shift) * amplitude.y
    );
    return position + offset;
}

#endif

//
// Copyright (c) Nathan Tannar
//

#include <TargetConditionals.h>

#if !TARGET_OS_WATCH

#include <metal_stdlib>
#include <SwiftUI/SwiftUI.h>

using namespace metal;

[[ stitchable ]]
half4 parameterizedNoise(float2 position, half4 color, float intensity, float frequency) {
    float value = fract(cos(dot(position * frequency, float2(12.9898, 78.233))) * 43758.5453);

    float r = color.r * mix(1.0, value, intensity);
    float g = color.g * mix(1.0, value, intensity);
    float b = color.b * mix(1.0, value, intensity);

    return half4(r, g, b, color.a);
}

#endif

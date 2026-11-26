//
// Copyright (c) Nathan Tannar
//

#include <TargetConditionals.h>

#if !TARGET_OS_WATCH

#include <metal_stdlib>
#include <SwiftUI/SwiftUI.h>

using namespace metal;

[[ stitchable ]]
half4 chromaticAberration(float2 position, SwiftUI::Layer layer, float2 offset)
{
    // Sample each channel from a slightly different location so the red
    // and blue channels split away from green in opposite directions.
    half4 r = layer.sample(position - offset);
    half4 g = layer.sample(position);
    half4 b = layer.sample(position + offset);

    // Colors are premultiplied, so each channel is already <= its own
    // alpha. Taking the max alpha keeps the result a valid premultiplied
    // color while letting the fringes extend past the original edges.
    half a = max(max(r.a, g.a), b.a);
    return half4(r.r, g.g, b.b, a);
}

#endif

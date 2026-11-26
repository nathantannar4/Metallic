//
// Copyright (c) Nathan Tannar
//

#include <TargetConditionals.h>

#if !TARGET_OS_WATCH

#include <metal_stdlib>
#include <SwiftUI/SwiftUI.h>

using namespace metal;

[[ stitchable ]]
half4 pixelate(float2 position, SwiftUI::Layer layer, float2 size, float scale)
{
    if (scale <= 1.0) {
        return layer.sample(position);
    }

    // Snap every pixel to the center of the block it falls in, so the
    // whole block shares a single sampled color.
    float2 cell = floor(position / scale);
    float2 center = (cell + 0.5) * scale;

    // The last row/column of blocks may only be partially inside the view.
    // Clamp so their center doesn't land outside the layer and come back
    // transparent.
    center = clamp(center, float2(0.0), max(size - 0.5, float2(0.0)));

    return layer.sample(center);
}

#endif

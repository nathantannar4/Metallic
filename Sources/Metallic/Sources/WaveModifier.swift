//
// Copyright (c) Nathan Tannar
//

#if !os(watchOS)

import SwiftUI

/// A modifier that distorts the view with a sine wave. `phase` is measured
/// in cycles, so animating it from 0 to 1 with
/// `repeatForever(autoreverses: false)` loops seamlessly.
@frozen
@available(iOS 17.0, macOS 14.0, tvOS 17.0, visionOS 1.0, *)
public struct WaveModifier: ViewModifier, Animatable {

    public var phase: CGFloat
    public var amplitude: CGSize
    public var wavelength: CGFloat
    public var isEnabled: Bool

    public nonisolated var animatableData: AnimatablePair<CGFloat, AnimatablePair<CGSize.AnimatableData, CGFloat>> {
        get {
            AnimatablePair(
                phase,
                AnimatablePair(
                    amplitude.animatableData,
                    wavelength
                )
            )
        }
        set {
            phase = newValue.first
            amplitude.animatableData = newValue.second.first
            wavelength = newValue.second.second
        }
    }

    /// - Parameters:
    ///   - phase: The offset of the wave, in cycles
    ///   - amplitude: The maximum horizontal and vertical displacement, in points
    ///   - wavelength: The distance between wave crests, in points
    @inlinable
    public init(
        phase: CGFloat,
        amplitude: CGSize = CGSize(width: 0, height: 6),
        wavelength: CGFloat = 80,
        isEnabled: Bool = true
    ) {
        self.phase = phase
        self.amplitude = amplitude
        self.wavelength = wavelength
        self.isEnabled = isEnabled
    }

    public func body(content: Content) -> some View {
        content
            .distortionEffect(
                Shader(
                    function: ShaderFunction(
                        library: ShaderLibrary.bundle(.module),
                        name: "wave"
                    ),
                    arguments: [
                        .float(phase),
                        .float2(amplitude),
                        .float(wavelength),
                    ]
                ),
                maxSampleOffset: CGSize(
                    width: abs(amplitude.width),
                    height: abs(amplitude.height)
                ),
                isEnabled: isEnabled
            )
    }
}

// MARK: - Previews

@available(iOS 17.0, macOS 14.0, tvOS 17.0, visionOS 1.0, *)
@available(watchOS, unavailable)
struct WaveModifier_Previews: PreviewProvider {
    static var previews: some View {
        ZStack {
            Preview()
        }
    }

    struct Preview: View {
        @State var isAnimating = false
        @State var amplitude: CGFloat = 6
        @State var wavelength: CGFloat = 80
        @State var isEnabled = true

        var body: some View {
            VStack {
                VStack {
                    #if !os(tvOS)
                    HStack {
                        Text("Amplitude")

                        Slider(value: $amplitude, in: 0...20)
                    }

                    HStack {
                        Text("Wavelength")

                        Slider(value: $wavelength, in: 10...200)
                    }
                    #endif

                    Toggle(isOn: $isEnabled) {
                        Text("Enabled")
                    }
                }
                .padding(.horizontal)

                Image(systemName: "flag.fill")
                    .font(.system(size: 100))
                    .foregroundStyle(.red.gradient)
                    .padding(amplitude)
                    .modifier(
                        WaveModifier(
                            phase: isAnimating ? 1 : 0,
                            amplitude: CGSize(width: 0, height: amplitude),
                            wavelength: wavelength,
                            isEnabled: isEnabled
                        )
                    )

                Text("Wavy")
                    .font(.system(size: 64, weight: .black))
                    .padding(amplitude)
                    .modifier(
                        WaveModifier(
                            phase: isAnimating ? 1 : 0,
                            amplitude: CGSize(width: amplitude, height: amplitude),
                            wavelength: wavelength,
                            isEnabled: isEnabled
                        )
                    )
            }
            .onAppear {
                withAnimation(.linear(duration: 1).repeatForever(autoreverses: false)) {
                    isAnimating = true
                }
            }
        }
    }
}

#endif

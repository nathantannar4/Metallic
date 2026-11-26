//
// Copyright (c) Nathan Tannar
//

#if !os(watchOS)

import SwiftUI

@frozen
@available(iOS 17.0, macOS 14.0, tvOS 17.0, visionOS 1.0, *)
public struct ParameterizedNoiseModifier: ViewModifier, Animatable {

    public var intensity: CGFloat
    public var frequency: CGFloat
    public var isEnabled: Bool

    public nonisolated var animatableData: AnimatablePair<CGFloat, CGFloat> {
        get {
            AnimatablePair(
                intensity,
                frequency
            )
        }
        set {
            intensity = newValue.first
            frequency = newValue.second
        }
    }

    @inlinable
    public init(
        intensity: CGFloat = 0.5,
        frequency: CGFloat = 1,
        isEnabled: Bool = true
    ) {
        self.intensity = intensity
        self.frequency = frequency
        self.isEnabled = isEnabled
    }

    public func body(content: Content) -> some View {
        content
            .colorEffect(
                Shader(
                    function: ShaderFunction(
                        library: ShaderLibrary.bundle(.module),
                        name: "parameterizedNoise"
                    ),
                    arguments: [
                        .float(intensity),
                        .float(frequency),
                    ]
                ),
                isEnabled: isEnabled
            )
    }
}

// MARK: - Previews

@available(iOS 17.0, macOS 14.0, tvOS 17.0, visionOS 1.0, *)
@available(watchOS, unavailable)
struct ParameterizedNoiseModifier_Previews: PreviewProvider {
    static var previews: some View {
        ZStack {
            Preview()
        }
    }

    struct Preview: View {
        @State var intensity: CGFloat = 0.5
        @State var frequency: CGFloat = 1
        @State var opacity: Double = 1
        @State var isEnabled = true

        var body: some View {
            VStack {
                VStack {
                    #if !os(tvOS)
                    HStack {
                        Text("Intensity")

                        Slider(value: $intensity, in: 0...1)
                    }

                    HStack {
                        Text("Frequency")

                        Slider(value: $frequency, in: 0...1)
                    }

                    HStack {
                        Text("Opacity")

                        Slider(value: $opacity, in: 0...1)
                    }
                    #endif

                    Toggle(isOn: $isEnabled) {
                        Text("Enabled")
                    }
                }
                .padding(.horizontal)

                Group {
                    Color.white
                    Color.black
                    Color.red
                    Color.blue
                    Color.yellow
                }
                .opacity(opacity)
                .modifier(
                    ParameterizedNoiseModifier(
                        intensity: intensity,
                        frequency: frequency,
                        isEnabled: isEnabled
                    )
                )
            }
        }
    }
}

#endif

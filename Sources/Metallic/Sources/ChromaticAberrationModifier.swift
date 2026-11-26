//
// Copyright (c) Nathan Tannar
//

#if !os(watchOS)

import SwiftUI

/// A modifier that splits the red and blue channels of the view apart,
/// like the color fringing of a cheap lens
@frozen
@available(iOS 17.0, macOS 14.0, tvOS 17.0, visionOS 1.0, *)
public struct ChromaticAberrationModifier: ViewModifier, Animatable {

    public var amount: CGFloat
    public var angle: Angle
    public var isEnabled: Bool

    public nonisolated var animatableData: AnimatablePair<CGFloat, Angle.AnimatableData> {
        get {
            AnimatablePair(
                amount,
                angle.animatableData
            )
        }
        set {
            amount = newValue.first
            angle.animatableData = newValue.second
        }
    }

    @inlinable
    public init(
        amount: CGFloat = 4,
        angle: Angle = .zero,
        isEnabled: Bool = true
    ) {
        self.amount = amount
        self.angle = angle
        self.isEnabled = isEnabled
    }

    public func body(content: Content) -> some View {
        let offset = CGSize(
            width: cos(angle.radians) * amount,
            height: sin(angle.radians) * amount
        )
        content
            .compositingGroup()
            .layerEffect(
                Shader(
                    function: ShaderFunction(
                        library: ShaderLibrary.bundle(.module),
                        name: "chromaticAberration"
                    ),
                    arguments: [
                        .float2(offset),
                    ]
                ),
                maxSampleOffset: CGSize(
                    width: abs(offset.width),
                    height: abs(offset.height)
                ),
                isEnabled: isEnabled
            )
    }
}

// MARK: - Previews

@available(iOS 17.0, macOS 14.0, tvOS 17.0, visionOS 1.0, *)
@available(watchOS, unavailable)
struct ChromaticAberrationModifier_Previews: PreviewProvider {
    static var previews: some View {
        ZStack {
            Preview()
        }
    }

    struct Preview: View {
        @State var amount: CGFloat = 4
        @State var angle: Double = 0
        @State var isEnabled = true

        var body: some View {
            VStack {
                VStack {
                    #if !os(tvOS)
                    HStack {
                        Text("Amount")

                        Slider(value: $amount, in: 0...20)
                    }

                    HStack {
                        Text("Angle")

                        Slider(value: $angle, in: 0...360)
                    }
                    #endif

                    Toggle(isOn: $isEnabled) {
                        Text("Enabled")
                    }
                }
                .padding(.horizontal)

                Text("Metallic")
                    .font(.system(size: 64, weight: .black))
                    .modifier(
                        ChromaticAberrationModifier(
                            amount: amount,
                            angle: .degrees(angle),
                            isEnabled: isEnabled
                        )
                    )

                Image(systemName: "camera.aperture")
                    .font(.system(size: 100))
                    .modifier(
                        ChromaticAberrationModifier(
                            amount: amount,
                            angle: .degrees(angle),
                            isEnabled: isEnabled
                        )
                    )
            }
        }
    }
}

#endif

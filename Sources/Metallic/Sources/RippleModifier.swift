//
// Copyright (c) Nathan Tannar
//

#if !os(watchOS)

import SwiftUI

/// A modifier that sends a damped ripple across the view from `origin`,
/// like a drop hitting the surface of water. Animate `progress` from 0 to 1
/// to play the ripple; the view is unaffected at both 0 and 1.
@frozen
@available(iOS 17.0, macOS 14.0, tvOS 17.0, visionOS 1.0, *)
public struct RippleModifier: ViewModifier, Animatable {

    public var progress: CGFloat
    public var origin: UnitPoint
    public var amplitude: CGFloat
    public var frequency: CGFloat
    public var decay: CGFloat
    public var isEnabled: Bool

    public nonisolated var animatableData: AnimatablePair<AnimatablePair<CGFloat, UnitPoint.AnimatableData>, AnimatablePair<CGFloat, AnimatablePair<CGFloat, CGFloat>>> {
        get {
            AnimatablePair(
                AnimatablePair(
                    progress,
                    origin.animatableData
                ),
                AnimatablePair(
                    amplitude,
                    AnimatablePair(
                        frequency,
                        decay
                    )
                )
            )
        }
        set {
            progress = newValue.first.first
            origin.animatableData = newValue.first.second
            amplitude = newValue.second.first
            frequency = newValue.second.second.first
            decay = newValue.second.second.second
        }
    }

    /// - Parameters:
    ///   - progress: The progress of the ripple, from 0 to 1
    ///   - origin: The point the ripple expands from
    ///   - amplitude: The maximum displacement of the ripple, in points
    ///   - frequency: The number of wave cycles in the ripple
    ///   - decay: How quickly the ripple settles behind its wavefront
    @inlinable
    public init(
        progress: CGFloat,
        origin: UnitPoint = .center,
        amplitude: CGFloat = 12,
        frequency: CGFloat = 6,
        decay: CGFloat = 4,
        isEnabled: Bool = true
    ) {
        self.progress = progress
        self.origin = origin
        self.amplitude = amplitude
        self.frequency = frequency
        self.decay = decay
        self.isEnabled = isEnabled
    }

    public func body(content: Content) -> some View {
        content
            .compositingGroup()
            .visualEffect { content, proxy in
                content
                    .layerEffect(
                        Shader(
                            function: ShaderFunction(
                                library: ShaderLibrary.bundle(.module),
                                name: "ripple"
                            ),
                            arguments: [
                                .float2(proxy.size),
                                .float(progress),
                                .float2(
                                    origin.x * proxy.size.width,
                                    origin.y * proxy.size.height
                                ),
                                .float(amplitude),
                                .float(frequency),
                                .float(decay),
                            ]
                        ),
                        maxSampleOffset: CGSize(
                            width: abs(amplitude),
                            height: abs(amplitude)
                        ),
                        isEnabled: isEnabled && progress > 0 && progress < 1
                    )
            }
    }
}

// MARK: - Previews

@available(iOS 17.0, macOS 14.0, tvOS 17.0, visionOS 1.0, *)
@available(watchOS, unavailable)
struct RippleModifier_Previews: PreviewProvider {
    static var previews: some View {
        ZStack {
            Preview()
        }
    }

    struct Preview: View {
        @State var progress: CGFloat = 0
        @State var origin: UnitPoint = .center
        @State var amplitude: CGFloat = 12
        @State var isEnabled = true

        var body: some View {
            VStack {
                LinearGradient(
                    colors: [.blue, .purple, .pink],
                    startPoint: .topLeading,
                    endPoint: .bottomTrailing
                )
                .overlay {
                    Image(systemName: "drop.fill")
                        .font(.system(size: 64))
                        .foregroundStyle(.white)
                }
                .frame(width: 240, height: 240)
                .clipShape(RoundedRectangle(cornerRadius: 24))
                .modifier(
                    RippleModifier(
                        progress: progress,
                        origin: origin,
                        amplitude: amplitude,
                        isEnabled: isEnabled
                    )
                )
                #if !os(tvOS)
                .onTapGesture(coordinateSpace: .local) { location in
                    trigger(at: UnitPoint(x: location.x / 240, y: location.y / 240))
                }
                #endif

                Button {
                    trigger(at: .center)
                } label: {
                    Text("Trigger Ripple")
                }

                VStack {
                    #if !os(tvOS)
                    HStack {
                        Text("Amplitude")

                        Slider(value: $amplitude, in: 0...40)
                    }
                    #endif

                    Toggle(isOn: $isEnabled) {
                        Text("Enabled")
                    }
                }
                .padding(.horizontal)
            }
        }

        func trigger(at origin: UnitPoint) {
            var transaction = Transaction()
            transaction.disablesAnimations = true
            withTransaction(transaction) {
                self.origin = origin
                progress = 0
            }
            withAnimation(.easeOut(duration: 1.5)) {
                progress = 1
            }
        }
    }
}

#endif

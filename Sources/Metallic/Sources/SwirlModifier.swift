//
// Copyright (c) Nathan Tannar
//

#if !os(watchOS)

import SwiftUI

/// A transition that swirls the view into a vortex
@frozen
@available(iOS 17.0, macOS 14.0, tvOS 17.0, visionOS 1.0, *)
public struct SwirlTransition: Transition {

    public var angle: Angle
    public var anchor: UnitPoint

    public init(
        angle: Angle = .degrees(720),
        anchor: UnitPoint = .center
    ) {
        self.angle = angle
        self.anchor = anchor
    }

    public func body(content: Content, phase: TransitionPhase) -> some View {
        content
            .modifier(
                SwirlModifier(
                    angle: .radians(angle.radians * phase.value),
                    anchor: anchor
                )
            )
            .scaleEffect(phase.isIdentity ? 1 : 0.5, anchor: anchor)
            .opacity(phase.isIdentity ? 1 : 0)
    }

    public static var properties: TransitionProperties {
        TransitionProperties(hasMotion: true)
    }
}

@available(iOS 17.0, macOS 14.0, tvOS 17.0, visionOS 1.0, *)
extension Transition where Self == SwirlTransition {

    public static var swirl: SwirlTransition { .init() }

    public static func swirl(
        angle: Angle = .degrees(720),
        anchor: UnitPoint = .center
    ) -> SwirlTransition {
        SwirlTransition(
            angle: angle,
            anchor: anchor
        )
    }
}

/// A modifier that twists the view around `anchor`. The twist is strongest
/// at the anchor and falls off to nothing at `radius`, which is relative to
/// half the diagonal of the view.
@frozen
@available(iOS 17.0, macOS 14.0, tvOS 17.0, visionOS 1.0, *)
public struct SwirlModifier: ViewModifier, Animatable {

    public var angle: Angle
    public var anchor: UnitPoint
    public var radius: CGFloat
    public var isEnabled: Bool

    public nonisolated var animatableData: AnimatablePair<Angle.AnimatableData, AnimatablePair<UnitPoint.AnimatableData, CGFloat>> {
        get {
            AnimatablePair(
                angle.animatableData,
                AnimatablePair(
                    anchor.animatableData,
                    radius
                )
            )
        }
        set {
            angle.animatableData = newValue.first
            anchor.animatableData = newValue.second.first
            radius = newValue.second.second
        }
    }

    @inlinable
    public init(
        angle: Angle,
        anchor: UnitPoint = .center,
        radius: CGFloat = 1,
        isEnabled: Bool = true
    ) {
        self.angle = angle
        self.anchor = anchor
        self.radius = radius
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
                                name: "swirl"
                            ),
                            arguments: [
                                .float2(proxy.size),
                                .float2(
                                    anchor.x * proxy.size.width,
                                    anchor.y * proxy.size.height
                                ),
                                .float(angle.radians),
                                .float(
                                    radius * hypot(proxy.size.width, proxy.size.height) / 2
                                ),
                            ]
                        ),
                        maxSampleOffset: proxy.size,
                        isEnabled: isEnabled && angle != .zero
                    )
            }
    }
}

// MARK: - Previews

@available(iOS 17.0, macOS 14.0, tvOS 17.0, visionOS 1.0, *)
@available(watchOS, unavailable)
struct SwirlModifier_Previews: PreviewProvider {
    static var previews: some View {
        ZStack {
            Preview()
        }
    }

    struct Preview: View {
        @State var flag = false
        @State var angle: Double = 180
        @State var radius: CGFloat = 1
        @State var isEnabled = true

        var body: some View {
            VStack {
                HStack {
                    if flag {
                        Color.orange
                            .overlay {
                                Image(systemName: "hurricane")
                                    .font(.system(size: 48))
                                    .foregroundStyle(.white)
                            }
                            .transition(.swirl)
                    }
                }
                .frame(width: 100, height: 100)

                Button {
                    withAnimation(.easeInOut(duration: 1)) {
                        flag.toggle()
                    }
                } label: {
                    Text("Trigger Transition")
                }

                Image(systemName: "checkerboard.rectangle")
                    .font(.system(size: 100))
                    .foregroundStyle(.indigo.gradient)
                    .modifier(
                        SwirlModifier(
                            angle: .degrees(angle),
                            radius: radius,
                            isEnabled: isEnabled
                        )
                    )

                VStack {
                    #if !os(tvOS)
                    HStack {
                        Text("Angle")

                        Slider(value: $angle, in: -720...720)
                    }

                    HStack {
                        Text("Radius")

                        Slider(value: $radius, in: 0...2)
                    }
                    #endif

                    Toggle(isOn: $isEnabled) {
                        Text("Enabled")
                    }
                }
                .padding(.horizontal)
            }
        }
    }
}

#endif

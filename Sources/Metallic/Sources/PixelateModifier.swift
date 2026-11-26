//
// Copyright (c) Nathan Tannar
//

#if !os(watchOS)

import SwiftUI

/// A transition that pixelates the view
@frozen
@available(iOS 17.0, macOS 14.0, tvOS 17.0, visionOS 1.0, *)
public struct PixelateTransition: Transition {

    public var scale: CGFloat

    public init(scale: CGFloat = 8) {
        self.scale = scale
    }

    public func body(content: Content, phase: TransitionPhase) -> some View {
        content
            .modifier(
                PixelateModifier(
                    scale: phase.isIdentity ? 1 : scale
                )
            )
            .opacity(phase.isIdentity ? 1 : 0)
    }

    public static var properties: TransitionProperties {
        TransitionProperties(hasMotion: false)
    }
}

@available(iOS 17.0, macOS 14.0, tvOS 17.0, visionOS 1.0, *)
extension Transition where Self == PixelateTransition {

    public static var pixelate: PixelateTransition { .init() }

    public static func pixelate(scale: CGFloat) -> PixelateTransition {
        PixelateTransition(scale: scale)
    }
}

/// A modifier that pixelates the view into square blocks of `scale` points
@frozen
@available(iOS 17.0, macOS 14.0, tvOS 17.0, visionOS 1.0, *)
public struct PixelateModifier: ViewModifier, Animatable {

    public var scale: CGFloat
    public var isEnabled: Bool

    public nonisolated var animatableData: CGFloat {
        get { scale }
        set { scale = newValue }
    }

    @inlinable
    public init(
        scale: CGFloat = 8,
        isEnabled: Bool = true
    ) {
        self.scale = scale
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
                                name: "pixelate"
                            ),
                            arguments: [
                                .float2(proxy.size),
                                .float(scale),
                            ]
                        ),
                        maxSampleOffset: CGSize(
                            width: max(scale, 0),
                            height: max(scale, 0)
                        ),
                        isEnabled: isEnabled && scale > 1
                    )
            }
    }
}

// MARK: - Previews

@available(iOS 17.0, macOS 14.0, tvOS 17.0, visionOS 1.0, *)
@available(watchOS, unavailable)
struct PixelateModifier_Previews: PreviewProvider {
    static var previews: some View {
        ZStack {
            Preview()
        }
    }

    struct Preview: View {
        @State var flag = false
        @State var scale: CGFloat = 8
        @State var isEnabled = true

        var body: some View {
            VStack {
                Image(systemName: flag ? "star.fill" : "heart.fill")
                    .font(.system(size: 100))
                    .foregroundStyle(.pink.gradient)
                    .transition(.pixelate)
                    .id(flag)

                Button {
                    withAnimation(.easeInOut(duration: 1)) {
                        flag.toggle()
                    }
                } label: {
                    Text("Trigger Transition")
                }

                Image(systemName: "globe.americas.fill")
                    .font(.system(size: 100))
                    .foregroundStyle(.blue.gradient)
                    .modifier(
                        PixelateModifier(
                            scale: scale,
                            isEnabled: isEnabled
                        )
                    )

                VStack {
                    #if !os(tvOS)
                    HStack {
                        Text("Scale")

                        Slider(value: $scale, in: 1...32)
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

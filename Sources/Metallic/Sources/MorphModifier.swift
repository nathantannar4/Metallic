//
// Copyright (c) Nathan Tannar
//

#if !os(watchOS)

import SwiftUI

/// A transition that morphs the view
@frozen
@available(iOS 17.0, macOS 14.0, tvOS 17.0, *)
public struct MorphTransition: Transition {

    public init() { }

    public func body(content: Content, phase: TransitionPhase) -> some View {
        content
            .modifier(
                MorphModifier(
                    progress: phase.isIdentity ? 0 : 1,
                )
            )
    }

    public static var properties: TransitionProperties {
        TransitionProperties(hasMotion: false)
    }
}

@available(iOS 17.0, macOS 14.0, tvOS 17.0, visionOS 1.0, *)
extension Transition where Self == MorphTransition {

    public static var morph: MorphTransition { .init() }
}

/// A modifier that morphs the view based on an alpha threshold
@frozen
@available(iOS 17.0, macOS 14.0, tvOS 17.0, visionOS 1.0, *)
public struct MorphModifier: ViewModifier, Animatable {

    public var progress: CGFloat
    public var isEnabled: Bool

    public nonisolated var animatableData: CGFloat {
        get { progress }
        set { progress = newValue }
    }

    @inlinable
    public init(
        progress: CGFloat,
        isEnabled: Bool = true
    ) {
        self.progress = progress
        self.isEnabled = isEnabled
    }

    public func body(content: Content) -> some View {
        content
            .compositingGroup()
            .visualEffect { content, proxy in
                content
                    .blur(radius: isEnabled ? max(proxy.size.width, proxy.size.height) / 2 * progress : 0)
                    .layerEffect(
                        Shader(
                            function: ShaderFunction(
                                library: ShaderLibrary.bundle(.module),
                                name: "morph"
                            ),
                            arguments: []
                        ),
                        maxSampleOffset: proxy.size,
                        isEnabled: isEnabled
                    )
            }
    }
}

// MARK: - Previews

@available(iOS 17.0, macOS 14.0, tvOS 17.0, visionOS 1.0, *)
@available(watchOS, unavailable)
struct MorphModifier_Previews: PreviewProvider {
    static var previews: some View {
        ZStack {
            Preview()
        }
    }

    struct Preview: View {
        @State var flag = false
        @State var progress: CGFloat = 0.5
        @State var isEnabled = true

        var body: some View {
            VStack {
                Image(systemName: flag ? "star.fill" : "heart.fill")
                    .font(.system(size: 100))
                    .transition(.morph)
                    .id(flag)

                Button {
                    withAnimation {
                        flag.toggle()
                    }
                } label: {
                    Text("Trigger Transition")
                }

                ZStack {
                    Image(systemName: "star.fill")
                        .modifier(
                            MorphModifier(
                                progress: 1 - progress
                            )
                        )

                    Image(systemName: "heart.fill")
                        .modifier(
                            MorphModifier(
                                progress: progress,
                                isEnabled: isEnabled
                            )
                        )
                }
                .font(.system(size: 100))

                VStack {
                    #if !os(tvOS)
                    HStack {
                        Text("Progress")

                        Slider(value: $progress, in: 0...1)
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

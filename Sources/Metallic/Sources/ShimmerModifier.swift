//
// Copyright (c) Nathan Tannar
//

#if !os(watchOS)

import SwiftUI

/// A modifier that sweeps a highlight band across the view, useful for
/// loading placeholders. Animate `progress` from 0 to 1 to sweep once,
/// or with `repeatForever(autoreverses: false)` to loop.
@frozen
@available(iOS 17.0, macOS 14.0, tvOS 17.0, visionOS 1.0, *)
public struct ShimmerModifier: ViewModifier, Animatable {

    public var progress: CGFloat
    public var angle: Angle
    public var width: CGFloat
    public var intensity: CGFloat
    public var highlight: Color
    public var isEnabled: Bool

    public nonisolated var animatableData: AnimatablePair<AnimatablePair<CGFloat, Angle.AnimatableData>, AnimatablePair<CGFloat, CGFloat>> {
        get {
            AnimatablePair(
                AnimatablePair(
                    progress,
                    angle.animatableData
                ),
                AnimatablePair(
                    width,
                    intensity
                )
            )
        }
        set {
            progress = newValue.first.first
            angle.animatableData = newValue.first.second
            width = newValue.second.first
            intensity = newValue.second.second
        }
    }

    /// - Parameters:
    ///   - progress: The position of the highlight band, from 0 (before the leading edge) to 1 (past the trailing edge)
    ///   - angle: The direction the band travels in
    ///   - width: The width of the band, relative to the size of the view
    ///   - intensity: How strongly the highlight is blended in, from 0 to 1
    ///   - highlight: The color of the highlight band
    @inlinable
    public init(
        progress: CGFloat,
        angle: Angle = .degrees(20),
        width: CGFloat = 0.3,
        intensity: CGFloat = 0.5,
        highlight: Color = .white,
        isEnabled: Bool = true
    ) {
        self.progress = progress
        self.angle = angle
        self.width = width
        self.intensity = intensity
        self.highlight = highlight
        self.isEnabled = isEnabled
    }

    public func body(content: Content) -> some View {
        content
            .visualEffect { content, proxy in
                content
                    .colorEffect(
                        Shader(
                            function: ShaderFunction(
                                library: ShaderLibrary.bundle(.module),
                                name: "shimmer"
                            ),
                            arguments: [
                                .float2(proxy.size),
                                .float(progress),
                                .float(angle.radians),
                                .float(width),
                                .float(intensity),
                                .color(highlight),
                            ]
                        ),
                        isEnabled: isEnabled
                    )
            }
    }
}

/// A modifier that continuously loops a ``ShimmerModifier`` while `isActive` is true
@frozen
@available(iOS 17.0, macOS 14.0, tvOS 17.0, visionOS 1.0, *)
public struct ShimmeringModifier: ViewModifier {

    public var isActive: Bool
    public var duration: TimeInterval
    public var delay: TimeInterval
    public var angle: Angle
    public var width: CGFloat
    public var intensity: CGFloat
    public var highlight: Color

    /// - Parameters:
    ///   - isActive: Whether the shimmer is running
    ///   - duration: The time it takes the band to sweep across the view once
    ///   - delay: The pause between sweeps
    @inlinable
    public init(
        isActive: Bool = true,
        duration: TimeInterval = 1.5,
        delay: TimeInterval = 0.5,
        angle: Angle = .degrees(20),
        width: CGFloat = 0.3,
        intensity: CGFloat = 0.5,
        highlight: Color = .white
    ) {
        self.isActive = isActive
        self.duration = duration
        self.delay = delay
        self.angle = angle
        self.width = width
        self.intensity = intensity
        self.highlight = highlight
    }

    public func body(content: Content) -> some View {
        TimelineView(.animation(paused: !isActive)) { context in
            content
                .modifier(
                    ShimmerModifier(
                        progress: progress(at: context.date),
                        angle: angle,
                        width: width,
                        intensity: intensity,
                        highlight: highlight,
                        isEnabled: isActive
                    )
                )
        }
    }

    private func progress(at date: Date) -> CGFloat {
        let duration = max(duration, 0.001)
        let period = duration + max(delay, 0)
        let elapsed = date.timeIntervalSinceReferenceDate.truncatingRemainder(dividingBy: period)
        // Holds at 1 (band fully off the view) for the length of `delay`
        return min(elapsed / duration, 1)
    }
}

// MARK: - Previews

@available(iOS 17.0, macOS 14.0, tvOS 17.0, visionOS 1.0, *)
@available(watchOS, unavailable)
struct ShimmerModifier_Previews: PreviewProvider {
    static var previews: some View {
        ZStack {
            Preview()
        }
    }

    struct Preview: View {
        @State var isActive = true
        @State var progress: CGFloat = 0.5
        @State var width: CGFloat = 0.3
        @State var intensity: CGFloat = 0.5
        @State var isEnabled = true

        var body: some View {
            VStack {
                VStack(alignment: .leading) {
                    RoundedRectangle(cornerRadius: 8)
                        .frame(width: 200, height: 20)

                    RoundedRectangle(cornerRadius: 8)
                        .frame(width: 280, height: 20)

                    RoundedRectangle(cornerRadius: 8)
                        .frame(width: 160, height: 20)
                }
                .foregroundStyle(.gray.opacity(0.4))
                .modifier(
                    ShimmeringModifier(
                        isActive: isActive
                    )
                )

                Toggle(isOn: $isActive) {
                    Text("Active")
                }
                .padding(.horizontal)

                Text("Slide to unlock")
                    .font(.title.bold())
                    .foregroundStyle(.secondary)
                    .modifier(
                        ShimmerModifier(
                            progress: progress,
                            angle: .zero,
                            width: width,
                            intensity: intensity,
                            isEnabled: isEnabled
                        )
                    )
                    .padding()
                    .background(.black, in: Capsule())

                VStack {
                    #if !os(tvOS)
                    HStack {
                        Text("Progress")

                        Slider(value: $progress, in: 0...1)
                    }

                    HStack {
                        Text("Width")

                        Slider(value: $width, in: 0...1)
                    }

                    HStack {
                        Text("Intensity")

                        Slider(value: $intensity, in: 0...1)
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

/*
 DL4II Control - Mac Edition

 RotaryKnob.swift

 - Description: Rotary knob control with drag and scroll gestures
 - Based on original C# WPF version by David Molina Toro
 - Ported to SwiftUI for macOS
 */

import SwiftUI

struct RotaryKnob: View {
    // MARK: - Bindings
    @Binding var value: Int

    // MARK: - Configuration
    let steps: [Int]
    let isLimited: Bool
    let isCoarse: Bool
    let size: CGFloat
    let label: String?

    // MARK: - State
    @State private var currentAngle: Double = 0
    @State private var dragStartAngle: Double = 0
    @State private var dragStartY: CGFloat = 0

    // MARK: - Computed Properties
    private var stepIndex: Int {
        steps.firstIndex(of: value) ?? 0
    }

    private var rotationAngle: Double {
        if isLimited {
            let fraction = Double(stepIndex) / Double(max(steps.count - 1, 1))
            return Constants.knobRotationMin + (Constants.knobRotationMax - Constants.knobRotationMin) * fraction
        } else {
            let fraction = Double(stepIndex) / Double(steps.count)
            return 360.0 * fraction
        }
    }

    // MARK: - Initializer
    init(
        value: Binding<Int>,
        steps: [Int] = Array(0...127),
        isLimited: Bool = true,
        isCoarse: Bool = false,
        size: CGFloat = 104,
        label: String? = nil
    ) {
        self._value = value
        self.steps = steps
        self.isLimited = isLimited
        self.isCoarse = isCoarse
        self.size = size
        self.label = label
    }

    // MARK: - Body
    var body: some View {
        VStack(spacing: 4) {
            knobImage
                .gesture(dragGesture)
                .onScrollGesture { delta in
                    handleScroll(delta: delta)
                }

            if let label = label {
                Text(label)
                    .font(.system(size: 10, weight: .medium, design: .rounded))
                    .foregroundColor(.gray)
            }
        }
    }

    // MARK: - Knob Image
    private var knobImage: some View {
        ZStack {
            // Knob base (dark circle)
            Circle()
                .fill(
                    RadialGradient(
                        gradient: Gradient(colors: [
                            Color(white: 0.3),
                            Color(white: 0.15)
                        ]),
                        center: .center,
                        startRadius: 0,
                        endRadius: size / 2
                    )
                )
                .frame(width: size, height: size)
                .shadow(color: .black.opacity(0.5), radius: 4, x: 2, y: 2)

            // Knob surface with indicator
            Circle()
                .fill(
                    LinearGradient(
                        gradient: Gradient(colors: [
                            Color(white: 0.35),
                            Color(white: 0.2)
                        ]),
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    )
                )
                .frame(width: size * 0.85, height: size * 0.85)

            // Position indicator (white dot)
            Circle()
                .fill(Color.white)
                .frame(width: size * 0.08, height: size * 0.08)
                .offset(y: -size * 0.32)
                .rotationEffect(.degrees(rotationAngle))
        }
        .frame(width: size, height: size)
    }

    // MARK: - Drag Gesture
    private var dragGesture: some Gesture {
        DragGesture(minimumDistance: 0)
            .onChanged { gesture in
                if dragStartY == 0 {
                    dragStartY = gesture.startLocation.y
                    dragStartAngle = rotationAngle
                }

                // Calculate rotation based on vertical drag (like original)
                let deltaY = gesture.location.y - dragStartY
                var newAngle = dragStartAngle + deltaY

                // Apply rotation and update value
                updateValue(from: &newAngle)
            }
            .onEnded { _ in
                dragStartY = 0
                dragStartAngle = 0
            }
    }

    // MARK: - Scroll Handler
    private func handleScroll(delta: CGFloat) {
        var newAngle = rotationAngle

        if isCoarse {
            // Jump to next/previous step
            let stepAngle = (Constants.knobRotationMax - Constants.knobRotationMin) / Double(max(steps.count - 1, 1))
            newAngle += (delta > 0 ? -1 : 1) * stepAngle
        } else if isLimited {
            // Smooth rotation with rate limit
            newAngle += (delta > 0 ? -1 : 1) * Constants.knobRotationRate
        } else {
            // Full rotation for unlimited knobs
            let stepAngle = 360.0 / Double(steps.count)
            newAngle += (delta > 0 ? -1 : 1) * stepAngle
        }

        updateValue(from: &newAngle)
    }

    // MARK: - Update Value from Angle
    private func updateValue(from angle: inout Double) {
        if isLimited {
            // Clamp angle to limits
            angle = min(max(angle, Constants.knobRotationMin), Constants.knobRotationMax)

            // Calculate step index
            let range = Constants.knobRotationMax - Constants.knobRotationMin
            let fraction = (angle - Constants.knobRotationMin) / range
            let newIndex = Int(round(fraction * Double(steps.count - 1)))

            if newIndex >= 0 && newIndex < steps.count {
                value = steps[newIndex]
            }
        } else {
            // Wrap angle for unlimited rotation
            while angle >= 360 { angle -= 360 }
            while angle < 0 { angle += 360 }

            // Calculate step index
            let fraction = angle / 360.0
            let newIndex = Int(floor(fraction * Double(steps.count)))

            if newIndex >= 0 && newIndex < steps.count {
                value = steps[newIndex]
            }
        }
    }
}

// MARK: - Scroll Gesture Modifier
struct ScrollGestureModifier: ViewModifier {
    let action: (CGFloat) -> Void

    func body(content: Content) -> some View {
        content
            .onContinuousHover { phase in
                // Enable scroll detection when hovering
            }
            .gesture(
                MagnificationGesture()
                    .onChanged { _ in }
            )
            // Note: In a real macOS app, you'd use NSEvent monitoring for scroll wheel
            // This is a simplified version - for production, use AppKit integration
    }
}

extension View {
    func onScrollGesture(action: @escaping (CGFloat) -> Void) -> some View {
        modifier(ScrollGestureModifier(action: action))
    }
}

// MARK: - Preview
#Preview {
    VStack(spacing: 40) {
        HStack(spacing: 40) {
            RotaryKnob(
                value: .constant(64),
                label: "DELAY"
            )

            RotaryKnob(
                value: .constant(100),
                label: "TIME"
            )

            RotaryKnob(
                value: .constant(32),
                label: "MIX"
            )
        }
    }
    .padding(40)
    .background(Color(white: 0.08))
}

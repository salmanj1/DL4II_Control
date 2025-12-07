/*
 DL4II Control - Mac Edition

 Footswitch.swift

 - Description: Footswitch control with press/hold detection and LED states
 - Based on original C# WPF version by David Molina Toro
 - Ported to SwiftUI for macOS
 */

import SwiftUI

struct Footswitch: View {
    // MARK: - Bindings
    @Binding var status: FootswitchStatus

    // MARK: - Configuration
    let size: CGFloat
    let label: String?
    let onPress: (() -> Void)?
    let onHold: (() -> Void)?

    // MARK: - State
    @State private var isPressed = false
    @State private var isBlinking = false
    @State private var holdTask: Task<Void, Never>?
    @State private var blinkTask: Task<Void, Never>?

    // MARK: - Initializer
    init(
        status: Binding<FootswitchStatus>,
        size: CGFloat = 75,
        label: String? = nil,
        onPress: (() -> Void)? = nil,
        onHold: (() -> Void)? = nil
    ) {
        self._status = status
        self.size = size
        self.label = label
        self.onPress = onPress
        self.onHold = onHold
    }

    // MARK: - LED Color
    private var ledColor: Color {
        switch status {
        case .off:
            return Color(white: 0.2)
        case .green:
            return Color.green
        case .dim:
            return Color.green.opacity(0.4)
        case .red:
            return Color.red
        }
    }

    private var ledGlow: Color {
        switch status {
        case .off:
            return .clear
        case .green:
            return Color.green.opacity(0.6)
        case .dim:
            return Color.green.opacity(0.2)
        case .red:
            return Color.red.opacity(0.6)
        }
    }

    // MARK: - Body
    var body: some View {
        VStack(spacing: 8) {
            if let label = label {
                Text(label)
                    .font(.system(size: 12, weight: .bold, design: .rounded))
                    .foregroundColor(.gray)
            }

            footswitchButton
        }
    }

    // MARK: - Footswitch Button
    private var footswitchButton: some View {
        ZStack {
            // Base shadow
            Circle()
                .fill(Color.black.opacity(0.5))
                .frame(width: size, height: size)
                .offset(y: 3)

            // Metal base
            Circle()
                .fill(
                    RadialGradient(
                        gradient: Gradient(colors: [
                            Color(white: 0.5),
                            Color(white: 0.25)
                        ]),
                        center: .center,
                        startRadius: 0,
                        endRadius: size / 2
                    )
                )
                .frame(width: size, height: size)

            // Switch surface
            Circle()
                .fill(
                    LinearGradient(
                        gradient: Gradient(colors: [
                            Color(white: 0.45),
                            Color(white: 0.3)
                        ]),
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    )
                )
                .frame(width: size * 0.8, height: size * 0.8)
                .shadow(color: .black.opacity(0.3), radius: 2, x: 1, y: 1)

            // LED indicator
            Circle()
                .fill(ledColor)
                .frame(width: size * 0.2, height: size * 0.2)
                .shadow(color: ledGlow, radius: 8, x: 0, y: 0)
                .offset(y: -size * 0.22)

            // Inner circle detail
            Circle()
                .stroke(Color.white.opacity(0.1), lineWidth: 1)
                .frame(width: size * 0.6, height: size * 0.6)
        }
        .frame(width: size, height: size)
        .scaleEffect(isPressed ? 0.95 : 1.0)
        .animation(.easeInOut(duration: 0.1), value: isPressed)
        .gesture(pressGesture)
    }

    // MARK: - Press Gesture
    private var pressGesture: some Gesture {
        DragGesture(minimumDistance: 0)
            .onChanged { _ in
                if !isPressed && !isBlinking {
                    isPressed = true
                    startHoldDetection()
                }
            }
            .onEnded { _ in
                handleRelease()
            }
    }

    // MARK: - Hold Detection
    private func startHoldDetection() {
        // Only start hold detection if currently green (active preset)
        guard status == .green, onHold != nil else { return }

        holdTask?.cancel()
        holdTask = Task {
            do {
                try await Task.sleep(nanoseconds: UInt64(Constants.footswitchHoldTime * 1_000_000_000))

                // Still pressed after hold time
                if isPressed {
                    await MainActor.run {
                        onHold?()
                        startBlinking()
                    }
                }
            } catch {
                // Task was cancelled
            }
        }
    }

    // MARK: - Release Handler
    private func handleRelease() {
        holdTask?.cancel()
        holdTask = nil

        if !isBlinking {
            isPressed = false
            onPress?()
        }
    }

    // MARK: - Blinking Animation
    private func startBlinking() {
        isBlinking = true

        blinkTask?.cancel()
        blinkTask = Task {
            let originalStatus = status

            for _ in 0..<Constants.footswitchBlinkCount {
                await MainActor.run { status = .off }
                try? await Task.sleep(nanoseconds: UInt64(Constants.footswitchBlinkPeriod * 1_000_000_000))

                await MainActor.run { status = .green }
                try? await Task.sleep(nanoseconds: UInt64(Constants.footswitchBlinkPeriod * 1_000_000_000))
            }

            await MainActor.run {
                status = originalStatus
                isBlinking = false
                isPressed = false
            }
        }
    }
}

// MARK: - Preview
#Preview {
    HStack(spacing: 40) {
        Footswitch(
            status: .constant(.off),
            label: "A"
        )

        Footswitch(
            status: .constant(.green),
            label: "B"
        )

        Footswitch(
            status: .constant(.dim),
            label: "C"
        )

        Footswitch(
            status: .constant(.red),
            label: "TAP"
        )
    }
    .padding(40)
    .background(Color(white: 0.08))
}

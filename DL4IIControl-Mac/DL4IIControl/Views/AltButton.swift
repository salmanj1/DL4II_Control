/*
 DL4II Control - Mac Edition

 AltButton.swift

 - Description: Alt button for switching between modern and legacy delay models
 - Based on original C# WPF version by David Molina Toro
 - Ported to SwiftUI for macOS
 */

import SwiftUI

struct AltButton: View {
    // MARK: - Bindings
    @Binding var status: AltButtonStatus

    // MARK: - Configuration
    let size: CGFloat

    // MARK: - State
    @State private var isPressed = false

    // MARK: - Computed Properties
    private var buttonColor: Color {
        switch status {
        case .white:
            return Color.white
        case .green:
            return Color.green
        }
    }

    private var glowColor: Color {
        switch status {
        case .white:
            return Color.white.opacity(0.3)
        case .green:
            return Color.green.opacity(0.5)
        }
    }

    // MARK: - Initializer
    init(status: Binding<AltButtonStatus>, size: CGFloat = 36) {
        self._status = status
        self.size = size
    }

    // MARK: - Body
    var body: some View {
        ZStack {
            // Button base
            RoundedRectangle(cornerRadius: 6)
                .fill(Color(white: 0.15))
                .frame(width: size, height: size)
                .shadow(color: .black.opacity(0.5), radius: 2, x: 1, y: 1)

            // Button surface
            RoundedRectangle(cornerRadius: 4)
                .fill(
                    LinearGradient(
                        gradient: Gradient(colors: [
                            Color(white: 0.25),
                            Color(white: 0.18)
                        ]),
                        startPoint: .top,
                        endPoint: .bottom
                    )
                )
                .frame(width: size - 4, height: size - 4)

            // LED indicator
            Circle()
                .fill(buttonColor)
                .frame(width: size * 0.4, height: size * 0.4)
                .shadow(color: glowColor, radius: 6, x: 0, y: 0)

            // Label
            Text("ALT")
                .font(.system(size: 7, weight: .bold, design: .rounded))
                .foregroundColor(.gray)
                .offset(y: size * 0.35)
        }
        .frame(width: size, height: size + 10)
        .scaleEffect(isPressed ? 0.9 : 1.0)
        .animation(.easeInOut(duration: 0.1), value: isPressed)
        .onTapGesture {
            withAnimation(.easeInOut(duration: 0.1)) {
                isPressed = true
            }

            DispatchQueue.main.asyncAfter(deadline: .now() + 0.1) {
                isPressed = false
                // Toggle status
                status = (status == .white) ? .green : .white
            }
        }
    }
}

// MARK: - Preview
#Preview {
    HStack(spacing: 40) {
        AltButton(status: .constant(.white))
        AltButton(status: .constant(.green))
    }
    .padding(40)
    .background(Color(white: 0.08))
}

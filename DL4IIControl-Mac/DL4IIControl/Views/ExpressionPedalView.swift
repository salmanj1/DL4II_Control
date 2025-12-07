/*
 DL4II Control - Mac Edition

 ExpressionPedalView.swift

 - Description: Expression pedal emulation with LFO/envelope options
 - Sends CC3 (0-127) per manual
 */

import SwiftUI
import Combine

struct ExpressionPedalView: View {
    @ObservedObject var midiManager: MIDIManager
    let channel: UInt8

    @State private var pedalValue: Double = 0
    @State private var isLFOActive = false
    @State private var lfoRate: Double = 1.0      // Hz
    @State private var lfoShape: LFOShape = .sine
    @State private var lfoMin: Double = 0
    @State private var lfoMax: Double = 127

    @State private var lfoTimer: AnyCancellable?
    @State private var lfoPhase: Double = 0

    var body: some View {
        VStack(spacing: 16) {
            // Header
            HStack {
                Text("EXPRESSION PEDAL")
                    .font(.system(size: 14, weight: .bold, design: .rounded))
                    .foregroundColor(.cyan)

                Spacer()

                Text("CC3")
                    .font(.system(size: 11, weight: .medium, design: .monospaced))
                    .foregroundColor(.gray)
            }

            // Main pedal slider
            VStack(spacing: 8) {
                HStack {
                    Text("0")
                        .font(.system(size: 10))
                        .foregroundColor(.gray)

                    GeometryReader { geometry in
                        ZStack(alignment: .leading) {
                            // Track
                            RoundedRectangle(cornerRadius: 4)
                                .fill(Color(white: 0.2))
                                .frame(height: 20)

                            // Fill
                            RoundedRectangle(cornerRadius: 4)
                                .fill(
                                    LinearGradient(
                                        colors: [.cyan.opacity(0.6), .cyan],
                                        startPoint: .leading,
                                        endPoint: .trailing
                                    )
                                )
                                .frame(width: CGFloat(pedalValue / 127) * geometry.size.width, height: 20)
                        }
                        .gesture(
                            DragGesture(minimumDistance: 0)
                                .onChanged { value in
                                    let newValue = max(0, min(127, value.location.x / geometry.size.width * 127))
                                    pedalValue = newValue
                                    sendPedalValue()
                                }
                        )
                    }
                    .frame(height: 20)

                    Text("127")
                        .font(.system(size: 10))
                        .foregroundColor(.gray)
                }

                Text("\(Int(pedalValue))")
                    .font(.system(size: 24, weight: .bold, design: .monospaced))
                    .foregroundColor(.cyan)
            }

            Divider()
                .background(Color.gray.opacity(0.3))

            // LFO Section
            VStack(spacing: 12) {
                HStack {
                    Toggle("LFO", isOn: $isLFOActive)
                        .toggleStyle(.switch)
                        .controlSize(.small)
                        .onChange(of: isLFOActive) { _, active in
                            if active {
                                startLFO()
                            } else {
                                stopLFO()
                            }
                        }

                    Spacer()

                    Picker("Shape", selection: $lfoShape) {
                        ForEach(LFOShape.allCases) { shape in
                            Text(shape.displayName).tag(shape)
                        }
                    }
                    .pickerStyle(.segmented)
                    .frame(width: 180)
                    .disabled(!isLFOActive)
                }

                // Rate slider
                HStack {
                    Text("Rate")
                        .font(.system(size: 11))
                        .foregroundColor(.gray)
                        .frame(width: 40, alignment: .leading)

                    Slider(value: $lfoRate, in: 0.1...10, step: 0.1)
                        .disabled(!isLFOActive)

                    Text("\(lfoRate, specifier: "%.1f") Hz")
                        .font(.system(size: 10, design: .monospaced))
                        .foregroundColor(.gray)
                        .frame(width: 50)
                }

                // Range sliders
                HStack(spacing: 20) {
                    HStack {
                        Text("Min")
                            .font(.system(size: 11))
                            .foregroundColor(.gray)
                            .frame(width: 30, alignment: .leading)

                        Slider(value: $lfoMin, in: 0...127, step: 1)
                            .disabled(!isLFOActive)

                        Text("\(Int(lfoMin))")
                            .font(.system(size: 10, design: .monospaced))
                            .foregroundColor(.gray)
                            .frame(width: 30)
                    }

                    HStack {
                        Text("Max")
                            .font(.system(size: 11))
                            .foregroundColor(.gray)
                            .frame(width: 30, alignment: .leading)

                        Slider(value: $lfoMax, in: 0...127, step: 1)
                            .disabled(!isLFOActive)

                        Text("\(Int(lfoMax))")
                            .font(.system(size: 10, design: .monospaced))
                            .foregroundColor(.gray)
                            .frame(width: 30)
                    }
                }
            }

            // Quick presets
            HStack(spacing: 8) {
                Text("Quick:")
                    .font(.system(size: 10))
                    .foregroundColor(.gray)

                ForEach([0, 32, 64, 96, 127], id: \.self) { value in
                    Button(action: {
                        pedalValue = Double(value)
                        sendPedalValue()
                    }) {
                        Text("\(value)")
                            .font(.system(size: 10, weight: .medium, design: .monospaced))
                            .foregroundColor(.white)
                            .padding(.horizontal, 8)
                            .padding(.vertical, 4)
                            .background(Color(white: 0.2))
                            .cornerRadius(4)
                    }
                    .buttonStyle(.plain)
                }
            }
        }
        .padding()
        .background(Color(white: 0.1))
        .cornerRadius(12)
        .onDisappear {
            stopLFO()
        }
    }

    // MARK: - LFO
    enum LFOShape: String, CaseIterable, Identifiable {
        case sine = "Sine"
        case triangle = "Tri"
        case square = "Sq"
        case sawUp = "Saw↑"
        case sawDown = "Saw↓"

        var id: String { rawValue }
        var displayName: String { rawValue }
    }

    private func startLFO() {
        lfoPhase = 0
        let updateRate: Double = 30 // updates per second

        lfoTimer = Timer.publish(every: 1.0 / updateRate, on: .main, in: .common)
            .autoconnect()
            .sink { _ in
                updateLFO(deltaTime: 1.0 / updateRate)
            }
    }

    private func stopLFO() {
        lfoTimer?.cancel()
        lfoTimer = nil
    }

    private func updateLFO(deltaTime: Double) {
        lfoPhase += deltaTime * lfoRate
        if lfoPhase >= 1.0 {
            lfoPhase -= 1.0
        }

        let normalizedValue: Double
        switch lfoShape {
        case .sine:
            normalizedValue = (sin(lfoPhase * 2 * .pi) + 1) / 2
        case .triangle:
            normalizedValue = lfoPhase < 0.5 ? lfoPhase * 2 : 2 - lfoPhase * 2
        case .square:
            normalizedValue = lfoPhase < 0.5 ? 1 : 0
        case .sawUp:
            normalizedValue = lfoPhase
        case .sawDown:
            normalizedValue = 1 - lfoPhase
        }

        pedalValue = lfoMin + normalizedValue * (lfoMax - lfoMin)
        sendPedalValue()
    }

    private func sendPedalValue() {
        midiManager.sendControlChange(
            channel: channel,
            controller: MIDIControlChange.expressionPedal.rawValue,
            value: UInt8(Int(pedalValue))
        )
    }
}

// MARK: - Preview
#Preview {
    ExpressionPedalView(midiManager: MIDIManager(), channel: 0)
        .frame(width: 400)
        .padding()
        .background(Color(white: 0.08))
}

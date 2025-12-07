/*
 DL4II Control - Mac Edition

 DeviceControlView.swift

 - Description: Main device control interface
 - Based on original C# WPF version by David Molina Toro
 - Ported to SwiftUI for macOS
 */

import SwiftUI

struct DeviceControlView: View {
    // MARK: - State
    @StateObject private var viewModel = DeviceControlViewModel()

    // MARK: - Body
    var body: some View {
        HStack(spacing: 0) {
            // Main device panel
            mainPanel
                .frame(width: 800)

            // Auxiliary panel
            auxPanel
                .frame(width: 250)
        }
        .background(Color(white: 0.08))
    }

    // MARK: - Main Panel
    private var mainPanel: some View {
        VStack(spacing: 0) {
            // Header
            headerSection

            // Delay section
            delaySection
                .padding(.top, 20)

            Spacer()

            // Reverb section
            reverbSection

            // Footswitches
            footswitchSection
                .padding(.bottom, 30)
        }
        .padding(.horizontal, 30)
    }

    // MARK: - Header Section
    private var headerSection: some View {
        HStack {
            Text("DL4 MkII")
                .font(.system(size: 28, weight: .bold, design: .rounded))
                .foregroundColor(.white)

            Spacer()

            // Connection status
            HStack(spacing: 8) {
                Circle()
                    .fill(viewModel.isConnected ? Color.green : Color.red)
                    .frame(width: 10, height: 10)
                Text(viewModel.isConnected ? "Connected" : "Disconnected")
                    .font(.system(size: 12, weight: .medium))
                    .foregroundColor(.gray)
            }
        }
        .padding(.top, 20)
    }

    // MARK: - Delay Section
    private var delaySection: some View {
        VStack(spacing: 16) {
            // Section label
            HStack {
                Text("DELAY")
                    .font(.system(size: 14, weight: .bold, design: .rounded))
                    .foregroundColor(Color(white: 0.6))

                Spacer()

                // Alt button for modern/legacy toggle
                AltButton(status: $viewModel.altButtonStatus)
            }

            // Delay model name
            Text(viewModel.currentDelayName)
                .font(.system(size: 18, weight: .semibold, design: .rounded))
                .foregroundColor(.white)
                .frame(maxWidth: .infinity, alignment: .leading)

            // Delay knobs row
            HStack(spacing: 30) {
                RotaryKnob(
                    value: $viewModel.delaySelected,
                    steps: viewModel.delayModelSteps,
                    isLimited: false,
                    isCoarse: true,
                    label: "MODEL"
                )

                RotaryKnob(
                    value: $viewModel.delayTime,
                    label: "TIME"
                )

                RotaryKnob(
                    value: $viewModel.delayRepeats,
                    label: "REPEATS"
                )

                RotaryKnob(
                    value: $viewModel.delayTweak,
                    label: viewModel.delayTweakLabel
                )

                RotaryKnob(
                    value: $viewModel.delayTweez,
                    label: viewModel.delayTweezLabel
                )

                RotaryKnob(
                    value: $viewModel.delayMix,
                    label: "MIX"
                )
            }

            // Note subdivision selector
            HStack(spacing: 16) {
                Text("NOTE:")
                    .font(.system(size: 12, weight: .medium))
                    .foregroundColor(.gray)

                ForEach(TimeSubdivisions.allCases) { subdivision in
                    Button(action: {
                        viewModel.delayNotes = subdivision.midiValue
                    }) {
                        Text(subdivision.displayName)
                            .font(.system(size: 11, weight: .medium, design: .monospaced))
                            .foregroundColor(viewModel.delayNotes == subdivision.midiValue ? .green : .gray)
                            .padding(.horizontal, 6)
                            .padding(.vertical, 4)
                            .background(
                                RoundedRectangle(cornerRadius: 4)
                                    .fill(viewModel.delayNotes == subdivision.midiValue
                                          ? Color.green.opacity(0.2)
                                          : Color.clear)
                            )
                    }
                    .buttonStyle(.plain)
                }
            }
        }
    }

    // MARK: - Reverb Section
    private var reverbSection: some View {
        VStack(spacing: 16) {
            // Section label
            HStack {
                Text("REVERB")
                    .font(.system(size: 14, weight: .bold, design: .rounded))
                    .foregroundColor(Color.orange.opacity(0.8))
                Spacer()
            }

            // Reverb model name
            Text(viewModel.currentReverbName)
                .font(.system(size: 18, weight: .semibold, design: .rounded))
                .foregroundColor(.white)
                .frame(maxWidth: .infinity, alignment: .leading)

            // Reverb knobs row
            HStack(spacing: 30) {
                RotaryKnob(
                    value: $viewModel.reverbSelected,
                    steps: Array(0...15),
                    isLimited: false,
                    isCoarse: true,
                    label: "MODEL"
                )

                RotaryKnob(
                    value: $viewModel.reverbDecay,
                    label: "DECAY"
                )

                RotaryKnob(
                    value: $viewModel.reverbTweak,
                    label: viewModel.reverbTweakLabel
                )

                RotaryKnob(
                    value: $viewModel.reverbRouting,
                    steps: [0, 1, 2],
                    isLimited: true,
                    isCoarse: true,
                    label: "ROUTING"
                )

                RotaryKnob(
                    value: $viewModel.reverbMix,
                    label: "MIX"
                )
            }

            // Routing indicator
            Text(viewModel.currentRoutingName)
                .font(.system(size: 12, weight: .medium))
                .foregroundColor(.orange)
        }
        .padding(.bottom, 30)
    }

    // MARK: - Footswitch Section
    private var footswitchSection: some View {
        HStack(spacing: 60) {
            Footswitch(
                status: $viewModel.footswitchA,
                label: "A",
                onPress: { viewModel.selectPresetBank(0) },
                onHold: { viewModel.saveToPresetBank(0) }
            )

            Footswitch(
                status: $viewModel.footswitchB,
                label: "B",
                onPress: { viewModel.selectPresetBank(1) },
                onHold: { viewModel.saveToPresetBank(1) }
            )

            Footswitch(
                status: $viewModel.footswitchC,
                label: "C",
                onPress: { viewModel.selectPresetBank(2) },
                onHold: { viewModel.saveToPresetBank(2) }
            )

            Footswitch(
                status: $viewModel.footswitchTap,
                label: "TAP",
                onPress: { viewModel.tapTempo() }
            )
        }
    }

    // MARK: - Auxiliary Panel
    private var auxPanel: some View {
        VStack(spacing: 30) {
            // Channel selector
            NumberSelector(
                title: "CHANNEL",
                value: $viewModel.midiChannel,
                range: Constants.channelCountMin...Constants.channelCountMax
            )

            // Preset selector
            NumberSelector(
                title: "PRESET",
                value: $viewModel.currentPreset,
                range: Constants.presetCountMin...Constants.presetCountMax
            )

            Spacer()

            // Parameter labels
            VStack(spacing: 16) {
                HStack {
                    Text(viewModel.delayTweakLabel)
                        .font(.system(size: 11, weight: .medium))
                        .foregroundColor(.gray)
                        .frame(maxWidth: .infinity)

                    Text(viewModel.delayTweezLabel)
                        .font(.system(size: 11, weight: .medium))
                        .foregroundColor(.gray)
                        .frame(maxWidth: .infinity)
                }

                HStack {
                    Text(viewModel.reverbTweakLabel)
                        .font(.system(size: 11, weight: .medium))
                        .foregroundColor(.orange)
                        .frame(maxWidth: .infinity)

                    Text(viewModel.currentRoutingName)
                        .font(.system(size: 11, weight: .medium))
                        .foregroundColor(.orange)
                        .frame(maxWidth: .infinity)
                }
            }

            Spacer()

            // SET footswitch
            Footswitch(
                status: $viewModel.footswitchSet,
                label: "SET",
                onPress: { viewModel.toggleBypass() }
            )

            // Error display
            if let error = viewModel.errorMessage {
                Text(error)
                    .font(.system(size: 11, weight: .medium))
                    .foregroundColor(.red)
                    .multilineTextAlignment(.center)
                    .padding(.horizontal)
            }
        }
        .padding(.vertical, 30)
        .padding(.horizontal, 20)
        .background(Color(white: 0.06))
    }
}

// MARK: - Number Selector
struct NumberSelector: View {
    let title: String
    @Binding var value: Int
    let range: ClosedRange<Int>

    var body: some View {
        VStack(spacing: 8) {
            Text(title)
                .font(.system(size: 12, weight: .bold, design: .rounded))
                .foregroundColor(.gray)

            HStack(spacing: 12) {
                Button(action: {
                    if value > range.lowerBound {
                        value -= 1
                    }
                }) {
                    Image(systemName: "chevron.down")
                        .font(.system(size: 14, weight: .bold))
                        .foregroundColor(.green)
                }
                .buttonStyle(.plain)

                Text("\(value)")
                    .font(.system(size: 20, weight: .semibold, design: .monospaced))
                    .foregroundColor(.green)
                    .frame(width: 50)

                Button(action: {
                    if value < range.upperBound {
                        value += 1
                    }
                }) {
                    Image(systemName: "chevron.up")
                        .font(.system(size: 14, weight: .bold))
                        .foregroundColor(.green)
                }
                .buttonStyle(.plain)
            }
        }
    }
}

// MARK: - Preview
#Preview {
    DeviceControlView()
        .frame(width: 1050, height: 600)
}

/*
 DL4II Control - Mac Edition

 MIDISettingsView.swift

 - Description: MIDI port selection, channel configuration, and channel learn wizard
 - Per manual: MIDI channel learn, THRU settings, USB vs 5-pin note
 */

import SwiftUI

struct MIDISettingsView: View {
    @ObservedObject var midiManager: MIDIManager
    @Binding var midiChannel: Int
    @Binding var pcDisplayMode: PCDisplayMode

    @State private var showChannelLearnWizard = false

    var body: some View {
        VStack(spacing: 20) {
            // Header
            HStack {
                Text("MIDI SETTINGS")
                    .font(.system(size: 16, weight: .bold, design: .rounded))
                    .foregroundColor(.white)
                Spacer()
            }

            // Connection Status
            connectionSection

            Divider().background(Color.gray.opacity(0.3))

            // Port Selection
            portSelectionSection

            Divider().background(Color.gray.opacity(0.3))

            // Channel Configuration
            channelSection

            Divider().background(Color.gray.opacity(0.3))

            // Display Mode
            displayModeSection

            // Info about one-way control
            infoSection
        }
        .padding()
        .background(Color(white: 0.1))
        .cornerRadius(12)
        .sheet(isPresented: $showChannelLearnWizard) {
            ChannelLearnWizardView(
                midiManager: midiManager,
                midiChannel: $midiChannel,
                isPresented: $showChannelLearnWizard
            )
        }
    }

    // MARK: - Connection Section
    private var connectionSection: some View {
        HStack {
            Circle()
                .fill(midiManager.isConnected ? Color.green : Color.red)
                .frame(width: 12, height: 12)
                .shadow(color: midiManager.isConnected ? .green.opacity(0.5) : .red.opacity(0.5), radius: 4)

            VStack(alignment: .leading, spacing: 2) {
                Text(midiManager.isConnected ? "Connected" : "Disconnected")
                    .font(.system(size: 14, weight: .semibold))
                    .foregroundColor(midiManager.isConnected ? .green : .red)

                if midiManager.isConnected, let device = midiManager.connectedDeviceName {
                    Text(device)
                        .font(.system(size: 11))
                        .foregroundColor(.gray)
                }
            }

            Spacer()

            Button(action: {
                Task { @MainActor in
                    midiManager.refreshDeviceList()
                }
            }) {
                HStack(spacing: 4) {
                    Image(systemName: "arrow.clockwise")
                    Text("Refresh")
                }
                .font(.system(size: 11, weight: .medium))
                .foregroundColor(.blue)
            }
            .buttonStyle(.plain)
        }
    }

    // MARK: - Port Selection
    private var portSelectionSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("MIDI Output Port")
                .font(.system(size: 12, weight: .semibold))
                .foregroundColor(.gray)

            if midiManager.availableDevices.isEmpty {
                Text("No MIDI devices found")
                    .font(.system(size: 12))
                    .foregroundColor(.gray.opacity(0.6))
                    .italic()
            } else {
                ForEach(midiManager.availableDevices) { device in
                    Button(action: {
                        midiManager.connectToDevice(named: device.name)
                    }) {
                        HStack {
                            Image(systemName: device.name.contains("USB") ? "cable.connector" : "pianokeys")
                                .foregroundColor(.gray)

                            Text(device.name)
                                .font(.system(size: 12))
                                .foregroundColor(.white)

                            Spacer()

                            if midiManager.connectedDeviceName == device.name {
                                Image(systemName: "checkmark.circle.fill")
                                    .foregroundColor(.green)
                            }
                        }
                        .padding(.horizontal, 12)
                        .padding(.vertical, 8)
                        .background(
                            midiManager.connectedDeviceName == device.name
                            ? Color.green.opacity(0.15)
                            : Color(white: 0.15)
                        )
                        .cornerRadius(6)
                    }
                    .buttonStyle(.plain)
                }
            }

            // USB vs 5-pin note from manual
            HStack(spacing: 6) {
                Image(systemName: "info.circle")
                    .foregroundColor(.blue.opacity(0.7))
                Text("DL4 MkII supports same MIDI messages over USB and 5-pin (except MIDI Clock over USB)")
                    .font(.system(size: 10))
                    .foregroundColor(.gray.opacity(0.8))
            }
        }
    }

    // MARK: - Channel Section
    private var channelSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                Text("MIDI Channel")
                    .font(.system(size: 12, weight: .semibold))
                    .foregroundColor(.gray)

                Spacer()

                Button(action: { showChannelLearnWizard = true }) {
                    HStack(spacing: 4) {
                        Image(systemName: "wand.and.stars")
                        Text("Channel Learn")
                    }
                    .font(.system(size: 10, weight: .medium))
                    .foregroundColor(.orange)
                }
                .buttonStyle(.plain)
            }

            HStack(spacing: 16) {
                Picker("Channel", selection: $midiChannel) {
                    ForEach(1...16, id: \.self) { ch in
                        Text("\(ch)").tag(ch)
                    }
                }
                .pickerStyle(.menu)
                .frame(width: 80)

                Text("Default: 1 (factory)")
                    .font(.system(size: 10))
                    .foregroundColor(.gray.opacity(0.6))
            }
        }
    }

    // MARK: - Display Mode Section
    private var displayModeSection: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("Program Change Display")
                .font(.system(size: 12, weight: .semibold))
                .foregroundColor(.gray)

            Picker("PC Display", selection: $pcDisplayMode) {
                ForEach(PCDisplayMode.allCases) { mode in
                    Text(mode.displayName).tag(mode)
                }
            }
            .pickerStyle(.segmented)
            .frame(width: 160)

            Text("Some MIDI controllers display PC as 1-128 instead of standard 0-127")
                .font(.system(size: 10))
                .foregroundColor(.gray.opacity(0.6))
        }
    }

    // MARK: - Info Section
    private var infoSection: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack(spacing: 6) {
                Image(systemName: "exclamationmark.triangle")
                    .foregroundColor(.yellow)
                Text("One-Way Control")
                    .font(.system(size: 11, weight: .semibold))
                    .foregroundColor(.yellow)
            }

            Text("DL4 MkII does not transmit MIDI for its own knob/switch actions. The app shows \"Last Sent\" state and cannot auto-sync from pedal changes.")
                .font(.system(size: 10))
                .foregroundColor(.gray.opacity(0.8))
                .fixedSize(horizontal: false, vertical: true)
        }
        .padding(12)
        .background(Color.yellow.opacity(0.1))
        .cornerRadius(8)
    }
}

// MARK: - Channel Learn Wizard
struct ChannelLearnWizardView: View {
    @ObservedObject var midiManager: MIDIManager
    @Binding var midiChannel: Int
    @Binding var isPresented: Bool

    @State private var step = 1

    var body: some View {
        VStack(spacing: 24) {
            // Header
            HStack {
                Text("MIDI Channel Learn")
                    .font(.system(size: 18, weight: .bold))
                Spacer()
                Button(action: { isPresented = false }) {
                    Image(systemName: "xmark.circle.fill")
                        .font(.system(size: 20))
                        .foregroundColor(.gray)
                }
                .buttonStyle(.plain)
            }

            // Steps
            VStack(alignment: .leading, spacing: 16) {
                WizardStep(
                    number: 1,
                    isActive: step == 1,
                    isComplete: step > 1,
                    title: "Open Global Settings on DL4 MkII",
                    description: "Hold the TAP footswitch while powering on, or access via the menu."
                )

                WizardStep(
                    number: 2,
                    isActive: step == 2,
                    isComplete: step > 2,
                    title: "Set MIDI Channel to \"Learn\"",
                    description: "Navigate to MIDI Channel and select \"Assigned based on next received PC message\"."
                )

                WizardStep(
                    number: 3,
                    isActive: step == 3,
                    isComplete: step > 3,
                    title: "Select Channel and Send Test",
                    description: "Choose the channel below and tap \"Send PC\" to set the pedal's channel."
                )

                if step >= 3 {
                    HStack(spacing: 16) {
                        Picker("Channel", selection: $midiChannel) {
                            ForEach(1...16, id: \.self) { ch in
                                Text("Channel \(ch)").tag(ch)
                            }
                        }
                        .pickerStyle(.menu)
                        .frame(width: 140)

                        Button(action: sendTestPC) {
                            HStack {
                                Image(systemName: "paperplane.fill")
                                Text("Send PC")
                            }
                            .padding(.horizontal, 16)
                            .padding(.vertical, 8)
                            .background(Color.green)
                            .foregroundColor(.black)
                            .cornerRadius(8)
                        }
                        .buttonStyle(.plain)
                    }
                }

                WizardStep(
                    number: 4,
                    isActive: step == 4,
                    isComplete: step > 4,
                    title: "Verify on Pedal",
                    description: "The DL4 MkII should now respond on channel \(midiChannel). Test by changing a preset."
                )
            }

            Spacer()

            // Navigation
            HStack {
                if step > 1 {
                    Button("Back") {
                        step -= 1
                    }
                    .buttonStyle(.plain)
                }

                Spacer()

                if step < 4 {
                    Button("Next") {
                        step += 1
                    }
                    .buttonStyle(.borderedProminent)
                } else {
                    Button("Done") {
                        isPresented = false
                    }
                    .buttonStyle(.borderedProminent)
                }
            }
        }
        .padding(24)
        .frame(width: 500, height: 500)
        .background(Color(white: 0.12))
    }

    private func sendTestPC() {
        // Send PC 0 (Preset A) on selected channel
        midiManager.sendProgramChange(
            channel: UInt8(midiChannel - 1),
            program: 0
        )
    }
}

// MARK: - Wizard Step
struct WizardStep: View {
    let number: Int
    let isActive: Bool
    let isComplete: Bool
    let title: String
    let description: String

    var body: some View {
        HStack(alignment: .top, spacing: 12) {
            ZStack {
                Circle()
                    .fill(isComplete ? Color.green : (isActive ? Color.blue : Color(white: 0.25)))
                    .frame(width: 28, height: 28)

                if isComplete {
                    Image(systemName: "checkmark")
                        .font(.system(size: 12, weight: .bold))
                        .foregroundColor(.white)
                } else {
                    Text("\(number)")
                        .font(.system(size: 12, weight: .bold))
                        .foregroundColor(.white)
                }
            }

            VStack(alignment: .leading, spacing: 4) {
                Text(title)
                    .font(.system(size: 13, weight: .semibold))
                    .foregroundColor(isActive ? .white : .gray)

                Text(description)
                    .font(.system(size: 11))
                    .foregroundColor(.gray.opacity(0.8))
                    .fixedSize(horizontal: false, vertical: true)
            }
        }
        .opacity(isActive || isComplete ? 1 : 0.5)
    }
}

// MARK: - Preview
#Preview {
    MIDISettingsView(
        midiManager: MIDIManager(),
        midiChannel: .constant(1),
        pcDisplayMode: .constant(.zeroIndexed)
    )
    .frame(width: 400)
    .padding()
    .background(Color(white: 0.08))
}

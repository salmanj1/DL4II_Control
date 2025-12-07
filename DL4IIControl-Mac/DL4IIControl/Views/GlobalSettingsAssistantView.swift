/*
 DL4II Control - Mac Edition

 GlobalSettingsAssistantView.swift

 - Description: Guided assistant for DL4 MkII global settings (not exposed via MIDI CC)
 - Per manual: MIDI Channel, MIDI Thru, Receive MIDI Clock
 */

import SwiftUI

struct GlobalSettingsAssistantView: View {
    @ObservedObject var midiManager: MIDIManager
    let channel: UInt8

    @State private var selectedSetting: GlobalSetting? = nil
    @State private var showMIDIThruTest = false
    @State private var showClockTest = false

    var body: some View {
        VStack(spacing: 20) {
            // Header
            HStack {
                VStack(alignment: .leading, spacing: 4) {
                    Text("GLOBAL SETTINGS ASSISTANT")
                        .font(.system(size: 16, weight: .bold, design: .rounded))
                        .foregroundColor(.white)

                    Text("Settings configured on the pedal (not via MIDI)")
                        .font(.system(size: 11))
                        .foregroundColor(.gray)
                }
                Spacer()
            }

            // Info banner
            HStack(spacing: 8) {
                Image(systemName: "info.circle.fill")
                    .foregroundColor(.blue)
                Text("These settings must be changed directly on the DL4 MkII. This panel provides guidance and testing tools.")
                    .font(.system(size: 11))
                    .foregroundColor(.gray)
            }
            .padding(12)
            .background(Color.blue.opacity(0.1))
            .cornerRadius(8)

            // Settings list
            VStack(spacing: 12) {
                ForEach(GlobalSetting.allCases) { setting in
                    GlobalSettingRow(
                        setting: setting,
                        isExpanded: selectedSetting == setting,
                        onTap: {
                            withAnimation(.easeInOut(duration: 0.2)) {
                                selectedSetting = selectedSetting == setting ? nil : setting
                            }
                        },
                        midiManager: midiManager,
                        channel: channel
                    )
                }
            }

            Spacer()

            // How to access global settings
            VStack(alignment: .leading, spacing: 8) {
                Text("How to Access Global Settings")
                    .font(.system(size: 12, weight: .semibold))
                    .foregroundColor(.orange)

                Text("Hold the TAP footswitch while powering on the DL4 MkII, or navigate through the preset menu system.")
                    .font(.system(size: 11))
                    .foregroundColor(.gray)
            }
            .padding(12)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(Color.orange.opacity(0.1))
            .cornerRadius(8)
        }
        .padding()
        .background(Color(white: 0.1))
        .cornerRadius(12)
    }
}

// MARK: - Global Setting
enum GlobalSetting: String, CaseIterable, Identifiable {
    case midiChannel = "MIDI Channel"
    case midiThru = "MIDI Thru"
    case receiveMIDIClock = "Receive MIDI Clock"

    var id: String { rawValue }

    var icon: String {
        switch self {
        case .midiChannel: return "number.circle"
        case .midiThru: return "arrow.right.arrow.left"
        case .receiveMIDIClock: return "clock"
        }
    }

    var description: String {
        switch self {
        case .midiChannel:
            return "Sets the MIDI channel (1-16) that DL4 MkII responds to. Can also use \"Learn\" mode to set channel from incoming PC message."
        case .midiThru:
            return "When ON, MIDI messages received at the input are passed through to the output. Useful for daisy-chaining devices."
        case .receiveMIDIClock:
            return "Controls tempo sync: OFF (internal tap tempo), ON (sync to external clock), or AUTO (sync when clock present, internal otherwise)."
        }
    }

    var options: [String] {
        switch self {
        case .midiChannel:
            return ["1-16", "Learn (from next PC)"]
        case .midiThru:
            return ["OFF", "ON"]
        case .receiveMIDIClock:
            return ["OFF", "ON", "AUTO"]
        }
    }

    var testAvailable: Bool {
        switch self {
        case .midiThru, .receiveMIDIClock: return true
        case .midiChannel: return false
        }
    }
}

// MARK: - Global Setting Row
struct GlobalSettingRow: View {
    let setting: GlobalSetting
    let isExpanded: Bool
    let onTap: () -> Void
    let midiManager: MIDIManager
    let channel: UInt8

    @State private var isTestRunning = false
    @State private var testResult: String?

    var body: some View {
        VStack(spacing: 0) {
            // Header
            Button(action: onTap) {
                HStack {
                    Image(systemName: setting.icon)
                        .font(.system(size: 16))
                        .foregroundColor(.cyan)
                        .frame(width: 30)

                    Text(setting.rawValue)
                        .font(.system(size: 13, weight: .medium))
                        .foregroundColor(.white)

                    Spacer()

                    Image(systemName: isExpanded ? "chevron.up" : "chevron.down")
                        .font(.system(size: 12))
                        .foregroundColor(.gray)
                }
                .padding(12)
                .background(Color(white: 0.15))
            }
            .buttonStyle(.plain)

            // Expanded content
            if isExpanded {
                VStack(alignment: .leading, spacing: 12) {
                    Text(setting.description)
                        .font(.system(size: 11))
                        .foregroundColor(.gray)
                        .fixedSize(horizontal: false, vertical: true)

                    // Options
                    HStack(spacing: 8) {
                        Text("Options:")
                            .font(.system(size: 10, weight: .semibold))
                            .foregroundColor(.gray)

                        ForEach(setting.options, id: \.self) { option in
                            Text(option)
                                .font(.system(size: 10, weight: .medium))
                                .foregroundColor(.white)
                                .padding(.horizontal, 8)
                                .padding(.vertical, 4)
                                .background(Color(white: 0.25))
                                .cornerRadius(4)
                        }
                    }

                    // Test button if available
                    if setting.testAvailable {
                        Divider().background(Color.gray.opacity(0.3))

                        HStack {
                            Button(action: runTest) {
                                HStack(spacing: 6) {
                                    if isTestRunning {
                                        ProgressView()
                                            .controlSize(.small)
                                    } else {
                                        Image(systemName: "play.fill")
                                    }
                                    Text(testButtonTitle)
                                }
                                .font(.system(size: 11, weight: .medium))
                                .foregroundColor(.black)
                                .padding(.horizontal, 12)
                                .padding(.vertical, 6)
                                .background(Color.green)
                                .cornerRadius(6)
                            }
                            .buttonStyle(.plain)
                            .disabled(isTestRunning)

                            if let result = testResult {
                                Text(result)
                                    .font(.system(size: 10))
                                    .foregroundColor(.gray)
                            }
                        }

                        Text(testDescription)
                            .font(.system(size: 10))
                            .foregroundColor(.gray.opacity(0.7))
                    }
                }
                .padding(12)
                .background(Color(white: 0.12))
            }
        }
        .cornerRadius(8)
        .overlay(
            RoundedRectangle(cornerRadius: 8)
                .stroke(Color(white: 0.2), lineWidth: 1)
        )
    }

    private var testButtonTitle: String {
        switch setting {
        case .midiThru: return "Test MIDI Thru"
        case .receiveMIDIClock: return "Send Clock"
        default: return "Test"
        }
    }

    private var testDescription: String {
        switch setting {
        case .midiThru:
            return "Sends a test message. If THRU is ON, you should see it on any device connected to DL4's MIDI output."
        case .receiveMIDIClock:
            return "Sends MIDI clock for 5 seconds. If enabled, DL4 MkII tempo should sync to ~120 BPM."
        default:
            return ""
        }
    }

    private func runTest() {
        isTestRunning = true
        testResult = nil

        switch setting {
        case .midiThru:
            // Send a note on/off as test
            midiManager.sendNoteOn(channel: channel, note: 60, velocity: 100)
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.1) {
                midiManager.sendNoteOff(channel: channel, note: 60)
            }
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.5) {
                isTestRunning = false
                testResult = "Test message sent. Check MIDI output device."
            }

        case .receiveMIDIClock:
            // Send MIDI clock at 120 BPM for 5 seconds
            let clockInterval = 60.0 / 120.0 / 24.0  // 24 ppqn
            var clockCount = 0
            let maxClocks = Int(5.0 / clockInterval)

            // Start message
            midiManager.sendMIDIRealtime(0xFA)  // Start

            Timer.scheduledTimer(withTimeInterval: clockInterval, repeats: true) { timer in
                midiManager.sendMIDIRealtime(0xF8)  // Clock
                clockCount += 1

                if clockCount >= maxClocks {
                    timer.invalidate()
                    midiManager.sendMIDIRealtime(0xFC)  // Stop

                    DispatchQueue.main.async {
                        isTestRunning = false
                        testResult = "Sent 120 BPM clock for 5 seconds."
                    }
                }
            }

        default:
            isTestRunning = false
        }
    }
}

// MARK: - Preview
#Preview {
    GlobalSettingsAssistantView(midiManager: MIDIManager(), channel: 0)
        .frame(width: 450, height: 600)
        .padding()
        .background(Color(white: 0.08))
}

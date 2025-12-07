/*
 DL4II Control - Mac Edition

 ContentView.swift

 - Description: Main content view with tabbed interface
 - Integrates all control panels for complete DL4 MkII MIDI control
 */

import SwiftUI

struct ContentView: View {
    @EnvironmentObject var midiManager: MIDIManager

    // MARK: - State
    @State private var selectedTab: Tab = .control
    @State private var midiChannel: Int = 1
    @State private var currentPreset: Int = 1
    @State private var pcDisplayMode: PCDisplayMode = .zeroIndexed

    // MARK: - Tabs
    enum Tab: String, CaseIterable {
        case control = "Control"
        case presets = "Presets"
        case looper = "Looper"
        case expression = "Expression"
        case settings = "Settings"
        case help = "Help"

        var icon: String {
            switch self {
            case .control: return "dial.medium"
            case .presets: return "square.grid.3x3"
            case .looper: return "waveform.circle"
            case .expression: return "slider.horizontal.3"
            case .settings: return "gearshape"
            case .help: return "questionmark.circle"
            }
        }
    }

    var body: some View {
        NavigationSplitView {
            // Sidebar
            sidebar
        } detail: {
            // Main content
            mainContent
        }
        .frame(minWidth: 1100, minHeight: 700)
        .background(Color(white: 0.08))
    }

    // MARK: - Sidebar
    private var sidebar: some View {
        VStack(spacing: 0) {
            // App title
            VStack(spacing: 4) {
                Text("DL4 MkII")
                    .font(.system(size: 20, weight: .bold, design: .rounded))
                    .foregroundColor(.white)
                Text("MIDI Control")
                    .font(.system(size: 12, weight: .medium))
                    .foregroundColor(.gray)
            }
            .padding(.vertical, 20)

            Divider().background(Color.gray.opacity(0.3))

            // Connection status
            connectionStatus
                .padding(.vertical, 12)

            Divider().background(Color.gray.opacity(0.3))

            // Tab buttons
            VStack(spacing: 4) {
                ForEach(Tab.allCases, id: \.self) { tab in
                    TabButton(
                        tab: tab,
                        isSelected: selectedTab == tab
                    ) {
                        selectedTab = tab
                    }
                }
            }
            .padding(.vertical, 12)

            Spacer()

            // Quick info
            VStack(spacing: 8) {
                HStack {
                    Text("Channel:")
                        .font(.system(size: 10))
                        .foregroundColor(.gray)
                    Spacer()
                    Text("\(midiChannel)")
                        .font(.system(size: 10, weight: .bold, design: .monospaced))
                        .foregroundColor(.green)
                }

                HStack {
                    Text("Preset:")
                        .font(.system(size: 10))
                        .foregroundColor(.gray)
                    Spacer()
                    Text(PresetMapping.displayName(forPreset: currentPreset))
                        .font(.system(size: 10, weight: .bold, design: .monospaced))
                        .foregroundColor(.green)
                }
            }
            .padding(.horizontal, 16)
            .padding(.bottom, 16)
        }
        .frame(width: 180)
        .background(Color(white: 0.06))
    }

    // MARK: - Connection Status
    private var connectionStatus: some View {
        HStack(spacing: 8) {
            Circle()
                .fill(midiManager.isConnected ? Color.green : Color.red)
                .frame(width: 8, height: 8)
                .shadow(color: midiManager.isConnected ? .green.opacity(0.5) : .red.opacity(0.5), radius: 3)

            VStack(alignment: .leading, spacing: 2) {
                Text(midiManager.isConnected ? "Connected" : "Disconnected")
                    .font(.system(size: 10, weight: .medium))
                    .foregroundColor(midiManager.isConnected ? .green : .red)

                if let device = midiManager.connectedDeviceName {
                    Text(device)
                        .font(.system(size: 8))
                        .foregroundColor(.gray)
                        .lineLimit(1)
                }
            }

            Spacer()
        }
        .padding(.horizontal, 16)
    }

    // MARK: - Main Content
    @ViewBuilder
    private var mainContent: some View {
        ScrollView {
            VStack(spacing: 20) {
                switch selectedTab {
                case .control:
                    ControlTabView(
                        midiManager: midiManager,
                        channel: UInt8(midiChannel - 1),
                        currentPreset: $currentPreset
                    )

                case .presets:
                    PresetBrowserView(
                        midiManager: midiManager,
                        channel: UInt8(midiChannel - 1),
                        currentPreset: $currentPreset,
                        pcDisplayMode: $pcDisplayMode
                    )

                case .looper:
                    LooperControlView(
                        midiManager: midiManager,
                        channel: UInt8(midiChannel - 1)
                    )

                case .expression:
                    ExpressionPedalView(
                        midiManager: midiManager,
                        channel: UInt8(midiChannel - 1)
                    )

                case .settings:
                    VStack(spacing: 20) {
                        MIDISettingsView(
                            midiManager: midiManager,
                            midiChannel: $midiChannel,
                            pcDisplayMode: $pcDisplayMode
                        )

                        GlobalSettingsAssistantView(
                            midiManager: midiManager,
                            channel: UInt8(midiChannel - 1)
                        )
                    }

                case .help:
                    HelpView()
                }
            }
            .padding(24)
        }
        .background(Color(white: 0.08))
    }
}

// MARK: - Tab Button
struct TabButton: View {
    let tab: ContentView.Tab
    let isSelected: Bool
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            HStack(spacing: 10) {
                Image(systemName: tab.icon)
                    .font(.system(size: 14))
                    .frame(width: 20)

                Text(tab.rawValue)
                    .font(.system(size: 12, weight: isSelected ? .semibold : .regular))

                Spacer()
            }
            .foregroundColor(isSelected ? .white : .gray)
            .padding(.horizontal, 16)
            .padding(.vertical, 10)
            .background(isSelected ? Color.blue.opacity(0.3) : Color.clear)
            .cornerRadius(8)
        }
        .buttonStyle(.plain)
        .padding(.horizontal, 8)
    }
}

// MARK: - Control Tab View (Main delay/reverb controls)
struct ControlTabView: View {
    @ObservedObject var midiManager: MIDIManager
    let channel: UInt8
    @Binding var currentPreset: Int

    // Delay parameters
    @State private var delayModel: Int = 0
    @State private var delayTime: Int = 64
    @State private var delayRepeats: Int = 64
    @State private var delayTweak: Int = 64
    @State private var delayTweez: Int = 64
    @State private var delayMix: Int = 64
    @State private var delaySubdivision: NoteSubdivision = .quarter

    // Reverb parameters
    @State private var reverbModel: Int = 0
    @State private var reverbDecay: Int = 64
    @State private var reverbTweak: Int = 64
    @State private var reverbRouting: Int = 1
    @State private var reverbMix: Int = 64

    // Bypass
    @State private var isBypassed: Bool = false

    var body: some View {
        VStack(spacing: 24) {
            // Delay Section
            delaySection

            Divider().background(Color.gray.opacity(0.3))

            // Reverb Section
            reverbSection

            Divider().background(Color.gray.opacity(0.3))

            // Quick actions
            quickActionsSection
        }
        .padding()
        .background(Color(white: 0.1))
        .cornerRadius(12)
    }

    // MARK: - Delay Section
    private var delaySection: some View {
        VStack(spacing: 16) {
            HStack {
                Text("DELAY")
                    .font(.system(size: 14, weight: .bold, design: .rounded))
                    .foregroundColor(.white)

                Spacer()

                // Model picker
                Picker("Model", selection: $delayModel) {
                    ForEach(DelayModelType.allModels, id: \.cc1Value) { model in
                        Text(model.displayName).tag(model.cc1Value)
                    }
                }
                .pickerStyle(.menu)
                .frame(width: 180)
                .onChange(of: delayModel) { _, newValue in
                    sendCC(.delayModel, value: newValue)
                }
            }

            // Current model info
            if let modelType = DelayModelType.from(cc1Value: delayModel) {
                HStack {
                    Text(modelType.displayName)
                        .font(.system(size: 16, weight: .semibold))
                        .foregroundColor(.cyan)

                    Spacer()

                    if modelType.isMkII {
                        Text("MkII")
                            .font(.system(size: 10, weight: .bold))
                            .foregroundColor(.white)
                            .padding(.horizontal, 8)
                            .padding(.vertical, 2)
                            .background(Color.blue)
                            .cornerRadius(4)
                    } else if modelType.isLegacy {
                        Text("Legacy")
                            .font(.system(size: 10, weight: .bold))
                            .foregroundColor(.white)
                            .padding(.horizontal, 8)
                            .padding(.vertical, 2)
                            .background(Color.orange)
                            .cornerRadius(4)
                    }
                }
            }

            // Delay knobs
            HStack(spacing: 24) {
                ParameterKnob(label: "TIME", value: $delayTime) { sendCC(.delayTime, value: $0) }
                ParameterKnob(label: "REPEATS", value: $delayRepeats) { sendCC(.delayRepeats, value: $0) }
                ParameterKnob(label: currentTweakLabel, value: $delayTweak) { sendCC(.delayTweak, value: $0) }
                ParameterKnob(label: currentTweezLabel, value: $delayTweez) { sendCC(.delayTweez, value: $0) }
                ParameterKnob(label: "MIX", value: $delayMix) { sendCC(.delayMix, value: $0) }
            }

            // Note subdivisions
            HStack(spacing: 8) {
                Text("NOTE:")
                    .font(.system(size: 11, weight: .medium))
                    .foregroundColor(.gray)

                ForEach(NoteSubdivision.allCases) { sub in
                    Button(action: {
                        delaySubdivision = sub
                        sendCC(.delaySubdivision, value: sub.midiValue)
                    }) {
                        Text(sub.displayName)
                            .font(.system(size: 10, weight: .medium, design: .monospaced))
                            .foregroundColor(delaySubdivision == sub ? .black : .gray)
                            .padding(.horizontal, 8)
                            .padding(.vertical, 4)
                            .background(delaySubdivision == sub ? Color.cyan : Color(white: 0.15))
                            .cornerRadius(4)
                    }
                    .buttonStyle(.plain)
                }

                Spacer()

                // Tap tempo
                Button(action: tapTempo) {
                    HStack(spacing: 4) {
                        Image(systemName: "metronome")
                        Text("TAP")
                    }
                    .font(.system(size: 11, weight: .bold))
                    .foregroundColor(.white)
                    .padding(.horizontal, 12)
                    .padding(.vertical, 6)
                    .background(Color.orange)
                    .cornerRadius(6)
                }
                .buttonStyle(.plain)
            }
        }
    }

    // MARK: - Reverb Section
    private var reverbSection: some View {
        VStack(spacing: 16) {
            HStack {
                Text("REVERB")
                    .font(.system(size: 14, weight: .bold, design: .rounded))
                    .foregroundColor(.orange)

                Spacer()

                // Model picker
                Picker("Model", selection: $reverbModel) {
                    ForEach(SecretReverbModel.allCases) { model in
                        Text(model.displayName).tag(model.rawValue)
                    }
                }
                .pickerStyle(.menu)
                .frame(width: 160)
                .onChange(of: reverbModel) { _, newValue in
                    sendCC(.reverbModel, value: newValue)
                }
            }

            // Current reverb info
            if let reverb = SecretReverbModel(rawValue: reverbModel) {
                Text(reverb.displayName)
                    .font(.system(size: 16, weight: .semibold))
                    .foregroundColor(.orange)
                    .frame(maxWidth: .infinity, alignment: .leading)
            }

            // Reverb knobs
            HStack(spacing: 24) {
                ParameterKnob(label: "DECAY", value: $reverbDecay) { sendCC(.reverbDecay, value: $0) }
                ParameterKnob(label: currentReverbTweakLabel, value: $reverbTweak) { sendCC(.reverbTweak, value: $0) }
                ParameterKnob(label: "MIX", value: $reverbMix) { sendCC(.reverbMix, value: $0) }

                // Routing selector
                VStack(spacing: 4) {
                    Text("ROUTING")
                        .font(.system(size: 9, weight: .medium))
                        .foregroundColor(.gray)

                    Picker("Routing", selection: $reverbRouting) {
                        ForEach(ReverbRouting.allCases) { routing in
                            Text(routing.shortName).tag(routing.rawValue)
                        }
                    }
                    .pickerStyle(.segmented)
                    .frame(width: 100)
                    .onChange(of: reverbRouting) { _, newValue in
                        sendCC(.reverbRouting, value: newValue)
                    }

                    if let routing = ReverbRouting(rawValue: reverbRouting) {
                        Text(routing.displayName)
                            .font(.system(size: 9))
                            .foregroundColor(.orange)
                    }
                }
            }
        }
    }

    // MARK: - Quick Actions
    private var quickActionsSection: some View {
        HStack(spacing: 16) {
            // Bypass toggle
            Button(action: toggleBypass) {
                HStack(spacing: 6) {
                    Circle()
                        .fill(isBypassed ? Color.red : Color.green)
                        .frame(width: 10, height: 10)
                    Text(isBypassed ? "BYPASSED" : "ACTIVE")
                        .font(.system(size: 11, weight: .bold))
                }
                .foregroundColor(.white)
                .padding(.horizontal, 16)
                .padding(.vertical, 8)
                .background(isBypassed ? Color.red.opacity(0.3) : Color.green.opacity(0.3))
                .cornerRadius(8)
            }
            .buttonStyle(.plain)

            Spacer()

            // Last sent indicator
            HStack(spacing: 6) {
                Circle()
                    .fill(Color.green)
                    .frame(width: 6, height: 6)
                Text("Last Sent • DL4 MkII does not report state")
                    .font(.system(size: 10))
                    .foregroundColor(.gray)
            }
        }
    }

    // MARK: - Computed Properties
    private var currentTweakLabel: String {
        DelayModelType.from(cc1Value: delayModel)?.tweakLabel ?? "TWEAK"
    }

    private var currentTweezLabel: String {
        DelayModelType.from(cc1Value: delayModel)?.tweezLabel ?? "TWEEZ"
    }

    private var currentReverbTweakLabel: String {
        SecretReverbModel(rawValue: reverbModel)?.tweakLabel ?? "TWEAK"
    }

    // MARK: - MIDI Actions
    private func sendCC(_ cc: MIDIControlChange, value: Int) {
        midiManager.sendControlChange(channel: channel, controller: cc.rawValue, value: UInt8(value))
    }

    private func tapTempo() {
        midiManager.sendControlChange(channel: channel, controller: MIDIControlChange.tapTempo.rawValue, value: 127)
    }

    private func toggleBypass() {
        isBypassed.toggle()
        let value: UInt8 = isBypassed ? 127 : 0
        midiManager.sendControlChange(channel: channel, controller: MIDIControlChange.presetBypass.rawValue, value: value)
    }
}

// MARK: - Parameter Knob
struct ParameterKnob: View {
    let label: String
    @Binding var value: Int
    let onChange: (Int) -> Void

    var body: some View {
        VStack(spacing: 8) {
            // Knob visualization
            ZStack {
                Circle()
                    .stroke(Color(white: 0.3), lineWidth: 4)
                    .frame(width: 60, height: 60)

                Circle()
                    .trim(from: 0, to: CGFloat(value) / 127.0)
                    .stroke(Color.cyan, style: StrokeStyle(lineWidth: 4, lineCap: .round))
                    .frame(width: 60, height: 60)
                    .rotationEffect(.degrees(-90))

                Text("\(value)")
                    .font(.system(size: 14, weight: .bold, design: .monospaced))
                    .foregroundColor(.white)
            }
            .gesture(
                DragGesture(minimumDistance: 0)
                    .onChanged { gesture in
                        let delta = -gesture.translation.height / 2
                        let newValue = max(0, min(127, value + Int(delta)))
                        if newValue != value {
                            value = newValue
                            onChange(value)
                        }
                    }
            )

            Text(label)
                .font(.system(size: 9, weight: .medium))
                .foregroundColor(.gray)
                .lineLimit(1)
                .minimumScaleFactor(0.8)
        }
        .frame(width: 70)
    }
}

// MARK: - Help View
struct HelpView: View {
    var body: some View {
        VStack(alignment: .leading, spacing: 20) {
            Text("DL4 MkII MIDI Control")
                .font(.system(size: 20, weight: .bold))
                .foregroundColor(.white)

            VStack(alignment: .leading, spacing: 16) {
                helpSection(
                    title: "Getting Started",
                    content: "Connect your DL4 MkII via USB-C or 5-pin MIDI. The app will auto-detect the device. Make sure your MIDI channel matches the pedal's setting (default: 1)."
                )

                helpSection(
                    title: "One-Way Control",
                    content: "Important: The DL4 MkII does not transmit MIDI for its own knob/switch actions. The app shows \"Last Sent\" state and cannot automatically sync from pedal changes."
                )

                helpSection(
                    title: "Model Coverage",
                    content: """
                    • MkII Delays (CC1 0-14): Vintage Digital, Crisscross, Euclidean, Dual Delay, Pitch Echo, ADT, Ducked, Harmony, Heliosphere, Transistor, Cosmos, Multi Pass, Adriatic, Elephant Man, Glitch
                    • Legacy Delays (CC1 15-29): Digital, Digital w/ Mod, Echo Platter, Stereo, Ping Pong, Reverse, Dynamic, Auto-Vol, Tube Echo, Tape Echo, Multi-Head, Sweep, Analog, Analog Mod, Lo Res Delay
                    • Secret Reverbs (CC2 0-15): Room, Searchlights, Particle Verb, Double Tank, Octo, Tile, Ducking, Plateaux, Cave, Plate, Ganymede, Chamber, Hot Springs, Hall, Glitz, Reverb Off
                    """
                )

                helpSection(
                    title: "Presets",
                    content: "PC 0-5 = Presets A-F, PC 6-127 = Presets 7-128. Some controllers display PC as 1-128 instead of 0-127 — use the Settings panel to switch display modes."
                )

                helpSection(
                    title: "Looper Control",
                    content: "Use CC mode (CC60-66) or Note mode (C-1 through A-1) for looper transport. Note mode provides additional discrete commands like Record, Overdub, Play, and Stop."
                )
            }

            Spacer()
        }
        .padding()
        .background(Color(white: 0.1))
        .cornerRadius(12)
    }

    private func helpSection(title: String, content: String) -> some View {
        VStack(alignment: .leading, spacing: 8) {
            Text(title)
                .font(.system(size: 14, weight: .semibold))
                .foregroundColor(.cyan)

            Text(content)
                .font(.system(size: 12))
                .foregroundColor(.gray)
                .fixedSize(horizontal: false, vertical: true)
        }
    }
}

// MARK: - Preview
#Preview {
    ContentView()
        .environmentObject(MIDIManager())
}

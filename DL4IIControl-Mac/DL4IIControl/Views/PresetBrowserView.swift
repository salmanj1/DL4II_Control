/*
 DL4II Control - Mac Edition

 PresetBrowserView.swift

 - Description: Full 128 preset browser (A-F + 7-128)
 - Per manual: PC 000 = Preset A ... PC 005 = F, PC 006-127 = Presets 7-128
 */

import SwiftUI

struct PresetBrowserView: View {
    @ObservedObject var midiManager: MIDIManager
    let channel: UInt8

    @Binding var currentPreset: Int
    @Binding var pcDisplayMode: PCDisplayMode

    @State private var showAllPresets = false

    var body: some View {
        VStack(spacing: 16) {
            // Header
            HStack {
                Text("PRESETS")
                    .font(.system(size: 14, weight: .bold, design: .rounded))
                    .foregroundColor(.white)

                Spacer()

                // PC display mode toggle
                Picker("PC Mode", selection: $pcDisplayMode) {
                    ForEach(PCDisplayMode.allCases) { mode in
                        Text(mode.displayName).tag(mode)
                    }
                }
                .pickerStyle(.segmented)
                .frame(width: 120)
            }

            // Quick access: A-F presets
            VStack(spacing: 8) {
                Text("Quick Access (A-F)")
                    .font(.system(size: 11, weight: .medium))
                    .foregroundColor(.gray)

                HStack(spacing: 12) {
                    ForEach(1...6, id: \.self) { preset in
                        PresetButton(
                            preset: preset,
                            isSelected: currentPreset == preset,
                            pcDisplayMode: pcDisplayMode
                        ) {
                            selectPreset(preset)
                        }
                    }
                }
            }

            Divider()
                .background(Color.gray.opacity(0.3))

            // Current preset display
            HStack {
                VStack(alignment: .leading, spacing: 4) {
                    Text("Current Preset")
                        .font(.system(size: 11, weight: .medium))
                        .foregroundColor(.gray)

                    HStack(spacing: 8) {
                        Text(PresetMapping.displayName(forPreset: currentPreset))
                            .font(.system(size: 28, weight: .bold, design: .rounded))
                            .foregroundColor(.green)

                        Text("(PC \(pcDisplayMode.displayValue(forPC: PresetMapping.pcValue(forPreset: currentPreset))))")
                            .font(.system(size: 12, weight: .medium, design: .monospaced))
                            .foregroundColor(.gray)
                    }
                }

                Spacer()

                // Navigation buttons
                HStack(spacing: 8) {
                    Button(action: { navigatePreset(-1) }) {
                        Image(systemName: "chevron.left")
                            .font(.system(size: 16, weight: .bold))
                            .frame(width: 36, height: 36)
                            .background(Color(white: 0.2))
                            .cornerRadius(8)
                    }
                    .buttonStyle(.plain)
                    .keyboardShortcut(.leftArrow, modifiers: [])

                    Button(action: { navigatePreset(1) }) {
                        Image(systemName: "chevron.right")
                            .font(.system(size: 16, weight: .bold))
                            .frame(width: 36, height: 36)
                            .background(Color(white: 0.2))
                            .cornerRadius(8)
                    }
                    .buttonStyle(.plain)
                    .keyboardShortcut(.rightArrow, modifiers: [])
                }
            }

            // Expand to show all presets
            DisclosureGroup(
                isExpanded: $showAllPresets,
                content: {
                    presetGrid
                },
                label: {
                    Text("All Presets (7-128)")
                        .font(.system(size: 12, weight: .medium))
                        .foregroundColor(.gray)
                }
            )
            .accentColor(.gray)

            // Last sent indicator
            HStack {
                Circle()
                    .fill(Color.green)
                    .frame(width: 6, height: 6)
                Text("Last Sent: Preset \(PresetMapping.displayName(forPreset: currentPreset))")
                    .font(.system(size: 10))
                    .foregroundColor(.gray)
                Spacer()
                Text("DL4 MkII cannot report current preset state")
                    .font(.system(size: 9))
                    .foregroundColor(.gray.opacity(0.6))
            }
        }
        .padding()
        .background(Color(white: 0.1))
        .cornerRadius(12)
    }

    // MARK: - Preset Grid (7-128)
    private var presetGrid: some View {
        let columns = Array(repeating: GridItem(.flexible(), spacing: 4), count: 12)

        return LazyVGrid(columns: columns, spacing: 4) {
            ForEach(7...128, id: \.self) { preset in
                Button(action: { selectPreset(preset) }) {
                    Text("\(preset)")
                        .font(.system(size: 10, weight: currentPreset == preset ? .bold : .regular, design: .monospaced))
                        .foregroundColor(currentPreset == preset ? .black : .gray)
                        .frame(width: 28, height: 24)
                        .background(currentPreset == preset ? Color.green : Color(white: 0.15))
                        .cornerRadius(4)
                }
                .buttonStyle(.plain)
            }
        }
        .padding(.top, 8)
    }

    // MARK: - Actions
    private func selectPreset(_ preset: Int) {
        currentPreset = preset
        let pc = PresetMapping.pcValue(forPreset: preset)
        midiManager.sendProgramChange(channel: channel, program: pc)
    }

    private func navigatePreset(_ direction: Int) {
        let newPreset = currentPreset + direction
        if newPreset >= 1 && newPreset <= 128 {
            selectPreset(newPreset)
        }
    }
}

// MARK: - Preset Button
struct PresetButton: View {
    let preset: Int
    let isSelected: Bool
    let pcDisplayMode: PCDisplayMode
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            VStack(spacing: 2) {
                Text(PresetMapping.shortName(forPreset: preset))
                    .font(.system(size: 18, weight: .bold, design: .rounded))
                    .foregroundColor(isSelected ? .black : .white)

                Text("PC \(pcDisplayMode.displayValue(forPC: PresetMapping.pcValue(forPreset: preset)))")
                    .font(.system(size: 8, weight: .medium, design: .monospaced))
                    .foregroundColor(isSelected ? .black.opacity(0.6) : .gray)
            }
            .frame(width: 50, height: 50)
            .background(isSelected ? Color.green : Color(white: 0.2))
            .cornerRadius(8)
            .shadow(color: isSelected ? Color.green.opacity(0.4) : .clear, radius: 6)
        }
        .buttonStyle(.plain)
    }
}

// MARK: - Preview
#Preview {
    PresetBrowserView(
        midiManager: MIDIManager(),
        channel: 0,
        currentPreset: .constant(1),
        pcDisplayMode: .constant(.zeroIndexed)
    )
    .frame(width: 500)
    .padding()
    .background(Color(white: 0.08))
}

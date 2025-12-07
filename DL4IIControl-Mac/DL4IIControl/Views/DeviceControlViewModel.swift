/*
 DL4II Control - Mac Edition

 DeviceControlViewModel.swift

 - Description: View model for device control state management
 - Based on original C# WPF version by David Molina Toro
 - Ported to SwiftUI for macOS
 */

import SwiftUI
import Combine

@MainActor
class DeviceControlViewModel: ObservableObject {
    // MARK: - MIDI Connection
    @Published var isConnected: Bool = false
    @Published var errorMessage: String?

    // MARK: - Channel and Preset
    @Published var midiChannel: Int = Constants.defaultMIDIChannel
    @Published var currentPreset: Int = Constants.defaultPreset

    // MARK: - Delay Parameters
    @Published var delaySelected: Int = 0
    @Published var delayTime: Int = 64
    @Published var delayNotes: Int = 64  // Quarter note default
    @Published var delayRepeats: Int = 64
    @Published var delayTweak: Int = 64
    @Published var delayTweez: Int = 64
    @Published var delayMix: Int = 64

    // MARK: - Reverb Parameters
    @Published var reverbSelected: Int = 0
    @Published var reverbDecay: Int = 64
    @Published var reverbTweak: Int = 64
    @Published var reverbRouting: Int = 1  // Parallel default
    @Published var reverbMix: Int = 64

    // MARK: - Button States
    @Published var altButtonStatus: AltButtonStatus = .white
    @Published var footswitchA: FootswitchStatus = .green
    @Published var footswitchB: FootswitchStatus = .dim
    @Published var footswitchC: FootswitchStatus = .dim
    @Published var footswitchTap: FootswitchStatus = .off
    @Published var footswitchSet: FootswitchStatus = .off

    // MARK: - Tap Tempo
    private var lastTapTime: Date?
    private var tapTempoTask: Task<Void, Never>?

    // MARK: - MIDI Manager Reference
    private var midiManager: MIDIManager?
    private var cancellables = Set<AnyCancellable>()

    // MARK: - Computed Properties
    var isLegacyMode: Bool {
        altButtonStatus == .green
    }

    var delayModelSteps: [Int] {
        if isLegacyMode {
            return LegacyModels.allCases.map { $0.rawValue }
        } else {
            return DelayModels.allCases.map { $0.rawValue }
        }
    }

    var currentDelayName: String {
        if isLegacyMode {
            return LegacyModels(rawValue: delaySelected)?.displayName ?? "Unknown"
        } else {
            return DelayModels(rawValue: delaySelected)?.displayName ?? "Unknown"
        }
    }

    var delayTweakLabel: String {
        if isLegacyMode {
            return LegacyModels(rawValue: delaySelected)?.tweakTweezLabels.tweak ?? "TWEAK"
        } else {
            return DelayModels(rawValue: delaySelected)?.tweakTweezLabels.tweak ?? "TWEAK"
        }
    }

    var delayTweezLabel: String {
        if isLegacyMode {
            return LegacyModels(rawValue: delaySelected)?.tweakTweezLabels.tweez ?? "TWEEZ"
        } else {
            return DelayModels(rawValue: delaySelected)?.tweakTweezLabels.tweez ?? "TWEEZ"
        }
    }

    var currentReverbName: String {
        return ReverbModels(rawValue: reverbSelected)?.displayName ?? "Unknown"
    }

    var reverbTweakLabel: String {
        return ReverbModels(rawValue: reverbSelected)?.tweakLabel ?? "TWEAK"
    }

    var currentRoutingName: String {
        return ReverbRouting(rawValue: reverbRouting)?.displayName ?? "Parallel"
    }

    // MARK: - Initialization
    init() {
        setupBindings()
    }

    // MARK: - Setup
    private func setupBindings() {
        // Watch for alt button changes to adjust delay model
        $altButtonStatus
            .dropFirst()
            .sink { [weak self] status in
                self?.handleAltButtonChange(status)
            }
            .store(in: &cancellables)

        // Watch for parameter changes to send MIDI
        setupMIDIBindings()
    }

    private func setupMIDIBindings() {
        // Delay selected
        $delaySelected
            .dropFirst()
            .sink { [weak self] value in
                self?.sendCC(.delaySelected, value: value)
            }
            .store(in: &cancellables)

        // Delay time
        $delayTime
            .dropFirst()
            .sink { [weak self] value in
                self?.sendCC(.delayTime, value: value)
            }
            .store(in: &cancellables)

        // Delay notes
        $delayNotes
            .dropFirst()
            .sink { [weak self] value in
                self?.sendCC(.delayNotes, value: value)
            }
            .store(in: &cancellables)

        // Delay repeats
        $delayRepeats
            .dropFirst()
            .sink { [weak self] value in
                self?.sendCC(.delayRepeats, value: value)
            }
            .store(in: &cancellables)

        // Delay tweak
        $delayTweak
            .dropFirst()
            .sink { [weak self] value in
                self?.sendCC(.delayTweak, value: value)
            }
            .store(in: &cancellables)

        // Delay tweez
        $delayTweez
            .dropFirst()
            .sink { [weak self] value in
                self?.sendCC(.delayTweez, value: value)
            }
            .store(in: &cancellables)

        // Delay mix
        $delayMix
            .dropFirst()
            .sink { [weak self] value in
                self?.sendCC(.delayMix, value: value)
            }
            .store(in: &cancellables)

        // Reverb selected
        $reverbSelected
            .dropFirst()
            .sink { [weak self] value in
                self?.sendCC(.reverbSelected, value: value)
            }
            .store(in: &cancellables)

        // Reverb decay
        $reverbDecay
            .dropFirst()
            .sink { [weak self] value in
                self?.sendCC(.reverbDecay, value: value)
            }
            .store(in: &cancellables)

        // Reverb tweak
        $reverbTweak
            .dropFirst()
            .sink { [weak self] value in
                self?.sendCC(.reverbTweak, value: value)
            }
            .store(in: &cancellables)

        // Reverb routing
        $reverbRouting
            .dropFirst()
            .sink { [weak self] value in
                self?.sendCC(.reverbRouting, value: value)
            }
            .store(in: &cancellables)

        // Reverb mix
        $reverbMix
            .dropFirst()
            .sink { [weak self] value in
                self?.sendCC(.reverbMix, value: value)
            }
            .store(in: &cancellables)
    }

    // MARK: - Alt Button Handler
    private func handleAltButtonChange(_ status: AltButtonStatus) {
        // When switching modes, adjust the delay selection to the corresponding model
        if status == .green {
            // Switching to legacy mode
            if delaySelected < 15 {
                delaySelected = Constants.altDelayInitial
            }
        } else {
            // Switching to modern mode
            if delaySelected >= 15 && delaySelected < 30 {
                delaySelected = 0
            }
        }
    }

    // MARK: - Footswitch Actions
    func selectPresetBank(_ bank: Int) {
        // Update footswitch states
        footswitchA = bank == 0 ? .green : .dim
        footswitchB = bank == 1 ? .green : .dim
        footswitchC = bank == 2 ? .green : .dim

        // Calculate and send preset change
        let presetBase = (currentPreset - 1) / 3 * 3
        let newPreset = presetBase + bank + 1
        sendProgramChange(newPreset)
    }

    func saveToPresetBank(_ bank: Int) {
        // Save current configuration to preset
        // In a full implementation, this would save to ConfigManager
        print("Saving to preset bank \(bank)")
    }

    func tapTempo() {
        // Send tap tempo CC
        sendCC(.tapTempo, value: 127)

        // Visual feedback
        tapTempoTask?.cancel()
        tapTempoTask = Task {
            footswitchTap = .red

            try? await Task.sleep(nanoseconds: 100_000_000) // 100ms

            footswitchTap = .off
        }
    }

    func toggleBypass() {
        // Toggle bypass state
        let bypassValue: Int = footswitchSet == .off ? 127 : 0
        sendCC(.presetBypass, value: bypassValue)

        footswitchSet = footswitchSet == .off ? .green : .off
    }

    // MARK: - MIDI Sending
    private func sendCC(_ cc: SettingsCC, value: Int) {
        midiManager?.sendControlChange(
            channel: UInt8(midiChannel - 1),
            controller: UInt8(cc.rawValue),
            value: UInt8(max(0, min(127, value)))
        )
    }

    private func sendProgramChange(_ program: Int) {
        midiManager?.sendProgramChange(
            channel: UInt8(midiChannel - 1),
            program: UInt8(max(0, min(127, program - 1)))
        )
    }

    // MARK: - MIDI Manager Connection
    func setMIDIManager(_ manager: MIDIManager) {
        self.midiManager = manager

        // Subscribe to connection status
        manager.$isConnected
            .receive(on: DispatchQueue.main)
            .assign(to: &$isConnected)

        manager.$errorMessage
            .receive(on: DispatchQueue.main)
            .assign(to: &$errorMessage)
    }
}

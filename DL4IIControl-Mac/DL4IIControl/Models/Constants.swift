/*
 DL4II Control - Mac Edition

 Constants.swift

 - Description: Application constants
 - Based on original C# version by David Molina Toro
 - Ported to Swift for macOS
 */

import Foundation

struct Constants {
    // MARK: - Device Configuration
    static let deviceConnectionPeriod: TimeInterval = 2.0
    static let deviceUpdatePeriod: TimeInterval = 0.1
    static let deviceErrorPeriod: TimeInterval = 2.0
    static let deviceMIDIPeriod: TimeInterval = 0.1

    // MARK: - Knob Rotation
    static let knobRotationMin: Double = -150.0
    static let knobRotationMax: Double = 150.0
    static let knobRotationRate: Double = 10.0

    // MARK: - Channel Settings
    static let channelCountMin: Int = 1
    static let channelCountMax: Int = 16

    // MARK: - Preset Settings
    static let presetCountMin: Int = 1
    static let presetCountMax: Int = 128

    // MARK: - Selection Knob
    static let altDelayInitial: Int = 15
    static let maxKnobValues: Int = 128

    // MARK: - Footswitch
    static let footswitchHoldTime: TimeInterval = 2.0
    static let footswitchBlinkPeriod: TimeInterval = 0.5
    static let footswitchBlinkCount: Int = 4

    // MARK: - Default MIDI Device Name
    static let defaultMIDIDeviceName: String = "DL4 MkII MIDI"
    static let defaultMIDIChannel: Int = 2
    static let defaultPreset: Int = 1
}

/*
 DL4II Control - Mac Edition

 Enums.swift

 - Description: Complete MIDI CC mappings per DL4 MkII manual
 - All MkII Delays (CC1 0-14), Legacy Delays (CC1 15-29), Secret Reverbs (CC2 0-15)
 */

import Foundation

// MARK: - MIDI Control Change Numbers (per DL4 MkII Manual)
enum MIDIControlChange: UInt8 {
    // Model Selection
    case delayModel         = 1     // CC1: 0-29 for delay models, 30 for looper
    case reverbModel        = 2     // CC2: 0-15 for reverb models

    // Expression & Bypass
    case expressionPedal    = 3     // CC3: 0-127 expression pedal position
    case presetBypass       = 4     // CC4: 0-63 enable, 64-127 bypass

    // Looper Mode
    case classicLooperMode  = 9     // CC9: 0-63 off, 64-127 on

    // Delay Parameters
    case delayTime          = 11    // CC11: 0-127
    case delaySubdivision   = 12    // CC12: note subdivision values
    case delayRepeats       = 13    // CC13: 0-127
    case delayTweak         = 14    // CC14: 0-127 (model-specific meaning)
    case delayTweez         = 15    // CC15: 0-127 (model-specific meaning)
    case delayMix           = 16    // CC16: 0-127

    // Reverb Parameters
    case reverbDecay        = 17    // CC17: 0-127
    case reverbTweak        = 18    // CC18: 0-127 (Predelay/Diffusion, model-specific)
    case reverbRouting      = 19    // CC19: 0=Reverb→Delay, 1=Parallel, 2=Delay→Reverb
    case reverbMix          = 20    // CC20: 0-127

    // Looper Transport (CC mode)
    case looperRecordOverdub = 60   // CC60: ≥64 toggles record/overdub
    case looperPlayStop      = 61   // CC61: ≥64 toggles play/stop
    case looperPlayOnce      = 62   // CC62: ≥64 triggers play once
    case looperUndoRedo      = 63   // CC63: ≥64 toggles undo/redo
    case tapTempo            = 64   // CC64: ≥64 sends tap
    case looperReverse       = 65   // CC65: ≥64 toggles forward/reverse
    case looperHalfSpeed     = 66   // CC66: ≥64 toggles full/half speed
}

// MARK: - Looper MIDI Notes (per manual)
enum LooperMIDINote: UInt8, CaseIterable, Identifiable {
    case recordOverdubToggle = 0    // C-1: Toggle Record/Overdub
    case playStopToggle      = 1    // C#-1: Toggle Play/Stop
    case playOnce            = 2    // D-1: Play Once
    case record              = 3    // D#-1: Record
    case undoRedoToggle      = 4    // E-1: Toggle Undo/Redo
    case overdub             = 5    // F-1: Overdub
    case reverseToggle       = 6    // F#-1: Toggle Reverse
    case play                = 7    // G-1: Play
    case halfSpeedToggle     = 8    // G#-1: Toggle Half-Speed
    case stop                = 9    // A-1: Stop

    var id: UInt8 { rawValue }

    var displayName: String {
        switch self {
        case .recordOverdubToggle: return "Record/Overdub"
        case .playStopToggle: return "Play/Stop"
        case .playOnce: return "Play Once"
        case .record: return "Record"
        case .undoRedoToggle: return "Undo/Redo"
        case .overdub: return "Overdub"
        case .reverseToggle: return "Reverse"
        case .play: return "Play"
        case .halfSpeedToggle: return "Half-Speed"
        case .stop: return "Stop"
        }
    }

    var noteName: String {
        switch self {
        case .recordOverdubToggle: return "C-1"
        case .playStopToggle: return "C#-1"
        case .playOnce: return "D-1"
        case .record: return "D#-1"
        case .undoRedoToggle: return "E-1"
        case .overdub: return "F-1"
        case .reverseToggle: return "F#-1"
        case .play: return "G-1"
        case .halfSpeedToggle: return "G#-1"
        case .stop: return "A-1"
        }
    }
}

// MARK: - MkII Delay Models (CC1 values 0-14)
enum MkIIDelayModel: Int, CaseIterable, Identifiable {
    case vintageDigital = 0
    case crisscross     = 1
    case euclidean      = 2
    case dualDelay      = 3
    case pitchEcho      = 4
    case adt            = 5
    case ducked         = 6
    case harmony        = 7
    case heliosphere    = 8
    case transistor     = 9
    case cosmos         = 10
    case multiPass      = 11
    case adriatic       = 12
    case elephantMan    = 13
    case glitch         = 14

    var id: Int { rawValue }

    var displayName: String {
        switch self {
        case .vintageDigital: return "Vintage Digital"
        case .crisscross: return "Crisscross"
        case .euclidean: return "Euclidean"
        case .dualDelay: return "Dual Delay"
        case .pitchEcho: return "Pitch Echo"
        case .adt: return "ADT"
        case .ducked: return "Ducked"
        case .harmony: return "Harmony"
        case .heliosphere: return "Heliosphere"
        case .transistor: return "Transistor"
        case .cosmos: return "Cosmos"
        case .multiPass: return "Multi Pass"
        case .adriatic: return "Adriatic"
        case .elephantMan: return "Elephant Man"
        case .glitch: return "Glitch"
        }
    }

    /// Per manual: TWEAK meaning for each MkII model (CC14)
    var tweakLabel: String {
        switch self {
        case .vintageDigital: return "Bit Depth & Sample Rate"
        case .crisscross: return "Delay Time B"
        case .euclidean: return "Step Fill"
        case .dualDelay: return "Right Delay Time"
        case .pitchEcho: return "Pitch Interval"
        case .adt: return "Distortion"
        case .ducked: return "Threshold"
        case .harmony: return "Key"
        case .heliosphere: return "Reverb Mix"
        case .transistor: return "Headroom"
        case .cosmos: return "Heads Select"
        case .multiPass: return "Tap Pattern"
        case .adriatic: return "Mod Rate"
        case .elephantMan: return "Mod Depth"
        case .glitch: return "Pitch"
        }
    }

    /// Per manual: TWEEZ meaning for each MkII model (CC15)
    var tweezLabel: String {
        switch self {
        case .vintageDigital: return "Mod Depth"
        case .crisscross: return "Cross Amount"
        case .euclidean: return "Rotate"
        case .dualDelay: return "Right Feedback"
        case .pitchEcho: return "Pitch Cents"
        case .adt: return "Mod Depth"
        case .ducked: return "Ducking Amount"
        case .harmony: return "Pitch Modes"
        case .heliosphere: return "Mod Depth"
        case .transistor: return "Wow & Flutter"
        case .cosmos: return "Wow & Flutter"
        case .multiPass: return "Delay Mode"
        case .adriatic: return "Mod Depth"
        case .elephantMan: return "Mode"
        case .glitch: return "Glitch Amount"
        }
    }
}

// MARK: - Legacy Delay Models (CC1 values 15-29)
enum LegacyDelayModel: Int, CaseIterable, Identifiable {
    case digital        = 15
    case digitalMod     = 16
    case echoPlatter    = 17
    case stereo         = 18
    case pingPong       = 19
    case reverse        = 20
    case dynamic        = 21
    case autoVol        = 22
    case tubeEcho       = 23
    case tapeEcho       = 24
    case multiHead      = 25
    case sweep          = 26
    case analog         = 27
    case analogMod      = 28
    case loResDelay     = 29

    var id: Int { rawValue }

    var displayName: String {
        switch self {
        case .digital: return "Digital"
        case .digitalMod: return "Digital w/ Mod"
        case .echoPlatter: return "Echo Platter"
        case .stereo: return "Stereo"
        case .pingPong: return "Ping Pong"
        case .reverse: return "Reverse"
        case .dynamic: return "Dynamic"
        case .autoVol: return "Auto-Vol"
        case .tubeEcho: return "Tube Echo"
        case .tapeEcho: return "Tape Echo"
        case .multiHead: return "Multi-Head"
        case .sweep: return "Sweep"
        case .analog: return "Analog"
        case .analogMod: return "Analog Mod"
        case .loResDelay: return "Lo Res Delay"
        }
    }

    /// Per manual: TWEAK meaning for each Legacy model (CC14)
    var tweakLabel: String {
        switch self {
        case .digital: return "Bass"
        case .digitalMod: return "Mod Rate"
        case .echoPlatter: return "Wow & Flutter"
        case .stereo: return "Right Delay Time"
        case .pingPong: return "Time Offset"
        case .reverse: return "Mod Rate"
        case .dynamic: return "Threshold"
        case .autoVol: return "Mod Depth"
        case .tubeEcho: return "Wow & Flutter"
        case .tapeEcho: return "Bass"
        case .multiHead: return "Heads 1/2"
        case .sweep: return "Sweep Rate"
        case .analog: return "Bass"
        case .analogMod: return "Mod Rate"
        case .loResDelay: return "Tone"
        }
    }

    /// Per manual: TWEEZ meaning for each Legacy model (CC15)
    var tweezLabel: String {
        switch self {
        case .digital: return "Treble"
        case .digitalMod: return "Mod Depth"
        case .echoPlatter: return "Drive"
        case .stereo: return "Right Repeats"
        case .pingPong: return "Stereo Spread"
        case .reverse: return "Mod Depth"
        case .dynamic: return "Ducking"
        case .autoVol: return "Swell Time"
        case .tubeEcho: return "Drive"
        case .tapeEcho: return "Treble"
        case .multiHead: return "Heads 3/4"
        case .sweep: return "Sweep Depth"
        case .analog: return "Treble"
        case .analogMod: return "Mod Depth"
        case .loResDelay: return "Resolution"
        }
    }
}

// MARK: - Classic Looper (CC1 value 30)
struct ClassicLooperModel {
    static let cc1Value: Int = 30
    static let displayName = "Classic Looper"
    static let tweakLabel = "Echo Mod"      // CC14 in looper context
    static let tweezLabel = "Echo Volume"   // CC15 in looper context
}

// MARK: - Secret Reverb Models (CC2 values 0-15)
enum SecretReverbModel: Int, CaseIterable, Identifiable {
    case room           = 0
    case searchlights   = 1
    case particleVerb   = 2
    case doubleTank     = 3
    case octo           = 4
    case tile           = 5
    case ducking        = 6
    case plateaux       = 7
    case cave           = 8
    case plate          = 9
    case ganymede       = 10
    case chamber        = 11
    case hotSprings     = 12
    case hall           = 13
    case glitz          = 14
    case reverbOff      = 15

    var id: Int { rawValue }

    var displayName: String {
        switch self {
        case .room: return "Room"
        case .searchlights: return "Searchlights"
        case .particleVerb: return "Particle Verb"
        case .doubleTank: return "Double Tank"
        case .octo: return "Octo"
        case .tile: return "Tile"
        case .ducking: return "Ducking"
        case .plateaux: return "Plateaux"
        case .cave: return "Cave"
        case .plate: return "Plate"
        case .ganymede: return "Ganymede"
        case .chamber: return "Chamber"
        case .hotSprings: return "Hot Springs"
        case .hall: return "Hall"
        case .glitz: return "Glitz"
        case .reverbOff: return "Reverb Off"
        }
    }

    /// Per manual: TWEAK meaning for each Secret Reverb (CC18)
    var tweakLabel: String {
        switch self {
        case .room: return "Predelay"
        case .searchlights: return "Intensity"
        case .particleVerb: return "Condition"
        case .doubleTank: return "Mod Depth"
        case .octo: return "Intensity"
        case .tile: return "Predelay"
        case .ducking: return "Predelay"
        case .plateaux: return "Pitch Modes"
        case .cave: return "Predelay"
        case .plate: return "Predelay"
        case .ganymede: return "Mod Depth"
        case .chamber: return "Predelay"
        case .hotSprings: return "Spring Count"
        case .hall: return "Predelay"
        case .glitz: return "Mod Depth"
        case .reverbOff: return "—"
        }
    }
}

// MARK: - Reverb Routing (CC19 values)
enum ReverbRouting: Int, CaseIterable, Identifiable {
    case reverbToDelay  = 0     // Reverb → Delay
    case parallel       = 1     // Parallel
    case delayToReverb  = 2     // Delay → Reverb

    var id: Int { rawValue }

    var displayName: String {
        switch self {
        case .reverbToDelay: return "Reverb → Delay"
        case .parallel: return "Parallel"
        case .delayToReverb: return "Delay → Reverb"
        }
    }

    var shortName: String {
        switch self {
        case .reverbToDelay: return "R→D"
        case .parallel: return "||"
        case .delayToReverb: return "D→R"
        }
    }
}

// MARK: - Note Subdivisions (CC12 values per manual)
enum NoteSubdivision: Int, CaseIterable, Identifiable {
    case eighthTriplet      = 0
    case eighth             = 1
    case eighthDotted       = 2
    case quarterTriplet     = 3
    case quarter            = 4
    case quarterDotted      = 5
    case halfTriplet        = 6
    case half               = 7
    case halfDotted         = 8

    var id: Int { rawValue }

    /// CC12 MIDI values per manual
    var midiValue: Int {
        switch self {
        case .eighthTriplet: return 12
        case .eighth: return 25
        case .eighthDotted: return 38
        case .quarterTriplet: return 50
        case .quarter: return 64
        case .quarterDotted: return 75
        case .halfTriplet: return 89
        case .half: return 102
        case .halfDotted: return 116
        }
    }

    var displayName: String {
        switch self {
        case .eighthTriplet: return "1/8T"
        case .eighth: return "1/8"
        case .eighthDotted: return "1/8."
        case .quarterTriplet: return "1/4T"
        case .quarter: return "1/4"
        case .quarterDotted: return "1/4."
        case .halfTriplet: return "1/2T"
        case .half: return "1/2"
        case .halfDotted: return "1/2."
        }
    }
}

// MARK: - Preset Mapping (per manual)
/// PC 000 = Preset A, PC 001 = B, ... PC 005 = F, PC 006-127 = Presets 7-128
struct PresetMapping {
    static let presetCount = 128

    static func pcValue(forPreset preset: Int) -> UInt8 {
        // Presets 1-128 map to PC 0-127
        guard preset >= 1 && preset <= 128 else { return 0 }
        return UInt8(preset - 1)
    }

    static func preset(forPC pc: UInt8) -> Int {
        return Int(pc) + 1
    }

    static func displayName(forPreset preset: Int) -> String {
        switch preset {
        case 1: return "A"
        case 2: return "B"
        case 3: return "C"
        case 4: return "D"
        case 5: return "E"
        case 6: return "F"
        default: return "\(preset)"
        }
    }

    /// For presets A-F, return the letter; for 7-128, return the number
    static func shortName(forPreset preset: Int) -> String {
        switch preset {
        case 1: return "A"
        case 2: return "B"
        case 3: return "C"
        case 4: return "D"
        case 5: return "E"
        case 6: return "F"
        default: return "\(preset)"
        }
    }
}

// MARK: - Footswitch UI Status
enum FootswitchStatus {
    case off        // LED off
    case active     // Green/lit - current preset
    case dim        // Dimmed - available but not selected
    case engaged    // Red - momentary action (tap tempo flash)
}

// MARK: - PC Display Mode (per manual warning)
/// Some controllers display Program Change as 1-128 instead of 0-127
enum PCDisplayMode: String, CaseIterable, Identifiable {
    case zeroIndexed = "0-127"   // MIDI standard (PC 0-127)
    case oneIndexed = "1-128"    // Some controllers show 1-128

    var id: String { rawValue }
    var displayName: String { rawValue }

    func displayValue(forPC pc: UInt8) -> String {
        switch self {
        case .zeroIndexed: return "\(pc)"
        case .oneIndexed: return "\(Int(pc) + 1)"
        }
    }
}

// MARK: - Delay Model Type (unified selector)
enum DelayModelType {
    case mkII(MkIIDelayModel)
    case legacy(LegacyDelayModel)
    case looper

    var cc1Value: Int {
        switch self {
        case .mkII(let model): return model.rawValue
        case .legacy(let model): return model.rawValue
        case .looper: return ClassicLooperModel.cc1Value
        }
    }

    var displayName: String {
        switch self {
        case .mkII(let model): return model.displayName
        case .legacy(let model): return model.displayName
        case .looper: return ClassicLooperModel.displayName
        }
    }

    var tweakLabel: String {
        switch self {
        case .mkII(let model): return model.tweakLabel
        case .legacy(let model): return model.tweakLabel
        case .looper: return ClassicLooperModel.tweakLabel
        }
    }

    var tweezLabel: String {
        switch self {
        case .mkII(let model): return model.tweezLabel
        case .legacy(let model): return model.tweezLabel
        case .looper: return ClassicLooperModel.tweezLabel
        }
    }

    var isMkII: Bool {
        if case .mkII = self { return true }
        return false
    }

    var isLegacy: Bool {
        if case .legacy = self { return true }
        return false
    }

    var isLooper: Bool {
        if case .looper = self { return true }
        return false
    }

    /// Create from CC1 value
    static func from(cc1Value: Int) -> DelayModelType? {
        if let mkII = MkIIDelayModel(rawValue: cc1Value) {
            return .mkII(mkII)
        } else if let legacy = LegacyDelayModel(rawValue: cc1Value) {
            return .legacy(legacy)
        } else if cc1Value == ClassicLooperModel.cc1Value {
            return .looper
        }
        return nil
    }

    /// All delay models in order (MkII 0-14, Legacy 15-29, Looper 30)
    static var allModels: [DelayModelType] {
        var models: [DelayModelType] = []
        models += MkIIDelayModel.allCases.map { .mkII($0) }
        models += LegacyDelayModel.allCases.map { .legacy($0) }
        models.append(.looper)
        return models
    }
}

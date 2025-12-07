/*
 DL4II Control - Mac Edition

 Enums.swift

 - Description: Enumeration definitions for MIDI control
 - Based on original C# version by David Molina Toro
 - Ported to Swift for macOS
 */

import Foundation

// MARK: - MIDI Control Change Settings
enum SettingsCC: Int {
    case delaySelected   = 1
    case reverbSelected  = 2
    case expressionPedal = 3
    case presetBypass    = 4
    case looperMode      = 9
    case delayTime       = 11
    case delayNotes      = 12
    case delayRepeats    = 13
    case delayTweak      = 14
    case delayTweez      = 15
    case delayMix        = 16
    case reverbDecay     = 17
    case reverbTweak     = 18
    case reverbRouting   = 19
    case reverbMix       = 20
    case tapTempo        = 64
}

// MARK: - Delay Models (Modern)
enum DelayModels: Int, CaseIterable, Identifiable {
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
    case looper         = 30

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
        case .looper: return "Looper"
        }
    }

    var tweakTweezLabels: (tweak: String, tweez: String) {
        switch self {
        case .vintageDigital: return ("RESOLUTION", "MOD DEPTH")
        case .crisscross: return ("DELAY TIME B", "CROSS AMOUNT")
        case .euclidean: return ("STEP FILL", "ROTATE")
        case .dualDelay: return ("RIGHT DELAY TIME", "RIGHT FEEDBACK")
        case .pitchEcho: return ("PITCH INTERVAL", "PITCH CENTS")
        case .adt: return ("DISTORTION", "MOD DEPTH")
        case .ducked: return ("THRESHOLD", "DUCKING AMOUNT")
        case .harmony: return ("KEY", "PITCH MODES")
        case .heliosphere: return ("REVERB MIX", "MOD DEPTH")
        case .transistor: return ("HEADROOM", "WOW & FLUTTER")
        case .cosmos: return ("HEADS SELECT", "WOW & FLUTTER")
        case .multiPass: return ("TAP PATTERN", "DELAY MODE")
        case .adriatic: return ("MOD RATE", "MOD DEPTH")
        case .elephantMan: return ("MOD DEPTH", "MODE")
        case .glitch: return ("PITCH", "GLITCH AMOUNT")
        case .looper: return ("ECHO MOD", "ECHO VOLUME")
        }
    }
}

// MARK: - Legacy Delay Models
enum LegacyModels: Int, CaseIterable, Identifiable {
    case digital     = 15
    case digitalMod  = 16
    case echoPlatter = 17
    case stereo      = 18
    case pingPong    = 19
    case reverse     = 20
    case dynamic     = 21
    case autoVol     = 22
    case tubeEcho    = 23
    case tapeEcho    = 24
    case multiHead   = 25
    case sweep       = 26
    case analog      = 27
    case analogMod   = 28
    case loResDelay  = 29
    case looper      = 30

    var id: Int { rawValue }

    var displayName: String {
        switch self {
        case .digital: return "Digital"
        case .digitalMod: return "Digital w/Mod"
        case .echoPlatter: return "Echo Platter"
        case .stereo: return "Stereo"
        case .pingPong: return "Ping Pong"
        case .reverse: return "Reverse"
        case .dynamic: return "Dynamic"
        case .autoVol: return "Auto Volume"
        case .tubeEcho: return "Tube Echo"
        case .tapeEcho: return "Tape Echo"
        case .multiHead: return "Multi Head"
        case .sweep: return "Sweep"
        case .analog: return "Analog"
        case .analogMod: return "Analog w/Mod"
        case .loResDelay: return "Lo Res Delay"
        case .looper: return "Looper"
        }
    }

    var tweakTweezLabels: (tweak: String, tweez: String) {
        switch self {
        case .digital: return ("BASS", "TREBLE")
        case .digitalMod: return ("MOD RATE", "MOD DEPTH")
        case .echoPlatter: return ("WOW & FLUTTER", "DRIVE")
        case .stereo: return ("RIGHT DELAY TIME", "RIGHT REPEATS")
        case .pingPong: return ("TIME OFFSET", "STEREO SPREAD")
        case .reverse: return ("MOD RATE", "MOD DEPTH")
        case .dynamic: return ("THRESHOLD", "DUCKING")
        case .autoVol: return ("MOD DEPTH", "SWELL TIME")
        case .tubeEcho: return ("WOW & FLUTTER", "DRIVE")
        case .tapeEcho: return ("BASS", "TREBLE")
        case .multiHead: return ("HEADS 1/2", "HEADS 3/4")
        case .sweep: return ("SWEEP RATE", "SWEEP DEPTH")
        case .analog: return ("BASS", "TREBLE")
        case .analogMod: return ("MOD RATE", "MOD DEPTH")
        case .loResDelay: return ("TONE", "RESOLUTION")
        case .looper: return ("ECHO MOD", "ECHO VOLUME")
        }
    }
}

// MARK: - Reverb Models
enum ReverbModels: Int, CaseIterable, Identifiable {
    case room         = 0
    case searchlights = 1
    case particleVerb = 2
    case doubleTank   = 3
    case octo         = 4
    case tile         = 5
    case ducking      = 6
    case plateaux     = 7
    case cave         = 8
    case plate        = 9
    case ganymede     = 10
    case chamber      = 11
    case hotSprings   = 12
    case hall         = 13
    case glitz        = 14
    case reverbOff    = 15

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

    var tweakLabel: String {
        switch self {
        case .room, .tile, .ducking, .cave, .plate, .chamber, .hall:
            return "PREDELAY"
        case .searchlights, .octo:
            return "INTENSITY"
        case .particleVerb:
            return "CONDITION"
        case .doubleTank, .ganymede, .glitz:
            return "MOD DEPTH"
        case .plateaux:
            return "PITCH MODES"
        case .hotSprings:
            return "SPRING COUNT"
        case .reverbOff:
            return "NONE"
        }
    }
}

// MARK: - Reverb Routing
enum ReverbRouting: Int, CaseIterable, Identifiable {
    case reverbDelay = 0
    case parallel    = 1
    case delayReverb = 2

    var id: Int { rawValue }

    var displayName: String {
        switch self {
        case .reverbDelay: return "Reverb → Delay"
        case .parallel: return "Parallel"
        case .delayReverb: return "Delay → Reverb"
        }
    }
}

// MARK: - Footswitch Status
enum FootswitchStatus {
    case off
    case green
    case dim
    case red

    var color: String {
        switch self {
        case .off: return "gray"
        case .green: return "green"
        case .dim: return "dimGreen"
        case .red: return "red"
        }
    }
}

// MARK: - Alt Button Status
enum AltButtonStatus {
    case white  // Modern delays
    case green  // Legacy delays
}

// MARK: - Time Subdivisions
enum TimeSubdivisions: Int, CaseIterable, Identifiable {
    case eighthTriplet  = 0
    case eighthFull     = 1
    case eighthDotted   = 2
    case quarterTriplet = 3
    case quarterFull    = 4
    case quarterDotted  = 5
    case halfTriplet    = 6
    case halfFull       = 7
    case halfDotted     = 8

    var id: Int { rawValue }

    var midiValue: Int {
        switch self {
        case .eighthTriplet: return 12
        case .eighthFull: return 25
        case .eighthDotted: return 38
        case .quarterTriplet: return 50
        case .quarterFull: return 64
        case .quarterDotted: return 75
        case .halfTriplet: return 89
        case .halfFull: return 102
        case .halfDotted: return 116
        }
    }

    var displayName: String {
        switch self {
        case .eighthTriplet: return "1/8T"
        case .eighthFull: return "1/8"
        case .eighthDotted: return "1/8."
        case .quarterTriplet: return "1/4T"
        case .quarterFull: return "1/4"
        case .quarterDotted: return "1/4."
        case .halfTriplet: return "1/2T"
        case .halfFull: return "1/2"
        case .halfDotted: return "1/2."
        }
    }
}

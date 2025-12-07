/*
 DL4II Control - Mac Edition

 LooperControlView.swift

 - Description: Looper transport controls (CC60-66 + Note mode)
 - Per DL4 MkII manual: Record/Overdub, Play/Stop, Play Once, Undo/Redo, Reverse, Half-Speed
 */

import SwiftUI

struct LooperControlView: View {
    @ObservedObject var midiManager: MIDIManager
    let channel: UInt8

    @State private var useNoteMode = false
    @State private var isRecording = false
    @State private var isPlaying = false
    @State private var isReversed = false
    @State private var isHalfSpeed = false

    var body: some View {
        VStack(spacing: 20) {
            // Header
            HStack {
                Text("LOOPER")
                    .font(.system(size: 16, weight: .bold, design: .rounded))
                    .foregroundColor(.orange)

                Spacer()

                // CC vs Note mode toggle
                Toggle("Note Mode", isOn: $useNoteMode)
                    .toggleStyle(.switch)
                    .controlSize(.small)
                    .font(.system(size: 11))
                    .foregroundColor(.gray)
            }

            // Main transport row
            HStack(spacing: 16) {
                LooperButton(
                    title: "REC/OVR",
                    subtitle: useNoteMode ? "C-1" : "CC60",
                    isActive: isRecording,
                    color: .red
                ) {
                    sendLooperCommand(.recordOverdub)
                    isRecording.toggle()
                }

                LooperButton(
                    title: "PLAY/STOP",
                    subtitle: useNoteMode ? "C#-1" : "CC61",
                    isActive: isPlaying,
                    color: .green
                ) {
                    sendLooperCommand(.playStop)
                    isPlaying.toggle()
                }

                LooperButton(
                    title: "PLAY ONCE",
                    subtitle: useNoteMode ? "D-1" : "CC62",
                    isActive: false,
                    color: .blue
                ) {
                    sendLooperCommand(.playOnce)
                }

                LooperButton(
                    title: "UNDO/REDO",
                    subtitle: useNoteMode ? "E-1" : "CC63",
                    isActive: false,
                    color: .yellow
                ) {
                    sendLooperCommand(.undoRedo)
                }
            }

            // Effects row
            HStack(spacing: 16) {
                LooperButton(
                    title: "REVERSE",
                    subtitle: useNoteMode ? "F#-1" : "CC65",
                    isActive: isReversed,
                    color: .purple
                ) {
                    sendLooperCommand(.reverse)
                    isReversed.toggle()
                }

                LooperButton(
                    title: "HALF SPEED",
                    subtitle: useNoteMode ? "G#-1" : "CC66",
                    isActive: isHalfSpeed,
                    color: .cyan
                ) {
                    sendLooperCommand(.halfSpeed)
                    isHalfSpeed.toggle()
                }

                Spacer()
            }

            // Note mode additional buttons
            if useNoteMode {
                Divider()
                    .background(Color.gray.opacity(0.3))

                Text("Note Mode Only")
                    .font(.system(size: 11, weight: .medium))
                    .foregroundColor(.gray)

                HStack(spacing: 16) {
                    LooperButton(
                        title: "RECORD",
                        subtitle: "D#-1",
                        isActive: false,
                        color: .red
                    ) {
                        sendNoteCommand(.record)
                    }

                    LooperButton(
                        title: "OVERDUB",
                        subtitle: "F-1",
                        isActive: false,
                        color: .orange
                    ) {
                        sendNoteCommand(.overdub)
                    }

                    LooperButton(
                        title: "PLAY",
                        subtitle: "G-1",
                        isActive: false,
                        color: .green
                    ) {
                        sendNoteCommand(.play)
                    }

                    LooperButton(
                        title: "STOP",
                        subtitle: "A-1",
                        isActive: false,
                        color: .gray
                    ) {
                        sendNoteCommand(.stop)
                    }
                }
            }

            // Info text
            Text("DL4 MkII does not send looper state — UI reflects last sent commands")
                .font(.system(size: 10))
                .foregroundColor(.gray.opacity(0.6))
                .multilineTextAlignment(.center)
        }
        .padding()
        .background(Color(white: 0.1))
        .cornerRadius(12)
    }

    // MARK: - Looper Commands
    enum LooperCommand {
        case recordOverdub, playStop, playOnce, undoRedo, reverse, halfSpeed
    }

    private func sendLooperCommand(_ command: LooperCommand) {
        if useNoteMode {
            // Send Note On
            let note: LooperMIDINote
            switch command {
            case .recordOverdub: note = .recordOverdubToggle
            case .playStop: note = .playStopToggle
            case .playOnce: note = .playOnce
            case .undoRedo: note = .undoRedoToggle
            case .reverse: note = .reverseToggle
            case .halfSpeed: note = .halfSpeedToggle
            }
            midiManager.sendNoteOn(channel: channel, note: note.rawValue, velocity: 127)
            // Send Note Off after brief delay
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.05) {
                midiManager.sendNoteOff(channel: channel, note: note.rawValue)
            }
        } else {
            // Send CC with value >= 64
            let cc: MIDIControlChange
            switch command {
            case .recordOverdub: cc = .looperRecordOverdub
            case .playStop: cc = .looperPlayStop
            case .playOnce: cc = .looperPlayOnce
            case .undoRedo: cc = .looperUndoRedo
            case .reverse: cc = .looperReverse
            case .halfSpeed: cc = .looperHalfSpeed
            }
            midiManager.sendControlChange(channel: channel, controller: cc.rawValue, value: 127)
        }
    }

    private func sendNoteCommand(_ note: LooperMIDINote) {
        midiManager.sendNoteOn(channel: channel, note: note.rawValue, velocity: 127)
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.05) {
            midiManager.sendNoteOff(channel: channel, note: note.rawValue)
        }
    }
}

// MARK: - Looper Button
struct LooperButton: View {
    let title: String
    let subtitle: String
    let isActive: Bool
    let color: Color
    let action: () -> Void

    @State private var isPressed = false

    var body: some View {
        Button(action: action) {
            VStack(spacing: 4) {
                ZStack {
                    RoundedRectangle(cornerRadius: 8)
                        .fill(isActive ? color : Color(white: 0.2))
                        .frame(width: 60, height: 40)
                        .shadow(color: isActive ? color.opacity(0.5) : .clear, radius: 6)

                    if isActive {
                        RoundedRectangle(cornerRadius: 8)
                            .stroke(color, lineWidth: 2)
                            .frame(width: 60, height: 40)
                    }
                }

                Text(title)
                    .font(.system(size: 9, weight: .bold, design: .rounded))
                    .foregroundColor(.white)

                Text(subtitle)
                    .font(.system(size: 8, weight: .medium, design: .monospaced))
                    .foregroundColor(.gray)
            }
        }
        .buttonStyle(.plain)
        .scaleEffect(isPressed ? 0.95 : 1.0)
    }
}

// MARK: - Preview
#Preview {
    LooperControlView(midiManager: MIDIManager(), channel: 0)
        .frame(width: 400)
        .padding()
        .background(Color(white: 0.08))
}

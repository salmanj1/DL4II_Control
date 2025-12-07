/*
 DL4II Control - Mac Edition

 DL4IIControlApp.swift

 - Description: Main application entry point
 - Based on original C# WPF version by David Molina Toro
 - Ported to SwiftUI for macOS
 */

import SwiftUI

@main
struct DL4IIControlApp: App {
    @StateObject private var midiManager = MIDIManager()

    var body: some Scene {
        WindowGroup {
            ContentView()
                .environmentObject(midiManager)
        }
        .windowStyle(.hiddenTitleBar)
        .windowResizability(.contentSize)
        .commands {
            // MIDI menu
            CommandGroup(after: .appSettings) {
                Menu("MIDI") {
                    Button("Refresh Devices") {
                        Task { @MainActor in
                            midiManager.refreshDeviceList()
                        }
                    }
                    .keyboardShortcut("r", modifiers: [.command])

                    Divider()

                    ForEach(midiManager.availableDevices) { device in
                        Button(device.name) {
                            Task { @MainActor in
                                midiManager.connectToDevice(named: device.name)
                            }
                        }
                    }
                }
            }
        }
    }
}

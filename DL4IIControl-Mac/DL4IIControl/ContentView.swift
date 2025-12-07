/*
 DL4II Control - Mac Edition

 ContentView.swift

 - Description: Main content view wrapper
 - Based on original C# WPF version by David Molina Toro
 - Ported to SwiftUI for macOS
 */

import SwiftUI

struct ContentView: View {
    @EnvironmentObject var midiManager: MIDIManager
    @StateObject private var viewModel = DeviceControlViewModel()

    var body: some View {
        DeviceControlView()
            .frame(minWidth: 1050, minHeight: 600)
            .onAppear {
                viewModel.setMIDIManager(midiManager)
            }
    }
}

#Preview {
    ContentView()
        .environmentObject(MIDIManager())
}

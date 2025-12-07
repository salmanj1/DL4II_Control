/*
 DL4II Control - Mac Edition

 MIDIManager.swift

 - Description: CoreMIDI wrapper for USB MIDI communication
 - Handles USB-C MIDI device connection and MIDI message sending
 - Based on original C# version by David Molina Toro
 - Ported to Swift for macOS using CoreMIDI
 */

import Foundation
import CoreMIDI
import Combine

@MainActor
class MIDIManager: ObservableObject {
    // MARK: - Published Properties
    @Published var isConnected: Bool = false
    @Published var errorMessage: String?
    @Published var availableDevices: [MIDIDeviceInfo] = []
    @Published var connectedDeviceName: String?

    // MARK: - MIDI References
    private var midiClient: MIDIClientRef = 0
    private var outputPort: MIDIPortRef = 0
    private var destinationEndpoint: MIDIEndpointRef = 0

    // MARK: - Configuration
    private var targetDeviceName: String = Constants.defaultMIDIDeviceName

    // MARK: - User Defaults Keys
    private let preferredDeviceKey = "preferredMIDIDevice"

    // MARK: - Connection Timer
    private var connectionTimer: Timer?
    private var commandQueue: [(UInt8, UInt8, UInt8)] = []  // (status, data1, data2)
    private var commandTimer: Timer?

    // MARK: - Initialization
    init() {
        setupMIDI()
        startConnectionMonitoring()
    }

    deinit {
        cleanup()
    }

    // MARK: - Setup
    private func setupMIDI() {
        // Create MIDI client
        let clientName = "DL4II Control" as CFString
        var notifyBlock: MIDINotifyBlock = { [weak self] notification in
            Task { @MainActor in
                self?.handleMIDINotification(notification)
            }
        }

        let status = MIDIClientCreateWithBlock(clientName, &midiClient, notifyBlock)

        if status != noErr {
            errorMessage = "Failed to create MIDI client: \(status)"
            return
        }

        // Create output port
        let portName = "DL4II Output" as CFString
        let portStatus = MIDIOutputPortCreate(midiClient, portName, &outputPort)

        if portStatus != noErr {
            errorMessage = "Failed to create MIDI output port: \(portStatus)"
            return
        }

        // Scan for devices
        refreshDeviceList()
    }

    // MARK: - Device Management
    func refreshDeviceList() {
        var devices: [MIDIDeviceInfo] = []

        let destinationCount = MIDIGetNumberOfDestinations()

        for i in 0..<destinationCount {
            let endpoint = MIDIGetDestination(i)

            if let name = getMIDIObjectName(endpoint) {
                devices.append(MIDIDeviceInfo(
                    name: name,
                    endpoint: endpoint,
                    index: i
                ))
            }
        }

        availableDevices = devices

        // Auto-connect to target device if found
        if !isConnected {
            connectToDevice(named: targetDeviceName)
        }
    }

    func connectToDevice(named name: String) {
        targetDeviceName = name

        // Save as preferred device
        UserDefaults.standard.set(name, forKey: preferredDeviceKey)

        // Find matching destination
        let destinationCount = MIDIGetNumberOfDestinations()

        for i in 0..<destinationCount {
            let endpoint = MIDIGetDestination(i)

            if let deviceName = getMIDIObjectName(endpoint),
               deviceName.contains(name) {
                destinationEndpoint = endpoint
                connectedDeviceName = deviceName
                isConnected = true
                errorMessage = nil
                print("Connected to MIDI device: \(deviceName)")
                return
            }
        }

        connectedDeviceName = nil
        isConnected = false
    }

    private func getMIDIObjectName(_ object: MIDIObjectRef) -> String? {
        var nameRef: Unmanaged<CFString>?
        let status = MIDIObjectGetStringProperty(object, kMIDIPropertyName, &nameRef)

        if status == noErr, let name = nameRef?.takeRetainedValue() {
            return name as String
        }

        return nil
    }

    // MARK: - Connection Monitoring
    private func startConnectionMonitoring() {
        connectionTimer = Timer.scheduledTimer(withTimeInterval: Constants.deviceConnectionPeriod, repeats: true) { [weak self] _ in
            Task { @MainActor in
                self?.checkConnection()
            }
        }

        commandTimer = Timer.scheduledTimer(withTimeInterval: Constants.deviceMIDIPeriod, repeats: true) { [weak self] _ in
            Task { @MainActor in
                self?.processCommandQueue()
            }
        }
    }

    private func checkConnection() {
        // Verify current connection is still valid
        if isConnected && destinationEndpoint != 0 {
            // Check if endpoint still exists
            let destinationCount = MIDIGetNumberOfDestinations()
            var found = false

            for i in 0..<destinationCount {
                if MIDIGetDestination(i) == destinationEndpoint {
                    found = true
                    break
                }
            }

            if !found {
                isConnected = false
                destinationEndpoint = 0
            }
        }

        // Try to reconnect if disconnected
        if !isConnected {
            refreshDeviceList()
        }
    }

    private func handleMIDINotification(_ notification: UnsafePointer<MIDINotification>) {
        switch notification.pointee.messageID {
        case .msgSetupChanged:
            refreshDeviceList()
        case .msgObjectAdded:
            refreshDeviceList()
        case .msgObjectRemoved:
            checkConnection()
        default:
            break
        }
    }

    // MARK: - Command Queue
    private func processCommandQueue() {
        guard isConnected, !commandQueue.isEmpty else { return }

        // Process one command at a time to match original timing behavior
        if let command = commandQueue.first {
            commandQueue.removeFirst()
            sendMIDIMessage(status: command.0, data1: command.1, data2: command.2)
        }
    }

    // MARK: - MIDI Sending
    func sendControlChange(channel: UInt8, controller: UInt8, value: UInt8) {
        let status: UInt8 = 0xB0 | (channel & 0x0F)
        queueCommand(status: status, data1: controller, data2: value)
    }

    func sendProgramChange(channel: UInt8, program: UInt8) {
        let status: UInt8 = 0xC0 | (channel & 0x0F)
        queueCommand(status: status, data1: program, data2: 0)
    }

    func sendNoteOn(channel: UInt8, note: UInt8, velocity: UInt8) {
        let status: UInt8 = 0x90 | (channel & 0x0F)
        queueCommand(status: status, data1: note, data2: velocity)
    }

    func sendNoteOff(channel: UInt8, note: UInt8, velocity: UInt8 = 0) {
        let status: UInt8 = 0x80 | (channel & 0x0F)
        queueCommand(status: status, data1: note, data2: velocity)
    }

    /// Send MIDI realtime messages (Clock, Start, Stop, etc.)
    /// These are single-byte messages: 0xF8 (Clock), 0xFA (Start), 0xFC (Stop)
    func sendMIDIRealtime(_ status: UInt8) {
        guard isConnected, destinationEndpoint != 0 else { return }

        var packet = MIDIPacket()
        packet.timeStamp = 0
        packet.length = 1
        packet.data.0 = status

        var packetList = MIDIPacketList(numPackets: 1, packet: packet)
        MIDISend(outputPort, destinationEndpoint, &packetList)
    }

    private func queueCommand(status: UInt8, data1: UInt8, data2: UInt8) {
        commandQueue.append((status, data1, data2))
    }

    private func sendMIDIMessage(status: UInt8, data1: UInt8, data2: UInt8) {
        guard isConnected, destinationEndpoint != 0 else {
            errorMessage = "Not connected to MIDI device"
            return
        }

        var packet = MIDIPacket()
        packet.timeStamp = 0
        packet.length = 3
        packet.data.0 = status
        packet.data.1 = data1
        packet.data.2 = data2

        var packetList = MIDIPacketList(numPackets: 1, packet: packet)

        let sendStatus = MIDISend(outputPort, destinationEndpoint, &packetList)

        if sendStatus != noErr {
            errorMessage = "Failed to send MIDI message: \(sendStatus)"
        } else {
            errorMessage = nil
        }
    }

    // MARK: - Cleanup
    private func cleanup() {
        connectionTimer?.invalidate()
        commandTimer?.invalidate()

        if outputPort != 0 {
            MIDIPortDispose(outputPort)
        }

        if midiClient != 0 {
            MIDIClientDispose(midiClient)
        }
    }
}

// MARK: - MIDI Device Info
struct MIDIDeviceInfo: Identifiable, Hashable {
    let name: String
    let endpoint: MIDIEndpointRef
    let index: Int

    var id: String { name }

    func hash(into hasher: inout Hasher) {
        hasher.combine(name)
        hasher.combine(index)
    }

    static func == (lhs: MIDIDeviceInfo, rhs: MIDIDeviceInfo) -> Bool {
        lhs.name == rhs.name && lhs.index == rhs.index
    }
}

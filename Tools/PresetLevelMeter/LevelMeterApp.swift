import SwiftUI
import AppKit
import AVFoundation

let dataRoot = URL(fileURLWithPath:ProcessInfo.processInfo.environment["PRESET_METER_DATA"] ?? "/Volumes/Alian/PresetLevelMeter-Data",isDirectory:true)
func number(_ value: Double?, _ unit: String = "") -> String { value.map { String(format:"%.1f%@",$0,unit) } ?? "—" }

final class MeterModel: ObservableObject {
    @Published var devices = [InputDevice]()
    @Published var deviceID: UInt32 = 0
    @Published var channel = 1
    @Published var preset = "DGT 01 Velvet Clean"
    @Published var guitar = "PRS SE DGT"
    @Published var setup = "FR-12 fixed mic position / fixed XR18 gain / fixed speaker volume"
    @Published var running = false
    @Published var reading: Reading?
    @Published var history = [Measurement]()
    @Published var referenceID: UUID?
    @Published var status = "Select the microphone interface and USB channel. No listening until you start a take."
    private let capture = AudioCapture()
    private var timer: Timer?
    private var activeDevice: InputDevice?
    private var terminationObserver: NSObjectProtocol?
    var reference: Measurement? { history.first { $0.id == referenceID } }
    var selectedDevice: InputDevice? { devices.first { $0.id == deviceID } }
    var delta: Double? {
        guard let device = activeDevice, let reading else { return nil }
        return suggestedAdjustment(reference:reference,measured:Measurement(date:Date(),preset:preset,guitar:guitar,setup:setup,device:device.name,channel:channel,reading:reading))
    }
    init() {
        terminationObserver = NotificationCenter.default.addObserver(forName:NSApplication.willTerminateNotification,object:nil,queue:.main) { [weak self] _ in self?.cancel() }
        refresh()
        let log = dataRoot.appendingPathComponent("measurements.jsonl")
        if let text = try? String(contentsOf:log,encoding:.utf8) {
            let decoder = JSONDecoder(); decoder.dateDecodingStrategy = .iso8601
            history = text.split(separator:"\n").compactMap { try? decoder.decode(Measurement.self,from:Data($0.utf8)) }
        }
    }
    func refresh() {
        guard !running else { return }
        devices = inputDevices()
        if !devices.contains(where:{$0.id == deviceID}) { deviceID = devices.first(where:{$0.name.localizedCaseInsensitiveContains("XR18") || $0.name.localizedCaseInsensitiveContains("X18")})?.id ?? 0 }
    }
    func start() {
        guard !running, let device = selectedDevice else { status = "Choose the XR18 audio device first."; return }
        guard !preset.trimmingCharacters(in:.whitespacesAndNewlines).isEmpty,
              !guitar.trimmingCharacters(in:.whitespacesAndNewlines).isEmpty,
              !setup.trimmingCharacters(in:.whitespacesAndNewlines).isEmpty else { status = "Fill in preset, guitar and setup before recording."; return }
        guard FileManager.default.fileExists(atPath:"/Volumes/Alian"), dataRoot.standardizedFileURL.path.hasPrefix("/Volumes/Alian/") else { status = "Alian is unavailable, or the log destination is not on Alian. Nothing was recorded."; return }
        switch AVCaptureDevice.authorizationStatus(for:.audio) {
        case .authorized: begin(device)
        case .notDetermined:
            AVCaptureDevice.requestAccess(for:.audio) { granted in DispatchQueue.main.async {
                if granted { self.begin(device) } else { self.status = "Microphone access was denied. Enable Preset Level Meter in System Settings → Privacy & Security → Microphone." }
            }}
        default: status = "Microphone access is disabled. Enable Preset Level Meter in System Settings → Privacy & Security → Microphone."
        }
    }
    private func begin(_ device: InputDevice) {
        do {
            try FileManager.default.createDirectory(at:dataRoot,withIntermediateDirectories:true)
            // Test the exact destination before capturing, with no internal-drive fallback.
            try Data().write(to:dataRoot.appendingPathComponent(".storage-check"),options:.atomic)
            try capture.start(device:device,channel:channel)
            activeDevice = device; reading = nil; running = true
            status = "Listening. Play the same 10–20 second riff; then Save Take. This app has no audio output."
            timer = Timer.scheduledTimer(withTimeInterval:0.25,repeats:true) { [weak self] _ in self?.tick() }
        } catch { status = error.localizedDescription }
    }
    private func tick() {
        let (result,error) = capture.snapshot(); reading = result
        if let error { cancel(); status = error; return }
        do { try writeLive(result) } catch { cancel(); status = "Logging stopped: \(error.localizedDescription)"; return }
        if result.seconds >= 60 { finish() }
    }
    func resetTake() {
        guard running else { return }; capture.resetMeasurement(); reading = nil
        status = "Measurement reset. Keep playing to measure only the new preset level."
    }
    func cancel() {
        timer?.invalidate(); timer = nil; capture.stop(); running = false
        // Avoid presenting a stale live take as if capture were still active.
        try? Data("{\"listening\":false}".utf8).write(to:dataRoot.appendingPathComponent("live.json"),options:.atomic)
        status = "Take stopped without adding a history entry."
    }
    func finish() {
        guard running, let device = activeDevice else { return }
        timer?.invalidate(); timer = nil
        capture.stop()
        let (result,error) = capture.snapshot(); reading = result; running = false
        guard error == nil else { status = error!; return }
        var entry = Measurement(date:Date(),preset:preset,guitar:guitar,setup:setup,device:device.name,channel:channel,reading:result,referenceID:referenceID)
        entry.suggestedDB = suggestedAdjustment(reference:reference,measured:entry)
        do {
            let encoder = JSONEncoder(); encoder.dateEncodingStrategy = .iso8601
            var data = try encoder.encode(entry); data.append(10)
            let url = dataRoot.appendingPathComponent("measurements.jsonl")
            if !FileManager.default.fileExists(atPath:url.path) { try Data().write(to:url,options:.withoutOverwriting) }
            let file = try FileHandle(forWritingTo:url); defer { try? file.close() }
            try file.seekToEnd(); try file.write(contentsOf:data); try file.synchronize()
            history.append(entry)
            try writeLive(result)
            status = entry.validForComparison ? "Saved take on Alian. Select Use as Reference on your preferred take, or measure another preset." : "Saved with a warning: use at least 3 seconds of audible, unclipped playing before comparing."
        } catch { status = "Take could not be saved: \(error.localizedDescription)" }
    }
    private func writeLive(_ value: Reading) throws {
        struct Live: Encodable {
            var updated: Date; var listening: Bool; var preset: String; var guitar: String
            var setup: String; var device: String; var channel: Int; var reading: Reading
            var referencePreset: String?; var suggestedDB: Double?
        }
        guard let device = activeDevice else { return }
        guard FileManager.default.fileExists(atPath:"/Volumes/Alian") else { throw CaptureError(message:"Alian was disconnected.") }
        let live = Live(updated:Date(),listening:running,preset:preset,guitar:guitar,setup:setup,device:device.name,channel:channel,reading:value,referencePreset:reference?.preset,suggestedDB:delta)
        let encoder = JSONEncoder(); encoder.dateEncodingStrategy = .iso8601; encoder.outputFormatting = [.prettyPrinted,.sortedKeys]
        try encoder.encode(live).write(to:dataRoot.appendingPathComponent("live.json"),options:.atomic)
    }
}
struct MeterView: View {
    @StateObject var model = MeterModel()
    var body: some View {
        VStack(alignment:.leading,spacing:16) {
            HStack { Text("Preset Level Meter").font(.largeTitle.bold()); Spacer(); Text(model.running ? "● LISTENING" : "READY").foregroundStyle(model.running ? .green : .secondary) }
            Text("Compare the same riff at a fixed mic position. Adjust presets in Stadium Edit.").foregroundStyle(.secondary)
            GroupBox("Microphone input — keep this XR18 channel out of every speaker mix") {
                HStack {
                    Picker("Device",selection:$model.deviceID) {
                        Text("Choose input device").tag(UInt32(0))
                        ForEach(model.devices) { Text("\($0.name) (\($0.channels) channels)").tag($0.id) }
                    }
                    Picker("USB channel",selection:$model.channel) { ForEach(1...max(1,model.selectedDevice?.channels ?? 1),id:\.self) { Text("\($0)").tag($0) } }.frame(width:160)
                    Button("Refresh") { model.refresh() }
                }.padding(8).disabled(model.running)
            }
            HStack { TextField("Preset name",text:$model.preset); TextField("Guitar",text:$model.guitar) }.disabled(model.running)
            TextField("Setup label — change if mic position, gain or speaker volume changes",text:$model.setup).disabled(model.running)
            HStack(spacing:30) {
                metric("Integrated",number(model.reading?.integratedLUFS),"LUFS")
                metric("Short-term (3 s)",number(model.reading?.shortTermLUFS),"LUFS")
                metric("Momentary",number(model.reading?.momentaryLUFS),"LUFS")
                metric("Average",number(model.reading?.rmsDBFS),"dBFS RMS")
                metric("Sample peak",number(model.reading?.samplePeakDBFS),"dBFS")
            }.frame(maxWidth:.infinity).padding().background(.quaternary,in:RoundedRectangle(cornerRadius:12))
            HStack {
                if model.running {
                    Button("Save Take") { model.finish() }.keyboardShortcut(.return,modifiers:[])
                    Button("Reset Take") { model.resetTake() }
                    Button("Cancel Take") { model.cancel() }
                } else { Button("Start Take") { model.start() }.keyboardShortcut(.return,modifiers:[]) }
                Text(number(model.reading?.seconds," s"))
                Spacer()
                Text(model.reading?.clippedSamples ?? 0 > 0 ? "CLIPPING — lower the XR18 preamp gain, then repeat all reference takes" : "No sample clipping detected").foregroundStyle(model.reading?.clippedSamples ?? 0 > 0 ? .red : .secondary)
            }
            Text(model.status).font(.callout).textSelection(.enabled).frame(minHeight:34,alignment:.topLeading)
            HStack {
                Text("Reference: \(model.reference?.preset ?? "choose a saved take below")").font(.headline)
                Spacer()
                Text(model.delta.map { String(format:"Suggested preset change: %+.1f dB",$0) } ?? "Suggested change: —").font(.headline)
            }
            ScrollView {
                LazyVStack(alignment:.leading,spacing:10) {
                    ForEach(model.history.reversed()) { take in
                        HStack {
                            VStack(alignment:.leading) {
                                Text(take.preset).bold()
                                Text("\(take.guitar) · \(take.date.formatted(date:.omitted,time:.shortened)) · \(number(take.reading.seconds," s"))").font(.caption).foregroundStyle(.secondary)
                            }.frame(width:240,alignment:.leading)
                            Text(number(take.reading.integratedLUFS," LUFS")).frame(width:110,alignment:.trailing)
                            Text(number(take.reading.rmsDBFS," dBFS")).frame(width:110,alignment:.trailing)
                            Text(suggestedAdjustment(reference:model.reference,measured:take).map { String(format:"%+.1f dB",$0) } ?? "—").frame(width:85)
                            Spacer()
                            Button(take.id == model.referenceID ? "Reference ✓" : "Use as Reference") { model.referenceID = take.id }.disabled(!take.validForComparison || model.running)
                            if !take.validForComparison { Text("Repeat take").foregroundStyle(.orange) }
                        }.padding(10).background(.quaternary,in:RoundedRectangle(cornerRadius:8))
                    }
                }
            }.frame(minHeight:140)
            Text("Digital levels are not room dB SPL. A close instrument mic supports relative comparisons; its frequency response and position affect the result. Keep gain, mic position and playing consistent. LUFS estimates perceived loudness; confirm by ear.").font(.caption).foregroundStyle(.secondary)
            HStack { Text("Logs: \(dataRoot.path)").font(.caption).textSelection(.enabled); Spacer(); Button("Show Logs") { NSWorkspace.shared.open(dataRoot) } }
        }.padding(24).frame(minWidth:1000,minHeight:740)
            .onChange(of:model.deviceID) { _,_ in model.channel = 1 }
    }
    func metric(_ title: String,_ value: String,_ unit: String) -> some View {
        VStack(alignment:.leading) { Text(title).font(.caption).foregroundStyle(.secondary); Text(value).font(.system(size:29,weight:.semibold,design:.monospaced)); Text(unit).font(.caption) }.frame(maxWidth:.infinity,alignment:.leading)
    }
}
final class MeterAppDelegate: NSObject, NSApplicationDelegate {
    func applicationShouldTerminateAfterLastWindowClosed(_ sender: NSApplication) -> Bool { true }
}
@main struct LevelMeterApp: App {
    @NSApplicationDelegateAdaptor(MeterAppDelegate.self) var delegate
    init() {
        if CommandLine.arguments.contains("--self-test") { selfTest(); exit(0) }
        if CommandLine.arguments.contains("--devices") {
            for device in inputDevices() { print("\(device.name)\t\(device.channels) input channels") }
            exit(0)
        }
    }
    var body: some Scene { WindowGroup { MeterView() }.defaultSize(width:1060,height:780) }
}

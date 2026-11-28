#if DEBUG
import Foundation
import StadiumNetwork
import StadiumProtocol

/// Opt-in physical handoff qualification. Ephemeral helper; no pairing/settings writes.
@MainActor func verifyOfficialEditorHandoff(_ monitor:StadiumMonitor) async {
    let directory=FileManager.default.urls(for:.documentDirectory,in:.userDomainMask)[0]
    let report=directory.appendingPathComponent("official-handoff-check.json")
    func record(_ value:[String:Any]) {
        if let data=try? JSONSerialization.data(withJSONObject:value) {try? data.write(to:report,options:.atomic)}
    }
    guard let expected=ProcessInfo.processInfo.environment["STADIUM_HANDOFF_HELPER_NAME"],!expected.isEmpty else{record(["stage":"missing explicit helper"]);return}
    record(["stage":"discovering"])
    let hub=BluetoothEditorHub.shared;hub.search();defer{hub.stopSearch()}
    do {
        var chosen:UUID?
        for _ in 0..<100 {
            try Task.checkCancellation()
            for helper in hub.helpers {
                if let info=try? await hub.information(helper.id),info.name==expected {chosen=helper.id;break}
            }
            if chosen != nil {break};try await Task.sleep(for:.milliseconds(250))
        }
        guard let chosen else{throw ProtocolError.invalid("The explicitly selected handoff helper was not found.")}
        let pair=try await PedalBridgeConnection.automaticBluetooth(chosen)
        monitor.connect(host:pair.host,route:.bridge,bridgePair:pair)
        for _ in 0..<240 {if monitor.connected {break};try await Task.sleep(for:.milliseconds(250))}
        guard monitor.connected,let before=monitor.snapshot else{throw ProtocolError.invalid("Initial handoff connection did not complete.")}
        let initialConnection=monitor.connectionID
        let original=before.rawEditBuffer
        try original.write(to:directory.appendingPathComponent("official-handoff-before.bin"),options:.atomic)
        record(["stage":"ready","connected":true,"bluetooth":pair.bluetooth])
        for _ in 0..<480 {if !monitor.connected,monitor.errorText != nil {break};try await Task.sleep(for:.milliseconds(250))}
        guard !monitor.connected,monitor.errorText != nil else{throw ProtocolError.invalid("Official editor did not interrupt the active session.")}
        record(["stage":"notice","connected":false,"notice":true])
        for _ in 0..<480 {if monitor.connected {break};try await Task.sleep(for:.milliseconds(250))}
        guard monitor.connected,let after=monitor.snapshot else{throw ProtocolError.invalid("OK did not restore the editor connection.")}
        let unchanged=after.rawEditBuffer==original && after.presetID==before.presetID && after.activeSnapshot==before.activeSnapshot && after.dirty==before.dirty
        try after.rawEditBuffer.write(to:directory.appendingPathComponent("official-handoff-after.bin"),options:.atomic)
        record(["stage":"complete","connected":true,"freshConnection":monitor.connectionID != initialConnection,"toneUnchanged":unchanged,"bluetooth":pair.bluetooth])
    }catch {record(["stage":"failed","error":error.localizedDescription])}
}
#endif

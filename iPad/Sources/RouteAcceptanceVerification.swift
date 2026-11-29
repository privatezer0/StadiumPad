#if DEBUG
import Foundation
import StadiumProtocol
import StadiumNetwork

/// Explicitly opted-in spare-only hardware qualification, never included in Release.
@MainActor func verifyRouteAcceptance(_ monitor:StadiumMonitor)async->[String:Any] {
    let folder=FileManager.default.urls(for:.documentDirectory,in:.userDomainMask)[0]
    let report=folder.appendingPathComponent("route-acceptance-\(UUID().uuidString).json")
    var checks:[String]=[],failure:String?,source:DeviceSnapshot?,spare:Int?
    guard ProcessInfo.processInfo.environment["STADIUM_SPARE_AUTHORIZATION"]=="owner-approved-spare-and-restore",let session=monitor.routeAcceptanceSession else{return ["passed":false,"error":"Explicit spare authorization and connection required."]}
    func record() {try? JSONSerialization.data(withJSONObject:["checks":checks,"failure":failure ?? "","at":Date().timeIntervalSince1970],options:.prettyPrinted).write(to:report,options:.atomic)}
    func check(_ ok:Bool,_ label:String)throws {guard ok else{throw ProtocolError.invalid(label)};checks.append(label);record()}
    func native(_ v:Value)throws->Value {
        var root=v.object,cg=v["cg__"].object,e=v["cg__"]["entt"].object,ctm=e["ctm_",default:.null].object
        let targets=e["trgs",default:.null].items,index=ctm["stid",default:.null].items
        let ids=targets.compactMap{$0["id__"].integer},indices=index.compactMap(\.integer)
        guard ids.count==targets.count,indices.count==index.count,Set(ids).count==ids.count,Set(indices).count==indices.count,Set(ids)==Set(indices) else{throw ProtocolError.invalid("Ambiguous native target table.")}
        e["trgs"] = .array(targets.sorted{($0["id__"].integer ?? -1)<($1["id__"].integer ?? -1)})
        ctm["stid"] = .array(index.sorted{($0.integer ?? -1)<($1.integer ?? -1)});e["ctm_"] = .object(ctm);cg["entt"] = .object(e);root["cg__"] = .object(cg);return .object(root)
    }
    monitor.busy=true;defer{monitor.busy=false}
    var saved:Data?,inventory:[PresetSlot]=[]
    do {
        let original=try await session.snapshot();source=original
        try check(!original.dirty,"Original source clean; unsaved edits will not be discarded")
        guard let id=original.presetID else{throw ProtocolError.invalid("Missing source location.")}
        saved=try await session.read(.contentData(id)).data;guard saved != nil else{throw ProtocolError.invalid("Saved native backup unavailable.")}
        inventory=try await session.userPresets().filter{!$0.empty && ($0.contentID ?? 0)>0};record()
        let copy=try await session.copyCurrent(name:"iPad Route QA",expectedID:id,backups:monitor.routeAcceptanceBackups)
        spare=copy.preset.contentID;try JSONEncoder().encode(copy).write(to:report.appendingPathExtension("spare.json"),options:.atomic)
        try check(spare != nil && spare != id && !inventory.contains{$0.contentID==spare},"New empty spare verified")
        var state=try await session.openPreservedCopy(copy)
        guard let block=state.blocks.first(where:{b in monitor.definitions(b).contains{p in p.key.lowercased().contains("bass") && p.type=="f" && !p.harness}}),let p=monitor.definitions(block).first(where:{$0.key.lowercased().contains("bass") && $0.type=="f" && !$0.harness}),let value=block.value(p),let number=value.numeric else{throw ProtocolError.invalid("Safe Bass parameter unavailable on spare.")}
        let baseline=state
        state=try await session.setBlockEnabled(context:state.context(for:block),enabled:!block.enabled,expected:block.enabled,backups:monitor.routeAcceptanceBackups)
        guard let changed=state.blocks.first(where:{$0.id==block.id}) else{throw ProtocolError.closed}
        try check(changed.enabled != block.enabled,"Power toggle confirmed on pedal")
        state=try await session.setBlockEnabled(context:state.context(for:changed),enabled:block.enabled,expected:changed.enabled,backups:monitor.routeAcceptanceBackups)
        guard let current=state.blocks.first(where:{$0.id==block.id}) else{throw ProtocolError.closed}
        let delta=(p.maximum-p.minimum)*0.01,desired:Value = .number(number+delta<=p.maximum ? number+delta:number-delta)
        state=try await session.setParameter(context:state.context(for:current),definition:p,value:desired,expected:value,backups:monitor.routeAcceptanceBackups)
        guard let edited=state.blocks.first(where:{$0.id==block.id}),let live=edited.value(p) else{throw ProtocolError.closed}
        try check(sameParameterValue(live,try p.validated(desired)),"Bass edit confirmed on pedal")
        state=try await session.setParameter(context:state.context(for:edited),definition:p,value:value,expected:live,backups:monitor.routeAcceptanceBackups)
        try check(state.blocks==baseline.blocks,"Every block and parameter restored on spare")
        state=try await session.savePreset(expectedID:spare!,backups:monitor.routeAcceptanceBackups)
        try check(!state.dirty,"Only new spare saved and read back")
        let after=try await session.userPresets().filter{!$0.empty && ($0.contentID ?? 0)>0 && $0.contentID != spare}
        try check(after==inventory,"All existing saved preset references preserved")
    }catch {failure=error.localizedDescription;record()}
    // Restore only the captured original from the verified spare, never an unrelated selection.
    if let original=source,let id=original.presetID {
        do {
            var state=try await session.snapshot()
            try check(state.presetID==id || spare != nil && state.presetID==spare,"Restoration context still owned")
            if state.presetID != id {state=try await session.loadPreset(id,expectedID:state.presetID!,discardingChangesWith:monitor.routeAcceptanceBackups)}
            if state.activeSnapshot != original.activeSnapshot {state=try await session.activateSnapshot(original.activeSnapshot,expectedID:id,expectedSnapshot:state.activeSnapshot,backups:monitor.routeAcceptanceBackups)}
            for _ in 0..<4 {if try native(state.editBuffer)==native(original.editBuffer){break};try await Task.sleep(for:.milliseconds(250));state=try await session.snapshot()}
            try check(state.presetID==id && state.activeSnapshot==original.activeSnapshot && state.dirty==original.dirty,"Original location scene and clean state restored")
            try check(try native(state.editBuffer)==native(original.editBuffer),"Complete original native settings restored")
            if let saved {try check(try await session.read(.contentData(id)).data==saved,"Original saved native bytes untouched")}
            monitor.snapshot=state
        }catch {failure=(failure.map{$0+"; "} ?? "")+"Restoration: "+error.localizedDescription}
    }
    record();return ["passed":failure==nil,"checks":checks,"error":failure ?? ""]
}
#endif

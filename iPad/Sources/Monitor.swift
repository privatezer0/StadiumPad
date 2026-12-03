import SwiftUI
import UIKit
import Network
import StadiumProtocol
import StadiumNetwork

@MainActor final class StadiumMonitor:ObservableObject {
    private var reconnectAfterNotice:(()->Void)?
    func chooseConnectionAfterError(){reconnectAfterNotice=nil;errorText=nil;stop(reason:"choose connection after error")}
    func acknowledgeError(){errorText=nil;let retry=reconnectAfterNotice;reconnectAfterNotice=nil;retry?()}
    func watchOfficialEditor()async {
        while !Task.isCancelled {
            let anotherEditor=await OfficialEditor.refresh()
            if (connected || connecting),anotherEditor {interruptForEditor()}
            do{try await Task.sleep(for:.milliseconds(500))}catch{return}
        }
    }
    private func interruptForEditor(_ detail:String?=nil){
        let host=currentHost,port=currentPort,route=connectionRoute,pair=activeBridgePair,interface=currentNetworkInterface
        stop(reason:"editor handoff")
        reconnectAfterNotice={ [weak self] in self?.connect(host:host,port:port,route:route,interface:interface,bridgePair:pair) }
        status=detail ?? "StadiumPad released the pedal for another editor."
        errorText=StadiumConnectionHelp.editorConflict
    }
    @Published var connectionID=UUID()
    @Published private(set) var bridgeConnection:PedalBridgeConnection?
    var bridgeMatrixAvailable:Bool {connected && bridgeConnection?.matrixAvailable==true}
    private var disconnectTask:Task<Void,Never>?
    private var lastStopReason=""
    private var activeBridgePair:PedalBridgePair?
    private let hybridDiscovery=StadiumDiscovery()
    private var matrixLease:PedalBridgeMatrixSession?
    private var matrixLeaseTask:Task<Void,Never>?
    private var hybridDirect=false
    private var bridgeReconnectTask:Task<Void,Never>?
    @Published private(set) var reconnectingBridge=false
    var tabletTransport:String {
        guard connected else{return "No connection"}
        if hybridDirect{return "Hybrid"}
        if !hybridDirect,activeBridgePair != nil{return "Full PedalBridge"}
        return connectionRoute == .usb || connectionInterface.contains("USB/Ethernet") ? "USB":"Wi-Fi"
    }
    func waitForHelperRestart(){
        guard activeBridgePair?.bluetooth==true else{return}
        // The server closes the old lease; fail() reconnects with fresh state only.
        status="PedalBridge is restarting…"
    }
    private var bridgeResumePair:PedalBridgePair?
    func pauseForBackground() {
        let pair=connectionRoute.usesHelper ? activeBridgePair:nil
        stop(reason:"background");bridgeResumePair=pair
    }
    func resumeFromBackground() {
        guard let pair=bridgeResumePair else{return}
        bridgeResumePair=nil
        guard !connected,!connecting else{return}
        // A new lease and fresh snapshot only. Interrupted edits never replay.
        connect(host:pair.host,route:connectionRoute,bridgePair:pair)
    }
    @Published var currentHost=""
    @Published var connectionRoute:StadiumConnectionRoute = .automatic
    @Published var connectionInterface="Disconnected"
    @Published var tunerRequested=false
    @Published var tunerReference:Double?
    #if DEBUG
    private(set) var tunerAcknowledgments:[Bool]=[]
    #endif
    @Published var status="Connect to your Stadium to view its current preset."
    @Published var snapshot:DeviceSnapshot?
    // Presentation only. Native transaction contexts always use snapshot.
    @Published private(set) var pendingScene:Int?
    @Published private(set) var sceneSwitching=false
    private var sceneIntents=SceneIntentBuffer()
    private var sceneTask:Task<Void,Never>?
    private var sceneConfirmed:Int?
    var displayedScene:Int {pendingScene ?? snapshot?.activeSnapshot ?? 0}
    var canSelectScene:Bool {connected && (!busy || sceneSwitching)}
    @Published private(set) var pendingPreset:PresetSlot?
    @Published private(set) var pendingBlockOrder:[SignalBlock]?
    @Published var connected=false
    @Published var connecting=false
    private(set) var lastEvent:Date?
    private var matrixPresentations:Set<UUID>=[]
    func beginMatrixPresentation()->UUID {let id=UUID();matrixPresentations.insert(id);return id}
    func endMatrixPresentation(_ id:UUID){matrixPresentations.remove(id)}
    #if DEBUG
    var debugMatrixPresentationCount:Int {matrixPresentations.count}
    #endif
    @Published var focusedBlock:StadiumBlockFocus?
    private(set) var focusedPresetID:Int?
    private(set) var selectionRememberedAt=Date.distantPast
    private var currentNetworkInterface:NWInterface?
    private var currentPort:UInt16=2001
    @Published var presets:[PresetSlot]=[]
    @Published var presetFolders:[PresetFolder]=[]
    @Published var factoryPresets:[PresetSlot]=[]
    @Published var cloneHierarchy:Value = .null
    @Published var libraryEntries:[Int:[LibraryEntry]]=[:]
    @Published var presetContainer = -2
    @Published var globalEQ:GlobalEQState?
    private var eqCommitTask:Task<Void,Never>?
    private var eqViewRevision:UInt64=0
    @Published var commandProperties:[String:Value]=[:]
    let commandCatalog:[String:[CommandParameter]] = {
        guard let url=Bundle.main.url(forResource:"CommandCatalog",withExtension:"json"),let data=try? Data(contentsOf:url) else{return [:]}
        return (try? JSONDecoder().decode([String:[CommandParameter]].self,from:data)) ?? [:]
    }()
    @Published var stompProperties:[String:Value]=[:]
    @Published private(set) var parameterEditing=false
    private var parameterIntents=ParameterIntentBuffer()
    @Published private var editorBusy=false
    private var matrixWriting=false
    var busy:Bool {get{editorBusy || matrixWriting}set{editorBusy=newValue}}
    @Published var errorText:String?
    @Published var lastAction:String?
    @Published var lastCopy:PreservedPreset?
    let backups=PresetBackupStore(root:FileManager.default.urls(for:.documentDirectory,in:.userDomainMask)[0].appendingPathComponent("Preset Backups"))
    let catalog:[String:ModelDefinition] = {
        guard let url=Bundle.main.url(forResource:"ParameterCatalog",withExtension:"json"),let data=try? Data(contentsOf:url),let catalog=try? JSONDecoder().decode([String:ModelDefinition].self,from:data) else{return [:]};return catalog
    }()
    let focusCatalog:[String:FocusDefinition] = {
        guard let url=Bundle.main.url(forResource:"FocusCatalog",withExtension:"json"),let data=try? Data(contentsOf:url) else{return [:]}
        return (try? JSONDecoder().decode([String:FocusDefinition].self,from:data)) ?? [:]
    }()
    func applyFocus(context:EditContext,changes:[FocusChange],expected:[String:Value])async throws {
        guard !busy,connected,let current=session else{throw ProtocolError.invalid("Finish the current update before adjusting Focus.")}
        busy=true;defer{busy=false};let token=generation
        let batch=try changes.map {change -> ParameterChange in
            guard let old=expected[change.definition.identity] else{throw ProtocolError.invalid("A Focus parameter is unavailable on this device.")}
            return ParameterChange(definition:change.definition,value:change.value,expected:old)
        }
        do {
            let after=try await current.setParameters(context:context,changes:batch,backups:backups)
            guard token==generation else{throw CancellationError()}
            snapshot=after;lastAction="Focus tone updated · unsaved";report()
        } catch {if token==generation {lastAction=nil};throw error}
    }
    private var worker:Task<Void,Never>?
    private var subscriber:Task<Void,Never>?
    private var refreshTask:Task<Void,Never>?
    private var pendingFocus:StadiumBlockFocus?
    private var liveRevision=0
    private var session:StadiumSession?
    private var generation=UUID()
    let names:[String:String] = {
        guard let url=Bundle.main.url(forResource:"ModelNames",withExtension:"json"),let data=try? Data(contentsOf:url),let names=try? JSONDecoder().decode([String:String].self,from:data) else{return [:]};return names
    }()
    func blockName(_ block:SignalBlock)->String {catalog[String(block.model)]?.name ?? names[String(block.model)] ?? "Effect block \(block.position)"}
    func connect(host:String,port:UInt16=2001,route:StadiumConnectionRoute = .automatic,interface:NWInterface?=nil,bridgePair:PedalBridgePair?=nil) {
        guard !busy else{return}
        stop(reason:"new connection");activeBridgePair=bridgePair;connectionRoute=route;connectionID=UUID();currentHost=host;currentPort=port;currentNetworkInterface=interface;snapshot=nil;presets=[];presetFolders=[];factoryPresets=[];libraryEntries=[:];stompProperties=[:];commandProperties=[:];globalEQ=nil;lastCopy=nil;lastAction=nil
        if OfficialEditor.running(){interruptForEditor();return}
        let token=UUID();generation=token
        lastEvent=nil;let current=StadiumSession();session=current;connecting=true;status="Connecting…"
        let previousDisconnect=disconnectTask
        worker=Task {
            do {
                await previousDisconnect?.value
                try Task.checkCancellation()
                let bridge:PedalBridgeConnection?
                if route.usesHelper {guard let bridgePair else{throw ProtocolError.invalid("Choose PedalBridge first.")};bridge=try await PedalBridgeConnection.open(bridgePair)}else{bridge=nil}
                var directState:DeviceSnapshot?
                if route == .hybrid,let bridge {directState=try await connectDirectHybrid(current,bridge:bridge)}
                #if DEBUG
                let eqTrace:TraceRecorder?
                if ProcessInfo.processInfo.environment["STADIUM_TRACE_MATRIX"]=="1" {
                    let folder=FileManager.default.urls(for:.documentDirectory,in:.userDomainMask)[0]
                    eqTrace=try TraceRecorder(path:folder.appendingPathComponent("matrix-events-"+UUID().uuidString+".jsonl").path,maximumBytes:2*1024*1024,channels:[Int(port)])
                }else if ProcessInfo.processInfo.environment["STADIUM_TRACE_GLOBAL_EQ"]=="1" {
                    let folder=FileManager.default.urls(for:.documentDirectory,in:.userDomainMask)[0]
                    eqTrace=try TraceRecorder(path:folder.appendingPathComponent("global-eq-wire-"+UUID().uuidString+".jsonl").path,maximumBytes:8*1024*1024)
                }else{eqTrace=nil}
                if directState==nil {try await current.connect(host:host,port:port,trace:eqTrace,route:route,interface:interface,bridge:bridge)}
                #else
                if directState==nil {try await current.connect(host:host,port:port,route:route,interface:interface,bridge:bridge)}
                #endif
                let state:DeviceSnapshot
                if let directState {state=directState}else{state=try await current.snapshot()}
                if let bridge {guard FileCompanion.deviceID(state.product)==bridge.deviceID else{throw ProtocolError.invalid("The Stadium connected to PedalBridge changed. Reconnect before editing.")}}
                guard generation==token,!Task.isCancelled else{await current.disconnect();return}
                hybridDirect=directState != nil
                let directInterface=await current.connectionInterface();bridgeConnection=hybridDirect ? nil:bridge;connectionInterface=hybridDirect ? "Hybrid · direct Stadium Wi-Fi":bridge.map{"Full PedalBridge · "+$0.upstream} ?? directInterface;snapshot=state;connecting=false;connected=true;status="Connected · \(connectionInterface)";report()
                if hybridDirect,let pair=bridgePair {maintainMatrixBridge(pair:pair,identity:FileCompanion.deviceID(state.product) ?? "",token:token)}
                subscriber=Task {
                    do {
                        while !Task.isCancelled {
                            let event=try await current.event(timeout:8)
                            guard generation==token,!Task.isCancelled else{return}
                            lastEvent=Date()
                            if let update=StadiumLiveUpdate.decode(event) {
                                liveRevision+=1
                                if case .selection(let path,let position)=update {
                                    let focus=StadiumBlockFocus(path:path,position:position);pendingFocus=focus
                                    if snapshot?.blocks.contains(where:{$0.path-1==path && $0.position==position})==true {focusedPresetID=snapshot?.presetID;focusedBlock=focus}
                                }
                                refreshFromEvent(current,token:token)
                            }
                            report()
                        }
                    } catch {if generation==token,!Task.isCancelled {fail(error)}}
                }
                while !Task.isCancelled {
                    try await Task.sleep(for:.seconds(5))
                    if busy || !matrixPresentations.isEmpty {continue}
                    let state=try await current.snapshot(product:state.product)
                    guard generation==token,!Task.isCancelled else{return}
                    if sceneSwitching {continue}
                    snapshot=state
                    if refreshTask==nil,let focus=pendingFocus,state.blocks.contains(where:{$0.path-1==focus.path && $0.position==focus.position}) {focusedPresetID=state.presetID;focusedBlock=focus;rememberExternalSelection(focus,in:state);pendingFocus=nil}
                    report()
                }
            } catch {if generation==token,!Task.isCancelled {fail(error)}}
        }
    }
    private func connectDirectHybrid(_ current:StadiumSession,bridge:PedalBridgeConnection)async throws->DeviceSnapshot? {
        #if DEBUG
        if ProcessInfo.processInfo.arguments.contains("--verify-hybrid-no-wifi") {return nil}
        #endif
        status="Looking for direct Stadium Wi-Fi…";hybridDiscovery.search()
        defer{hybridDiscovery.stop()}
        for _ in 0..<12 {try Task.checkCancellation();if !hybridDiscovery.devices.isEmpty {break};try await Task.sleep(for:.milliseconds(150))}
        for device in hybridDiscovery.devices.prefix(4) {
            do {
                try await current.connect(host:device.host,port:device.port,route:.wifi)
                let state=try await current.snapshot()
                guard FileCompanion.deviceID(state.product)==bridge.deviceID else{await current.disconnect();continue}
                return state
            }catch is CancellationError {throw CancellationError()}
            catch {await current.disconnect()}
        }
        status="Stadium Wi-Fi unavailable · using Full PedalBridge…";return nil
    }
    private func maintainMatrixBridge(pair:PedalBridgePair,identity:String,token:UUID) {
        matrixLeaseTask=Task {
            while generation==token,!Task.isCancelled {
                var ownedLease:PedalBridgeMatrixSession?
                do {
                    let bridge=try await PedalBridgeConnection.open(pair)
                    guard generation==token,!Task.isCancelled else{return}
                    guard bridge.deviceID==identity else{throw ProtocolError.invalid("PedalBridge is connected to another Stadium.")}
                    if !bridge.matrixAvailable {bridgeConnection=nil;try await Task.sleep(for:.seconds(3));continue}
                    let lease=try await bridge.matrixSession(identity:identity)
                    ownedLease=lease
                    guard generation==token,!Task.isCancelled else{await lease.close();return}
                    matrixLease=lease;bridgeConnection=bridge;report()
                    try await lease.waitForDisconnect()
                }catch {}
                await ownedLease?.close()
                guard generation==token,!Task.isCancelled else{return}
                matrixLease=nil;bridgeConnection=nil;report();try? await Task.sleep(for:.seconds(2))
            }
        }
    }
    private func refreshFromEvent(_ current:StadiumSession,token:UUID) {
        guard refreshTask==nil else{return}
        refreshTask=Task {
            do {
                try await Task.sleep(for:.milliseconds(60))
                for _ in 0..<3 {
                    while (busy || !matrixPresentations.isEmpty) && !Task.isCancelled {try await Task.sleep(for:.milliseconds(75))}
                    guard generation==token,!Task.isCancelled else{return}
                    let revision=liveRevision
                    let state=try await current.snapshot(product:snapshot?.product)
                    guard generation==token,!Task.isCancelled else{return}
                    if sceneSwitching {continue}
                    snapshot=state
                    if revision==liveRevision,let focus=pendingFocus {
                        if state.blocks.contains(where:{$0.path-1==focus.path && $0.position==focus.position}) {focusedPresetID=state.presetID;focusedBlock=focus;rememberExternalSelection(focus,in:state)}
                        pendingFocus=nil
                    }
                    report()
                    if revision==liveRevision {break}
                }
            } catch {if generation==token,!Task.isCancelled {fail(error)}}
            if generation==token {refreshTask=nil}
        }
    }
    #if DEBUG
    func prepareUSBSpare(name:String,expectedID:Int)async throws->PreservedPreset {
        guard connected,connectionRoute == .usb,connectionInterface=="USB/Ethernet",!busy,let session,snapshot?.presetID==expectedID else{throw ProtocolError.invalid("USB spare-copy context changed.")}
        let token=generation;busy=true;defer{busy=false}
        let copy=try await session.copyCurrent(name:name,expectedID:expectedID,backups:backups)
        guard token==generation else{throw CancellationError()};return copy
    }
    func readUSBSource()async throws->DeviceSnapshot {guard connected,let session else{throw ProtocolError.closed};return try await session.snapshot()}
    func readUSBSavedSource(_ id:Int)async throws->Data {
        guard connected,let session,snapshot?.presetID==id,let data=try await session.read(.contentData(id)).data else{throw ProtocolError.invalid("Source saved bytes are unavailable.")};return data
    }
    func matrixProperty()async throws->Value {guard connected,let session else{throw ProtocolError.closed};return try await session.read(.matrixMixer)}
    func matrixMIDIProperty()async throws->Value {guard connected,let session else{throw ProtocolError.closed};return try await session.read(.matrixMIDI)}
    #endif
    func readMatrixLevels()async throws->MatrixGuitarLevels {
        guard connected,let session else{throw ProtocolError.closed}
        let token=generation
        let value=try await session.matrixGuitarLevels()
        guard generation==token else{throw CancellationError()};return value
    }
    func navigateMatrixPanel(_ command:MatrixPanelCommand,channel:Int,send:@Sendable @escaping (Int)async throws->Void)async throws {
        guard connected,!busy,let session else{throw ProtocolError.invalid("Finish the current update before selecting an output.")};let token=generation
        matrixWriting=true;defer{if generation==token {matrixWriting=false;if matrixPresentations.isEmpty {objectWillChange.send()}}}
        try await session.navigateMatrixPanel(command,channel:channel,send:send)
        guard token==generation else{throw CancellationError()}
    }
    func matrixPanelChannel()async throws->Int {
        guard connected,let session else{throw ProtocolError.closed};let token=generation
        let channel=try await session.matrixPanelChannel();guard generation==token else{throw CancellationError()};return channel
    }
    func matrixChannels()async throws->[Int] {
        guard connected,let session else{throw ProtocolError.closed};let token=generation
        let channels=try await session.matrixMIDIChannels();guard generation==token else{throw CancellationError()};return channels
    }
    func setMatrixGuitar(output:Int,midi:Int,expected:MatrixGuitarLevels,channel:Int,send:@Sendable @escaping ()async throws->Void)async throws->MatrixGuitarLevels {
        guard connected,let session else{throw ProtocolError.closed};let token=generation
        let state=try await session.setMatrixGuitar(output:output,midi:midi,expected:expected,channel:channel,send:send)
        guard generation==token else{throw CancellationError()};return state
    }
    func matrixConsoleLive(_ base:MatrixConsoleState)async throws->MatrixConsoleState {
        guard connected,let session else{throw ProtocolError.closed}
        return try await session.matrixConsoleLive(base)
    }
    func readMatrixConsole()async throws->MatrixConsoleState {
        guard connected,let session else{throw ProtocolError.closed};let token=generation
        let state=try await session.matrixConsole();guard generation==token else{throw CancellationError()};return state
    }
    func setMatrixConsole(_ command:MatrixConsoleCommand,expected:MatrixConsoleState,channel:Int,send:@Sendable @escaping ()async throws->Void)async throws->MatrixConsoleState {
        guard connected,!busy,let session else{throw ProtocolError.invalid("Finish the current editor update before adjusting Matrix.")};let token=generation
        matrixWriting=true;defer{if generation==token {matrixWriting=false;if matrixPresentations.isEmpty {objectWillChange.send()}}}
        let state=try await session.setMatrixConsole(command,expected:expected,channel:channel,send:send)
        guard generation==token else{throw CancellationError()};return state
    }
    func clearMatrixSolos(_ command:MatrixClearSolosCommand,expected:MatrixConsoleState,channel:Int,send:@Sendable @escaping ()async throws->Void)async throws->MatrixConsoleState {
        guard connected,!busy,let session else{throw ProtocolError.invalid("Finish the current editor update before clearing solos.")}
        let token=generation;matrixWriting=true;defer{if token==generation {matrixWriting=false;if matrixPresentations.isEmpty {objectWillChange.send()}}}
        let state=try await session.clearMatrixSolos(command,expected:expected,channel:channel,send:send)
        guard token==generation else{throw CancellationError()};return state
    }
    func stop(reason:String="requested") {
        sceneTask?.cancel();sceneTask=nil;sceneIntents.clear();pendingScene=nil;sceneConfirmed=nil;sceneSwitching=false
        parameterIntents.clear();parameterEditing=false;pendingPreset=nil;pendingBlockOrder=nil
        lastStopReason=reason
        hybridDiscovery.stop();matrixLeaseTask?.cancel();matrixLeaseTask=nil
        let oldMatrixLease=matrixLease;matrixLease=nil;hybridDirect=false
        bridgeReconnectTask?.cancel();bridgeReconnectTask=nil;reconnectingBridge=false
        activeBridgePair=nil;bridgeResumePair=nil
        eqCommitTask?.cancel();eqCommitTask=nil
        generation=UUID();matrixWriting=false;editorBusy=false;refreshTask?.cancel();refreshTask=nil;pendingFocus=nil;focusedBlock=nil;focusedPresetID=nil;worker?.cancel();worker=nil;subscriber?.cancel();subscriber=nil
        let closeTuner=reason != "editor handoff" && tunerRequested;tunerRequested=false
        let old=session;let previous=disconnectTask
        disconnectTask=Task {await previous?.value;await oldMatrixLease?.close();if let old {if closeTuner {try? await old.setTuner(false)};await old.disconnect()}}
        session=nil;bridgeConnection=nil;connected=false;connecting=false;status="Disconnected. Last received values remain visible.";report()
    }
    private func selectionKey(_ state:DeviceSnapshot)->String? {
        RememberedBlockSelection.storageKey(product:state.product,endpoint:"\(currentHost):\(currentPort)",presetID:state.presetID)
    }
    private func rememberExternalSelection(_ focus:StadiumBlockFocus,in state:DeviceSnapshot) {
        guard UserDefaults.standard.object(forKey:"followStadiumSelection") as? Bool ?? true else{return}
        let previous=rememberedSelection(in:state)
        let slot=previous?.path==focus.path+1 && previous?.position==focus.position ? (previous?.slot ?? 0):0
        if let block=state.blocks.first(where:{$0.path-1==focus.path && $0.position==focus.position && $0.slot==slot}) {rememberSelection(block,in:state)}
    }
    func rememberSelection(_ block:SignalBlock,in state:DeviceSnapshot) {
        guard let key=selectionKey(state),state.blocks.contains(block),let data=try? JSONEncoder().encode(RememberedBlockSelection(block)) else{return}
        UserDefaults.standard.set(data,forKey:key);selectionRememberedAt=Date()
    }
    func rememberedSelection(in state:DeviceSnapshot)->SignalBlock? {
        guard let key=selectionKey(state),let data=UserDefaults.standard.data(forKey:key),data.count<512,let memory=try? JSONDecoder().decode(RememberedBlockSelection.self,from:data) else{return nil}
        return memory.resolve(in:state.blocks)
    }
    func selectBlock(context:EditContext)async {
        guard !busy,connected,let current=session else{return}
        busy=true;defer{busy=false};let token=generation
        do {let after=try await current.selectBlock(context:context);guard generation==token else{return};snapshot=after;lastAction="Block selected on Stadium";report()}
        catch {if generation==token {errorText=error.localizedDescription;lastAction=nil}}
    }
    func definitions(_ block:SignalBlock)->[ParameterDefinition] {catalog[String(block.model)]?.parameters.filter{$0.focusOnly != true && block.value($0) != nil} ?? []}
    func setBlockEnabled(context:EditContext,enabled:Bool,expected:Bool)async {
        guard connected,!busy,let current=session else{return}
        busy=true;defer{busy=false};let token=generation
        do {let state=try await current.setBlockEnabled(context:context,enabled:enabled,expected:expected,backups:backups);guard generation==token else{return};snapshot=state;lastAction="Block power updated · unsaved";report()}
        catch {if generation==token {errorText=error.localizedDescription;lastAction=nil;stop(reason:"unconfirmed edit")}}
    }
    func edit(context:EditContext,definition:ParameterDefinition,value:Value,expected:Value) async {
        guard connected,let current=session,!busy || parameterEditing else{return}
        do {try parameterIntents.append(context:context,definition:definition,value:value,expected:expected)}
        catch {errorText=error.localizedDescription;return}
        if parameterEditing {return}
        busy=true;parameterEditing=true;let token=generation
        defer{if generation==token {parameterIntents.clear();parameterEditing=false;busy=false}}
        while let intent=parameterIntents.take() {
            do {
                let state=try await current.setParameter(context:intent.context,definition:intent.definition,value:intent.value,expected:intent.expected,backups:backups)
                guard generation==token else{return}
                parameterIntents.confirmed(intent);snapshot=state;lastAction="\(intent.definition.name) updated · unsaved";report()
            }catch {
                if generation==token {parameterIntents.clear();errorText=error.localizedDescription;lastAction=nil;stop(reason:"unconfirmed edit")}
                return
            }
        }
    }
    func save(expectedID:Int?=nil)async {
        guard !busy,connected,let current=session,let currentID=snapshot?.presetID else{return};let id=expectedID ?? currentID
        guard currentID==id else{errorText="The preset changed after you opened Save. Review the current preset before saving.";return}
        busy=true;defer{busy=false};let token=generation
        do {let state=try await current.savePreset(expectedID:id,backups:backups);guard generation==token else{return};snapshot=state;lastAction="Saved to \(state.location.label) · \(state.presetName)";report()}
        catch {if generation==token {errorText=error.localizedDescription;lastAction=nil;stop(reason:"unconfirmed edit")}}
    }
    func copy(name:String,expectedID:Int?=nil)async {
        guard !busy,connected,let current=session,let id=snapshot?.presetID else{return}
        guard expectedID==nil || expectedID==id else{errorText="The preset changed. Reopen Save Copy before copying it.";return}
        busy=true;defer{busy=false};let token=generation
        do {
            let copy=try await current.copyCurrent(name:name,expectedID:id,backups:backups)
            lastCopy=copy
            guard generation==token else{return};lastAction="Copy saved in \(copy.preset.label) · \(copy.preset.name)"
            do {let state=try await current.openPreservedCopy(copy);guard generation==token else{return};snapshot=state;report()}
            catch {if generation==token {errorText=error.localizedDescription}}
        } catch {if generation==token {errorText=error.localizedDescription}}
    }
#if DEBUG
    func focusStoredBytesForVerification(_ id:Int)async throws->Data {
        guard connected,let current=session,let state=snapshot,state.presetID==id,state.presetName=="StadiumPad Focus Test",let bytes=try await current.read(.contentData(id)).data else{throw ProtocolError.invalid("Only the reviewed Focus spare may be inspected.")}
        return bytes
    }
    func storedSpareForVerification(_ id:Int)async throws->DeviceSnapshot {
        guard connected,let current=session,let state=snapshot,state.presetID==id,state.presetName=="StadiumPad Move Test",let bytes=try await current.read(.contentData(id)).data else{throw ProtocolError.invalid("Only the reviewed reorder test spare may be inspected.")}
        return DeviceSnapshot(product:state.product,editBuffer:try MessagePack.decode(bytes),preset:state.preset,activeSnapshot:state.activeSnapshot,rawEditBuffer:bytes,origin:state.origin)
    }
#endif
    func reorder(context:EditContext,to:Int)async->SignalBlock? {
        guard !busy,connected,let current=session,let before=snapshot else{return nil}
        let definitions=Dictionary(uniqueKeysWithValues:catalog.values.map{($0.id,$0)})
        do {pendingBlockOrder=try BlockReorderPlan(state:before,context:context,to:to,models:definitions).expected}
        catch {errorText=error.localizedDescription;return nil}
        let token=generation;busy=true;defer{if generation==token {pendingBlockOrder=nil;busy=false}}
        do {
            let after=try await current.reorderBlock(context:context,to:to,models:definitions,backups:backups)
            guard generation==token else{return nil};snapshot=after;lastAction="Block rearranged · unsaved";report()
            return after.blocks.first{$0.path-1==context.path && $0.position==to && $0.blockID==context.blockID && $0.slot==0}
        } catch {if generation==token {errorText=error.localizedDescription};return nil}
    }
    func replace(context:EditContext,destination:ModelDefinition)async->SignalBlock? {
        guard !busy,connected,let current=session,let source=catalog[String(context.modelID)] else{return nil}
        busy=true;defer{busy=false};let token=generation
        do {
            let state=try await current.replaceModel(context:context,source:source,destination:destination,backups:backups)
            guard generation==token else{return nil};snapshot=state;lastAction="\(destination.name) selected · unsaved";report()
            return state.blocks.first{$0.path-1==context.path && $0.position==context.position && $0.slot==context.slot}
        } catch {if generation==token {errorText=error.localizedDescription;lastAction=nil;stop(reason:"unconfirmed edit")};return nil}
    }
    #if DEBUG
    var debugSceneRecall:((Int)async throws->Void)?
    var debugSceneRead:(()async throws->DeviceSnapshot)?
    @Published var debugSceneSent:[Int]=[]
    private var debugConfirmedScene=0
    func prepareSceneHarness() {
        let scenes=(0..<8).map {Value.object(["si__":.int(Int64($0)),"name":.string("Scene \($0+1)"),"vald":.bool(true)])}
        snapshot=DeviceSnapshot(product:.null,editBuffer:.object(["cg__":.object(["entt":.object(["snps":.array(scenes)])])]),preset:.object(["cid_":.int(11),"name":.string("Scene responsiveness test")]),activeSnapshot:0)
        session=StadiumSession();connected=true
        debugSceneRecall={ [weak self] target in
            guard let self else{throw CancellationError()};self.debugSceneSent.append(target)
            try await Task.sleep(for:.seconds(4))
            if ProcessInfo.processInfo.arguments.contains("--scene-harness-fail") {throw ProtocolError.invalid("Synthetic scene rejection")}
            self.debugConfirmedScene=target
        }
        debugSceneRead={ [weak self] in
            guard let self,var state=self.snapshot else{throw CancellationError()}
            state.activeSnapshot=self.debugConfirmedScene;return state
        }
    }
    #endif
    private func recallScene(_ target:Int,current:StadiumSession,context:DeviceSnapshot)async throws {
        #if DEBUG
        if let debugSceneRecall {try await debugSceneRecall(target);return}
        #endif
        try await current.selectPerformanceSnapshot(target,from:context)
    }
    private func readSceneState(_ current:StadiumSession)async throws->DeviceSnapshot {
        #if DEBUG
        if let debugSceneRead {return try await debugSceneRead()}
        #endif
        return try await current.snapshot()
    }
    // Synchronous presentation at the tap, independent of transport/readback.
    func requestScene(_ index:Int,expectedID:Int?=nil,expectedSnapshot:Int?=nil) {
        guard canSelectScene,let current=session,let state=snapshot,let id=state.presetID,
              state.snapshots.contains(where:{$0.id==index && $0.defined}) else{return}
        guard (expectedID==nil || expectedID==id),sceneSwitching || expectedSnapshot==nil || expectedSnapshot==state.activeSnapshot else {
            errorText="The preset or scene changed. Reopen Scenes.";return
        }
        let requested=sceneIntents.request(index,confirmed:sceneConfirmed ?? state.activeSnapshot)
        pendingScene=sceneIntents.selected ?? (sceneSwitching ? sceneConfirmed:nil)
        guard requested else{return}
        guard !sceneSwitching else{return}
        sceneSwitching=true;sceneConfirmed=state.activeSnapshot;busy=true;errorText=nil
        let token=generation
        // Scene recall never saves preset content. Preserve the last confirmed
        // live bytes off the command path; all destructive edits keep full backups.
        if !state.rawEditBuffer.isEmpty {Task {
            do {try await backups.retain(contentID:state.preset["rcid"].integer ?? id,name:state.presetName+" (live)",data:state.rawEditBuffer)}
            catch {if generation==token {errorText="The local scene recovery copy could not be retained: \(error.localizedDescription)"}}
        }}
        sceneTask=Task {
            var confirmed=state.activeSnapshot,context=state
            defer {if generation==token {sceneIntents.clear();pendingScene=nil;sceneConfirmed=nil;sceneSwitching=false;busy=false;sceneTask=nil}}
            do {
                while generation==token {
                    try Task.checkCancellation()
                    if let target=sceneIntents.take(confirmed:confirmed) {
                        try await recallScene(target,current:current,context:context)
                        guard generation==token else{return}
                        confirmed=target;sceneConfirmed=target;sceneIntents.confirm(target)
                        // Keep the selected tile lit while the complete native
                        // state refreshes. Never put a predicted scene in snapshot.
                        pendingScene=sceneIntents.selected ?? confirmed
                        continue
                    }
                    let after=try await readSceneState(current)
                    guard generation==token else{return}
                    guard after.presetID==id else{throw ProtocolError.invalid("The preset changed. Pending scenes were cleared.")}
                    snapshot=after;context=after;confirmed=after.activeSnapshot;sceneConfirmed=confirmed
                    if sceneIntents.selected==nil {
                        lastAction="Scene \(confirmed+1) · \(after.snapshots.first{$0.id==confirmed}?.name ?? "")";report();return
                    }
                }
            } catch {
                guard generation==token else{return}
                sceneIntents.clear();pendingScene=nil;sceneSwitching=false;lastAction=nil
                // A sent recall is uncertain, never replay it or queued taps.
                // Restore presentation only from a fresh native read.
                if let fresh=try? await readSceneState(current),generation==token {snapshot=fresh}
                if generation==token {errorText=error.localizedDescription}
            }
        }
    }
    func activate(_ index:Int,expectedID:Int?=nil,expectedSnapshot:Int?=nil)async {
        requestScene(index,expectedID:expectedID,expectedSnapshot:expectedSnapshot)
        await sceneTask?.value
    }
    func setTuner(_ enabled:Bool)async {
        // Navigation must not silently drop tuner entry/exit while another editor
        // operation is busy. StadiumSession serializes these explicit commands
        // through the same FIFO transaction lock as all other device operations.
        guard connected,let current=session else{return};let token=generation
        tunerRequested=enabled
        do {
            try await current.setTuner(enabled);guard generation==token else{return}
            #if DEBUG
            tunerAcknowledgments.append(enabled)
            #endif
            lastAction=enabled ? "Tuner open command acknowledged · read pitch on Stadium":"Tuner exit acknowledged"
            if enabled {
                let values=try await current.read(.tunerProperties);guard generation==token else{return}
                tunerReference=values["vals"].items.first{$0["key_"].text=="global.tuner.reference.pitch"}?["val_"].numeric
            }
        } catch {if generation==token {errorText=error.localizedDescription}}
    }
    func refreshGlobalEQ()async {
        guard !busy,connected,let current=session else{return};let token=generation,revision=eqViewRevision
        do {let value=try await current.globalEQ();guard token==generation,revision==eqViewRevision else{return};globalEQ=value
            #if DEBUG
            if ProcessInfo.processInfo.arguments.contains("--observe-global-eq") {
                let folder=FileManager.default.urls(for:.documentDirectory,in:.userDomainMask)[0]
                let report:[String:Any] = ["receivedAt":Date().timeIntervalSince1970,"settings":value.value.json]
                try JSONSerialization.data(withJSONObject:report).write(to:folder.appendingPathComponent("global-eq-observed.json"),options:.atomic)
            }
            #endif
        }catch is CancellationError {}catch {if token==generation && !Task.isCancelled {errorText=error.localizedDescription}}
    }
    func editGlobalEQ(_ expected:GlobalEQState,_ output:EQOutput,_ operation:GlobalEQOperation,live:Bool=false)async->Bool {
        eqCommitTask?.cancel();eqCommitTask=nil
        #if DEBUG
        reportEQEdit("requested",expected,output,operation)
        #endif
        guard !busy,connected,let current=session else{return false};busy=true;eqViewRevision &+= 1;defer{busy=false};let token=generation
        do {let value:GlobalEQState
            if live {value=try await current.stageGlobalEQ(expected:expected,output:output,operation:operation,backups:backups)}else{value=try await current.editGlobalEQ(expected:expected,output:output,operation:operation,backups:backups)}
            guard token==generation else{return false};globalEQ=value;lastAction=live ? "Global EQ live":"Global EQ \(output.name) updated"
            #if DEBUG
            reportEQEdit(live ? "live-acknowledged":"stored-readback-confirmed",expected,output,operation)
            #endif
            return true}
        catch {
            #if DEBUG
            reportEQEdit("failed",expected,output,operation,error:error.localizedDescription)
            #endif
            if token==generation {errorText=error.localizedDescription};return false}
    }
    func finishGlobalEQGesture(output:EQOutput) {
        guard connected,let current=session,let expected=globalEQ else{return}
        eqCommitTask?.cancel();let token=generation
        eqCommitTask=Task {
            do {
                guard let value=try await current.commitGlobalEQ(expected:expected),token==generation,!Task.isCancelled else{return}
                globalEQ=value;lastAction="Global EQ updated"
                #if DEBUG
                reportEQEdit("stored-readback-confirmed",expected,output,.parameters([]))
                #endif
            }catch is CancellationError {}catch {
                if token==generation && !Task.isCancelled {
                    #if DEBUG
                    reportEQEdit("commit-failed",expected,output,.parameters([]),error:error.localizedDescription)
                    #endif
                    errorText=error.localizedDescription
                }
            }
        }
    }
    #if DEBUG
    func waitForGlobalEQConfirmation()async {await eqCommitTask?.value}
    private func reportEQEdit(_ stage:String,_ expected:GlobalEQState,_ output:EQOutput,_ operation:GlobalEQOperation,error:String?=nil) {
        guard ProcessInfo.processInfo.environment["STADIUM_TRACE_GLOBAL_EQ"]=="1" else{return}
        let updates=(try? operation.liveUpdates(in:expected,output:output)) ?? []
        var report:[String:Any] = ["diagnosticSchema":2,"build":Bundle.main.object(forInfoDictionaryKey:"CFBundleVersion") as? String ?? "unknown","at":Date().timeIntervalSince1970,"stage":stage,"busy":busy,"connected":connected,"output":output.rawValue,"settings":expected.value.json,"updates":updates.map{["key":$0.key,"value":$0.value.json]}]
        if let error {report["error"]=error}
        let folder=FileManager.default.urls(for:.documentDirectory,in:.userDomainMask)[0]
        do {
            let data=try JSONSerialization.data(withJSONObject:report,options:.sortedKeys)
            try data.write(to:folder.appendingPathComponent("global-eq-last-edit.json"),options:.atomic)
            if stage.contains("failed") {try data.write(to:folder.appendingPathComponent("global-eq-last-failure.json"),options:.atomic)}
        }catch {try? Data(error.localizedDescription.utf8).write(to:folder.appendingPathComponent("global-eq-diagnostic-error.txt"),options:.atomic)}
    }
    #endif
    func editCommand(_ context:CommandContext,_ operation:CommandCenterOperation)async->Bool {
        guard !busy,connected,let current=session else{return false};busy=true;defer{busy=false};let token=generation
        do {let state=try await current.editCommand(context:context,operation:operation,backups:backups);guard token==generation else{return false};snapshot=state;lastAction="Command assignment updated · unsaved";report();return true}
        catch {if token==generation {errorText=error.localizedDescription};return false}
    }
    func replaceCommands(expected:DeviceSnapshot,copies:[CommandCopy])async->Bool {
        guard !busy,connected,let current=session else{return false};busy=true;defer{busy=false};let token=generation
        do {let state=try await current.replaceCommands(expected:expected,copies:copies,backups:backups);guard token==generation else{return false};snapshot=state;lastAction="Command layout updated · unsaved";report();return true}
        catch {if token==generation {errorText=error.localizedDescription};return false}
    }
    func setStompAppearance(_ context:CommandContext,_ appearance:StompAppearance)async->Bool {
        guard !busy,connected,let current=session else{return false};busy=true;defer{busy=false};let token=generation
        do {let state=try await current.setStompAppearance(context:context,appearance:appearance,backups:backups);guard token==generation else{return false};snapshot=state;await refreshStompProperties();lastAction="Stomp appearance updated · unsaved";return true}
        catch {if token==generation {errorText=error.localizedDescription};return false}
    }
    func refreshCommandProperties()async {
        guard connected,let current=session else{return};let token=generation
        do {let values=try await current.read(.commandProperties);guard token==generation else{return};commandProperties=Dictionary(uniqueKeysWithValues:values["vals"].items.compactMap{row in row["key_"].text.map{($0,row["val_"])}})}catch {if token==generation {commandProperties=[:]}}
    }
    func refreshStompProperties()async {
        guard connected,let session,let id=snapshot?.presetID else{return};let token=generation
        do {let response=try await session.read(.stompProperties);guard generation==token,snapshot?.presetID==id else{return};var properties:[String:Value]=[:];for item in response["vals"].items {if let key=item["key_"].text {properties[key]=item["val_"]}};stompProperties=properties}
        catch {if generation==token {stompProperties=[:]}}
    }
    func createScene(_ index:Int,expectedID:Int,expectedSnapshot:Int)async->Bool {
        guard !busy,connected,let current=session else{return false};busy=true;defer{busy=false};let token=generation
        do {let state=try await current.createSnapshot(index,expectedID:expectedID,expectedSnapshot:expectedSnapshot,backups:backups);guard generation==token else{return false};snapshot=state;lastAction="Scene \(index+1) created · unsaved";report();return true}
        catch {if generation==token {errorText=error.localizedDescription};return false}
    }
    func press(_ plan:StompPlan)async->Bool {
        guard !busy,connected,let current=session else{return false};busy=true;defer{busy=false};let token=generation
        do {let state=try await current.pressStomp(plan,backups:backups);guard generation==token else{return false};snapshot=state;lastAction="Stomp \(plan.bank.uppercased())\(plan.number) · assigned effects updated";report();return true}
        catch {if generation==token {errorText=error.localizedDescription;lastAction=nil;stop(reason:"unconfirmed edit")};return false}
    }
    func readLibraryFolder(_ id:Int)async throws {
        guard connected,let session else{throw ProtocolError.closed};let token=generation
        let value=try await session.read(.container(id));guard generation==token else{throw CancellationError()}
        libraryEntries[id]=value.items.compactMap(LibraryEntry.init)
    }
    func refreshInventory()async throws {
        guard let session else{throw ProtocolError.closed};let token=generation
        for container in [-1,-2,-3,-4,-5,-6,-7,-8,-10,-11,-13,-14,-22,-23,-24,-25] {
            let value=try await session.read(.container(container));guard generation==token else{throw ProtocolError.closed};libraryEntries[container]=value.items.compactMap(LibraryEntry.init)
            if container == -1 {factoryPresets=value.items.map(PresetSlot.init).filter{($0.contentID ?? 0)>0}}
        }
        var folders:[PresetFolder]=[]
        for entry in libraryEntries[-5] ?? [] {
            let contents=try await session.read(.container(entry.id));guard generation==token else{throw ProtocolError.closed}
            let reference:Value = .object(["cid_":.int(Int64(entry.id)),"type":.int(1003),"posi":.int(Int64(entry.position)),"name":.string(entry.name)])
            if let folder=PresetFolder(reference:reference,contents:contents) {folders.append(folder)}
        }
        presetFolders=folders
        let clones=try await session.read(.cloneHierarchy);guard generation==token else{throw ProtocolError.closed};cloneHierarchy=clones
    }
    func library()async throws->[PresetSlot] {
        guard let session else{throw ProtocolError.closed}
        let token=generation;let container=presetContainer
        let fetched=try await session.presetLibrary(container:container)
        guard generation==token,presetContainer==container else{throw ProtocolError.closed}
        presets=fetched.filter{($0.contentID ?? 0)>0 && $0.type==2}.sorted{($0.position ?? 0)<($1.position ?? 0)}
        return fetched
    }
    func load(_ preset:PresetSlot)async->Bool {
        guard !busy,connected,let current=session,let id=preset.contentID,let expected=snapshot?.presetID else{return false}
        let token=generation;pendingPreset=preset;busy=true;defer{if generation==token {pendingPreset=nil;busy=false}}
        do {let state=try await current.loadPreset(id,expectedID:expected,discardingChangesWith:backups);guard generation==token else{return false};snapshot=state;lastAction="Opened \(preset.label) · \(preset.name)";report();return true}
        catch {if generation==token {errorText=error.localizedDescription};return false}
    }
    #if DEBUG
    var routeAcceptanceSession:StadiumSession? {session}
    var routeAcceptanceBackups:PresetBackupStore {backups}
    func benchmarkReadTiming()async throws->[String:Double] {
        guard connected,!busy,let current=session else{throw ProtocolError.closed}
        busy=true;defer{busy=false}
        return try await current.benchmarkSnapshotReads()
    }
    #endif
    private func fail(_ error:Error) {
        guard !(error is CancellationError) else{return}
        if error.localizedDescription.localizedCaseInsensitiveContains("Helix Stadium is open") || error.localizedDescription.localizedCaseInsensitiveContains("Another editor is using Stadium") {
            interruptForEditor();report();return
        }
        let host=currentHost,port=currentPort,route=connectionRoute,pair=activeBridgePair,interface=currentNetworkInterface
        stop(reason:"connection interrupted")
        reconnectAfterNotice={ [weak self] in self?.connect(host:host,port:port,route:route,interface:interface,bridgePair:pair) }
        status="The Stadium connection ended."
        if let native=error as? ProtocolError,case .localNetworkDenied=native {errorText=StadiumConnectionHelp.message(for:route,localNetworkBlocked:true)}
        else {errorText=StadiumConnectionHelp.message(for:route)}
        report()
    }
    private func report() {
        guard ProcessInfo.processInfo.environment["STADIUM_VERIFY"]=="1" else{return}
        let object:[String:Any]=["presetID":snapshot?.presetID ?? -1,"presetName":snapshot?.presetName ?? "","lastAction":lastAction ?? "","stopReason":lastStopReason,"error":errorText ?? "","captureRequested":ProcessInfo.processInfo.arguments.contains("--capture-bluetooth-ui"),"verifyBluetoothRequested":ProcessInfo.processInfo.arguments.contains("--verify-bluetooth"),"connected":connected,"connectionID":connectionID.uuidString,"tabletTransport":tabletTransport,"applicationState":UIApplication.shared.applicationState.rawValue,"firmware":snapshot?.firmware ?? "","blocks":snapshot?.blocks.count ?? 0,"snapshot":snapshot?.activeSnapshot ?? -1,"receivedEvent":lastEvent != nil,"dirty":snapshot?.dirty ?? false,"focusPath":focusedBlock?.path ?? -1,"focusPosition":focusedBlock?.position ?? -1,"namedParameters":snapshot?.blocks.reduce(0){$0+definitions($1).count} ?? 0,"at":Date().timeIntervalSince1970,"status":status]
        do {
            let root=FileManager.default.urls(for:.applicationSupportDirectory,in:.userDomainMask)[0].appendingPathComponent("StadiumRemote")
            try FileManager.default.createDirectory(at:root,withIntermediateDirectories:true)
            try JSONSerialization.data(withJSONObject:object,options:.prettyPrinted).write(to:root.appendingPathComponent("verification.json"),options:.atomic)
        } catch {print("Could not write the local verification report.")}
    }
}
struct StadiumDevice:Identifiable {var id:String;var host:String;var port:UInt16;var interface:NWInterface?=nil;var dashboardPort:UInt16?=nil;var dashboardURL:URL? {guard let dashboardPort else{return nil};var c=URLComponents();c.scheme="https";c.host=host;c.port=Int(dashboardPort);return c.url}}
@MainActor final class StadiumDiscovery:NSObject,ObservableObject,@preconcurrency NetServiceBrowserDelegate,@preconcurrency NetServiceDelegate {
    @Published var devices:[StadiumDevice]=[]
    @Published var searching=false
    @Published var error:String?
    private let browser=NetServiceBrowser()
    private let serviceType:String
    private var pending:[NetService]=[]
    private var timer:Task<Void,Never>?
    private var wifiBrowser:NWBrowser?
    private var wifiResolutions:[String:NWConnection]=[:]
    private var searchID=UUID()
    init(serviceType:String="_stadiumserver._tcp.") {self.serviceType=serviceType;super.init();browser.delegate=self}
    func search() {
        stop();devices=[];error=nil;searching=true
        if serviceType=="_stadiumserver._tcp." {searchWiFi()}
        else {browser.searchForServices(ofType:serviceType,inDomain:"local.")}
        timer=Task {try? await Task.sleep(for:.seconds(6));if !Task.isCancelled {stop()}}
    }
    func stop() {
        searchID=UUID();timer?.cancel();timer=nil;browser.stop()
        wifiBrowser?.cancel();wifiBrowser=nil
        for connection in wifiResolutions.values {connection.cancel()};wifiResolutions=[:]
        for service in pending {service.stop()};pending=[];searching=false
    }
    private func searchWiFi() {
        // A pedal can advertise the same hostname over USB and Wi-Fi. Resolve
        // the service on Wi-Fi and retain that verified numeric endpoint instead
        // of resolving its hostname again later through a different interface.
        let token=searchID,parameters=NWParameters.tcp
        parameters.requiredInterfaceType = .wifi
        let finder=NWBrowser(for:.bonjour(type:"_stadiumserver._tcp",domain:"local."),using:parameters)
        finder.browseResultsChangedHandler={[weak self] results,_ in Task{@MainActor in
            guard let self,self.searchID==token else{return}
            for result in results {
                guard case .service(let name,_,_,_)=result.endpoint,self.wifiResolutions[name]==nil else{continue}
                let settings=NWParameters.tcp;settings.requiredInterfaceType = .wifi
                if let interface=result.interfaces.first(where:{$0.type == .wifi}) {settings.requiredInterface=interface}
                let connection=NWConnection(to:result.endpoint,using:settings);self.wifiResolutions[name]=connection
                connection.stateUpdateHandler={[weak self,weak connection] state in Task{@MainActor in
                    guard let self,self.searchID==token,let connection else{return}
                    if case .ready=state,let path=connection.currentPath,path.usesInterfaceType(.wifi),case .hostPort(let host,let port)=path.remoteEndpoint {
                        let interface=result.interfaces.first(where:{$0.type == .wifi}) ?? path.availableInterfaces.first(where:{$0.type == .wifi})
                        let device=StadiumDevice(id:name,host:String(describing:host),port:port.rawValue,interface:interface)
                        if !self.devices.contains(where:{$0.id==name}) {self.devices.append(device)}
                        connection.cancel()
                    }
                }}
                connection.start(queue:.global(qos:.userInitiated))
            }
        }}
        finder.stateUpdateHandler={[weak self] state in Task{@MainActor in
            guard let self,self.searchID==token else{return}
            if case .failed=state {self.error="Search was unavailable. Allow Local Network access in Settings or enter your Stadium's address.";self.stop()}
        }}
        wifiBrowser=finder;finder.start(queue:.global(qos:.userInitiated))
    }
    func netServiceBrowser(_ browser:NetServiceBrowser,didFind service:NetService,moreComing:Bool) {pending.append(service);service.delegate=self;service.resolve(withTimeout:4)}
    func netServiceDidResolveAddress(_ sender:NetService) {
        guard let host=sender.hostName,sender.port>0,sender.port<65535 else{return}
        guard host.range(of:"^[A-Za-z0-9.-]+$",options:.regularExpression) != nil else{return}
        var device=StadiumDevice(id:sender.name,host:host,port:UInt16(sender.port))
        if serviceType=="_pedalbridge._tcp.",let data=sender.txtRecordData(),let raw=NetService.dictionary(fromTXTRecord:data)["dashboard"],let text=String(data:raw,encoding:.utf8),let port=UInt16(text),port>0 {device.dashboardPort=port}
        if !devices.contains(where:{$0.id==device.id}) {devices.append(device)}
    }
    func netServiceBrowser(_ browser:NetServiceBrowser,didNotSearch errorDict:[String:NSNumber]) {error="Search was unavailable. Allow Local Network access in Settings or enter your Stadium's address.";stop()}
}

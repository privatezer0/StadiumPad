import Foundation
import StadiumProtocol
import StadiumNetwork

// Explicit read-only hardware qualification. Pairing comes from a private file,
// never a command-line token or a committed fixture. No edits, MIDI or saves.
@main struct Check {
 static func main()async {
  do {
   if CommandLine.arguments.count==3,CommandLine.arguments[1]=="--matrix-stream-loopback" {
    let pair=try PedalBridgePair(link:String(contentsOfFile:CommandLine.arguments[2],encoding:.utf8))
    guard pair.host=="127.0.0.1" else{throw ProtocolError.invalid("Synthetic Matrix stream check is loopback-only.")}
    let bridge=try await PedalBridgeConnection.open(pair)
    let lease=try await bridge.matrixSession(identity:bridge.deviceID)
    do {
     let stream=try await bridge.openMatrixControl(identity:bridge.deviceID)
     for value in [20,40,80] {try await stream.send(MatrixConsoleCommand(output:3,source:5,field:.level,value:value),channel:5)}
     // Let the synthetic helper consume the burst before closing the window.
     try await Task.sleep(for:.milliseconds(50));await stream.close()
     try await Task.sleep(for:.milliseconds(50))
     let reopened=try await bridge.openMatrixControl(identity:bridge.deviceID)
     try await reopened.send(MatrixConsoleCommand(output:3,source:5,field:.pan,value:64),channel:5)
     try await Task.sleep(for:.milliseconds(50));await reopened.close();await lease.close()
     print("PASS Matrix stream burst and close/reopen")
    }catch{await lease.close();throw error}
    return
   }
   guard CommandLine.arguments.count==2 else{throw ProtocolError.invalid("Pass a private PedalBridge pairing-link file.")}
   let pair=try PedalBridgePair(link:String(contentsOfFile:CommandLine.arguments[1],encoding:.utf8))
   let bridge=try await PedalBridgeConnection.open(pair),session=StadiumSession()
   do {
    try await session.connect(host:pair.host,route:.bridge,bridge:bridge)
    let state=try await session.snapshot(),console=try await session.matrixConsole(),channels=try await session.matrixMIDIChannels()
    let result:[String:Any]=["connected":true,"firmware":state.firmware,"blocks":state.blocks.count,"matrixUSBAvailable":bridge.matrixAvailable,"matrixStrips":(1...3).reduce(0){$0+console.strips($1).count},"matrixChannelCount":channels.count,"upstream":bridge.upstream,"readOnly":true]
    print(String(data:try JSONSerialization.data(withJSONObject:result,options:.sortedKeys),encoding:.utf8)!)
    await session.disconnect()
   }catch{await session.disconnect();throw error}
  }catch{fputs("Read-only bridge check failed: \(error.localizedDescription)\n",stderr);exit(1)}
 }
}

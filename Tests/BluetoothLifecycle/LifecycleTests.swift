import Foundation
import CoreBluetooth
import StadiumProtocol
@main struct LifecycleTests {
 @MainActor static func pause(_ seconds:Double)async{try? await Task.sleep(nanoseconds:UInt64(seconds*1_000_000_000))}
 @MainActor static func peer(_ hub:BluetoothEditorHub)->(CBCentralManager,CBPeripheral){
  hub.search();let central=CBCentralManager.latest!;hub.centralManagerDidUpdateState(central)
  let p=CBPeripheral();p.information=try! JSONSerialization.data(withJSONObject:["protocol":2,"psm":129,"pin":String(repeating:"a",count:64),"name":"Test helper"])
  hub.centralManager(central,didDiscover:p,advertisementData:[:],rssi:0);return(central,p)
 }
 @MainActor static func main()async throws {
  let hub=BluetoothEditorHub();let(c,p)=peer(hub)
  let first=Task{try await hub.information(p.identifier)};await pause(0.05);c.finish(p);_ = try await first.value
  FileHandle.standardError.write(Data("First metadata attempt completed successfully.\n".utf8))
  await pause(2)
  p.state = .disconnected;p.answerReads=false
  var finished=false
  let second=Task{defer{finished=true};return try await hub.information(p.identifier)}
  await pause(0.05);c.finish(p);await pause(10.3)
  precondition(!finished,"A completed attempt's old deadline must not fail its replacement")
  p.reply();_ = try await second.value
  precondition(c.cancellations==0,"Old deadlines must not cancel the live peripheral")
  print("PASS: old metadata deadline cannot abort a newer attempt")
  let otherHub=BluetoothEditorHub();let(c3,p3)=peer(otherHub)
  p3.answerReads=false
  let unrelated=Task{try await otherHub.open(p3.identifier,psm:129,pin:String(repeating:"b",count:64))}
  await pause(0.05);c3.finish(p3);p3.reply();await pause(0.1)
  let info=try await otherHub.information(p3.identifier)
  precondition(info.pin==String(repeating:"a",count:64))
  precondition(c3.cancellations==0,"A different saved identity must not tear down shared discovery metadata")
  unrelated.cancel();do{_ = try await unrelated.value;preconditionFailure("Cancelled lookup must end")}catch{}
  print("PASS: unrelated identity lookup leaves discovery metadata connected")
  let shared=BluetoothEditorHub.shared;let(c2,p2)=peer(shared);p2.answerReads=false
  let pair=try PedalBridgePair(host:p2.identifier.uuidString,port:129,pin:String(repeating:"b",count:64),token:String(repeating:"0",count:40))
  let old=WireSocket(host:pair.host,port:pair.port,trace:nil,bridgePair:pair,bridgeRequest:["protocol":1,"channel":"pair"])
  let recovery=Task{try await old.start()};await pause(0.05);c2.finish(p2)
  let manual=Task{try await shared.information(p2.identifier)};await pause(0.05)
  await old.close();p2.reply();let selected=try await manual.value
  do{try await recovery.value;preconditionFailure("Stopped recovery must fail") }catch{}
  precondition(selected.pin==String(repeating:"a",count:64))
  precondition(c2.cancellations==0,"Stopped old-identity recovery must not disconnect manual helper selection")
  precondition(p2.openedChannels==0,"Cancelled recovery must not open an editor channel")
  print("PASS: stopping old recovery leaves manual helper selection connected; no editor writes")
 }
}

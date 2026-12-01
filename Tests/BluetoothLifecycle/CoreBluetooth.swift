// Test double only; production builds use Apple's CoreBluetooth framework.
import Foundation
public struct CBUUID:Equatable {public let value:String;public init(string:String){value=string.lowercased()}}
public enum CBManagerState:Int {case unknown,resetting,unsupported,unauthorized,poweredOff,poweredOn}
public enum CBPeripheralState:Int {case disconnected,connecting,connected,disconnecting}
public let CBCentralManagerScanOptionAllowDuplicatesKey="duplicates"
public let CBAdvertisementDataLocalNameKey="name"
@MainActor public protocol CBCentralManagerDelegate:AnyObject {
 func centralManagerDidUpdateState(_ central:CBCentralManager)
 func centralManager(_ central:CBCentralManager,didDiscover peripheral:CBPeripheral,advertisementData:[String:Any],rssi:NSNumber)
 func centralManager(_ central:CBCentralManager,didConnect peripheral:CBPeripheral)
 func centralManager(_ central:CBCentralManager,didFailToConnect peripheral:CBPeripheral,error:Error?)
 func centralManager(_ central:CBCentralManager,didDisconnectPeripheral peripheral:CBPeripheral,error:Error?)
}
@MainActor public protocol CBPeripheralDelegate:AnyObject {
 func peripheral(_ peripheral:CBPeripheral,didDiscoverServices error:Error?)
 func peripheral(_ peripheral:CBPeripheral,didDiscoverCharacteristicsFor service:CBService,error:Error?)
 func peripheral(_ peripheral:CBPeripheral,didUpdateValueFor characteristic:CBCharacteristic,error:Error?)
 func peripheral(_ peripheral:CBPeripheral,didOpen channel:CBL2CAPChannel?,error:Error?)
}
public final class CBCharacteristic {public let uuid:CBUUID;public var value:Data?;public init(_ uuid:CBUUID){self.uuid=uuid}}
public final class CBService {public let uuid:CBUUID;public var characteristics:[CBCharacteristic]?;public init(_ uuid:CBUUID){self.uuid=uuid}}
public final class CBL2CAPChannel {public let inputStream=InputStream(data:Data());public let outputStream=OutputStream.toMemory()}
@MainActor public final class CBPeripheral {
 public let identifier=UUID();public var name:String?="Test helper";public var state:CBPeripheralState = .disconnected
 public weak var delegate:CBPeripheralDelegate?;public var services:[CBService]?;public var answerReads=true
 public var information=Data();public var openedChannels=0
 public init(){}
 public func discoverServices(_ uuids:[CBUUID]?){services=(uuids ?? []).map(CBService.init);delegate?.peripheral(self,didDiscoverServices:nil)}
 public func discoverCharacteristics(_ uuids:[CBUUID]?,for service:CBService){service.characteristics=(uuids ?? []).map(CBCharacteristic.init);delegate?.peripheral(self,didDiscoverCharacteristicsFor:service,error:nil)}
 public func readValue(for characteristic:CBCharacteristic){if answerReads{reply()}}
 public func reply(){guard let c=services?.first?.characteristics?.first else{return};c.value=information;delegate?.peripheral(self,didUpdateValueFor:c,error:nil)}
 public func openL2CAPChannel(_ psm:UInt16){openedChannels+=1}
}
@MainActor public final class CBCentralManager {
 public static var latest:CBCentralManager!;public var state:CBManagerState = .poweredOn
 public weak var delegate:CBCentralManagerDelegate?;public var cancellations=0
 public init(delegate:CBCentralManagerDelegate?,queue:DispatchQueue?){self.delegate=delegate;Self.latest=self}
 public func retrieveConnectedPeripherals(withServices:[CBUUID])->[CBPeripheral]{[]}
 public func retrievePeripherals(withIdentifiers:[UUID])->[CBPeripheral]{[]}
 public func scanForPeripherals(withServices:[CBUUID]?,options:[String:Any]?){ }
 public func stopScan(){ }
 public func connect(_ p:CBPeripheral){p.state = .connecting}
 public func cancelPeripheralConnection(_ p:CBPeripheral){cancellations+=1;p.state = .disconnected;delegate?.centralManager(self,didDisconnectPeripheral:p,error:nil)}
 public func finish(_ p:CBPeripheral){p.state = .connected;delegate?.centralManager(self,didConnect:p)}
}

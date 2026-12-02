import Foundation

/// One in-flight scene and the latest explicit destination, never a tap backlog.
/// Clear on failure or connection/preset change; sent commands are never retried.
public struct SceneIntentBuffer:Sendable {
    public private(set) var selected:Int?
    public private(set) var inFlight:Int?
    public init() {}
    @discardableResult public mutating func request(_ index:Int,confirmed:Int)->Bool {
        guard (0..<8).contains(index),selected != index else{return false}
        if inFlight==nil,index==confirmed {selected=nil;return false}
        selected=index;return true
    }
    public mutating func take(confirmed:Int)->Int? {
        guard inFlight==nil,let target=selected else{return nil}
        guard target != confirmed else{selected=nil;return nil}
        inFlight=target;return target
    }
    public mutating func confirm(_ index:Int) {
        guard inFlight==index else{return}
        inFlight=nil
        if selected==index {selected=nil}
    }
    public mutating func clear(){selected=nil;inFlight=nil}
}

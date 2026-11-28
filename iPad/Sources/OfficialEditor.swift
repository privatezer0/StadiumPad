import Foundation
#if targetEnvironment(macCatalyst)
import Darwin
#endif

/// Public macOS process APIs, executable paths only; no arguments or app control.
enum OfficialEditor {
    static func running() -> Bool {
        #if targetEnvironment(macCatalyst)
        guard let library=dlopen("/usr/lib/libproc.dylib",RTLD_LAZY),
              let listSymbol=dlsym(library,"proc_listallpids"),let pathSymbol=dlsym(library,"proc_pidpath") else{return false}
        defer{dlclose(library)}
        typealias List = @convention(c) (UnsafeMutableRawPointer?,Int32)->Int32
        typealias Path = @convention(c) (Int32,UnsafeMutableRawPointer?,UInt32)->Int32
        let list=unsafeBitCast(listSymbol,to:List.self),path=unsafeBitCast(pathSymbol,to:Path.self)
        let count=Int(list(nil,0))+128
        guard count>128,count<1_000_000 else{return false}
        var pids=[Int32](repeating:0,count:count)
        let found=pids.withUnsafeMutableBytes{Int(list($0.baseAddress,Int32($0.count)))}
        guard found>0 else{return false}
        for pid in pids.prefix(min(found,count)) where pid>0 {
            var bytes=[CChar](repeating:0,count:4096)
            let length=bytes.withUnsafeMutableBytes{path(pid,$0.baseAddress,UInt32($0.count))}
            if length>0,String(cString:bytes).hasSuffix("/Helix Stadium.app/Contents/MacOS/Helix Stadium"){return true}
        }
        #endif
        return false
    }
}

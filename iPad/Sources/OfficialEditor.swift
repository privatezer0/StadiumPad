import Foundation
#if targetEnvironment(macCatalyst)
import XPC
#endif

/// A sandboxed native Mac service queries NSRunningApplication. The service has
/// no pedal, file, network or app-control capabilities; only a boolean reply.
@MainActor enum OfficialEditor {
    private static var detected=false
    static func running()->Bool {detected}
    static func refresh()async->Bool {
        #if targetEnvironment(macCatalyst)
        let queue=DispatchQueue(label:"stadium.editor-observer")
        let service=xpc_connection_create((Bundle.main.bundleIdentifier ?? "")+".EditorObserver",queue)
        let result:Bool=await withCheckedContinuation { continuation in
            var finished=false
            func finish(_ value:Bool) {
                guard !finished else{return};finished=true;continuation.resume(returning:value)
            }
            xpc_connection_set_event_handler(service){_ in Task{@MainActor in finish(false)}}
            xpc_connection_resume(service)
            let request=xpc_dictionary_create(nil,nil,0)
            xpc_dictionary_set_string(request,"query","editor-running")
            xpc_connection_send_message_with_reply(service,request,queue){reply in
                let value=xpc_get_type(reply)==XPC_TYPE_DICTIONARY && xpc_dictionary_get_bool(reply,"running")
                Task{@MainActor in finish(value)}
            }
            Task{@MainActor in try? await Task.sleep(for:.seconds(2));finish(false)}
        }
        xpc_connection_cancel(service);detected=result;return result
        #else
        return false
        #endif
    }
}

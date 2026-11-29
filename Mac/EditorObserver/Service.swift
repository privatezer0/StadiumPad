import Foundation
import AppKit
import XPC

@main struct EditorObserverService {
    static func main() {
        xpc_main { connection in
            xpc_connection_set_event_handler(connection) { request in
                guard xpc_get_type(request)==XPC_TYPE_DICTIONARY,
                      let query=xpc_dictionary_get_string(request,"query"),String(cString:query)=="editor-running",
                      let reply=xpc_dictionary_create_reply(request) else{return}
                DispatchQueue.main.async {
                    let running=NSRunningApplication.runningApplications(withBundleIdentifier:"com.line6.p35edit").contains{!$0.isTerminated}
                    xpc_dictionary_set_bool(reply,"running",running)
                    xpc_connection_send_message(connection,reply)
                }
            }
            xpc_connection_resume(connection)
        }
    }
}

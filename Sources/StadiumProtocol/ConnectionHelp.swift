import Foundation

/// Recovery instructions for an interrupted transport; never expose raw addresses
/// or claim another editor is running unless its presence was actually confirmed.
public enum StadiumConnectionHelp {
    public static let editorConflict="Another editor is using Stadium. Close any other editors on this system or other devices connected to the pedal, then tap OK to reconnect. Interrupted edits will not be resent."
    public static func message(for route:StadiumConnectionRoute,localNetworkBlocked:Bool=false)->String {
        if localNetworkBlocked {
            return "StadiumPad is blocked from accessing your local network.\n\nOn iPad, open Settings → Privacy & Security → Local Network and allow StadiumPad. On Mac, use System Settings → Privacy & Security → Local Network.\n\nIf StadiumPad is not listed, close and reopen the app and try again. This permission must be available before network editing can connect.\n\nTap OK to reconnect, or choose Connection settings. Interrupted changes will not be sent again."
        }
        let guidance:String
        switch route {
        case .usb:
            guidance="StadiumPad cannot reach Stadium through the USB cable.\n\nCheck that Stadium is powered on. Use a USB data cable and check any adapter or hub, then unplug and reconnect the cable."
        case .bridge,.hybrid:
            guidance="StadiumPad lost its connection through your selected PedalBridge.\n\nCheck that your Pi or Mac is powered on and PedalBridge is running. Keep the tablet near the bridge with Bluetooth on. Check that Stadium is powered on and connected to the bridge by USB, or is reachable on its Wi-Fi network. If Stadium's Wi-Fi has stopped responding, restart Stadium."
        case .automatic,.wifi:
            guidance="StadiumPad cannot reach Stadium over the network.\n\nCheck that Stadium is powered on, Remote Access is enabled, and both devices are on the same network. If Stadium's Wi-Fi has stopped responding, restart Stadium."
        }
        return guidance+"\n\nIf another editor is using this pedal, close it first. Tap OK to reconnect, or open Connection settings to choose another method. Interrupted changes will not be sent again."
    }
}

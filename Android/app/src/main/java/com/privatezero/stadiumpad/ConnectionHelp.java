package com.privatezero.stadiumpad;
import java.util.Locale;
/** User-facing recovery guidance. Raw transport details stay out of the main message. */
final class ConnectionHelp {
 static boolean bridge(String route){return "bridge".equals(route)||"hybrid".equals(route);}
 static boolean official(String detail){String d=String.valueOf(detail).toLowerCase(Locale.ROOT);return d.contains("helix stadium is open")||d.contains("official editor is open");}
 static String title(String route,String detail){if(official(detail))return "Helix Stadium is using the pedal";return bridge(route)?"PedalBridge connection lost":"Stadium is not reachable";}
 static String message(String route,String detail){
  if(official(detail))return "Close the official Helix Stadium editor on the computer connected to the pedal, then tap OK — Reconnect.\n\nYour interrupted changes will not be sent again.";
  if("usb".equals(route))return "StadiumPad cannot reach Stadium through the USB cable.\n\n• Check that Stadium is powered on.\n• Use a USB data cable between the tablet and Stadium, and check any adapter or hub.\n• Unplug and reconnect the cable.\n• Close another editor if it is using this pedal.\n\nTap OK — Reconnect, or open Connection settings to choose another method.";
  if(bridge(route))return "StadiumPad cannot complete the connection through your selected PedalBridge.\n\n• Check that your Pi or Mac is powered on and PedalBridge is running.\n• Keep the tablet near the bridge and turn on Bluetooth.\n• Check that Stadium is powered on and connected to that bridge by USB, or is reachable on its Wi-Fi network.\n• If Stadium is using Wi-Fi and has stopped responding, restart Stadium, then reconnect.\n\nOpen Connection settings to choose your bridge, or tap OK — Reconnect. Interrupted changes will not be sent again.";
  return "StadiumPad cannot reach your pedal over the network.\n\n• Check that Stadium is powered on and Remote Access is enabled.\n• Connect the tablet and Stadium to the same Wi-Fi network.\n• If Stadium's Wi-Fi has stopped responding, restart Stadium, then reconnect.\n• Close another editor if it is using this pedal.\n\nTap OK — Reconnect, or open Connection settings to choose USB, Full PedalBridge or Hybrid.";
 }
 static String description(String route){
  switch(route){
   case "wifi":return "Wi-Fi: connect this tablet directly to Stadium on the same Wi-Fi network. Enable Remote Access on Stadium.";
   case "usb":return "USB / cable: connect Stadium directly to this tablet with a USB data cable or supported USB network adapter.";
   case "bridge":return "Full PedalBridge: all controls go through your selected Pi or Mac over Bluetooth. Stadium connects to that bridge by USB or Wi-Fi.";
   case "hybrid":return "Hybrid PedalBridge: edit directly over Stadium Wi-Fi and use your USB-connected bridge for Matrix. If direct Wi-Fi is unavailable, connect through the bridge.";
   default:return "Automatic: use a connected Stadium USB cable first. Without USB, choose Stadium Wi-Fi or PedalBridge. Choose another mode here to keep a manual override.";
  }
 }
}

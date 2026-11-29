package com.privatezero.stadiumpad;
public class ConnectionHelpTests {
 public static void main(String[] args){
  String raw="failed to connect to /10.0.0.166: EHOSTUNREACH (No route to host)";
  for(String route:new String[]{"automatic","wifi","usb","bridge","hybrid"}){
   String m=ConnectionHelp.message(route,raw);
   if(m.contains("EHOST")||m.contains("10.0.")||m.contains("Another editor may"))throw new AssertionError("Raw or misleading error");
   if(!m.contains("Connection settings")&&!m.contains("connection settings"))throw new AssertionError("No way to change route");
  }
  if(!ConnectionHelp.message("wifi",raw).contains("restart Stadium"))throw new AssertionError("Wi-Fi recovery missing");
  if(!ConnectionHelp.message("usb",raw).contains("USB data cable"))throw new AssertionError("USB recovery missing");
  if(!ConnectionHelp.message("bridge",raw).contains("Bluetooth"))throw new AssertionError("Bridge recovery missing");
  if(!ConnectionHelp.title("bridge","The official editor is open").contains("Helix Stadium"))throw new AssertionError("Confirmed handoff missing");
  if(ConnectionHelp.description("automatic").equals(ConnectionHelp.description("bridge")))throw new AssertionError("Direct and bridge conflated");
  System.out.println("Plain-language route recovery and confirmed editor handoff pass.");
 }
}

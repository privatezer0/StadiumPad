package com.privatezero.stadiumpad;
import android.app.*;import android.content.*;import android.os.*;import java.io.*;import java.util.*;import java.util.concurrent.*;import org.json.*;import static com.privatezero.stadiumpad.Data.*;import static com.privatezero.stadiumpad.Models.*;
/** Explicit owner-only HIL. Never writes an existing saved preset; refuses dirty sources. */
public final class TransportAcceptanceInstrumentation extends Instrumentation {
 Bundle args;MainActivity activity;final List<String> checks=new ArrayList<>();File report;String failure;int code;
 void check(boolean ok,String note)throws Exception{require(ok,note);checks.add(note);if(report!=null)atomic(report,new JSONObject(map("checks",checks,"passed",false,"stage","in-progress")).toString().getBytes("UTF-8"));}
 State restoredReadback(Session s,State original,String route)throws Exception{
  State current=s.snapshot();
  // Recall acknowledgements can precede the final native target publication. Read only;
  // never replay a load or edit while waiting for the acknowledged state to settle.
  for(int attempt=0;attempt<4;attempt++){
   if(NativeReadback.equivalent(current.bytes,original.bytes))return current;
   File out=new File(activity.getExternalFilesDir(null),"restore-inspection-"+route);out.mkdirs();
   atomic(new File(out,"before.bin"),original.bytes);atomic(new File(out,"after-"+attempt+".bin"),current.bytes);
   Thread.sleep(250);current=s.snapshot();
  }
  return current;
 }
 @Override public void onCreate(Bundle b){super.onCreate(b);args=b;start();}
 @Override public void onStart(){Bundle result=new Bundle();try{
  require("owner-approved-spare-and-restore".equals(args.getString("authorization")),"Explicit spare authorization required");
  activity=(MainActivity)startActivitySync(new Intent(getTargetContext(),MainActivity.class).addFlags(Intent.FLAG_ACTIVITY_NEW_TASK|Intent.FLAG_ACTIVITY_CLEAR_TASK));
  report=new File(activity.getExternalFilesDir(null),"transport-acceptance.json");
  PedalBridge.Pair pair=activity.bridgeStore.pair;require(pair!=null&&BluetoothBridge.bluetooth(pair),"Select the intended Bluetooth PedalBridge before testing");
  String savedRoute=activity.connectionRoute,savedHost=activity.monitor.host;int savedPort=activity.monitor.preferences.getInt("port",2001);runOnMainSync(()->activity.monitor.stop());
  try{activity.monitor.worker.submit(()->{try{if("true".equals(args.getString("inspect")))inspect(pair);else {String only=args.getString("route");require(only==null||only.equals("wifi"),"Unsupported test route");for(String route:only==null?new String[]{"bridge","hybrid"}:new String[]{only})runRoute(pair,route);}return null;}catch(Exception e){throw new RuntimeException(e);}}).get(420,TimeUnit.SECONDS);code=-1;}
  finally{runOnMainSync(()->{if(ConnectionHelp.bridge(savedRoute))activity.monitor.connectBridge(pair,savedRoute);else activity.monitor.connect(savedHost,savedPort,savedRoute);});}
 }catch(Throwable e){failure=e.toString();code=0;}
 finally{try{Map<String,Object> out=map("checks",checks,"failure",failure,"passed",code==-1);atomic(report,new JSONObject(out).toString().getBytes("UTF-8"));}catch(Exception ignored){}result.putString("checks",new JSONArray(checks).toString());if(failure!=null)result.putString("failure",failure);finish(code,result);}}
 void inspect(PedalBridge.Pair pair)throws Exception{
  Session s=open(pair,"bridge");try{State current=s.snapshot();File dir=new File(activity.getFilesDir(),"Transport Acceptance Backups"),selected=null;
   for(File file:dir.listFiles())if(file.getName().startsWith("allocation-")&&file.getName().endsWith(".json")){JSONObject v=new JSONObject(new String(java.nio.file.Files.readAllBytes(file.toPath()),"UTF-8"));if(v.getInt("source")==current.id&&(selected==null||file.lastModified()>selected.lastModified()))selected=file;}
   require(selected!=null,"No matching previous source allocation; inspection only");JSONObject intent=new JSONObject(new String(java.nio.file.Files.readAllBytes(selected.toPath()),"UTF-8"));byte[] original=java.nio.file.Files.readAllBytes(new File(dir,current.id+"-live-"+intent.getString("sha256")+".bin").toPath());
   File out=new File(activity.getExternalFilesDir(null),"acceptance-inspection");out.mkdirs();atomic(new File(out,"before.bin"),original);atomic(new File(out,"after.bin"),current.bytes);byte[] saved=s.stored(current.id);atomic(new File(out,"saved.bin"),saved);
   State before=new State(s.origin,current.product,original,current.preset,current.scene,current.dirty);
   check(Session.blocksEqual(before,current),"Inspection: all original models, enable states, harness and parameter values preserved");
   check(deep(get(before.edit,"cg__","entt","snps"),get(current.edit,"cg__","entt","snps")),"Inspection: all original snapshot definitions preserved");
   File nativeSaved=new File(dir,current.id+"-saved-"+hash(saved)+".bin");check(nativeSaved.exists()&&Arrays.equals(saved,java.nio.file.Files.readAllBytes(nativeSaved.toPath())),"Inspection: original saved native bytes match retained backup");
   check(!current.dirty,"Inspection: original clean state preserved");
  }finally{s.close();}
 }
 Session open(PedalBridge.Pair pair,String route)throws Exception{
  File dir=new File(activity.getFilesDir(),"Transport Acceptance Backups");Session s=new Session(dir);
  if(route.equals("wifi")){
   PedalBridge.Connection identity=new PedalBridge.Connection(pair);boolean matched=false;
   for(HybridDiscovery.Endpoint endpoint:HybridDiscovery.find(activity)){
    Session candidate=new Session(dir);try{candidate.connect(endpoint.host,endpoint.port,null,PedalBridge.directNetwork(activity,"wifi"));State state=candidate.snapshot();require(PedalBridge.hash(s(get(state.product,"host","snum")).trim().getBytes("UTF-8")).equals(identity.device),"Different Stadium");s=candidate;matched=true;break;}catch(Exception e){candidate.close();}
   }
   require(matched,"No direct Wi-Fi Stadium matched the selected helper identity");
  }else if(route.equals("hybrid"))s.connectHybrid(activity,pair);else s.connect(pair.host,2001,pair,null);
  final Session active=s;Thread events=new Thread(()->{try{while(!active.closed)active.event();}catch(Exception ignored){}});events.setDaemon(true);events.start();return active;
 }
 Map<Integer,String> inventory(Session s)throws Exception{Map<Integer,String> rows=new TreeMap<>();for(Object r:s.container(-2)){int id=n(get(r,"cid_"));if(id>0&&n(get(r,"type"))==2)rows.put(id,hash(MP.encode(r)));}return rows;}
 void runRoute(PedalBridge.Pair pair,String route)throws Exception{
  Session s=open(pair,route);State original=null;int spare=0;Map<Integer,String> beforeInventory=null;byte[] saved=null;String stage="connect";
  try{
   original=s.snapshot();check(original.blocks.size()>0,route+": actual pedal grid read");
   if(route.equals("wifi"))check(s.bridge==null&&!s.hybridDirect&&s.matrixRoute()==null,route+": direct editor has no helper or Matrix lease");
   else{
    check(s.matrixRoute()!=null&&s.matrixRoute().matrix,route+": USB Matrix capability verified");
    check(arr(get(s.property("server.mixer.state"),"lyrs")).size()==3,route+": three real Matrix outputs readable");
    if(route.equals("bridge"))check(s.bridge!=null&&!s.hybridDirect,route+": full helper path forced");
    else check(s.hybridDirect&&s.bridge==null&&s.matrixBridge!=null,route+": direct Wi-Fi editor plus USB Matrix helper lease");
   }
   check(!original.dirty,route+": clean source; unsaved owner edits will not be discarded");
   beforeInventory=inventory(s);saved=s.stored(original.id);s.backup(original);
   final int originalID=original.id,originalScene=original.scene;
   State current=s.copy("Route QA "+Long.toHexString(System.currentTimeMillis()),original.id);spare=current.id;stage="spare";
   check(spare!=originalID&&!beforeInventory.containsKey(spare),route+": newly verified empty spare allocated");
   if(current.scene!=originalScene)current=s.activate(originalScene,current.id,current.scene,false);
   Block block=null;Param parameter=null;
   for(Block b:current.blocks){Model m=activity.monitor.models.get(b.model);if(b.slot!=0||b.pos%14<1||b.pos%14>12||m==null||!m.category.equals("amp"))continue;for(Param p:m.params)if(!p.harness&&p.type.equals("f")&&p.name.toLowerCase(Locale.US).contains("bass")&&b.value(p)!=null&&p.max>p.min){block=b;parameter=p;break;}if(block!=null)break;}
   require(block!=null&&parameter!=null,"A safe Bass tone control is required on the spare");
   State baseline=current;int path=block.path,pos=block.pos;Object value=block.value(parameter);boolean enabled=block.enabled;
   current=s.blockEnabled(new Models.Context(current,block),!enabled,enabled);check(current.block(path,pos,0).enabled!=enabled,route+": power toggle confirms on pedal");
   current=s.blockEnabled(new Models.Context(current,current.block(path,pos,0)),enabled,!enabled);check(current.block(path,pos,0).enabled==enabled,route+": power restored");
   double next=clamp(d(value)+(d(value)<(parameter.min+parameter.max)/2?.01:-.01)*(parameter.max-parameter.min),parameter.min,parameter.max);
   current=s.parameters(new Models.Context(current,current.block(path,pos,0)),Arrays.asList(new Change(parameter,next,value)));check(same(current.block(path,pos,0).value(parameter),next),route+": Bass parameter confirms");
   current=s.parameters(new Models.Context(current,current.block(path,pos,0)),Arrays.asList(new Change(parameter,value,current.block(path,pos,0).value(parameter))));check(Session.blocksEqual(baseline,current),route+": all blocks and values restored before save");
   current=s.save(spare);check(!current.dirty,route+": only allocated spare saved and read back");
   Map<Integer,String> after=inventory(s);after.remove(spare);check(beforeInventory.equals(after),route+": all prior saved preset references preserved");
  }finally{
   try{if(original!=null){State current=s.snapshot();require(current.id==original.id||spare>0&&current.id==spare,"Another preset was selected; restoration stopped");if(current.id!=original.id)current=s.load(original.id,current.id);if(current.scene!=original.scene)current=s.activate(original.scene,current.id,current.scene,false);check(current.id==original.id&&current.scene==original.scene&&current.dirty==original.dirty,route+": original location/scene/dirty state restored");current=restoredReadback(s,original,route);check(NativeReadback.equivalent(current.bytes,original.bytes),route+": complete original native settings restored (unordered target tables normalized)");if(saved!=null)check(Arrays.equals(saved,s.stored(original.id)),route+": original saved native bytes untouched");}}
   finally{s.close();}
  }
  // Reconnect is a fresh read, never a replay of a previous intent.
  Session again=open(pair,route);try{State a=restoredReadback(again,original,route);check(original!=null&&a.id==original.id&&NativeReadback.equivalent(a.bytes,original.bytes),route+": fresh reconnect preserves original tone");}finally{again.close();}
 }
}

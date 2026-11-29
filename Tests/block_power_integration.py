"""Exercise the Android power transaction against synthetic peers, never pedals."""
import copy, os, struct, subprocess, tempfile, threading, unittest
import msgpack
from integration_peer import Peer, exact, receive, ready, frame, osc, message

class PowerPeer(Peer):
 def __init__(self, mode):
  self.enabled=1; self.reads=0; self.gain=.5
  super().__init__(mode)
 def edit(self):
  return {'sfg_':{'flow':[{'blks':[1,{'id__':2,'enbl':self.enabled,'mdls':[{'id__':42,'parm':[{'pid_':1,'valu':self.gain}]}]}]}]}}
 def serve(self, listener, index):
  try:
   c,_=listener.accept(); self.sockets.append(c); c.settimeout(8)
   greeting=exact(c,64); c.sendall(greeting); receive(c); c.sendall(ready('PUB' if index==0 else 'ROUTER'))
   if index==0:
    receive(c)
    while not self.closed:threading.Event().wait(.05)
    return
   while not self.closed:
    _,data=receive(c); address,v=message(data); self.sent.append((address,v)); rid=v[0]; reply=address
    if address=='/ProductInfoGet':reply='/getProductInfo';args=[rid,msgpack.packb({'host':{}})]
    elif address=='/PropertyValueGet':reply='/getPropertyValue';args=[rid,0,b'lavppgsm'+msgpack.packb({'val_':False if v[1]=='volatile.preset.edited' else 50})]
    elif address=='/ActiveSnapshotIndexGet':reply='/getActiveSnapshotIndex';args=[rid,0]
    elif address=='/GetContentRef':args=[rid,msgpack.packb({'cid_':50,'ccid':-2,'posi':0,'type':2,'name':'Synthetic'})]
    elif address=='/EditBufferStateGet':
     self.reads+=1
     if self.mode=='stale' and self.reads>=2:self.enabled=0
     reply='/getEditBufferState';args=[rid,0,b'_sbepgsm'+msgpack.packb(self.edit())]
    elif address=='/GetContentData':args=[rid,b'_sbepgsm'+msgpack.packb(self.edit())]
    elif address=='/BlockEnableSet':
     assert v[1:]==[0,1,0],v
     if self.mode!='missing-readback':self.enabled=0
     if self.mode=='unrelated':self.gain=.75
     reply='/status';args=[rid,-1 if self.mode=='bad-ack' else 0,0]
    else:raise AssertionError('Unexpected request '+address)
    c.sendall(frame(osc(reply,args)))
  except (EOFError,OSError):pass
  except Exception as e:self.errors.append(str(e))

@unittest.skipUnless(os.environ.get('STADIUM_ANDROID_CLASSES'),'Compile Android parity tests first')
class PowerTests(unittest.TestCase):
 def test_confirm_and_reject_without_replay_or_save(self):
  for mode in ['normal','stale','missing-readback','bad-ack','unrelated']:
   with self.subTest(mode=mode):
    peer=PowerPeer(mode)
    try:
     with tempfile.TemporaryDirectory() as folder:
      result=subprocess.run([os.environ['STADIUM_JAVA'],'-cp',os.environ['STADIUM_ANDROID_CLASSES'],'com.privatezero.stadiumpad.ParitySessionTests',str(peer.port),folder,'power'],capture_output=True,text=True,timeout=15)
     self.assertEqual(peer.errors,[],result.stderr)
     self.assertEqual(result.returncode==0,mode=='normal',result.stdout+result.stderr)
     sent=[a for a,_ in peer.sent]
     self.assertEqual(sent.count('/BlockEnableSet'),0 if mode=='stale' else 1)
     self.assertNotIn('/SavePresetWithCID',sent);self.assertNotIn('/LoadPresetWithCID',sent)
    finally:peer.close()

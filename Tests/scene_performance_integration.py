"""Loopback-only scene recall ordering, failure and no-replay regression."""
import os, subprocess, tempfile, unittest
from pathlib import Path
from model_integration import ModelPeer, BINARY
class ScenePerformanceTests(unittest.TestCase):
 def check(self,mode='normal',extra=()):
  peer=ModelPeer(mode)
  try:
   with tempfile.TemporaryDirectory(dir=os.environ.get('STADIUM_TEST_ROOT')) as td:
    result=subprocess.run([str(BINARY),'--host','127.0.0.1','--port',str(peer.port),'--plan',str(Path(td)/'unused.json'),'--backups',str(Path(td)/'backups'),'--performance-scene-check',*extra],capture_output=True,text=True,timeout=15)
   self.assertEqual(peer.errors,[])
   return result,[a for a,_ in peer.sent]
  finally:peer.close()
 def test_command_precedes_all_confirmation_and_has_no_backup_download(self):
  result,sent=self.check();self.assertEqual(result.returncode,0,result.stderr)
  # Initial connection snapshot has exactly one full state read. Recall is next,
  # with no additional full snapshot, saved content or identity preflight.
  index=sent.index('/activateSnapshot')
  self.assertEqual(sent[:index],['/ProductInfoGet','/PropertyValueGet','/ActiveSnapshotIndexGet','/EditBufferStateGet','/GetContentRef','/ActiveSnapshotIndexGet','/PropertyValueGet','/PropertyValueGet'])
  self.assertEqual(sent[index+1:],['/PropertyValueGet','/ActiveSnapshotIndexGet'])
  self.assertNotIn('/GetContentData',sent);self.assertNotIn('/SavePresetWithCID',sent)
 def test_unconfirmed_scene_is_sent_once_and_never_saved(self):
  result,sent=self.check('scene-no-confirm');self.assertNotEqual(result.returncode,0)
  self.assertEqual(sent.count('/activateSnapshot'),1);self.assertNotIn('/SavePresetWithCID',sent)
 def test_preset_change_after_send_stops_without_replay(self):
  result,sent=self.check('scene-preset-change');self.assertNotEqual(result.returncode,0)
  self.assertEqual(sent.count('/activateSnapshot'),1)
 def test_empty_scene_is_refused_before_send(self):
  result,sent=self.check(extra=['--scene-invalid']);self.assertNotEqual(result.returncode,0)
  self.assertNotIn('/activateSnapshot',sent)
if __name__=='__main__':unittest.main()

"""Actual Swift/TLS mixer-window lifecycle against a synthetic PedalBridge."""
import asyncio,os,sys,tempfile,unittest
from pathlib import Path
from unittest.mock import AsyncMock,patch
SOURCE=Path(os.environ.get('PEDALBRIDGE_SOURCE','/nonexistent'))
BINARY=Path(os.environ.get('STADIUM_BRIDGE_CHECK',str(Path(__file__).resolve().parents[1]/'.build/debug/stadium-bridge-check')))
@unittest.skipUnless(SOURCE.is_dir() and BINARY.is_file(),'Set PEDALBRIDGE_SOURCE and STADIUM_BRIDGE_CHECK for cross-project loopback')
class MatrixStreamIntegration(unittest.IsolatedAsyncioTestCase):
 async def test_burst_close_and_reopen_without_per_message_reads(self):
  sys.path[:0]=[str(SOURCE),str(SOURCE/'tests')]
  import test_bridge
  fixture=test_bridge.NetworkTests();await fixture.asyncSetUp()
  try:
   with tempfile.TemporaryDirectory() as td:
    pair=Path(td)/'pair';pair.write_text(fixture.identity.link('127.0.0.1',fixture.port));pair.chmod(0o600)
    settings=AsyncMock(return_value=test_bridge.PROPERTIES)
    with patch('pedalbridge.server.running_editor',return_value=False),patch('pedalbridge.server.stadium.midi_settings',new=settings):
     process=await asyncio.create_subprocess_exec(str(BINARY),'--matrix-stream-loopback',str(pair),stdout=asyncio.subprocess.PIPE,stderr=asyncio.subprocess.PIPE)
     out,err=await asyncio.wait_for(process.communicate(),15)
     self.assertEqual(process.returncode,0,(out+err).decode())
     self.assertEqual([p[1][0][2] for p in fixture.target.midi.sent],[20,40,80,64])
     self.assertEqual(settings.await_count,2) # One setup read per opening, four sends.
     self.assertIsNone(fixture.target.midi.opened)
  finally:await fixture.asyncTearDown()
if __name__=='__main__':unittest.main()

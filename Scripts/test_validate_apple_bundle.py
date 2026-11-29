import unittest,tempfile,plistlib
from pathlib import Path
from validate_apple_bundle import validate_contents,RESOURCE_NAMES
class AppleUpdateIdentityTests(unittest.TestCase):
 def setUp(self):
  self.tmp=tempfile.TemporaryDirectory();self.addCleanup(self.tmp.cleanup);self.root=Path(self.tmp.name);self.app=self.root/'StadiumPad.app';self.app.mkdir();(self.root/'iPad/Resources').mkdir(parents=True)
  for name in RESOURCE_NAMES:
   (self.root/'iPad/Resources'/name).write_text('{"fixture":1}');(self.app/name).write_text('{"fixture":1}')
  self.info={'CFBundleIdentifier':'com.privatezero.stadiumremote','CFBundleVersion':'68'};self.write_info()
 def write_info(self):(self.app/'Info.plist').write_bytes(plistlib.dumps(self.info))
 def check(self):return validate_contents(self.app,self.root,'com.privatezero.stadiumremote','68')
 def test_actual_update_identity_and_current_resources_pass(self):self.assertEqual(self.check()['CFBundleVersion'],'68')
 def test_example_identifier_cannot_replace_the_real_app(self):
  self.info['CFBundleIdentifier']='com.example.stadiumpad';self.write_info()
  with self.assertRaisesRegex(ValueError,'separate app'):self.check()
 def test_old_build_is_rejected(self):
  self.info['CFBundleVersion']='65';self.write_info()
  with self.assertRaisesRegex(ValueError,'version'):self.check()
 def test_missing_editor_catalogue_is_rejected(self):
  (self.app/RESOURCE_NAMES[0]).unlink()
  with self.assertRaisesRegex(ValueError,'resource'):self.check()
 def test_stale_editor_catalogue_is_rejected(self):
  (self.app/RESOURCE_NAMES[1]).write_text('{}')
  with self.assertRaisesRegex(ValueError,'stale'):self.check()
 def test_empty_source_and_bundle_cannot_claim_full_editor(self):
  for path in [self.app/RESOURCE_NAMES[0],self.root/'iPad/Resources'/RESOURCE_NAMES[0]]:path.write_text('{}')
  with self.assertRaisesRegex(ValueError,'Empty'):self.check()
if __name__=='__main__':unittest.main()

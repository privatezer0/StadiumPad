"""Verify actual Mac Catalyst artifact capabilities before delivering an installer."""
import pathlib,plistlib,subprocess,sys
app=pathlib.Path(sys.argv[1]).resolve()
info=plistlib.loads((app/'Contents/Info.plist').read_bytes())
assert info['CFBundleIdentifier']=='com.privatezero.stadiumpad.mac','Wrong Mac application'
subprocess.run(['codesign','--verify','--deep','--strict',str(app)],check=True)
raw=subprocess.check_output(['codesign','-d','--entitlements',':-',str(app)],stderr=subprocess.DEVNULL)
e=plistlib.loads(raw)
for key in ['app-sandbox','network.client','device.bluetooth','device.usb','files.user-selected.read-write']:
 assert e.get('com.apple.security.'+key) is True,'Missing Mac capability: '+key
for key in ['com.apple.security.device.microphone','com.apple.security.personal-information.location']:
 assert not e.get(key),'Unneeded audio/location access'
sig=subprocess.check_output(['codesign','--display','--verbose=4',str(app)],stderr=subprocess.STDOUT,text=True)
assert 'runtime' in sig,'Mac hardened runtime missing'
for name in ['CommandCatalog.json','ModelNames.json','ParameterCatalog.json']:
 assert (app/'Contents/Resources'/name).stat().st_size>2,'Full editor catalog missing'

observer=app/'Contents/XPCServices/StadiumEditorObserver.xpc'
observer_info=plistlib.loads((observer/'Contents/Info.plist').read_bytes())
assert observer_info['CFBundleIdentifier']==info['CFBundleIdentifier']+'.EditorObserver','Wrong observer service identity'
assert observer_info['CFBundleExecutable']=='StadiumEditorObserver','Missing native observer executable'
subprocess.run(['codesign','--verify','--strict',str(observer)],check=True)
raw=subprocess.check_output(['codesign','-d','--entitlements',':-',str(observer)],stderr=subprocess.DEVNULL)
assert plistlib.loads(raw)=={'com.apple.security.app-sandbox':True},'Observer must remain sandboxed without device, network or file permissions'
print('Full Mac Catalyst signature, capabilities, editor resources and sandboxed read-only observer verified.')

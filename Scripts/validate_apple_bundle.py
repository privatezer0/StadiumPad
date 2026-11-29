"""Check the actual Apple bundle before installing or packaging an update."""
from pathlib import Path
import argparse,json,plistlib,subprocess,sys
RESOURCE_NAMES=('ModelNames.json','ParameterCatalog.json','CommandCatalog.json','FocusCatalog.json')

def validate_contents(bundle,source_root,expected_identifier,expected_build=None):
    bundle=Path(bundle);mac=(bundle/'Contents/Info.plist').exists()
    info=plistlib.loads((bundle/('Contents/Info.plist' if mac else 'Info.plist')).read_bytes())
    if info.get('CFBundleIdentifier')!=expected_identifier:
        raise ValueError('Wrong app identifier: this would install a separate app instead of updating StadiumPad.')
    if expected_build is not None and str(info.get('CFBundleVersion'))!=str(expected_build):
        raise ValueError('The built app version does not match the requested update.')
    resources=bundle/'Contents/Resources' if mac else bundle
    for name in RESOURCE_NAMES:
        source=Path(source_root)/'iPad/Resources'/name;packaged=resources/name
        if not source.is_file() or not packaged.is_file() or packaged.read_bytes()!=source.read_bytes():
            raise ValueError('Missing or stale editor resource: '+name)
        if not json.loads(packaged.read_bytes()):
            raise ValueError('Empty editor resource: '+name)
    return info

def main():
    parser=argparse.ArgumentParser();parser.add_argument('bundle',type=Path);parser.add_argument('--identifier');parser.add_argument('--build');args=parser.parse_args()
    mac=(args.bundle/'Contents/Info.plist').exists()
    expected=args.identifier or ('com.privatezero.stadiumpad.mac' if mac else 'com.privatezero.stadiumremote')
    info=validate_contents(args.bundle,Path(__file__).resolve().parents[1],expected,args.build)
    subprocess.run(['codesign','--verify','--deep','--strict',str(args.bundle)],check=True)
    if mac:subprocess.run([sys.executable,str(Path(__file__).with_name('validate_mac_app.py')),str(args.bundle)],check=True)
    print('Validated full editor resources, signature and update identity:',info['CFBundleIdentifier'],'build',info['CFBundleVersion'])
if __name__=='__main__':main()

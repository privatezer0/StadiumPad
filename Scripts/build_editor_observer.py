"""Embed the sandboxed native Mac observer in the Mac Catalyst application."""
from pathlib import Path
import os,plistlib,subprocess,tempfile

def main():
 if os.environ.get('EFFECTIVE_PLATFORM_NAME')!='-maccatalyst':return
 root=Path(os.environ['SRCROOT']);bundle=Path(os.environ['TARGET_BUILD_DIR'])/os.environ['FULL_PRODUCT_NAME']/'Contents/XPCServices/StadiumEditorObserver.xpc';contents=bundle/'Contents';binary=contents/'MacOS/StadiumEditorObserver';binary.parent.mkdir(parents=True,exist_ok=True)
 identifier=os.environ['PRODUCT_BUNDLE_IDENTIFIER']+'.EditorObserver'
 (contents/'Info.plist').write_bytes(plistlib.dumps(dict(CFBundleExecutable=binary.name,CFBundleIdentifier=identifier,CFBundlePackageType='XPC!',CFBundleVersion='1',CFBundleShortVersionString='1.0',XPCService=dict(ServiceType='Application',RunLoopType='NSRunLoop'))))
 sdk=subprocess.check_output(['xcrun','--sdk','macosx','--show-sdk-path'],text=True).strip()
 architectures=os.environ['ARCHS'].split()
 with tempfile.TemporaryDirectory(dir=os.environ.get('DERIVED_FILE_DIR')) as tmp:
  products=[]
  for arch in architectures:
   path=Path(tmp)/arch;products.append(path)
   subprocess.run(['xcrun','--sdk','macosx','swiftc','-parse-as-library','-O','-sdk',sdk,'-target',arch+'-apple-macos14.0','-module-cache-path',str(Path(os.environ['DERIVED_FILE_DIR'])/'observer-cache'),str(root/'Mac/EditorObserver/Service.swift'),'-framework','AppKit','-o',str(path)],check=True,env={**os.environ,'SDKROOT':sdk})
  subprocess.run(['xcrun','lipo','-create',*[str(p) for p in products],'-output',str(binary)],check=True)
 if os.environ.get('CODE_SIGNING_ALLOWED')!='NO':
  identity=os.environ.get('EXPANDED_CODE_SIGN_IDENTITY') or '-'
  subprocess.run(['codesign','--force','--options','runtime','--sign',identity,'--entitlements',str(root/'Mac/EditorObserver/Sandbox.entitlements'),str(bundle)],check=True)
if __name__=='__main__':main()

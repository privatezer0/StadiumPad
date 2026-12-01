"""Test real Swift Bluetooth/socket lifecycle without a radio or pedal."""
from pathlib import Path
import os,subprocess
root=Path(__file__).resolve().parents[1];os.chdir(root)
b=root/'work/BluetoothLifecycle';b.mkdir(parents=True,exist_ok=True)
subprocess.run(['xcrun','swiftc','-swift-version','5','-emit-module','-emit-library','-module-name','CoreBluetooth','Tests/BluetoothLifecycle/CoreBluetooth.swift','-emit-module-path',str(b/'CoreBluetooth.swiftmodule'),'-o',str(b/'libCoreBluetooth.dylib')],check=True)
subprocess.run(['xcrun','swiftc','-swift-version','5','-emit-module','-emit-library','-module-name','StadiumProtocol',*[str(p) for p in (root/'Sources/StadiumProtocol').glob('*.swift')],'-emit-module-path',str(b/'StadiumProtocol.swiftmodule'),'-o',str(b/'libStadiumProtocol.dylib')],check=True)
subprocess.run(['xcrun','swiftc','-swift-version','5','-parse-as-library','-I',str(b),'-L',str(b),'-lCoreBluetooth','-lStadiumProtocol','-Xlinker','-rpath','-Xlinker',str(b),'Sources/StadiumNetwork/BluetoothEditor.swift','Sources/StadiumNetwork/WireSocket.swift','Tests/BluetoothLifecycle/LifecycleTests.swift','-o',str(b/'lifecycle-tests')],check=True)
subprocess.run([str(b/'lifecycle-tests')],check=True)

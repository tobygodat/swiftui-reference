#!/usr/bin/env python3
"""Record what XCUITest says about elements/TeaShop.swift on each screen of a walk. Needs a Mac."""
import json, os, plistlib, shutil, subprocess, sys, tempfile
from pathlib import Path

from record import DEVICE, ROOT, RUNTIME, SDK, out


def main(target, only=None):
    work = Path(tempfile.mkdtemp())
    folder = work / "elements"
    folder.mkdir()
    shutil.copy(ROOT / "elements/symbols.txt", folder)
    program = work / "TeaShop.app"
    program.mkdir()
    out("xcrun", "--sdk", SDK, "swiftc", "-swift-version", "6", "-target", f"arm64-apple-ios{RUNTIME}-simulator", "-parse-as-library",
        "-module-name", "TeaShop", ROOT / "elements/TeaShop.swift", "-o", program / "TeaShop")
    (program / "Info.plist").write_bytes(plistlib.dumps({
        "CFBundleExecutable": "TeaShop", "CFBundleIdentifier": "reference.TeaShop", "CFBundleName": "TeaShop", "CFBundlePackageType": "APPL",
        "CFBundleShortVersionString": "1", "CFBundleVersion": "1", "MinimumOSVersion": RUNTIME, "UILaunchScreen": {}}))
    simctl = ["xcrun", "simctl"]
    device = out(*simctl, "create", "elements", f"com.apple.CoreSimulator.SimDeviceType.{DEVICE}",
                 "com.apple.CoreSimulator.SimRuntime.iOS-" + RUNTIME.replace(".", "-"))
    try:
        out(*simctl, "boot", device)
        out(*simctl, "bootstatus", device)
        out(*simctl, "install", device, program, timeout=300)
        done = subprocess.run(
            ["xcodebuild", "test", "-project", str(ROOT / "finger/Finger.xcodeproj"), "-scheme", "Finger", f"-only-testing:Finger/Elements/{only or 'testScreens'}",
             "-destination", f"id={device}", "-derivedDataPath", str(work / "build")],
            env={**os.environ, "TEST_RUNNER_ELEMENTS": str(folder)}, text=True, stdout=subprocess.PIPE, stderr=subprocess.STDOUT, timeout=2400)
        print(done.stdout[-12000:], flush=True)
        if only == "testSymbols":
            target.write_text((folder / "symbols.json").read_text())
            return done.returncode
        screens = json.loads((folder / "elements.json").read_text())
        target.write_text(json.dumps({"runtime": f"iOS {RUNTIME}", "device": DEVICE.replace("-", " "), "screens": screens}, ensure_ascii=False, indent=1) + "\n")
        return done.returncode
    finally:
        subprocess.run([*simctl, "delete", device], capture_output=True)
        shutil.rmtree(work, ignore_errors=True)


if __name__ == "__main__":
    sys.exit(main(Path(sys.argv[1]), *sys.argv[2:]))

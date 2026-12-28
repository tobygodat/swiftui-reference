#!/usr/bin/env python3
"""Build each case with Apple's tools, run it in the iOS Simulator and write its recordings. Needs a Mac."""
import argparse, hashlib, json, os, plistlib, re, shutil, subprocess, sys, tempfile, time, urllib.request
from concurrent.futures import ThreadPoolExecutor
from pathlib import Path

from compare import settle_order

sys.path.insert(0, str(Path(__file__).resolve().parent / "pictures"))
from memory import Memory, color, ink, line

ROOT = Path(__file__).resolve().parent
RUNTIME = os.environ.get("RUNTIME", "27.2")
DEVICE = "iPhone-17-Pro"
SDK = "iphonesimulator"
FINGER = {"touch", "touch twice", "press", "drag", "pull", "pinch"}
MODULES = Path(tempfile.gettempdir()) / "swiftui-reference-modules"


def out(*args, **kw):
    return subprocess.run([str(a) for a in args], check=True, text=True, stdout=subprocess.PIPE, **kw).stdout.strip()


def sha(path):
    return hashlib.sha256(path.read_bytes()).hexdigest()


def source_of(plan):
    beside = plan.with_suffix(".swift")
    return beside if beside.exists() else ROOT / "cases" / beside.name


def fetch(line):
    """Download a file that a case brings along, and check its hash."""
    wanted, url = line.split()
    for attempt in range(3):
        try:
            with urllib.request.urlopen(url, timeout=60) as answer:
                data = answer.read()
            break
        except OSError:
            if attempt == 2:
                raise
            time.sleep(5)
    if hashlib.sha256(data).hexdigest() != wanted:
        raise SystemExit(f"{url} has changed")
    return url.rsplit("/", 1)[1], data


def is_view(source):
    return bool(re.search(r":\s*(View|App)\b", source))


def build(source, work, sdk):
    """Return the program, its Swift language mode and, when Swift 6 mode rejected it, the errors."""
    name, text = source.stem, source.read_text()
    folder = work / name
    folder.mkdir()
    own_main = re.search(r"^@main\b", text, re.M)
    files, flags = [source], ["-parse-as-library"] if own_main or is_view(text) else []
    if is_view(text):
        files += [ROOT / "recorder/Recorder.swift", work / "start.o"]
        if not own_main:
            root = re.findall(r"^struct (\w+)\s*:\s*View\b", text, re.M)[-1]
            entry = folder / "Entry.swift"
            entry.write_text("import SwiftUI\n@main struct CaseEntry: App {\n"
                             f"    var body: some Scene {{ WindowGroup {{ {root}() }} }}\n}}\n")
            files.append(entry)
    rejected = []
    for mode in (6, 5):
        command = ["xcrun", "--sdk", SDK, "swiftc", "-swift-version", mode, "-target", f"arm64-apple-ios{RUNTIME}-simulator",
                   "-sdk", sdk, "-module-name", f"Case{name}", "-module-cache-path", MODULES,
                   *flags, *files, "-o", folder / name]
        done = subprocess.run([str(c) for c in command], text=True, capture_output=True)
        for line in dict.fromkeys(re.findall(rf"{name}\.swift:\d+:\d+: (?:warning|error): .*", done.stderr)):
            print(f"     Swift {mode} mode: {line}", flush=True)
        if done.returncode == 0:
            break
        rejected = rejected or list(dict.fromkeys(re.findall(r"error: (.*)", done.stderr)))
    else:
        print(f"FAIL {name} does not compile\n{done.stderr}", flush=True)
        return None, mode, rejected
    if is_view(text):
        app = work / f"{name}.app"
        app.mkdir()
        shutil.move(folder / name, app / name)
        listed = source.with_suffix(".files")
        files = [fetch(line) for line in listed.read_text().splitlines()] if listed.exists() else []
        for file, data in files:
            (app / file).write_bytes(data)
        (app / "Info.plist").write_bytes(plistlib.dumps({
            "CFBundleExecutable": name, "CFBundleIdentifier": f"reference.{name}", "CFBundleName": name,
            "CFBundlePackageType": "APPL", "CFBundleShortVersionString": "1", "CFBundleVersion": "1",
            "MinimumOSVersion": RUNTIME, "UILaunchScreen": {},
            **({"UIAppFonts": [file for file, _ in files if file.endswith((".ttf", ".otf"))]} if files else {})}))
        return app, mode, rejected
    return folder / name, mode, rejected


def play(sim, program, steps, limit, finger, look=None, read=None):
    if program.suffix != ".app":
        if steps:
            raise SystemExit(f"{program.name} has no view, so its steps must be empty")
        done = subprocess.run([*sim("spawn"), str(program)], text=True, capture_output=True, timeout=limit,
                              env={**os.environ, "SIMCTL_CHILD_TZ": "UTC"})
        step = {"step": 0, "printed": done.stdout.splitlines(), "nodes": []}
        if done.returncode:
            step["error"] = f"exit {done.returncode}"
            print(done.stderr[-3000:], file=sys.stderr)
        return {"steps": [step]}
    bundle = f"reference.{program.stem}"
    start = time.time()
    for attempt in range(5):
        try:
            subprocess.run([*sim("uninstall"), bundle], capture_output=True, timeout=120)
            out(*sim("install"), program, timeout=120)
            documents = Path(out(*sim("get_app_container"), bundle, "data", timeout=120)) / "Documents"
            out(*sim("launch"), bundle, timeout=120,
                env={**os.environ, "SIMCTL_CHILD_TZ": "UTC", "SIMCTL_CHILD_STEPS": json.dumps(steps),
                     "SIMCTL_CHILD_FINGER": str(finger), **({"SIMCTL_CHILD_LOOK": "1"} if look else {})})
            break
        except (subprocess.CalledProcessError, subprocess.TimeoutExpired) as error:
            if attempt == 4:
                raise
            print(f"     {program.stem} did not launch: {error.cmd[2]} {type(error).__name__}", flush=True)
            time.sleep(3)
            if attempt == 2:
                print("     restarting the simulator", flush=True)
                for verb in ("shutdown", "boot", "bootstatus"):
                    subprocess.run(sim(verb), capture_output=True, timeout=600)
    if time.time() - start > 30:
        print(f"     launching {program.stem} took {time.time() - start:.0f} s", flush=True)
    end = time.time() + limit
    while time.time() < end:
        if look and (finger / "screen").exists():
            start = time.time()
            look(int((finger / "screen").read_text()))
            end += time.time() - start
            (finger / "screen").unlink()
        if read and (finger / "point").exists():
            start = time.time()
            (finger / "color").write_text(read([int(word) for word in (finger / "point").read_text().split()]))
            end += time.time() - start
            (finger / "point").unlink()
        if (documents / "result.json").exists():
            return json.loads((documents / "result.json").read_text())
        time.sleep(0.2)
    printed = documents / "printed.txt"
    lines = printed.read_text().splitlines() if printed.exists() else []
    return {"steps": [{"step": 0, "printed": lines, "nodes": [], "error": f"no result after {limit} s"}]}


def start_finger(device, folder):
    """Run the UI test that touches the screen for `touch` steps, and return once it is ready."""
    log = open(folder / "log.txt", "w")
    finger = subprocess.Popen(
        ["xcodebuild", "test", "-project", str(ROOT / "finger/Finger.xcodeproj"), "-scheme", "Finger",
         "-destination", f"id={device}", "-derivedDataPath", str(folder / "build")],
        stdout=log, stderr=subprocess.STDOUT, env={**os.environ, "TEST_RUNNER_FINGER": str(folder)})
    end = time.time() + 1200
    while not (folder / "ready").exists():
        if finger.poll() is not None or time.time() > end:
            finger.kill()
            raise SystemExit("The finger did not start\n" + (folder / "log.txt").read_text()[-6000:])
        time.sleep(0.5)
    return finger


def write(path, recording):
    def one(value):
        return json.dumps(value, ensure_ascii=False)
    order = ("kind", "label", "value", "enabled", "frame", "actions")
    lines = [f" {one(k)}: {one(v)}" for k, v in recording.items() if k != "steps"]
    steps = []
    for step in recording["steps"]:
        fields = [f"   {one(k)}: {one(step[k])}" for k in ("step", "command", "error", "color") if k in step]
        for key in ("printed", "sometimes", "nodes"):
            if key not in step:
                continue
            rows = ",\n".join(f"    {one({k: row[k] for k in order if k in row} if key == 'nodes' else row)}" for row in step[key])
            fields.append(f"   {one(key)}: [" + (f"\n{rows}\n   ]" if rows else "]"))
        steps.append("  {\n" + ",\n".join(fields) + "\n  }")
    lines.append(' "steps": [\n' + ",\n".join(steps) + "\n ]")
    path.write_text("{\n" + ",\n".join(lines) + "\n}\n")


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("cases", nargs="*", help="case names; all of them by default")
    parser.add_argument("--out", type=Path, default=ROOT / "recordings")
    parser.add_argument("--steps", type=Path, default=ROOT / "cases", help="folder with the steps files")
    parser.add_argument("--limit", type=int, default=240, help="seconds for one scenario")
    parser.add_argument("--score", type=Path, help="score each screen against its picture in drawings/ and write the numbers here")
    parser.add_argument("--part", default="1/1", help="2/3 records the second third of the cases")
    args = parser.parse_args()
    plans = sorted(p for p in args.steps.glob("*.json") if not args.cases or p.stem in args.cases)
    if not plans or set(args.cases) - {p.stem for p in plans}:
        raise SystemExit("No steps file for " + (", ".join(args.cases) or str(args.steps)))
    if args.score:
        from look import Looker
        looker = Looker(ROOT / "drawings", args.steps)
        plans = [plan for plan in plans if looker.knows(plan.stem)]
    part, parts = map(int, args.part.split("/"))
    plans = plans[part - 1::parts]
    unplanned = {p.stem for p in (ROOT / "cases").glob("*.swift")} - {p.stem for p in (ROOT / "cases").glob("*.json")}
    if unplanned:
        raise SystemExit("No steps file for " + ", ".join(sorted(unplanned)))
    args.out.mkdir(parents=True, exist_ok=True)

    work = Path(tempfile.mkdtemp())
    sdk = out("xcrun", "--sdk", SDK, "--show-sdk-path")
    out("xcrun", "--sdk", SDK, "clang", "-target", f"arm64-apple-ios{RUNTIME}-simulator", "-isysroot", sdk,
        "-fobjc-arc", "-c", ROOT / "recorder/start.m", "-o", work / "start.o")
    xcode = out("xcodebuild", "-version").split()
    runtime = next(r for r in json.loads(out("xcrun", "simctl", "list", "runtimes", "-j"))["runtimes"]
                   if r["identifier"] == "com.apple.CoreSimulator.SimRuntime.iOS-" + RUNTIME.replace(".", "-"))
    environment = {
        "xcode": f"{xcode[1]} ({xcode[-1]})",
        "sdk": SDK + out("xcrun", "--sdk", SDK, "--show-sdk-version"),
        "swift": re.search(r"Swift version (\S+)", out("xcrun", "swift", "--version", stderr=subprocess.DEVNULL))[1],
        "runtime": f"iOS {runtime['version']} ({runtime['buildversion']})",
        "device": DEVICE.replace("-", " "),
    }
    print(environment, flush=True)

    folder, finger = work / "finger", None
    folder.mkdir()
    simctl = ["xcrun", "simctl"]
    device = out(*simctl, "create", "reference", f"com.apple.CoreSimulator.SimDeviceType.{DEVICE}", runtime["identifier"])
    sim = lambda verb: [*simctl, verb, device]
    failed, memory = False, None
    try:
        start = time.time()
        with ThreadPoolExecutor(3) as pool:
            built = dict(zip(plans, pool.map(lambda p: build(source_of(p), work, sdk), plans)))
        print(f"built {len(plans)} cases in {time.time() - start:.0f} s", flush=True)
        start = time.time()
        out(*sim("boot"))
        out(*sim("bootstatus"))
        print(f"started the simulator in {time.time() - start:.0f} s", flush=True)
        for key in ("AccessibilityEnabled", "ApplicationAccessibilityEnabled"):
            out(*sim("spawn"), "defaults", "write", "com.apple.Accessibility", key, "-bool", "true")
        first = next((program for program, _, _ in built.values() if program and program.suffix == ".app"), None)
        if first:
            play(sim, first, [], args.limit, folder)  # accessibility is still loading when the first app starts
        touched = {plan for plan in plans if any(step[0] in FINGER for steps in json.loads(plan.read_text()).values() for step in steps)}
        for plan, (program, mode, rejected) in sorted(built.items(), key=lambda item: item[0] in touched):
            if program is None:
                failed = True
                continue
            if plan in touched and finger is None:
                start = time.time()
                finger = start_finger(device, folder)
                print(f"started the finger in {time.time() - start:.0f} s", flush=True)
            for scenario, steps in json.loads(plan.read_text()).items():
                start = time.time()
                look = None
                if args.score:
                    looker.start(plan.stem, scenario)
                    look = lambda step: looker.look(step, device)
                if memory is None and any(step[0] in ("color", "ink", "line") for step in steps):
                    memory = Memory()
                    memory.screen(device, "bmp")  # the first screenshot can take minutes
                unread = []
                def read(place):
                    shot = memory.screen(device, "bmp")
                    unread.extend([] if shot else [place])
                    return {2: color, 4: ink, 5: line}[len(place)](shot or bytes(54), *place)
                result = play(sim, program, steps, args.limit, folder, look, read)
                stuck = result["steps"][0].get("error", "").startswith("no result")
                if (unread or stuck) and not args.score:  # the simulator sometimes stops giving screenshots or results until the next launch
                    print(f"     playing {plan.stem}.{scenario} again", flush=True)
                    unread.clear()
                    result = play(sim, program, steps, args.limit, folder, look, read)
                if args.score:
                    looker.finish(result["steps"])
                for step in result["steps"]:
                    step["printed"] = settle_order(step["printed"])
                seconds = round(time.time() - start, 1)
                recording = {
                    "case": plan.stem, "scenario": scenario,
                    "sourceSha256": sha(source_of(plan)), "stepsSha256": sha(plan),
                    **environment, "swiftMode": mode, "swift6Errors": rejected,
                    "window": result.get("window"), "scale": result.get("scale"),
                    "volatile": {"recordedAt": time.strftime("%Y-%m-%dT%H:%M:%SZ", time.gmtime()), "seconds": seconds,
                                 "run": os.environ.get("RUN_URL"), "commit": os.environ.get("GITHUB_SHA"),
                                 "image": os.environ.get("ImageVersion")},
                    "steps": result["steps"]}
                write(args.out / f"{plan.stem}.{scenario}.json", recording)
                errors = [s for s in result["steps"] if "error" in s]
                failed = failed or bool(errors)
                print(f"{'FAIL' if errors else 'ok  '} {plan.stem}.{scenario} {seconds} s", flush=True)
                for step in errors:
                    print(f"     step {step['step']} {step.get('command')}: {step['error']}", flush=True)
    finally:
        if finger:
            finger.kill()
        for disk in [memory, looker.memory if args.score else None]:
            if disk:
                disk.close()
        subprocess.run(sim("shutdown"), capture_output=True)
        subprocess.run(sim("delete"), capture_output=True)
        shutil.rmtree(work, ignore_errors=True)
    if args.score:
        failed = looker.write(args.score, environment) or failed
    return 1 if failed else 0


if __name__ == "__main__":
    sys.exit(main())

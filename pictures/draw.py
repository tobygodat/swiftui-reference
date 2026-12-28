#!/usr/bin/env python3
"""Draw our cases with vphone-linux's default host and save the pictures in drawings/. Usage: draw.py VPHONE_LINUX [CASE...]

Needs Linux with swiftc and chromium, and the packages in requirements.txt.
"""
import argparse
import base64
import hashlib
import io
import json
import re
import subprocess
import sys
import tempfile
from concurrent.futures import ThreadPoolExecutor
from pathlib import Path

from PIL import Image

from score import HEIGHT, SCALE, WIDTH

ROOT = Path(__file__).resolve().parent.parent
PAGE = """<!doctype html><meta charset="utf-8"><style>{fonts} body {{ margin: 0; overflow: hidden }} svg {{ display: block }}</style>{svg}"""


def faces(host):
    """The fonts that the host's own preview brings, with their files inside."""
    def inside(link):
        return f"url(data:font/woff2;base64,{base64.b64encode((host / 'font' / link[1]).read_bytes()).decode()})"

    found = re.findall(r"@font-face \{[^}]*\}", (host / "recorder/preview.css").read_text())
    return "".join(re.sub(r"url\(/([^)]*)\)", inside, face) for face in found)


def rasterize(svg, fonts, folder):
    """The drawing as Chromium shows it at 3 pixels per point, averaged down to 1."""
    page, picture = folder / "page.html", folder / "page.png"
    page.write_text(PAGE.format(fonts=fonts, svg=svg))
    subprocess.run(["chromium", "--headless", "--disable-gpu", "--hide-scrollbars", f"--force-device-scale-factor={SCALE}",
                    f"--window-size={WIDTH},{HEIGHT}", f"--user-data-dir={folder / 'profile'}", "--virtual-time-budget=2000",
                    "--force-color-profile=srgb", f"--screenshot={picture}", page.as_uri()], check=True, capture_output=True, timeout=120)
    with Image.open(picture) as image:
        if image.size != (WIDTH * SCALE, HEIGHT * SCALE):
            raise ValueError(f"Chromium drew {image.size}")
        image = image.convert("RGB").reduce(SCALE)
    data = io.BytesIO()
    image.save(data, "PNG", optimize=True)
    return data.getvalue()


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("host", type=Path)
    parser.add_argument("cases", nargs="*")
    args = parser.parse_args()
    host = args.host.resolve() / "swift-host"
    if subprocess.run(["git", "-C", str(host), "status", "--porcelain"], check=True, capture_output=True, text=True).stdout:
        raise SystemExit("Commit the host first, so that the pictures name the version that drew them")
    commit = subprocess.run(["git", "-C", str(host), "rev-parse", "HEAD"], check=True, capture_output=True, text=True).stdout.strip()
    sys.path.insert(0, str(host))
    from render import render

    fonts = faces(host)
    with tempfile.TemporaryDirectory() as temp:
        temp = Path(temp)
        done = subprocess.run([sys.executable, "-B", host / "conformance/run", *args.cases, "--json", "--reference", ROOT,
                               "--keep", temp / "kept"], stdout=subprocess.PIPE, text=True)
        if done.returncode == 2:
            raise SystemExit("The host could not be measured")
        results = json.loads(done.stdout)["results"]
        jobs = {}
        for name, result in results.items():
            trace = temp / "kept" / name / "trace.json"
            if trace.is_file():
                for frame in json.loads(trace.read_text())["frames"]:
                    try:
                        jobs[f"{name}.{frame['step']}"] = render(frame["tree"], phone=True)
                    except (KeyError, ValueError, TypeError) as error:
                        print(f"{name}.{frame['step']} cannot be drawn: {type(error).__name__} {error}", file=sys.stderr)
        pictures = {}

        def draw(svg):
            key = hashlib.sha256(svg.encode()).hexdigest()
            (temp / key).mkdir()
            return key, rasterize(svg, fonts, temp / key)

        with ThreadPoolExecutor(4) as pool:
            pictures = dict(pool.map(draw, dict.fromkeys(jobs.values())))
    folder = ROOT / "drawings"
    index = folder / "index.json"
    drawings = json.loads(index.read_text())["drawings"] if args.cases and index.exists() else {}
    if drawings and json.loads(index.read_text())["host"] != commit:
        raise SystemExit("The other pictures are from another version of the host. Draw every case again")
    for old in folder.glob("*.png"):
        if not args.cases or old.name.split(".")[0] in args.cases:
            old.unlink()
            drawings.pop(old.stem, None)
    for name, svg in jobs.items():
        (folder / f"{name}.png").write_bytes(pictures[hashlib.sha256(svg.encode()).hexdigest()])
        drawings[name] = results[name.rsplit(".", 1)[0]]["status"]
    index.write_text(json.dumps({"host": commit, "engine": "default", "drawings": dict(sorted(drawings.items()))}, indent=1) + "\n")
    print(f"{len(jobs)} screens, {len(pictures)} different pictures, by {commit}")


if __name__ == "__main__":
    main()

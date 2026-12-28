"""Refuse a folder that holds anything but score files: numbers, and names already in the recordings. Usage: numbers_only.py FOLDER"""
import json
import math
import sys
from pathlib import Path

PARTS = {"score", "position", "shape", "color", "pixels", "move"}
AREAS = {"screen", "text", "controls", "rest"}
ROOT = Path(__file__).resolve().parent.parent


def number(value):
    return type(value) in (int, float) and math.isfinite(value) and value == round(value, 1)


def part(value):
    return all(name in PARTS and (number(item) if name != "move" else len(item) == 2 and all(abs(v) <= 8 for v in item))
               for name, item in value.items())


def check(folder):
    for path in folder.rglob("*"):
        if path.is_dir():
            continue
        if path.suffix != ".json" or path.is_symlink() or path.stat().st_size > 8_000_000:
            raise SystemExit(f"{path.name} is not a score file")
        data = json.loads(path.read_text(encoding="utf-8"))
        if data.keys() != {"apple", "drawings", "scores"} or len(json.dumps([data["apple"], data["drawings"]])) > 1000:
            raise SystemExit(f"{path.name} says more than scores")
        for name, screen in data["scores"].items():
            case, scenario, step = name.split(".")
            source = next(p for p in (ROOT / "recordings" / f"{case}.{scenario}.json", ROOT / "checks/pictures" / f"{case}.json") if p.exists())
            known = {node["label"] for s in json.loads(source.read_text()).get("steps", ()) for node in s["nodes"]}
            good = screen.keys() <= AREAS | {"background", "elements"} and len(screen["elements"]) <= 60 and number(screen["background"])
            good = good and all(part(screen[area]) for area in AREAS & screen.keys())
            for item in screen["elements"]:
                good = good and part({k: v for k, v in item.items() if k not in ("kind", "label", "frame")}) and len(item["frame"]) == 4
                good = good and (not known or item["label"] in known) and len(item["label"]) <= 2000
            if not good:
                raise SystemExit(f"{path.name}, {name}: more than scores")
    print("Only names and numbers")


if __name__ == "__main__":
    check(Path(sys.argv[1]))

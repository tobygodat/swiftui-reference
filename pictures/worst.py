#!/usr/bin/env python3
"""List the screens and elements that look least like Apple's. Usage: worst.py [scores.json...] [--count 20] [--case NAME] [--text]"""
import argparse
import json
from pathlib import Path

PARTS = ("position", "shape", "color")


def line(name, item):
    return (f"{item['score']:6.1f}  " + "".join(f"{item[part]:9.1f}" for part in PARTS) + f"{item['pixels']:9}  {name}"
            + (f"  moved {item['move'][0]}, {item['move'][1]}" if "move" in item else ""))


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("scores", nargs="*", type=Path, default=[Path(__file__).resolve().parent.parent / "scores.json"])
    parser.add_argument("--count", type=int, default=20)
    parser.add_argument("--case")
    parser.add_argument("--text", action="store_true", help="list text elements too; Inter is not Apple's font, so they never reach 100")
    args = parser.parse_args()
    files = [json.loads(path.read_text()) for path in args.scores]
    if len({json.dumps([data["apple"], data["drawings"]]) for data in files}) != 1:
        raise SystemExit("These scores are of different drawings or from different systems")
    data = files[0]
    scores = {name: item for file in files for name, item in file["scores"].items() if not args.case or name.split(".")[0] == args.case}
    print(f"Drawn by {data['drawings'].get('host', '?')}. 100 is identical.\n")
    heading = " score   position    shape    color   pixels"
    print("The worst screen of each case, outside the places where Apple has text and controls\n" + heading)
    screens = [(item["rest"], name, item) for name, item in scores.items() if "rest" in item]
    screens.sort(key=lambda row: row[0]["score"])
    if not args.case:
        screens = list({name.split(".")[0]: (rest, name, item) for rest, name, item in reversed(screens)}.values())[::-1]
    for rest, name, item in sorted(screens, key=lambda row: row[0]["score"])[:args.count]:
        apart = ", ".join(f"{area} {item[area]['score']}" for area in ("text", "controls") if area in item)
        print(line(name, rest) + f"  ({apart}{', background ' + str(item['background']) if item['background'] else ''})")
    print("\nElements\n" + heading)
    elements, seen = [], set()
    for name, item in scores.items():
        for element in item["elements"]:
            key = name.split(".")[0], element["kind"], element["label"], element["score"], tuple(element["frame"][2:])
            if (args.text or element["kind"] not in ("text", "title")) and key not in seen:
                seen.add(key)
                elements.append((element["score"], name, element))
    for _, name, element in sorted(elements, key=lambda row: row[0])[:args.count]:
        print(line(f"{name} {element['kind']} {element['label'][:50]!r}", element))


if __name__ == "__main__":
    main()

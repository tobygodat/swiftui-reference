#!/usr/bin/env python3
"""Name the first difference between a Linux trace and an Apple recording.

compare.py TRACE RECORDING     a trace.json tree, or a text file of printed lines
compare.py RECORDINGS OTHERS   two recordings, or two folders of them, apart from "volatile"

Exit 0 when they agree, 1 when they differ, 2 when they cannot be compared.
"""
import json, sys
from collections import Counter
from itertools import groupby
from pathlib import Path

KINDS = ("text", "button", "toggle", "field")


class Unusable(Exception):
    pass


def leaves(nodes, disabled=False):
    for node in nodes:
        off = disabled or node.get("disabled", False)
        if "children" in node:
            yield from leaves(node["children"], off)
        else:
            yield node["kind"], node.get("title") or "", node.get("value") or "", not off


def screen(nodes):
    return [{"kind": k, "label": l, "value": v if k in ("toggle", "field") else "", "enabled": e}
            for k, l, v, e in nodes if k in KINDS]


def first_screen_difference(linux, apple):
    for index in range(max(len(linux), len(apple))):
        if index == len(linux):
            return f"item {index + 1}: Linux shows nothing more, Apple shows {apple[index]['kind']} {apple[index]['label']!r}"
        if index == len(apple):
            return f"item {index + 1}: Linux shows {linux[index]['kind']} {linux[index]['label']!r}, Apple shows nothing more"
        for field in ("kind", "label", "value", "enabled"):
            a, b = linux[index][field], apple[index][field]
            if a != b:
                name = "" if field == "label" else f" of {apple[index]['label']!r}"
                return f"item {index + 1}, {field}{name}: Linux {a!r}, Apple {b!r}"
    return None


def compare_trace(trace, recording):
    steps = {s["step"]: s for s in recording["steps"]}
    if not trace["frames"]:
        raise Unusable("The trace has no screens")
    skipped = set()
    for frame in trace["frames"]:
        step = steps.get(frame["step"])
        if step is None:
            return f"step {frame['step']}: Linux has this step, the recording ends at {max(steps)}", ""
        apple = [(n["kind"], n["label"], n["value"], n["enabled"]) for n in step["nodes"]]
        linux = list(leaves(frame["tree"]))
        skipped |= {n[0] for n in apple + linux if n[0] not in KINDS}
        found = first_screen_difference(screen(linux), screen(apple))
        if found:
            return f"step {frame['step']} {step.get('command', 'start')}, {found}", ""
    if trace.get("failure") or trace["completed"] != max(steps):
        return f"Linux stopped after step {trace['completed']} of {max(steps)}: {trace.get('failure')}", ""
    note = f"; not compared: {', '.join(sorted(skipped))}" if skipped else ""
    return None, f"{len(trace['frames'])} screens agree{note}"


def settle_order(lines, text=lambda line: line):
    """Sort each run of lines that start with "~": their order is not fixed."""
    result = []
    for loose, group in groupby(lines, lambda line: text(line).startswith("~")):
        result += sorted(group, key=text) if loose else group
    return result


def drop_extra(lines, steps):
    """Leave out lines that Apple prints only in some runs, where the recording allows them."""
    kept, sure, index = [], [line for step in steps for line in step["printed"]], 0
    extra = Counter(line for step in steps for line in step.get("sometimes", []))
    for line in lines:
        if index < len(sure) and line == sure[index]:
            index += 1
        elif extra[line]:
            extra[line] -= 1
            continue
        kept.append(line)
    return kept


def compare_lines(lines, recording):
    lines = settle_order(drop_extra(lines, recording["steps"]))
    apple = settle_order([(s, line) for s in recording["steps"] for line in s["printed"]], lambda pair: pair[1])
    for index in range(max(len(lines), len(apple))):
        a = lines[index] if index < len(lines) else None
        step, b = apple[index] if index < len(apple) else (None, None)
        if a != b:
            where = f"step {step['step']} {step.get('command', 'start')}, " if step else ""
            return f"{where}printed line {index + 1}: Linux {a!r}, Apple {b!r}", ""
    return None, f"{len(apple)} printed lines agree"


def first_value_difference(a, b, path=""):
    if isinstance(a, dict) and isinstance(b, dict):
        for key in [*a, *(k for k in b if k not in a)]:
            if path == "" and key == "volatile":
                continue
            if key not in a or key not in b:
                return f"{path}{key}: only in the {'first' if key in a else 'second'}"
            found = first_value_difference(a[key], b[key], f"{path}{key}.")
            if found:
                return found
    elif isinstance(a, list) and isinstance(b, list):
        for index, (x, y) in enumerate(zip(a, b)):
            found = first_value_difference(x, y, f"{path}{index}.")
            if found:
                return found
        if len(a) != len(b):
            return f"{path[:-1]}: {len(a)} items, then {len(b)}"
    elif a != b:
        return f"{path[:-1]}: {a!r}, then {b!r}"
    return None


def compare_recordings(first, second):
    for a, b in zip(first["steps"], second["steps"]):
        if "sometimes" in a and "sometimes" not in b:
            b["printed"], b["sometimes"] = drop_extra(b["printed"], [a]), a["sometimes"]
    return first_value_difference(first, second)


def compare_folders(first, second):
    a, b = ({p.name: p for p in folder.glob("*.json")} for folder in (first, second))
    if not a and not b:
        raise Unusable("No recordings")
    differ = False
    for name in sorted(a.keys() | b.keys()):
        if name not in a or name not in b:
            found = f"only in {first if name in a else second}"
        else:
            found = compare_recordings(json.loads(a[name].read_text()), json.loads(b[name].read_text()))
        if found:
            differ = True
            print(f"{name}: {found}")
    return "The recordings differ" if differ else None, f"{len(a)} recordings agree"


def main(first, second):
    if first.is_dir() and second.is_dir():
        return compare_folders(first, second)
    recording = json.loads(second.read_text())
    if "stepsSha256" not in recording:
        raise Unusable(f"{second} is not a recording")
    try:
        trace = json.loads(first.read_text())
    except ValueError:
        trace = None
    if isinstance(trace, dict) and "frames" in trace:
        return compare_trace(trace, recording)
    if isinstance(trace, dict) and "stepsSha256" in trace:
        return compare_recordings(trace, recording), "The recordings agree"
    return compare_lines(first.read_text().splitlines(), recording)


if __name__ == "__main__":
    if len(sys.argv) != 3:
        sys.exit(__doc__)
    try:
        difference, summary = main(Path(sys.argv[1]), Path(sys.argv[2]))
    except (Unusable, OSError, ValueError, KeyError) as error:
        print(f"Cannot compare: {error!r}", file=sys.stderr)
        sys.exit(2)
    print(difference or summary)
    sys.exit(1 if difference else 0)

#!/usr/bin/env python3
"""Join recordings of one commit whose printed lines vary.

merge.py OUT RUN RUN...   folders of recordings

Lines every run printed stay in "printed". Lines only some runs printed go in "sometimes".
Anything else that differs is an error.
"""
import json, sys
from collections import Counter
from difflib import SequenceMatcher
from pathlib import Path

from compare import first_value_difference
from record import write


def common(a, b):
    blocks = SequenceMatcher(None, a, b, autojunk=False).get_matching_blocks()
    return [line for block in blocks for line in a[block.a:block.a + block.size]]


def merge(runs):
    first = runs[0]
    for steps in zip(*(run["steps"] for run in runs)):
        printed = [step["printed"] for step in steps]
        sure = printed[0]
        for lines in printed[1:]:
            sure = common(sure, lines)
        extra = Counter()
        for lines in printed:
            extra |= Counter(lines) - Counter(sure)
        for step in steps:
            step["printed"] = sure
            if extra:
                step["sometimes"] = sorted(extra.elements())
    for run in runs[1:]:
        found = first_value_difference(first, run)
        if found:
            raise SystemExit(f"{first['case']}.{first['scenario']}: {found}")
    return first


if __name__ == "__main__":
    if len(sys.argv) < 4:
        sys.exit(__doc__)
    out, *folders = map(Path, sys.argv[1:])
    for path in sorted(folders[0].glob("*.json")):
        write(out / path.name, merge([json.loads((folder / path.name).read_text()) for folder in folders]))

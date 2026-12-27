#!/usr/bin/env python3
"""Join recordings of one commit whose printed lines vary.

merge.py OUT RUN RUN...   folders of recordings

Lines every run printed stay in "printed". Lines only some runs printed go in "sometimes".
Anything else that differs is an error.
"""
import json, sys
from collections import Counter
from pathlib import Path

from compare import first_value_difference
from record import write


def common(a, b):
    """The longest list of lines found in both in this order, keeping lines of fixed order before "~" lines."""
    best = [[(0, 0, ())] * (len(b) + 1) for _ in range(len(a) + 1)]
    for i, x in enumerate(a, 1):
        for j, y in enumerate(b, 1):
            best[i][j] = max(best[i - 1][j], best[i][j - 1], key=lambda found: found[:2])
            if x == y:
                fixed, length, lines = best[i - 1][j - 1]
                together = (fixed + (not x.startswith("~")), length + 1, (*lines, x))
                best[i][j] = max(together, best[i][j], key=lambda found: found[:2])
    return list(best[-1][-1][2])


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

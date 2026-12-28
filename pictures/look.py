"""Look at the simulator's screen while record.py plays a case, and keep only scores."""
import json

from memory import Memory
from score import compare, reduce

LIMITS = {1: "color", 2: "shape", 3: "color", 4: "position"}


class Looker:
    def __init__(self, drawings, steps):
        self.folder, self.checks = drawings, steps.name == "pictures"
        index = drawings / "index.json"
        self.index = json.loads(index.read_text()) if index.exists() and not self.checks else {"drawings": {}}
        self.scores, self.failed = {}, False
        self.others = {} if self.checks else {folder.name: {} for folder in sorted((drawings.parent / "variants").iterdir())}
        self.memory = Memory()

    def knows(self, case):
        return self.checks or any(name.split(".")[0] == case for name in self.index["drawings"])

    def start(self, case, scenario):
        self.key, self.screens = f"{case}.{scenario}", {}

    def look(self, step, device):
        if self.checks or f"{self.key}.{step}" in self.index["drawings"]:
            if picture := self.memory.screen(device, "png"):
                self.screens[step] = reduce(picture)
            else:
                print(f"FAIL no picture of {self.key}.{step}", flush=True)
                self.failed = True

    def finish(self, steps):
        nodes = {step["step"]: step["nodes"] for step in steps}
        for step, screen in self.screens.items():
            if step not in nodes:
                continue
            if self.checks:
                other = self.screens[0]
            else:
                other = reduce((self.folder / f"{self.key}.{step}.png").read_bytes())
            self.scores[f"{self.key}.{step}"] = compare(screen, other, nodes[step])
            for name, scores in self.others.items():
                if (picture := self.folder.parent / "variants" / name / f"{self.key}.{step}.png").exists():
                    scores[f"{self.key}.{step}"] = compare(screen, reduce(picture.read_bytes()), nodes[step])
        if self.checks:
            self.check()
        self.screens = {}

    def check(self):
        """A screen must score 100 against itself, and each mistake must score worse, mostly in the part it belongs to."""
        found = [self.scores[f"{self.key}.{step}"] for step in range(6)]
        problems = [f"step {step}: the same screen scored {found[step]['screen']['score']}" for step in (0, 5)
                    if any(item["score"] != 100 for item in [found[step]["screen"], *found[step]["elements"]])]
        for step, part in LIMITS.items():
            worst = min(found[step]["elements"], key=lambda item: item["score"])
            if found[step]["screen"]["score"] >= 100 or max(("position", "shape", "color"), key=worst.get) != part:
                problems.append(f"step {step}: {part} was not the main loss: {worst}")
        for step in range(6):
            worst = min(found[step]["elements"], key=lambda item: item["score"])
            print(f"     check {step}: screen {found[step]['screen']['score']}, worst {worst}", flush=True)
        for problem in problems:
            print("FAIL " + problem, flush=True)
        self.failed = self.failed or bool(problems)

    def write(self, path, environment):
        path.parent.mkdir(parents=True, exist_ok=True)
        about = {key: value for key, value in self.index.items() if key != "drawings"}
        for name, scores in {"": self.scores, **self.others}.items():
            file = path.with_stem(f"{path.stem}-{name}") if name else path
            file.write_text(json.dumps({"apple": environment, "drawings": about, "scores": scores}, indent=1, ensure_ascii=False) + "\n")
        return self.failed

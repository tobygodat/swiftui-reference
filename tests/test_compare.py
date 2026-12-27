import json, subprocess, sys, tempfile, unittest
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
sys.path.insert(0, str(ROOT))
from merge import merge


def node(kind, label, value="", enabled=True):
    return {"kind": kind, "label": label, "value": value, "enabled": enabled, "frame": [0, 0, 1, 1]}


RECORDING = {"stepsSha256": "x", "volatile": {"seconds": 1}, "steps": [
    {"step": 0, "printed": ["made 1"], "nodes": [node("title", "Home"), node("text", "0"), node("button", "Add")]},
    {"step": 1, "command": ["tap", "Add"], "printed": ["added"], "nodes": [node("text", "1"), node("button", "Add")]}]}


def trace(second="1"):
    tree = lambda count: [{"kind": "column", "children": [
        {"kind": "text", "title": count}, {"kind": "button", "title": "Add", "value": "plus"}]}]
    return {"completed": 1, "frames": [{"step": 0, "tree": tree("0")}, {"step": 1, "tree": tree(second)}]}


class CompareTest(unittest.TestCase):
    def run_tool(self, first, second=RECORDING):
        with tempfile.TemporaryDirectory() as folder:
            paths = [Path(folder, "first"), Path(folder, "second")]
            for path, value in zip(paths, (first, second)):
                path.write_text(value if isinstance(value, str) else json.dumps(value))
            done = subprocess.run([sys.executable, str(ROOT / "compare.py"), *map(str, paths)], text=True, capture_output=True)
            return done.returncode, done.stdout + done.stderr

    def test_same_screens(self):
        self.assertEqual(self.run_tool(trace()), (0, "2 screens agree; not compared: title\n"))

    def test_first_different_screen(self):
        code, text = self.run_tool(trace("2"))
        self.assertEqual((code, text), (1, "step 1 ['tap', 'Add'], item 1, label: Linux '2', Apple '1'\n"))

    def test_linux_stopped_early(self):
        short = {**trace(), "completed": 0, "failure": "no control"}
        short["frames"] = short["frames"][:1]
        self.assertEqual(self.run_tool(short), (1, "Linux stopped after step 0 of 1: no control\n"))

    def test_printed_lines(self):
        self.assertEqual(self.run_tool("made 1\nadded\n")[0], 0)
        code, text = self.run_tool("made 1\nmade 2\n")
        self.assertEqual((code, text), (1, "step 1 ['tap', 'Add'], printed line 2: Linux 'made 2', Apple 'added'\n"))

    def test_loose_lines_match_in_any_order(self):
        loose = {"stepsSha256": "x", "steps": [{"step": 0, "printed": ["a", "~ 1", "~ 2", "b"], "nodes": []}]}
        self.assertEqual(self.run_tool("a\n~ 2\n~ 1\nb\n", loose)[0], 0)
        self.assertEqual(self.run_tool("~ 2\na\n~ 1\nb\n", loose)[0], 1)

    def test_lines_apple_prints_only_sometimes(self):
        varies = {"stepsSha256": "x", "steps": [{"step": 0, "printed": ["a", "b"], "sometimes": ["b", "c"], "nodes": []}]}
        for text, code in (("a\nb\n", 0), ("a\nc\nb\nb\n", 0), ("a\nb\nb\nb\n", 1), ("b\na\n", 1), ("a\nc\n", 1)):
            self.assertEqual(self.run_tool(text, varies)[0], code, text)

    def test_merge_keeps_what_every_run_printed(self):
        def run(*lines):
            return {"case": "A", "scenario": "main", "volatile": {}, "steps": [{"step": 0, "printed": list(lines), "nodes": []}]}
        merged = merge([run("a", "b", "c"), run("a", "c"), run("a", "d", "c")])["steps"][0]
        self.assertEqual((merged["printed"], merged["sometimes"]), (["a", "c"], ["b", "d"]))
        merged = merge([run("~ a", "~ b", "~ b", "s", "z"), run("~ a", "s", "~ b", "z")])["steps"][0]
        self.assertEqual((merged["printed"], merged["sometimes"]), (["~ a", "s", "z"], ["~ b", "~ b"]))

    def test_recordings_ignore_only_volatile(self):
        self.assertEqual(self.run_tool({**RECORDING, "volatile": {"seconds": 9}})[0], 0)
        self.assertEqual(self.run_tool({**RECORDING, "stepsSha256": "y"})[0], 1)

    def test_unusable_input(self):
        self.assertEqual(self.run_tool(trace(), {})[0], 2)


if __name__ == "__main__":
    unittest.main()

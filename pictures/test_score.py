import io
import json
import tempfile
import unittest
from pathlib import Path

from PIL import Image, ImageDraw, ImageFilter

import numbers_only
from score import compare, reduce

CARD, WORD = [100, 200, 200, 120], [100, 400, 200, 40]
NODES = [{"kind": "element", "label": "card", "frame": CARD}, {"kind": "text", "label": "word", "frame": WORD}]


def screen(color=(50, 120, 230), right=0, shadow=80, width=2):
    image = Image.new("RGB", (1206, 2622), "white")
    dark = Image.new("L", image.size, 0)
    x = 3 * right
    ImageDraw.Draw(dark).rectangle([300 + x, 620, 900 + x, 980], fill=shadow)
    image.paste("black", mask=dark.filter(ImageFilter.GaussianBlur(20)))
    draw = ImageDraw.Draw(image)
    draw.rounded_rectangle([300 + x, 600, 900 + x, 960], 48, fill=color)
    for letter in range(12):
        draw.line([320 + 45 * letter, 1215, 340 + 45 * letter, 1300], fill="black", width=3 * width)
    data = io.BytesIO()
    image.save(data, "PNG")
    return reduce(data.getvalue())


class Scores(unittest.TestCase):
    @classmethod
    def setUpClass(cls):
        cls.right = screen()

    def judge(self, element, part, **mistake):
        found = compare(self.right, screen(**mistake), NODES)
        hit = found["elements"][element]
        self.assertLess(found["screen"]["score"], 100)
        self.assertLess(hit["score"], 100)
        self.assertEqual(max(("position", "shape", "color"), key=hit.get), part, hit)
        self.assertAlmostEqual(100 - hit["score"], hit["position"] + hit["shape"] + hit["color"], delta=0.3)
        self.assertEqual(found["elements"][1 - element]["score"], 100)
        return hit

    def test_the_same_screen_is_perfect(self):
        found = compare(self.right, screen(), NODES)
        self.assertEqual([found["screen"]["score"], *(item["score"] for item in found["elements"])], [100, 100, 100])

    def test_color(self):
        self.judge(0, "color", color=(60, 120, 205))

    def test_shadow(self):
        self.judge(0, "color", shadow=0)

    def test_weight(self):
        self.judge(1, "shape", width=3)

    def test_move(self):
        self.assertEqual(self.judge(0, "position", right=2)["move"], [-2, 0])

    def test_only_numbers_pass(self):
        found = compare(self.right, screen(right=2), [{**node, "label": "card"} for node in NODES])
        data = {"apple": {}, "drawings": {}, "scores": {"Mistakes.main.0": found}}
        with tempfile.TemporaryDirectory() as folder:
            file = Path(folder) / "scores.json"
            file.write_text(json.dumps(data))
            numbers_only.check(Path(folder))
            for change in ({"pixels": [[1, 2], [3, 4]]}, {"screen": {"score": 1.234}}):
                file.write_text(json.dumps({**data, "scores": {"Mistakes.main.0": {**found, **change}}}))
                self.assertRaises(SystemExit, numbers_only.check, Path(folder))
            file.write_text(json.dumps(data))
            (Path(folder) / "screen.png").write_bytes(b"")
            self.assertRaises(SystemExit, numbers_only.check, Path(folder))


if __name__ == "__main__":
    unittest.main()

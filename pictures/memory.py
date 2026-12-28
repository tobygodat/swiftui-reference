"""The simulator's screen, without a file on a real disk.

simctl can only save a screen as a file, so it goes to a small disk made of memory and is deleted once read.
"""
import struct
import subprocess
from collections import Counter
from pathlib import Path


class Memory:
    def __init__(self):
        self.disk = subprocess.run(["hdiutil", "attach", "-nomount", "ram://131072"], check=True, capture_output=True, text=True).stdout.strip()
        self.folder = Path(f"/Volumes/screens-{Path(self.disk).name}")
        subprocess.run(["diskutil", "eraseVolume", "HFS+", self.folder.name, self.disk], check=True, capture_output=True)

    def screen(self, device, kind):
        """The bytes of a screenshot, or None when the simulator gave none in four attempts."""
        if not self.folder.is_mount():
            raise SystemExit("There is no disk of memory for the screen")
        file = self.folder / f"screen.{kind}"
        for _ in range(4):
            try:
                subprocess.run(["xcrun", "simctl", "io", device, "screenshot", f"--type={kind}", str(file)], check=True, capture_output=True, timeout=30)
                return file.read_bytes()
            except (subprocess.CalledProcessError, subprocess.TimeoutExpired) as error:
                print(f"     reading the screen failed: {type(error).__name__}", flush=True)
            finally:
                file.unlink(missing_ok=True)
        return None

    def close(self):
        subprocess.run(["hdiutil", "detach", "-force", self.disk], capture_output=True)


def color(bitmap, x, y):
    """The color of one pixel of a BMP file, such as #34c759."""
    start, = struct.unpack_from("<I", bitmap, 10)
    width, height = struct.unpack_from("<ii", bitmap, 18)
    bits, = struct.unpack_from("<H", bitmap, 28)
    if bits not in (24, 32) or not (0 <= x < width and 0 <= y < abs(height)):
        return "none"
    row = y if height < 0 else height - 1 - y
    at = start + row * ((width * bits + 31) // 32 * 4) + x * bits // 8
    blue, green, red = bitmap[at:at + 3]
    return f"#{red:02x}{green:02x}{blue:02x}"


def line(bitmap, left, top, right, bottom, scale):
    """The colors along one row of pixels, each with the point where it starts."""
    colors = [color(bitmap, x, top) for x in range(left, right)]
    if not colors or "none" in colors:
        return "none"
    return ", ".join(f"{(left + at) / scale:.2f} {name}" for at, name in enumerate(colors) if at == 0 or colors[at - 1] != name)


def ink(bitmap, left, top, right, bottom):
    """The color in the box that is furthest from its most common color, such as that of letters on a button."""
    counts = Counter(color(bitmap, x, y) for y in range(top, bottom) for x in range(left, right))
    if not counts or "none" in counts:
        return "none"
    parts = lambda name: [int(name[i:i + 2], 16) for i in (1, 3, 5)]
    ground = parts(counts.most_common(1)[0][0])
    return max(sorted(counts), key=lambda name: sum((a - b) ** 2 for a, b in zip(parts(name), ground)))

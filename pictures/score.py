"""Score how far a drawing is from a screen, as numbers only.

Both pictures are 402 by 874 pixels, one pixel per point, reduced from 3 by averaging. Colors are compared in OKLab, where 0 is
the same color and 100 is black against white. A score is 100 minus the mean difference over the pixels where either
picture shows something other than its background. What is lost is split into three parts that add up to it:

position  what goes away when the drawing is moved to where it fits best, by at most 8 points
shape     what is left within a pixel of an edge: outlines, line widths, glyphs
color     what is left elsewhere: fills, gradients, shadows
"""
import io

import numpy as np
from PIL import Image, ImageCms

WIDTH, HEIGHT, SCALE = 402, 874, 3
REACH, MARGIN, INK, EDGE = 8, 4, 2.0, 6.0
GROUPS = {"text": "text", "title": "text", "button": "controls", "toggle": "controls", "field": "controls"}
SRGB = ImageCms.createProfile("sRGB")


def reduce(data):
    """A picture in memory as OKLab, one pixel per point."""
    image = Image.open(io.BytesIO(data))
    if profile := image.info.get("icc_profile"):
        image = ImageCms.profileToProfile(image.convert("RGB"), ImageCms.ImageCmsProfile(io.BytesIO(profile)), SRGB)
    image = image.convert("RGB")
    if image.size == (WIDTH * SCALE, HEIGHT * SCALE):
        image = image.reduce(SCALE)
    if image.size != (WIDTH, HEIGHT):
        raise ValueError(f"A picture of {image.size[0]} by {image.size[1]} pixels")
    return lab(np.asarray(image, dtype=np.float32) / 255)


def lab(rgb):
    linear = np.where(rgb <= 0.04045, rgb / 12.92, ((rgb + 0.055) / 1.055) ** 2.4)
    cones = np.cbrt(linear @ np.array([[0.4122214708, 0.2119034982, 0.0883024619], [0.5363325363, 0.6806995451, 0.2817188376],
                                       [0.0514459929, 0.1073969566, 0.6299787005]], dtype=np.float32))
    return 100 * cones @ np.array([[0.2104542553, 1.9779984951, 0.0259040371], [0.793617785, -2.428592205, 0.7827717662],
                                   [-0.0040720468, 0.4505937099, -0.808675766]], dtype=np.float32)


def distance(a, b):
    return np.minimum(np.sqrt(((a - b) ** 2).sum(axis=-1)), 100)


def counted():
    """Where screens are compared: not the status bar and not the home indicator, which only the simulator draws."""
    mask = np.ones((HEIGHT, WIDTH), dtype=bool)
    mask[:62] = False
    mask[852:, 120:282] = False
    return mask


COUNTED = counted()


def background(picture):
    """The most common color."""
    colors, counts = np.unique(np.round(picture[COUNTED]), axis=0, return_counts=True)
    return colors[counts.argmax()]


def edges(picture):
    """Within a pixel of a sharp change."""
    found = np.zeros(picture.shape[:2], dtype=bool)
    for axis in (0, 1):
        step = distance(np.delete(picture, 0, axis), np.delete(picture, -1, axis)) > EDGE
        for index in (0, 1):
            found |= np.pad(step, [((index, 1 - index) if a == axis else (0, 0)) for a in (0, 1)])
    return found


class Pair:
    """A screen and a drawing of it."""

    def __init__(self, screen, drawing):
        self.pictures = screen, drawing
        self.backgrounds = [background(p) for p in self.pictures]
        self.ink = [(distance(p, b) > INK) & COUNTED for p, b in zip(self.pictures, self.backgrounds)]
        self.edges = [edges(p) for p in self.pictures]

    def lost(self, box, dx=0, dy=0, within=None):
        """The difference at each pixel of the box, with the drawing moved by dx and dy, and whether it is near an edge."""
        top, bottom, left, right = box
        rows = np.clip(np.arange(top, bottom) - dy, 0, HEIGHT - 1)[:, None]
        columns = np.clip(np.arange(left, right) - dx, 0, WIDTH - 1)[None, :]
        here = np.s_[top:bottom, left:right]
        seen = (self.ink[0][here] | self.ink[1][rows, columns]) & COUNTED[here]
        if within is not None:
            seen = seen & within[here]
        return (distance(self.pictures[0][here], self.pictures[1][rows, columns]) * seen, seen,
                self.edges[0][here] | self.edges[1][rows, columns])

    def score(self, box=(0, HEIGHT, 0, WIDTH), within=None, move=True):
        lost, seen, near = self.lost(box, within=within)
        size = int(seen.sum())
        if not size:
            return None
        first, best, place = float(lost.sum()), float(lost.sum()), (0, 0)
        if move and first:
            for dy in range(-REACH, REACH + 1):
                for dx in range(-REACH, REACH + 1):
                    total = float(self.lost(box, dx, dy, within)[0].sum())
                    if total < best * 0.999:
                        best, place = total, (dx, dy)
            lost, _, near = self.lost(box, *place, within)
        shape = float(lost[near].sum())
        parts = {"position": first - best, "shape": shape, "color": best - shape}
        result = {"score": 100 - first / size, **{name: value / size for name, value in parts.items()}}
        result = {name: round(min(100, max(0, value)), 1) for name, value in result.items()}
        if first and result["score"] == 100:
            result["score"] = 99.9
        if best < first * 0.7:
            result["move"] = list(place)
        return {**result, "pixels": size}


def box_of(frame, margin=MARGIN):
    x, y, w, h = frame
    top, bottom = max(0, round(y) - margin), min(HEIGHT, round(y + h) + margin)
    left, right = max(0, round(x) - margin), min(WIDTH, round(x + w) + margin)
    return (top, bottom, left, right) if bottom - top > 2 * margin and right - left > 2 * margin else None


def compare(screen, drawing, nodes):
    """Scores for the screen, for text, controls and everything else apart, and for each recorded element."""
    pair = Pair(screen, drawing)
    owner = np.full((HEIGHT, WIDTH), 2, dtype=np.int8)
    places = [(node, box_of(node["frame"])) for node in nodes]
    for code, group in ((1, "controls"), (0, "text")):
        for node, box in places:
            if box and GROUPS.get(node["kind"]) == group:
                owner[box[0]:box[1], box[2]:box[3]] = code
    result = {"screen": pair.score(move=False), "background": round(float(distance(*pair.backgrounds)), 1)}
    for code, group in enumerate(("text", "controls", "rest")):
        result[group] = pair.score(within=owner == code, move=False)
    elements, seen = [], set()
    for node, box in places:
        key = node["kind"], node["label"], tuple(node["frame"])
        if box and key not in seen and len(elements) < 60 and (found := pair.score(box)):
            seen.add(key)
            elements.append({"kind": node["kind"], "label": node["label"], "frame": node["frame"], **found})
    return {**{name: value for name, value in result.items() if value is not None}, "elements": elements}

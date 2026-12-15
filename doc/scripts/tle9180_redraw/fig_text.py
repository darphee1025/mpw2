"""Write PDF text baselines as editable draw.io labels, including rotated pin numbers."""
import html
import math
from collections import defaultdict
from dataclasses import dataclass
from functools import lru_cache
from pathlib import Path
from xml.etree import ElementTree as ET

from PIL import ImageFont

FONT_DIR = Path("/System/Library/Fonts/Supplemental")


def fmt(value):
    return f"{value:.5f}".rstrip("0").rstrip(".") or "0"


def pdf_color(components):
    if not components:
        return "#000000"
    if isinstance(components, (float, int)):
        components = (components,)
    if len(components) == 1:
        components = components * 3
    if len(components) == 4:
        c, m, y, k = components
        components = tuple(1 - min(1, value + k) for value in (c, m, y))
    return "#" + "".join(f"{round(max(0, min(1, v)) * 255):02x}" for v in components[:3])


@dataclass
class Letter:
    along: float
    normal: float
    angle: float
    size: float
    advance: float
    font: str
    color: str
    text: str

    @classmethod
    def from_pdf(cls, c, height):
        a, b, c2, d, x, y_up = c["matrix"]
        # pdfplumber's 'size' equals the axis-aligned bbox height. For a rotated
        # label it can be the glyph *width*. Invert the transformed bbox.
        along_scale = math.hypot(a, b)
        across_scale = math.hypot(c2, d)
        if not along_scale or not across_scale:
            return None
        font_size = ((c["height"] - abs(b*c["adv"])) / abs(d) if abs(d) >= abs(c2)
                     else (c["width"] - abs(a*c["adv"])) / abs(c2)) * across_scale
        # Horizontal PDF text matrices may contain an internal text rise. The
        # superscripts/subscripts in this manual are explicitly positioned runs.
        angle = math.atan2(-b, a)
        ux, uy = math.cos(angle), math.sin(angle)
        y = height - y_up
        font = c["fontname"].split("+")[-1]
        text = c["text"]
        if "Symbol" in font and text == "W":
            text = "Ω"
        return cls(x*ux+y*uy, -x*uy+y*ux, angle, font_size,
                   c["adv"]*along_scale, font, pdf_color(c["non_stroking_color"]), text)


def font_style(font):
    styles = int("Bold" in font) + 2*int(any(word in font for word in ("Italic", "Oblique", "-It")))
    family = "Verdana" if "Verdana" in font else "Arial"
    return family, styles, 0.345


@lru_cache(maxsize=None)
def reference_font(family, style):
    suffix = ("", " Bold", " Italic", " Bold Italic")[style]
    path = FONT_DIR / f"{family}{suffix}.ttf"
    return ImageFont.truetype(str(path), size=512)


def split_layout_spaces(letters):
    """Repeated spaces often align labels in a PDF; fix each at its own source position."""
    positions = [index for index, letter in enumerate(letters) if letter.text.strip()]
    if not positions:
        return
    start = positions[0]
    previous = start
    for current in positions[1:]:
        if current - previous > 2:
            yield letters[start:previous + 1]
            start = current
        previous = current
    yield letters[start:previous + 1]



def glyph_runs(page, bbox):
    by_baseline = defaultdict(list)
    for char in page.chars:
        cx = (char["x0"] + char["x1"]) / 2
        cy = (char["top"] + char["bottom"]) / 2
        if not (bbox[0] <= cx <= bbox[2] and bbox[1] <= cy <= bbox[3]):
            continue
        letter = Letter.from_pdf(char, page.height)
        if letter is None or letter.size <= 0:
            continue
        key = (round(letter.angle, 4), round(letter.normal, 2),
               round(letter.size, 2), letter.font, letter.color)
        by_baseline[key].append(letter)
    for row in by_baseline.values():
        row.sort(key=lambda l: l.along)
        run = []
        for letter in row:
            if run:
                gap = letter.along - (run[-1].along + run[-1].advance)
                # Spaces in these PDFs have a PDF character, including spaces inside
                # normal labels. Larger jumps indicate independent adjacent pin labels.
                if gap > max(.45, letter.size * .14) or gap < -.22 * letter.size:
                    yield from split_layout_spaces(run)
                    run = []
            run.append(letter)
        if run:
            yield from split_layout_spaces(run)


def draw_pdf_text(root, page, bbox, scale=2, pad=16):
    """Emit labels into an existing mxCell root. Coordinates are PDF top-left points."""
    count = 0
    for run in glyph_runs(page, bbox):
        while run and not run[0].text.strip():
            run.pop(0)
        while run and not run[-1].text.strip():
            run.pop()
        if not run:
            continue
        first = run[0]
        last = run[-1]
        text = "".join(item.text for item in run)
        family, style, baseline_offset = font_style(first.font)
        font_size = first.size * scale
        width = (last.along + last.advance - first.along) * scale
        # HTML overflow is intentionally visible. Added width keeps Chromium from
        # ellipsizing or wrapping at a glyph's right side-bearing on zoom.
        nominal_width = reference_font(family, style).getlength(text) * font_size/512
        stretch = width / nominal_width if nominal_width else 1
        box_width = max(nominal_width, width) * 1.08 + 3
        box_height = font_size * 1.2
        local_x = first.along + box_width/(2*scale)
        local_y = first.normal - first.size*baseline_offset
        ca, sa = math.cos(first.angle), math.sin(first.angle)
        center_x = (local_x*ca-local_y*sa-bbox[0])*scale + pad
        center_y = (local_x*sa+local_y*ca-bbox[1])*scale + pad
        angle = math.degrees(first.angle) % 360
        value = f'<div style="white-space:pre;height:{fmt(box_height)}px;line-height:{fmt(box_height)}px;transform:scaleX({fmt(stretch)});transform-origin:left center">{html.escape(text)}</div>'
        cell = ET.SubElement(root, "mxCell", id=f"pdf-text-{count:04}", value=value,
                    style=("text;html=1;strokeColor=none;fillColor=none;align=left;"
                           "verticalAlign=middle;spacing=0;whiteSpace=nowrap;autosize=0;overflow=fill;"
                           f"fontFamily={family};fontSize={fmt(font_size)};fontStyle={style};"
                           f"fontColor={first.color};rotation={fmt(angle)};"),
                    vertex="1", parent="1")
        ET.SubElement(cell, "mxGeometry", x=fmt(center_x-box_width/2), y=fmt(center_y-box_height/2),
                      width=fmt(box_width), height=fmt(box_height), **{"as":"geometry"})
        count += 1
    return count

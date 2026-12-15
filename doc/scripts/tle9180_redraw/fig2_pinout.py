"""Keep each pair of Figure 2 lead rectangles together with its editable PDF labels."""
from collections import defaultdict
import re
from xml.etree import ElementTree as ET

from figs import fmt


# Rev. 1.21, Pin Definitions and Functions, pp. 11–17. Case follows the figure.
PIN_NAMES = (
    "GND APC ERR IH1 IL1 IL2 IH2 IH3 IL3 MISO MOSI CSN CLK_SPI VCC VO3 SOFF "
    "ISN3 ISP3 N.C. VDHP CH2 CL2 N.C. INH Vs N.C. CH1 CL1 CP_GND CB GL1 SL1 "
    "BH1 SH1 GH1 VDH1 SL2 GL2 N.C. VDH2 BH2 SH2 GH2 N.C. VDH3 BH3 SH3 GH3 "
    "SL3 GL3 GND N.C. PFB3 PFB2 PFB1 ISN2 ISP2 VO2 VRO VO1 ISP1 ISN1 AGND ENA"
).split()
# Only the marks actually drawn in Figure 2. CSN has no overbar in the figure.
OVERBARS = {3, 4, 7, 8, 16, 24}


def box(cell):
    geometry = cell.find("mxGeometry")
    if cell.get("edge"):
        points = [(float(p.get("x")), float(p.get("y"))) for p in geometry.iter("mxPoint")]
        xs, ys = zip(*points)
        return min(xs), min(ys), max(xs), max(ys)
    x, y, w, h = (float(geometry.get(key)) for key in ("x", "y", "width", "height"))
    if "rotation=270;" in cell.get("style", ""):
        x, y, w, h = x + (w-h)/2, y + (h-w)/2, h, w
    return x, y, x+w, y+h


def center(cell):
    x0, y0, x1, y1 = box(cell)
    return (x0+x1)/2, (y0+y1)/2


def group_pins(root):
    """Group source geometry in place, verifying all 64 pin/name associations."""
    cells = list(root)
    labels = {cell: re.sub("<[^>]+>", "", cell.get("value"))
              for cell in cells if cell.get("id", "").startswith("pdf-text-")}
    numbers = {int(label): cell for cell, label in labels.items() if label.isdecimal()}
    if numbers.keys() != set(range(1, 65)) or len(labels) != 130:
        raise ValueError("Expected 64 pin numbers, 64 names and two caption labels")

    centers = {n: center(cell) for n, cell in numbers.items()}
    # Each side has 16 pins in counter-clockwise order starting at the bottom left.
    def nearest(side, point):
        axis = 0 if side in (0, 2) else 1
        span = range(16*side+1, 16*side+17)
        return min(span, key=lambda n: abs(centers[n][axis] - point[axis]))

    middle_x = (centers[1][0] + centers[16][0])/2
    middle_y = (centers[17][1] + centers[32][1])/2

    def side_of(vertical_pin, point):
        if vertical_pin:
            return 0 if point[1] > middle_y else 2
        return 1 if point[0] > middle_x else 3

    groups = {n: [cell] for n, cell in numbers.items()}
    names, bars = {}, set()
    for cell, label in labels.items():
        if label.isdecimal() or label in ("Figure 2", "Pin Configuration"):
            continue
        point = center(cell)
        side = side_of("rotation=270;" in cell.get("style"), point)
        n = nearest(side, point)
        if label != PIN_NAMES[n-1] or n in names:
            raise ValueError(f"Pin {n} has unexpected or duplicated name {label}")
        names[n] = label
        groups[n].append(cell)

    leads = defaultdict(list)
    for cell in cells:
        style = cell.get("style", "")
        if style.startswith("rounded=0;") and "strokeColor=#000000;" in style:
            x0, y0, x1, y1 = box(cell)
            point = center(cell)
            side = side_of(y1-y0 > x1-x0, point)
            n = nearest(side, point)
            leads[n].append(cell)
            groups[n].append(cell)
        elif cell.get("edge") and not (cell.get("source") or cell.get("target")):
            x0, y0, x1, y1 = box(cell)
            # The page frame spans hundreds of units. Short marks outside the
            # package are the six separate PDF strokes denoting active-low pins.
            if max(x1-x0, y1-y0) < 50:
                point = center(cell)
                n = nearest(side_of(y1-y0 > x1-x0, point), point)
                bars.add(n)
                groups[n].append(cell)
    if (len(names) != 64 or set(leads) != set(numbers) or
            any(len(parts) != 2 for parts in leads.values()) or bars != OVERBARS):
        raise ValueError("Incomplete Figure 2 pin labels, outlines or polarity marks")

    for n in sorted(numbers):
        parts = groups[n]
        bounds = [box(cell) for cell in parts]
        x, y = min(b[0] for b in bounds), min(b[1] for b in bounds)
        right, bottom = max(b[2] for b in bounds), max(b[3] for b in bounds)
        identifier = f"fig2-pin-{n:02d}"
        group = ET.Element("mxCell", id=identifier, parent="1", style="group;",
                           vertex="1", connectable="0")
        ET.SubElement(group, "mxGeometry", x=fmt(x), y=fmt(y), width=fmt(right-x),
                      height=fmt(bottom-y), **{"as": "geometry"})
        # Put groups in the original lead paint layer, before the central pad.
        root.insert(list(root).index(leads[n][0]), group)
        for cell in parts:
            cell.set("parent", identifier)
            geometry = cell.find("mxGeometry")
            coords = geometry.iter("mxPoint") if cell.get("edge") else (geometry,)
            for point in coords:
                point.set("x", fmt(float(point.get("x")) - x))
                point.set("y", fmt(float(point.get("y")) - y))

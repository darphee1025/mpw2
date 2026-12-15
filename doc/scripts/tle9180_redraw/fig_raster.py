"""Editable reconstructions of bitmap-only timing figures in TLE9180D-32QK Rev. 1.21.

Coordinates are measured in the embedded bitmap's original pixels. The caller
positions it in PDF layout coordinates and adds the original frame and caption.
"""

from xml.etree import ElementTree as ET


BITMAP_SIZE = {
    15: (726, 472), 16: (726, 473), 17: (726, 471), 18: (726, 470),
    19: (726, 484), 20: (726, 474), 21: (726, 477), 22: (732, 544),
    23: (734, 510), 30: (397, 109),
}


def fmt(number):
    return f"{number:.4f}".rstrip("0").rstrip(".") or "0"


class TimingCanvas:
    def __init__(self, root, number, box):
        self.root = root
        self.number = number
        self.x0, self.y0, width, height = box
        original_width, original_height = BITMAP_SIZE[number]
        self.sx, self.sy = width / original_width, height / original_height
        self.index = 0

    def ident(self, label):
        self.index += 1
        return f"raster-{self.number}-{label}-{self.index}"

    def point(self, parent, xy, role=None):
        x, y = xy
        attributes = {"x": fmt(self.x0 + x * self.sx), "y": fmt(self.y0 + y * self.sy)}
        if role:
            attributes["as"] = role
        ET.SubElement(parent, "mxPoint", attributes)

    def path(self, label, coords, width=1.55, dashed=False, color="#000000"):
        style = ("noEdgeStyle=1;edgeStyle=none;rounded=0;startArrow=none;endArrow=none;"
                 f"strokeColor={color};strokeWidth={fmt(width * self.sx)};")
        if dashed:
            style += "dashed=1;dashPattern=8 5;"
        cell = ET.SubElement(self.root, "mxCell", id=self.ident(label), value="",
                             edge="1", parent="1", style=style)
        geo = ET.SubElement(cell, "mxGeometry", relative="1", **{"as": "geometry"})
        self.point(geo, coords[0], "sourcePoint")
        self.point(geo, coords[-1], "targetPoint")
        if len(coords) > 2:
            points = ET.SubElement(geo, "Array", {"as": "points"})
            for xy in coords[1:-1]:
                self.point(points, xy)
        return cell

    def line(self, label, x1, y1, x2, y2, **kwargs):
        return self.path(label, [(x1, y1), (x2, y2)], **kwargs)

    def vertex(self, label, x, y, w, h, style, value=""):
        cell = ET.SubElement(self.root, "mxCell", id=self.ident(label), value=value,
                             vertex="1", parent="1", style=style)
        ET.SubElement(cell, "mxGeometry", x=fmt(self.x0 + x * self.sx),
                      y=fmt(self.y0 + y * self.sy), width=fmt(w * self.sx),
                      height=fmt(h * self.sy), **{"as": "geometry"})
        return cell

    def text(self, label, x, ink_top, text, size=12.6, bold=True):
        # A glyph's ink is inset vertically inside the browser's font line box.
        line_height = 1.25 * size
        style = ("text;html=1;whiteSpace=nowrap;overflow=visible;align=left;"
                 "verticalAlign=middle;spacing=0;spacingLeft=0;spacingRight=0;"
                 "strokeColor=none;fillColor=none;fontFamily=Arial;"
                 f"fontSize={fmt(self.sy * size)};fontColor=#000000;fontStyle={int(bold)};")
        self.vertex(label, x, ink_top - (line_height - 0.72 * size) / 2,
                    30, line_height, style, text)

    def arrow(self, label, start, end, y, double=False, thin=1.55,
              head_length=14, head_height=9.6):
        # The source has long, narrow arrowheads. Separate native triangle
        # vertices keep their dimensions exact, also when a dimension is short.
        polarity = 1 if end > start else -1
        a = start + polarity * head_length if double else start
        b = end - polarity * head_length
        self.line(label + "-shaft", a, y, b, y, width=thin)
        tips = [(end, polarity)] + ([(start, -polarity)] if double else [])
        for tip, direction in tips:
            self.vertex(label + "-tip", tip - head_length if direction > 0 else tip,
                        y - head_height / 2, head_length, head_height,
                        "triangle;direction=" + ("east" if direction > 0 else "west") +
                        ";fillColor=#000000;strokeColor=none;")

    def hatch(self, label, x0, y0, x1, y1, cross=False):
        # Each interval, including its editable strokes, moves as one object.
        group = self.vertex(label, x0, y0, x1 - x0, y1 - y0,
                            "group;pointerEvents=0;")
        prior_x, prior_y = self.x0, self.y0
        start_index = len(self.root)
        self.x0 = self.y0 = 0
        w, h = x1 - x0, y1 - y0
        pitch, pen = (8, 0.75) if cross else (8, 1.0)
        color = "#8c8c8c" if cross else "#050505"
        for mirror in ([False, True] if cross else [False]):
            for i in range(-int(h // pitch) - 1, int(w // pitch) + 1):
                origin = i * pitch + 2
                first, last = max(0, -origin), min(h, w - origin)
                if first >= last:
                    continue
                a, b = first + origin, last + origin
                if mirror:
                    a, b = w - a, w - b
                self.line("hatch-line", a, first, b, last, width=pen, color=color)
        self.vertex("hatch-outline", 0, 0, w, h,
                    f"rounded=0;fillColor=none;strokeColor=#000000;strokeWidth={fmt(1.55*self.sx)};")
        for child in list(self.root)[start_index:]:
            child.set("parent", group.get("id"))
        self.x0, self.y0 = prior_x, prior_y

    def wave(self, label, start, end, high_y, low_y, initially_high, transitions):
        level = high_y if initially_high else low_y
        points = [(start, level)]
        for x in transitions:
            points.append((x, level))
            level = low_y if level == high_y else high_y
            points.append((x, level))
        points.append((end, level))
        self.path(label, points)


# Each tuple contains all transitions, including the recording's intentional
# asymmetry between the transient, permanent and SCD cases.
WAVES = {
    # number: fault rising/falling edges, ERR edges, ENA edges, flag transitions,
    #         additional flag-read tick marks, active gate-output intervals.
    15: ([186,307], [], [], [258,591], [], [(57,719)]),
    16: ([186], [], [], [258], [421,648], [(57,719)]),
    17: ([186,307], [258,345], [], [258,591], [], [(57,719)]),
    18: ([186], [258], [311,424], [258], [591], [(57,311),(424,721)]),
    19: ([186,307], [258,394], [], [258,591], [], [(57,258),(345,719)]),
    20: ([186], [258], [367,481], [258], [591], [(57,258)]),
    21: ([185,279], [257,436], [350,484], [257,590], [], [(56,257),(529,718)]),
    22: ([192], [264], [355,532], [264], [574], [(63,264)]),
    23: ([185], [257,443,599], [356,484], [257,568,599], [], [(56,257),(529,599)]),
}

# Vertical event guides include their own endpoint for the stacked t_EXT in F19.
GUIDES = {
    15: [(186,436),(258,436)],
    16: [(186,436),(258,436)],
    17: [(186,436),(258,436),(345,436)],
    18: [(186,436),(258,436),(349,436)],
    19: [(186,436),(258,466),(307,436),(345,436),(394,466)],
    20: [(186,436),(258,436),(347,436)],
    21: [(185,439),(257,439),(329,439),(350,439),(436,439),(484,439),(529,439)],
    22: [(192,436),(264,436),(336,436),(355,436),(441,436),(512,436)],
    23: [(185,436),(257,436),(330,436),(356,436),(443,436),(484,436),(529,436),(599,436)],
}

FILTER = "Fault filter and"
EXT = "t<sub>EXT</sub>"
RT = "t<sub>RT</sub>"
ENA = "ENA t<sub>clear</sub>"
PENA = "t<sub>pena</sub>"

# x1, x2, arrow y, label x, label ink top, label (asterisk denotes footnote 1).
DIMENSIONS = {
    15: [(186,258,418,180,441,FILTER)],
    16: [(186,258,418,180,441,FILTER)],
    17: [(186,258,419,183,441,FILTER),(258,345,419,291,433,EXT)],
    18: [(186,258,419,179,439,FILTER),(262,347,419,287,433,EXT)],
    19: [(186,258,418,168,443,FILTER),(307,345,418,313,430,RT),(258,394,455,317,469,EXT)],
    20: [(186,258,418,179,443,FILTER),(258,345,418,286,433,EXT)],
    21: [(185,257,422,179,446,FILTER),(257,328,422,284,436,EXT),(350,436,422,370,436,ENA),(487,529,422,496,437,PENA)],
    22: [(192,264,419,169,444,FILTER+"*"),(264,336,419,287,431,EXT),(355,441,419,377,431,ENA),(441,512,419,438,444,FILTER+"*")],
    23: [(185,257,418,165,443,FILTER+"*"),(257,330,418,286,431,EXT),(356,443,418,377,431,ENA),(487,529,418,492,432,PENA),(529,599,418,528,443,FILTER+"*")],
}


def draw_fault_timing(c, n):
    late = 4 if n == 21 else 0
    extra = 6 if n == 22 else 0
    x0 = 56 if n in (21,23) else 57
    x0 += extra
    right = {18:721,20:715,21:718,22:724,23:718}.get(n,719)
    fault, err, ena, flag, ticks, gates = WAVES[n]
    c.wave("fault-occurrence", 57 if n == 18 else 65+extra,
           {22:729,23:718}.get(n,723), 10+late,48+late,False,fault)
    c.wave("active-low-ERR",x0,{18:723,20:720,21:718,22:723,23:721}.get(n,719),
           74.5+late,112.5+late,True,err)
    c.wave("ENA",60+extra,{20:722,21:719,22:725,23:718}.get(n,719),
           150+late,188+late,True,ena)
    c.wave("SPI-status-flag",x0,{21:718,22:725,23:718}.get(n,719),
           226+late,264+late,False,flag)
    for pos in ticks:
        c.line("read-flag",pos,226+late,pos,264+late)

    gate_top = {17:283,18:286.5,21:286}.get(n,282.5)
    c.line("gate-off-baseline", x0, gate_top+38, right, gate_top+38)
    for start,end in gates:
        c.hatch("gate-interval",start,gate_top,end,gate_top+38)
    input_top = {17:358.5,18:358.5,21:362}.get(n,358)
    input_end = {18:719,20:719,21:718,22:725,23:718}.get(n,719)
    c.hatch("input-pins-interval",x0,input_top,input_end,input_top+38)
    if n == 22:
        c.hatch("ERR-indeterminate",441,74.5,512,112.5,cross=True)
        c.arrow("note-reference",549,515,93.5)
        c.text("note-reference-label",551,89,"1)",7.6)
    for x,last in GUIDES[n]:
        c.line("event-guide",x,2 if n!=21 else 3,x,last,dashed=True)

    lx = {18:4,19:4,20:4,21:4,22:11,23:4}.get(n,6)
    c.text("fault-label", lx,25 if n in (18,21) else 21,"Fault occurance",12.7)
    c.line("ERR-active-low-bar",2+extra,93.5+late,31+extra,93.5+late)
    c.text("ERR-label",lx,98+late,"ERR pin",12.7)
    c.text("ENA-label",lx,174+late,"ENA",12.7)
    flagname = "Warning" if n<17 else "Fault" if n<19 else "Error"
    c.text("flag-label",lx,230+late,flagname+" Flag",12.7)
    c.text("SPI-label",lx,247+late,"(SPI Status bit)",12.7)
    c.text("output-label",lx,300+late,"Gxx-Sxx",11.9)
    c.text("input-label",lx,366+late,"IHx and",12.7)
    c.text("input-pins-label",lx,383+late,"ILx pins",12.7)
    reads = {16:[(296,380,414,246),(520,605,638,246)],
             21:[(636,628,598,248.5)],22:[(614,613,578,248.5)],
             23:[(654,650,578,245)]}.get(n,[(637,629,599,245)])
    for text_x,start,end,y in reads:
        c.arrow("readout-arrow",start,end,y)
        c.text("readout-label",text_x,y-13.5,"Clear on read",11.7)
        c.text("readout-label",text_x,y+2,"(SPI read out)",11.7)
    for left,right,y,x,top,label in DIMENSIONS[n]:
        c.arrow("time-interval",left,right,y,double=True)
        if label.startswith(FILTER):
            c.text("filter-delay",x,top,FILTER,11.6)
            footnote = "<sup>1)</sup>" if label.endswith("*") else ""
            c.text("reaction-delay",x,top+16,"reaction time"+footnote,11.6)
        else:
            c.text("time-parameter",x,top,label,10.6)
    if n == 22:
        c.text("footnote",1,496,
               "<sup>1)</sup> Dependent on the diagnostic function the ERR pin might be set or not. It is recommended that µC shall not process the data of",11.7,False)
        c.text("footnote",1,513,
               "the ERR pin in this case. ENA low time shall be greater than tclear and the maximum configured fault filter time including the fault",11.7,False)
        c.text("footnote",1,529,"reaction time.",11.7,False)
    if n == 23:
        c.text("footnote",13,494,
               "<sup>1)</sup> Short Circuit will only detected if external FET is turned on.",11.7,False)


def draw_watchdog(c):
    for x,y1,y2 in [(14,16,102),(260,16,64),(373,16,102)]:
        c.line("time-marker",x,y1,x,y2,width=1.5)
    c.line("window",14,35,373,35,width=1.4)
    for a,b,y in [(14,260,54.4),(260,373,54.4),(14,373,92)]:
        c.arrow("window-dimension",a,b,y,double=True,thin=1,head_length=11,head_height=7)
    for x,y,s in [(1,4,"T = 0"),(244,4,"T = T<sub>LW</sub>"),(351,4,"T = T<sub>WWD</sub>"),
                  (99,57,"Locked Window"),(270,57,"Evaluation Window"),
                  (132,96,"Watchdog Window Period")]:
        c.text("watchdog-label",x,y,s,10.5,False)


def draw_raster(root, number, box):
    """Append native Draw.io cells for Figure 15–23 or Figure 30 in box x,y,w,h."""
    canvas = TimingCanvas(root, number, box)
    if number == 30:
        draw_watchdog(canvas)
    else:
        draw_fault_timing(canvas, number)

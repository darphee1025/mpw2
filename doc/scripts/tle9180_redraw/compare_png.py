"""Compare the actual draw.io PNG exports to the corresponding annotated-free PDF crops."""
from pathlib import Path
import argparse
import json
import re
import xml.etree.ElementTree as ET

import numpy as np
import pdfplumber
import pypdfium2 as pdfium
from PIL import Image, ImageDraw, ImageFilter

PROJECT = Path(__file__).resolve().parents[3]
PDF = PROJECT / "doc/inputs/reference/specification/Infineon-TLE9180d-32qk-datasheet-en.pdf"
BASE = PROJECT / "doc/inputs/reference/specification/draw.io/TLE9180D-32QK"
PAGES = {1:10, 2:11, 4:33, 5:34, 6:34, 7:37, 12:50, 13:51, 14:53,
         15:67, 16:67, 17:68, 18:68, 19:69, 20:69, 21:70, 22:70, 23:71,
         24:79, 25:81, 26:83, 27:84, 28:85, 29:87, 30:89, 31:104, 32:105,
         33:107, 34:109, 35:111, 36:202, 37:203}


def figure_frame(page, number):
    borders = sorted((line for line in page.lines if abs(line['x0'] - 42.37) < .08
                      and line['width'] < .05 and line['height'] > 40), key=lambda line: line['top'])
    siblings = [key for key, p in PAGES.items() if p == page.page_number]
    border = borders[siblings.index(number)]
    return (42.37, border['top'], 552.91, border['bottom'])


def source_crop(page, document, number):
    left, top, right, bottom = figure_frame(page, number)
    # Figure 7 has a two-line caption. The other captions fit on one line.
    yend = bottom + (35 if number == 7 else 20)
    scale = 2
    bmp = document[page.page_number - 1].render(scale=scale, draw_annots=False)
    full = bmp.to_pil().convert('RGB')
    bounds = tuple(round(x * scale) for x in (left - 2, top - 2, right + 2, yend))
    return full.crop(bounds), (4, 4, round((right-left)*scale), round((bottom-top)*scale))


def mask(image):
    pixels = np.asarray(image.convert('RGB'))
    return pixels.min(axis=2) < 181


def align(export, reference_size, frame):
    """Locate the outer PDF frame in the PNG. Fit by frame width and top only."""
    ink = mask(export)
    rows = ink.sum(axis=1)
    candidates = np.flatnonzero(rows > .68*min(1022, ink.shape[1]))
    if not len(candidates):
        y = int(np.argmax(rows))
    else:
        y = int(candidates[0])
    xs = np.flatnonzero(ink[y])
    left, right = int(xs.min()), int(xs.max())
    fx, fy, width, height = frame
    factor = width / max(1,right-left)
    size = tuple(max(1,round(x*factor)) for x in export.size)
    scaled = export.resize(size, Image.Resampling.LANCZOS)
    canvas = Image.new('RGB', reference_size, 'white')
    canvas.paste(scaled, (round(fx-left*factor),round(fy-y*factor)))
    return canvas, [left, y, right, round(factor,4)]


def coverage(a,b):
    """Fraction of dark source pixels within 2 pixels (1 PDF point) of export ink."""
    am = mask(a)
    near = np.asarray(Image.fromarray(mask(b)).convert('L').filter(ImageFilter.MaxFilter(5))) > 0
    return round(100 * (am & near).sum() / max(1,am.sum()), 2)


def compare(root, export, page, document, number, destination):
    cells = root.findall('.//mxCell')
    ids = {cell.get('id') for cell in cells}
    assert len(ids)==len(cells), f'duplicate IDs in Figure {number}'
    for cell in cells:
        assert all(cell.get(key) is None or cell.get(key) in ids for key in ('source','target','parent'))
        assert 'shape=image;' not in cell.get('style','') and 'image=data:image' not in cell.get('style','')
    source,frame = source_crop(page, document, number)
    png = Image.open(export).convert('RGBA')
    white = Image.new('RGBA',png.size,'white')
    white.alpha_composite(png)
    actual, reg = align(white.convert('RGB'), source.size,frame)
    sw,sh=source.size
    comparison=Image.new('RGB',(sw*2+18,sh+28),'white')
    pen=ImageDraw.Draw(comparison)
    pen.text((5,6),f'Figure {number}  |  Infineon Rev. 1.21  |  p.{page.page_number}', fill='#223449')
    pen.text((sw+22,6),'draw.io PNG',fill='#223449')
    comparison.paste(source,(0,26))
    comparison.paste(actual,(sw+18,26))
    pen.line((sw+9,0,sw+9,comparison.height),fill='#aab4bc')
    comparison.save(destination / f'Figure_{number:02d}.png',optimize=True)
    inner = (8,8,sw-8,frame[1]+frame[3]-3)
    a,b=source.crop(inner),actual.crop(inner)
    return dict(figure=number, pdf_page=page.page_number, name=root.get('name'),
                source_ink_near_export_pct=coverage(a,b),
                export_ink_near_source_pct=coverage(b,a),
                vertices=sum(c.get('vertex')=='1' for c in cells),
                edges=sum(c.get('edge')=='1' for c in cells),
                attached_ends=sum(key in c.attrib for c in cells for key in ('source','target')),
                fitted_export_frame=reg)


def main():
    parser=argparse.ArgumentParser(description=__doc__)
    parser.add_argument('--partial',action='store_true', help='compare the currently exported subset')
    parser.add_argument('--book',type=Path,default=BASE.parent/'TLE9180D-32QK_Architecture_Application_and_Timing_Diagrams.drawio')
    args=parser.parse_args()
    dest=BASE/'compare'; dest.mkdir(parents=True,exist_ok=True)
    doc=pdfium.PdfDocument(PDF)
    results=[]
    with pdfplumber.open(PDF) as source:
        for pg in ET.parse(args.book).getroot().findall('diagram'):
            match=re.match(r'Figure\s+(\d+)', pg.get('name',''))
            if not match:
                raise ValueError(pg.get('name'))
            num=int(match[1]); png=BASE/'png'/f'Figure_{num:02}.png'
            if args.partial and not png.exists():
                continue
            results.append(compare(pg,png,source.pages[PAGES[num]-1],doc,num,dest))
    if not args.partial:
        assert sorted(r['figure'] for r in results)==sorted(PAGES), 'incomplete set'
    (dest/'checks.json').write_text(json.dumps(results,indent=2)+'\n')
    for row in results:
        print(row['figure'],row['source_ink_near_export_pct'],row['export_ink_near_source_pct'],row['attached_ends'])


if __name__=='__main__':
    main()

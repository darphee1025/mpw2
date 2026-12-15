"""Append numbered editable figure pages to the TLE9180D architecture, application and timing diagram collection.

Preserve the original page bytes and any unrelated user pages. New pages carry
their source figure number so a regeneration can replace only those pages.
"""
import argparse
from pathlib import Path
import re
import xml.etree.ElementTree as ET

from compare_png import BASE, PAGES

BOOK = BASE.parent / "TLE9180D-32QK_Architecture_Application_and_Timing_Diagrams.drawio"
BUILD = Path('/private/tmp/tle9180qa/figure_pages')

TITLE = {
    1:'Block Diagram', 2:'Pin Configuration', 4:'SPI Bus Architecture', 5:'SPI CRC', 6:'SPI Timing',
    7:'Charge Pumps and Gate Drivers', 12:'Shoot-Through Protection and Dead Time',
    13:'Shunt Signal Conditioning', 14:'CSA Calibration',
    15:'Warning · Transient', 16:'Warning · Permanent', 17:'Error · Transient',
    18:'Error · Permanent', 19:'Auto Restart · Transient', 20:'Auto Restart · Permanent',
    21:'Latched Error · Transient', 22:'Latched Error · Permanent', 23:'Latched SCD · Permanent',
    24:'VCC Undervoltage Detection', 25:'Low-Side SCD Timing', 26:'High-Side SCD Self-Test',
    27:'Low-Side SCD Self-Test', 28:'Normal-Mode SCD Test', 29:'Configuration CRC',
    30:'Window Watchdog', 32:'LIMP Entry and Exit', 33:'Self-Test Entry and Exit',
    34:'Power-Up Sequence', 35:'SPI Frame Format', 36:'Application Circuit',
    37:'Recommended Application Circuit'
}


def assemble(source, pages_dir, partial=False):
    original = source.read_bytes()
    old_pages = ET.fromstring(original).findall('diagram')
    if not any(pg.get('id') == 'tle9180d-32qk-figure-31' for pg in old_pages):
        raise ValueError('Expected the original Figure 31 in the book')
    snippets = []
    numbers = set()
    for path in sorted(pages_dir.glob('*.drawio')):
        pg = ET.parse(path).getroot().find('diagram')
        match = re.fullmatch(r'tle9180d-figure-(\d+)', pg.get('id',''))
        if not match:
            raise ValueError(f'Unrecognized generated page ID: {path}')
        num=int(match[1])
        if num in numbers or num not in TITLE:
            raise ValueError(f'Duplicate or out-of-scope figure: {num}')
        pg.set('name',f'Figure {num:02d} · {TITLE[num]}')
        pg.set('redrawSource','TLE9180D-1.21')
        snippets.append((num,ET.tostring(pg,encoding='utf-8')))
        numbers.add(num)
    if not partial and numbers != set(PAGES)-{31}:
        raise ValueError(f'Missing pages: {sorted(set(PAGES)-numbers-{31})}')
    # Keep user ordering and leave unsupplied diagrams byte-identical in partial builds.
    new_bytes = original
    for number, snippet in sorted(snippets):
        owned = rb'<diagram\b(?=[^>]*\bredrawSource="TLE9180D-1\.21")(?=[^>]*\bid="tle9180d-figure-(\d+)")[^>]*>.*?</diagram>'
        positions = [(int(m[1]), m) for m in re.finditer(owned, new_bytes, re.DOTALL)]
        current = next((m for n, m in positions if n == number), None)
        if current:
            new_bytes = new_bytes[:current.start()] + snippet + new_bytes[current.end():]
        else:
            following = next((m for n, m in positions if n > number), None)
            offset = following.start() if following else new_bytes.rindex(b'</mxfile>')
            new_bytes = new_bytes[:offset] + snippet + b'\n  ' + new_bytes[offset:]
    root = ET.fromstring(new_bytes)
    if len({p.get('id') for p in root.findall('diagram')}) != len(root.findall('diagram')):
        raise ValueError('Duplicate page ID')
    count = str(len(root.findall('diagram'))).encode()
    new_bytes = re.sub(rb'(<mxfile\b[^>]*?\bpages=")\d+(")', rb'\g<1>'+count+rb'\2', new_bytes, count=1)
    return new_bytes


if __name__=='__main__':
    parser=argparse.ArgumentParser(description=__doc__)
    parser.add_argument('--pages',type=Path,default=BUILD)
    parser.add_argument('--book',type=Path,default=BOOK)
    parser.add_argument('--output',type=Path,required=True)
    parser.add_argument('--partial',action='store_true')
    args=parser.parse_args()
    result=assemble(args.book,args.pages,args.partial)
    tmp=args.output.with_name(args.output.name+'.tmp')
    tmp.write_bytes(result)
    tmp.replace(args.output)

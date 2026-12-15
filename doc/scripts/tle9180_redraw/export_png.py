"""Export selected page numbers directly from the assembled draw.io file."""
import argparse
from pathlib import Path
import re
import subprocess
import xml.etree.ElementTree as ET
from assemble import BASE, BOOK

def main():
    cli = '/Applications/draw.io.app/Contents/MacOS/draw.io'
    parser=argparse.ArgumentParser(description=__doc__)
    parser.add_argument('numbers',nargs='*',type=int,help='figure numbers (default: all)')
    args=parser.parse_args()
    dest=BASE/'png'
    dest.mkdir(parents=True,exist_ok=True)
    for index,page in enumerate(ET.parse(BOOK).getroot().findall('diagram'),1):
        n=int(re.match(r'Figure\s+(\d+)',page.get('name'))[1])
        if args.numbers and n not in args.numbers:
            continue
        target=dest/f'Figure_{n:02}.png'
        subprocess.run([cli,'--export','--format','png','--scale','2',
                        '--page-index',str(index),'--output',str(target),str(BOOK)],
                       check=True,timeout=120)

if __name__=='__main__':
    main()

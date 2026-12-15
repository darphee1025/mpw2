"""Rebuild the selected TLE9180D drawings using native draw.io geometry and labels.

Run in the jw environment from the project root. Only the raster figures invoke
the separately transcribed timing diagrams. PDF page coordinates are in points.
"""
import argparse
import base64
from collections import defaultdict
from contextlib import contextmanager
from dataclasses import dataclass
import json
import math
from pathlib import Path
from urllib.parse import quote
import xml.etree.ElementTree as ET
import zlib

import pdfplumber
from pdfminer.converter import PDFLayoutAnalyzer
from pdfminer.utils import apply_matrix_pt

ROOT = Path(__file__).resolve().parents[3]
PDF = ROOT / 'doc/inputs/reference/specification/Infineon-TLE9180d-32qk-datasheet-en.pdf'
BASE = ROOT / 'doc/inputs/reference/specification/draw.io'
OUTPUT = Path('/private/tmp/tle9180qa/figure_pages')
SCALE, PAD = 2, 16
# Figure, source page and index of the enclosing full-width frame on the page.
FIGURES = {
    1: (10,0,'Block_Diagram'), 2: (11,0,'Pin_Configuration'), 4: (33,0,'SPI_Bus_Architecture'),
    5: (34,0,'SPI_CRC_Shift_Registers'), 6: (34,1,'SPI_Timing_Parameters'),
    7: (37,0,'Charge_Pumps_and_Floating_MOSFET_Driver'),
    12: (50,0,'Shoot_Through_Protection_and_Dead_Time'),
    13: (51,0,'Shunt_Signal_Conditioning'), 14: (53,0,'CSA_Calibration'),
    15: (67,0,'Warning_Transient_Fault'), 16: (67,1,'Warning_Permanent_Fault'),
    17: (68,0,'Error_Transient_Fault'), 18: (68,1,'Error_Permanent_Fault'),
    19: (69,0,'Auto_Restart_Transient_Fault'), 20: (69,1,'Auto_Restart_Permanent_Fault'),
    21: (70,0,'Latched_Error_Transient_Fault'), 22: (70,1,'Latched_Error_Permanent_Fault'),
    23: (71,0,'Latched_Error_SCD_Permanent_Fault'), 24: (79,0,'VCC_Undervoltage_Sequence'),
    25: (81,0,'Low_Side_Short_Circuit_Detection'), 26: (83,0,'High_Side_SCD_Self_Test'),
    27: (84,0,'Low_Side_SCD_Self_Test'), 28: (85,0,'Normal_Mode_SCD_Test'),
    29: (87,0,'Configuration_CRC_Shift_Registers'), 30: (89,0,'Window_Watchdog_Timing'),
    31: (104,0,'Digital_Operation_Modes'), 32: (105,0,'LIMP_Mode_Entry_and_Exit'),
    33: (107,0,'Self_Test_Mode_Entry_and_Exit'), 34: (109,0,'Power_Up_Sequence'),
    35: (111,0,'SPI_Frame_Format'), 36: (202,0,'Simplified_Application_Circuit'),
    37: (203,0,'Recommended_Application_Circuit')
}


def fmt(v):
    return f'{v:.5f}'.rstrip('0').rstrip('.') or '0'


def color(channels):
    if isinstance(channels,(int,float)):
        channels=(channels,)*3
    elif not channels:
        channels=(0,0,0)
    elif len(channels)==1:
        channels=channels*3
    elif len(channels)==4:
        *cmy,k=channels
        channels=[1-min(1,c+k) for c in cmy]
    return '#' + ''.join(f'{max(0,min(255,round(v*255))):02X}' for v in channels[:3])


@dataclass
class Paint:
    commands: list
    stroke: str
    fill: str
    width: float
    dash: tuple

    def bbox(self):
        points = [p for op,pts in self.commands for p in pts]
        x,y = zip(*points)
        return min(x),min(y),max(x),max(y)


@contextmanager
def observe_paint(page):
    """Collect paths before pdfminer splits compound paths or forgets stroke CTM."""
    original = PDFLayoutAnalyzer.paint_path
    records=[]
    def collect(device,state,stroke,fill,evenodd,commands):
        matrix = device.ctm
        def xy(x,y):
            px,py=apply_matrix_pt(matrix,(float(x),float(y)))
            return px, page.height-py
        ops=[]
        for command in commands:
            op,*args=command
            points=[xy(*args[i:i+2]) for i in range(0,len(args),2)]
            if op=='h' and ops and ops[-1][0]=='h':
                continue
            ops.append((op,points))
        a,b,c,d,*_=matrix
        scale=math.sqrt(abs(a*d-b*c))
        if ops and ops[0][0]=='m' and len(ops)>1 and (stroke or fill):
            dash=state.dash[0] if state.dash else ()
            records.append(Paint(ops,color(state.scolor) if stroke else 'none',
                            color(state.ncolor) if fill else 'none',float(state.linewidth),
                            tuple(float(v)*scale for v in dash)))
        # call without dispatching the recursive paint_path back through collect
        patched=PDFLayoutAnalyzer.paint_path
        try:
            PDFLayoutAnalyzer.paint_path=original
            return original(device,state,stroke,fill,evenodd,commands)
        finally:
            PDFLayoutAnalyzer.paint_path=patched
    PDFLayoutAnalyzer.paint_path=collect
    try:
        yield records
    finally:
        PDFLayoutAnalyzer.paint_path=original


def crop_box(page, index, number):
    borders=sorted((l for l in page.lines if 42<l['x0']<42.4 and 553<l['x1']<553.3
                         and l['height']<.01 and 80<l['top']<800), key=lambda l:l['top'])
    top,bottom=borders[index*2:index*2+2]
    # Figure 7 has a second caption line, including a blue chapter reference.
    cap_bottom=bottom['top']+(32 if number==7 else 20)
    caption=[c for c in page.chars if bottom['top']+1<c['top']<cap_bottom]
    return (top['x0']-.15,top['top']-.15,top['x1']+.15,max(c['bottom'] for c in caption)+.5)


def is_rect(points):
    xs,ys=zip(*points)
    x0,y0,x1,y1=min(xs),min(ys),max(xs),max(ys)
    if x1-x0<.25 or y1-y0<.25:
        return False
    corners={(x,y) for x in (x0,x1) for y in (y0,y1)}
    return (all(any(math.dist(point,c)<.09 for c in corners) for point in points)
            and all(any(math.dist(point,c)<.09 for point in points) for c in corners))


def same_outline(first,second):
    if first==second:
        return True
    # Filled polygons and their stroked outlines may begin at different corners.
    # Only fuse single closed contours with the same cyclic sequence of points.
    def polygon(commands):
        if (commands[-1][0]!='h' or sum(op=='m' for op,_ in commands)!=1 or
                any(op not in ('m','l','h') for op,_ in commands)):
            return []
        pts=[pt for _,points in commands for pt in points]
        if len(pts)>1 and math.dist(pts[0],pts[-1])<.055:
            pts.pop()
        return pts
    a,b=polygon(first),polygon(second)
    if not a or len(a)!=len(b):
        return False
    return any(all(math.dist(p,b[(start+step*i)%len(b)])<.055 for i,p in enumerate(a))
               for start in range(len(b)) for step in (-1,1))



class Drawing:
    def __init__(self,number,bbox):
        self.number=number
        self.box=bbox
        self.mx=ET.Element('mxfile',host='app.diagrams.net')
        diag=ET.SubElement(self.mx,'diagram',id=f'tle9180d-figure-{number}',name=f'Figure {number}')
        model=ET.SubElement(diag,'mxGraphModel',grid='0',guides='1',connect='1',page='1',
                       pageWidth=fmt((bbox[2]-bbox[0])*SCALE+2*PAD),
                       pageHeight=fmt((bbox[3]-bbox[1])*SCALE+2*PAD),
                       background='#FFFFFF',adaptiveColors='none')
        self.root=ET.SubElement(model,'root')
        ET.SubElement(self.root,'mxCell',id='0')
        ET.SubElement(self.root,'mxCell',id='1',parent='0',value=f'Figure {number}')
        self.vertices=[]
        self.edges=[]
        self.arrowheads=[]

    def xy(self,p):
        return (p[0]-self.box[0])*SCALE+PAD,(p[1]-self.box[1])*SCALE+PAD

    def path_geometry(self,record):
        ops=[]
        for op,pts in record.commands:
            pts=[self.xy(p) for p in pts]
            if op=='v':
                pts=[ops[-1][1][-1],*pts]
                op='c'
            elif op=='y':
                pts=[*pts,pts[-1]]
                op='c'
            if op=='c' and ops and ops[-1][1] and all(math.dist(p,ops[-1][1][-1]) < .001 for p in pts):
                continue
            ops.append((op,pts))
        return ops

    def draw(self,idx,record):
        ops=self.path_geometry(record)
        points=[p for op,pts in ops for p in pts]
        xs,ys=zip(*points)
        x,y=min(xs),min(ys)
        w,h=max(xs)-x,max(ys)-y
        if max(w,h)<.01:
            return
        # pdfminer do_w already applies the CTM. Rasterized PDF hairlines occupy
        # at least one output pixel even at widths smaller than a device pixel.
        style=f'strokeColor={record.stroke};fillColor={record.fill};strokeWidth={fmt(max(.5,record.width*SCALE))};'
        if record.dash and record.width>0:
            style+='dashed=1;dashPattern='+' '.join(fmt(v/record.width) for v in record.dash)+';'
        ops_text=''.join(op for op,pts in ops)
        orthopoly=all(op in 'mlh' for op,_ in ops) and ops_text.count('m')==1
        closed=ops[-1][0]=='h' or math.dist(points[0],points[-1])<.0001
        identifier=f'pdf-{idx}'
        if self.number in (32,33) and ops_text=='mc' and record.fill=='none':
            self.edge(identifier,points,style+'bezier=1;')
            return
        if orthopoly and record.fill=='none' and not closed:
            self.edge(identifier,points,style)
            return
        if w<.002 or h<.002:
            if record.stroke!='none':
                self.edge(identifier,points,style)
            return
        rect=orthopoly and closed and is_rect(points)
        # A native ellipse has a cardinal vertex at each side of its bounds.
        ellipse=ops_text.rstrip('h')=='mcccc' and all(
            min(abs(a-x),abs(a-x-w),abs(b-y),abs(b-y-h))<.02
            for _,pts in ops if pts for a,b in [pts[-1]])
        if rect:
            shape='rounded=0;'
        elif ellipse:
            shape='ellipse;'
        else:
            shape='shape=stencil('+self.stencil(ops,(x,y,w,h),record)+');'
        cell=ET.SubElement(self.root,'mxCell',id=identifier,parent='1',vertex='1',style=shape+style)
        ET.SubElement(cell,'mxGeometry',x=fmt(x),y=fmt(y),width=fmt(w),height=fmt(h),**{'as':'geometry'})
        if orthopoly and record.fill not in ('none','#FFFFFF') and record.stroke=='none':
            corners=list(dict.fromkeys((round(a,3),round(b,3)) for a,b in points))
            if len(corners)==3:
                self.arrowheads.append((cell,corners,record.fill))
        if (rect or ellipse or record.fill!='none') and w>=.25 and h>=.25:
            self.vertices.append((identifier,(x,y,w,h),rect,ellipse,points))

    def edge(self,identifier,points,style):
        keep=[]
        for p in points:
            if not keep or math.dist(keep[-1],p)>.00001:
                keep.append(p)
        if len(keep)<2:
            return
        cell=ET.SubElement(self.root,'mxCell',id=identifier,parent='1',edge='1',
                           style='noEdgeStyle=1;rounded=0;endArrow=none;startArrow=none;'+style)
        geo=ET.SubElement(cell,'mxGeometry',relative='1',**{'as':'geometry'})
        for p,key in [(keep[0],'sourcePoint'),(keep[-1],'targetPoint')]:
            ET.SubElement(geo,'mxPoint',x=fmt(p[0]),y=fmt(p[1]),**{'as':key})
        if len(keep)>2:
            arr=ET.SubElement(geo,'Array',**{'as':'points'})
            for px,py in keep[1:-1]:
                ET.SubElement(arr,'mxPoint',x=fmt(px),y=fmt(py))
        self.edges.append((cell,keep))

    def stencil(self,ops,bounds,rec):
        x,y,w,h=bounds
        xml=ET.Element('shape',name='PDF vector',w='100',h='100',aspect='variable',strokewidth='inherit')
        front=ET.SubElement(xml,'foreground')
        path=ET.SubElement(front,'path')
        for op,pts in ops:
            if op=='h':
                ET.SubElement(path,'close')
                continue
            attrs={}
            for j,(a,b) in enumerate(pts):
                num=str(j+1) if op=='c' else ''
                attrs['x'+num]=fmt((a-x)*100/w)
                attrs['y'+num]=fmt((b-y)*100/h)
            ET.SubElement(path,{'m':'move','l':'line','c':'curve'}[op],attrs)
        mode='fillstroke' if rec.fill!='none' and rec.stroke!='none' else ('fill' if rec.fill!='none' else 'stroke')
        ET.SubElement(front,mode)
        s=quote(ET.tostring(xml,encoding='unicode'),safe="~()*!.'-")
        pack=zlib.compressobj(wbits=-15)
        return base64.b64encode(pack.compress(s.encode())+pack.flush()).decode()

    def join_arrowheads(self):
        # The PDF paints triangles independently of their shafts. Match a shaft
        # at the centre of its triangle base and put a native marker on that edge.
        # Require agreement in position and direction to avoid matching gate symbols.
        removed=set()
        for cell,corners,fill in self.arrowheads:
            hits=[]
            for i,tip in enumerate(corners):
                a,b=corners[(i+1)%3],corners[(i+2)%3]
                base=((a[0]+b[0])/2,(a[1]+b[1])/2)
                length=math.dist(tip,base)
                half=math.dist(a,b)/2
                if length<.8 or half<.2 or not 1.6<length/half<3.7:
                    continue
                if abs(math.dist(tip,a)-math.dist(tip,b))>.08*length:
                    continue
                ux,uy=(tip[0]-base[0])/length,(tip[1]-base[1])/length
                for edge,pts in self.edges:
                    if 'strokeColor='+fill+';' not in edge.get('style'):
                        continue
                    for j,k,side in [(0,1,'start'),(-1,-2,'end')]:
                        px,py=pts[j]
                        gap=math.dist(base,(px,py))
                        if gap>max(1.6,length*.23):
                            continue
                        sx,sy=px-pts[k][0],py-pts[k][1]
                        if sx*ux+sy*uy<.96*math.hypot(sx,sy):
                            continue
                        hits.append((gap,edge,pts,j,side,tip,length,half))
            if not hits:
                continue
            _,edge,pts,j,side,tip,length,half=min(hits,key=lambda it:it[0])
            if 'bezier=1;' in edge.get('style'):
                # Preserve the source cubic. Under the head extend its shaft by a
                # collinear cubic (draw.io stores 3n-1 interior control points).
                base=pts[j]
                ctrl=[tuple(t*(1-f)+b*f for t,b in zip(tip,base)) for f in (1/3,2/3)]
                if j==0:
                    pts[:0]=[tip,*ctrl]
                else:
                    pts.extend([*reversed(ctrl),tip])
                arr=edge.find('mxGeometry/Array')
                arr.clear(); arr.set('as','points')
                for ax,ay in pts[1:-1]:
                    ET.SubElement(arr,'mxPoint',x=fmt(ax),y=fmt(ay))
            else:
                pts[j]=tip
            end=edge.find("mxGeometry/mxPoint[@as='"+('sourcePoint' if j==0 else 'targetPoint')+"']")
            end.set('x',fmt(tip[0]))
            end.set('y',fmt(tip[1]))
            stroke=float(edge.get('style').split('strokeWidth=')[1].split(';')[0])
            kind='blockThin' if length/half>2.5 else 'block'
            edge.set('style',edge.get('style')+f'{side}Arrow={kind};{side}Fill=1;'
                     f'{side}Size={fmt(max(.1,length-stroke))};{side}StrokeColor=transparent;{side}FillColor={fill};')
            self.root.remove(cell)
            removed.add(cell.get('id'))
        self.vertices=[v for v in self.vertices if v[0] not in removed]

    def attach(self):
        # Use explicit entry/exit positions to keep the original wire routes when
        # terminal symbols, IC blocks or wire junctions are moved in the editor.
        endpoints=[]
        for edge,points in self.edges:
            if max(abs(points[-1][i]-points[0][i]) for i in [0,1])>1000:
                continue  # outer figure frame
            for key,name,p in [('source','exit',points[0]),('target','entry',points[-1])]:
                endpoints.append((edge,key,name,p))
        junctions=defaultdict(list)
        for row in endpoints:
            p=row[-1]
            junctions[tuple(round(v*4) for v in p)].append(row)
        glued=0
        for group in junctions.values():
            p=group[0][-1]
            candidates=[]
            is_flow=self.number in (14,24,26,27,28,32,33,34)
            tolerance=4 if is_flow else 1.1
            for identifier,(x,y,w,h),rect,ellipse,points in self.vertices:
                px,py=p
                if not(x-tolerance<=px<=x+w+tolerance and y-tolerance<=py<=y+h+tolerance):
                    continue
                if ellipse:
                    radius=math.hypot((px-x-w/2)/(w/2),(py-y-h/2)/(h/2))
                    dist=abs(1-radius)*min(w,h)/2
                    if max(w,h)<=11 and radius<=1.1:dist=0
                elif rect:
                    dist=min(abs(px-x),abs(px-x-w),abs(py-y),abs(py-y-h))
                else:
                    dist=min(math.dist(p,v) for v in points)
                if dist<=tolerance:
                    candidates.append((0,round(dist,2),w*h,identifier,(x,y,w,h)))
                elif is_flow and w<300 and h<220 and x-.03<=px<=x+w+.03 and y-.03<=py<=y+h+.03:
                    # Some shafts in the source start or end inside an opaque
                    # decision/state body. Keep their geometry and its paint order.
                    candidates.append((1,w*h,round(dist,2),identifier,(x,y,w,h)))
            if candidates:
                _,_,_,terminal,bounds=min(candidates)
            elif len(group)>1 and len({entry[0].get('id') for entry in group})>1:
                terminal=f'junction-{len(self.root)}'
                bounds=(p[0]-.05,p[1]-.05,.1,.1)
                cell=ET.SubElement(self.root,'mxCell',id=terminal,vertex='1',parent='1',
                      style='ellipse;strokeColor=none;fillColor=none;')
                x,y,w,h=bounds
                ET.SubElement(cell,'mxGeometry',x=fmt(x),y=fmt(y),width=fmt(w),height=fmt(h),**{'as':'geometry'})
            else:
                continue
            x,y,w,h=bounds
            for cell,side,which,(px,py) in group:
                # Never collapse a short pin segment into a self-loop.
                opposite='target' if side=='source' else 'source'
                if cell.get(opposite)==terminal and not is_flow:
                    continue
                cell.set(side,terminal)
                cell.set('style',cell.get('style')+
                        f'{which}X={fmt((px-x)/w)};{which}Y={fmt((py-y)/h)};{which}Perimeter=0;')
                glued+=1
        return glued


    def attach_branches(self):
        # A timing arrow on a flat waveform is a measurement. A T-junction in a
        # CRC or flow schematic is instead a real connection to the host segment.
        if self.number not in (5,14,24,26,27,28,29,34):
            return
        for edge,points in self.edges:
            for side,j,k,which in [('source',0,1,'exit'),('target',-1,-2,'entry')]:
                if edge.get(side):
                    continue
                p=points[j]; q=points[k]
                matches=[]
                for host,route in self.edges:
                    if host is edge or 'bezier=1' in host.get('style'):
                        continue
                    lengths=[math.dist(a,b) for a,b in zip(route,route[1:])]
                    total=sum(lengths)
                    if not total or (total>1000 and 'Arrow=block' not in host.get('style')):
                        continue
                    walked=0
                    for a,b,seg in zip(route,route[1:],lengths):
                        if seg:
                            dx,dy=b[0]-a[0],b[1]-a[1]
                            fraction=((p[0]-a[0])*dx+(p[1]-a[1])*dy)/(seg*seg)
                            perpendicular=abs((p[0]-q[0])*dx+(p[1]-q[1])*dy)
                            shared_shaft=(self.number==24 and side=='source' and 'Arrow=block' in host.get('style'))
                            if 0.002<fraction<.998 and (perpendicular<.12*seg*math.dist(p,q) or shared_shaft):
                                ax,ay=a[0]+fraction*dx,a[1]+fraction*dy
                                dist=math.dist(p,(ax,ay))
                                if dist<1.9:
                                    matches.append((dist,host.get('id'),(walked+fraction*seg)/total,ax,ay))
                        walked+=seg
                if matches:
                    _,host,position,ax,ay=min(matches)
                    anchor=f'branch-{edge.get("id")}-{side}'
                    item=ET.SubElement(self.root,'mxCell',id=anchor,parent=host,vertex='1',connectable='1',
                                       style='ellipse;strokeColor=none;fillColor=none;')
                    geom=ET.SubElement(item,'mxGeometry',x=fmt(2*position-1),y='0',width='.02',height='.02',
                                       relative='1',**{'as':'geometry'})
                    ET.SubElement(geom,'mxPoint',x=fmt(p[0]-ax-.01),y=fmt(p[1]-ay-.01),**{'as':'offset'})
                    edge.set(side,anchor)
                    edge.set('style',edge.get('style')+f'{which}X=.5;{which}Y=.5;{which}Perimeter=0;')

    def parent_flow_labels(self):
        if self.number not in (14,24,26,27,28,32,33,34):
            return
        nodes = [(i,b) for i,b,rect,ell,points in self.vertices
                 if 18 <= b[2] <= 300 and 12 <= b[3] <= 220]
        for cell in self.root:
            if not cell.get('id','').startswith('pdf-text-'):
                continue
            geo=cell.find('mxGeometry')
            x,y,w,h=[float(geo.get(k)) for k in ('x','y','width','height')]
            # Short labels have a few spare pixels in their editing box.
            px,py=x+min(w/2,max(2,(w-5)*.45)),y+h/2
            containers=[(nw*nh,idx,nx,ny) for idx,(nx,ny,nw,nh) in nodes
                        if nx<=px<=nx+nw and ny<=py<=ny+nh
                        and x>=nx-2 and x+w*.82<=nx+nw+2]
            if containers:
                _,idx,nx,ny=min(containers)
                cell.set('parent',idx)
                geo.set('x',fmt(x-nx)); geo.set('y',fmt(y-ny))


def generate(page,records,number,index,name):
    bbox=crop_box(page,index,number)
    drawing=Drawing(number,bbox)
    target=OUTPUT/f'TLE9180D-32QK_Figure_{number:02}_{name}.drawio'
    if number==31:
        source=BASE/'TLE9180D-32QK_Architecture_Application_and_Timing_Diagrams.drawio'
        target=source
        root=ET.parse(source).getroot().find("diagram[@id='tle9180d-32qk-figure-31']")
        glued=sum(len([v for v in ('source','target') if c.get(v)]) for c in root.iter('mxCell'))
    else:
        # Fill and outline are often adjacent copies of the same path in this PDF.
        # Combine them so dragging a block moves its fill and border together.
        combined=[]
        for path in records:
            if (combined and same_outline(combined[-1].commands,path.commands) and combined[-1].stroke=='none'
                    and path.fill=='none' and path.stroke!='none'):
                prior=combined.pop()
                path=Paint(path.commands,path.stroke,prior.fill,path.width,path.dash)
            combined.append(path)
        for i,path in enumerate(combined):
            x0,y0,x1,y1=path.bbox()
            if (bbox[0]-.15<=x0<=x1<=bbox[2]+.15 and bbox[1]-.15<=y0<=y1<=bbox[3]+.15):
                drawing.draw(i,path)
        drawing.join_arrowheads()
        drawing.attach()
        drawing.attach_branches()
        glued=sum(int(key in cell.attrib) for cell,_ in drawing.edges for key in ("source","target"))
        for im in page.images:
            cx,cy=(im['x0']+im['x1'])/2,(im['top']+im['bottom'])/2
            if bbox[0]<cx<bbox[2] and bbox[1]<cy<bbox[3]:
                from fig_raster import draw_raster
                ux,uy=drawing.xy((im['x0'],im['top']))
                draw_raster(drawing.root,number,(ux,uy,im['width']*SCALE,im['height']*SCALE))
        from fig_text import draw_pdf_text
        draw_pdf_text(drawing.root,page,bbox,scale=SCALE,pad=PAD)
        drawing.parent_flow_labels()
        if number==2:
            from fig2_pinout import group_pins
            group_pins(drawing.root)
        if number in (5,29):
            from crc_examples import add_crc_examples
            add_crc_examples(drawing.mx.find(".//mxGraphModel"), number)
        if number==6:
            from fig6_parameters import add_parameters
            add_parameters(drawing.mx.find(".//mxGraphModel"))
        ET.indent(drawing.mx)
        ET.ElementTree(drawing.mx).write(target,encoding='utf-8',xml_declaration=True)
    return {'file':(str(target.relative_to(ROOT)) if number==31 else target.name),'number':number,'pages':[{'page':page.page_number,'bbox':bbox}],
            'terminal_attachments':glued}


def main():
    parser=argparse.ArgumentParser()
    parser.add_argument('numbers',type=int,nargs='*',help='figure numbers (default: full selection)')
    args=parser.parse_args()
    selected=args.numbers or list(FIGURES)
    OUTPUT.mkdir(parents=True,exist_ok=True)
    by_page=defaultdict(list)
    for n in selected:
        p,frame,title=FIGURES[n]
        by_page[p].append((n,frame,title))
    generated=[]
    with pdfplumber.open(PDF) as document:
        for p,figs in sorted(by_page.items()):
            page=document.pages[p-1]
            with observe_paint(page) as records:
                _=page.layout
            for n,frame,title in figs:
                generated.append(generate(page,records,n,frame,title))
            page.close()
    manifest=OUTPUT/'manifest.json'
    if args.numbers and manifest.exists():
        prior=json.loads(manifest.read_text())
        generated.extend(e for e in prior if e['number'] not in selected)
    manifest.write_text(json.dumps(sorted(generated,key=lambda e:e['number']),indent=2)+'\n')
    for entry in sorted(generated,key=lambda e:e['number']):
        print(entry['file'],entry['terminal_attachments'])


if __name__=='__main__':
    main()

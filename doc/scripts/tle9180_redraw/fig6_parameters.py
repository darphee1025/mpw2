"""Editable key to Figure 6 using Infineon Rev. 1.21, Table 7, pp. 34–35."""
from xml.etree import ElementTree as ET

# Figure letter, Table 7 symbol suffix, interval on the waveform, min, max, spec ID.
# All times are ns. None marks an unspecified limit and is never printed as zero.
PARAMETERS = [
    ('A', 'wscklh', 'SPI_CLK 高电平脉宽', 37, None, 3),
    ('B', 'wsckll', 'SPI_CLK 低电平脉宽', 37, None, 4),
    ('C', 'clk', 'SPI_CLK 周期（相邻上升沿之间）', 100, None, 2),
    ('D', 'clkf', 'SPI_CLK 下降时间', None, 13, 5),
    ('E', 'clkr', 'SPI_CLK 上升时间', None, 13, 6),
    ('F', 'su', 'MOSI 建立时间（采样上升沿之前）', 20, None, 11),
    ('G', 'hi', 'MOSI 保持时间（采样上升沿之后）', 20, None, 12),
    ('H', 'a', 'CSN 拉低至 MISO 首位有效', 0, 50, 14),
    ('I', 'v', 'SPI_CLK 下降沿至 MISO 新数据有效', 0, 30, 13),
    ('K', 'dis', 'CSN 拉高至 MISO 进入高阻态', None, 100, 16),
    ('L', 'lead', 'CSN 拉低至第一个 SPI_CLK 上升沿', 35, None, 17),
    ('M', 'lag', '最后一个 SPI_CLK 下降沿至 CSN 拉高', 25, None, 15),
    ('N', 'td', '相邻传输间隔（两帧之间的 CSN 高电平）', 330, None, 19),
    ('O', 'csf', 'CSN 下降时间', None, 50, 10),
    ('P', 'csr', 'CSN 上升时间', None, 50, 9),
    ('Q', 'dr', 'MISO 上升时间', None, 20, 7),
    ('R', 'df', 'MISO 下降时间', None, 20, 8),
]
GROUP = 'figure6-timing-parameters'
WIDTH = 1022
COLUMNS = (62, 177, 413, 78, 76, 78, 138)
ROW_HEIGHT = 28


def add_parameters(model):
    root = model.find('root')
    if root.find(f"mxCell[@id='{GROUP}']") is not None:
        return
    top = round(float(model.get('pageHeight')))
    group = ET.SubElement(root, 'mxCell', id=GROUP, parent='1', vertex='1',
                          style='group;connectable=0;')
    height = 723
    ET.SubElement(group, 'mxGeometry', x='16', y=str(top), width=str(WIDTH),
                  height=str(height), **{'as': 'geometry'})
    model.set('pageHeight', str(top + height + 16))

    def cell(name, text, x, y, width, height, extra):
        style = ('html=1;whiteSpace=nowrap;rounded=0;spacing=0;verticalAlign=middle;'
                 'align=left;fontFamily=Arial;fontSize=15;fontColor=#182D40;'
                 'fillColor=none;strokeColor=none;'+extra)
        item = ET.SubElement(root, 'mxCell', id=GROUP+'-'+name, parent=GROUP, vertex='1',
                             value=str(text), style=style)
        ET.SubElement(item, 'mxGeometry', x=str(x), y=str(y), width=str(width),
                      height=str(height), **{'as':'geometry'})

    cell('title', 'SPI 时序参数', 0, 0, 350, 30, 'fontSize=23;fontStyle=1;')
    cell('source', 'TLE9180D-32QK  ·  Rev. 1.21  ·  Table 7  ·  pp. 34–35',
         350, 0, WIDTH-350, 30, 'align=right;fontSize=14;fontColor=#40576A;')
    cell('conditions', '时间单位为 ns。适用条件为 Tj = −40 至 +150 °C，VS = 5.5 至 60 V，SPI 频率 10 MHz。'
         '“—”表示手册未规定该项。', 0, 33, WIDTH, 23, 'fontSize=14;')
    headers = ('标记','参数符号','波形中的时间区间','Min.','Typ.','Max.','规格编号')
    rows = [(None,headers)]
    for letter,suffix,meaning,low,high,ref in PARAMETERS:
        rows.append((letter,(letter,'tSPI_'+suffix,meaning,low,'—',high,f'P_6.5.{ref}')))
    for i,(letter,values) in enumerate(rows):
        x = 0
        for j,(width,value) in enumerate(zip(COLUMNS,values)):
            align = 'align=center;' if j in (0,3,4,5,6) else 'spacingLeft=10;'
            bg = '#1F4058' if not i else ('#F2F6F9' if i % 2 == 0 else '#FFFFFF')
            style = f'fillColor={bg};strokeColor=#C3CED7;strokeWidth=0.7;'+align
            if not i:
                style += 'fontColor=#FFFFFF;fontStyle=1;'
            elif j == 0:
                style += 'fontStyle=1;'
            elif j == 1:
                style += 'fontFamily=Menlo;fontSize=14;'
            cell(f'{letter or "head"}-{j}', '—' if value is None else value, x, 63+i*ROW_HEIGHT,
                 width, ROW_HEIGHT, style)
            x += width
    notes = [
        ('B 项符号', 'Figure 6 图例写作 tSPI_wsckl，Table 7 写作 tSPI_wsckll；本表采用 Table 7。原图未使用字母 J。'),
        ('O / P 边沿', '波形箭头 O 位于 CSN 上升沿、P 位于下降沿。图例和 Table 7 定义相反：O 为下降时间，P 为上升时间。'),
        ('N 项例外', '由配置模式切换至正常运行模式时，帧间最小间隔由 330 ns 增至 1.2 µs（脚注 35，§13.5）。'),
        ('测量条件', 'H、I、Q、R 按 10%–80% 电平测量，MISO 负载 ≤ 25 pF（脚注 34）；其余列项按 10%–90%（脚注 33）。'),
    ]
    for i,(label,detail) in enumerate(notes):
        y = 579+i*32
        cell(f'note-{i}-key',label,0,y,106,30,'fontSize=14;fontStyle=1;')
        cell(f'note-{i}',detail,106,y,WIDTH-106,30,'fontSize=14;')

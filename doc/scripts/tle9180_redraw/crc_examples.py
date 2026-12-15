"""Editable CRC keys and reproducible vectors for datasheet Figures 5 and 29."""
from xml.etree import ElementTree as ET


DEFAULT_CONFIG = bytes.fromhex("80 03 1C 56 07 A0 95 30 70 10 20 60 0E 0E 85 50 0E 02 00")
SUPPORT = "https://community.infineon.com/t5/栅极驱动器/TLE9180-CRC8计算问题/td-p/1198551"
WIDTH = 1022


def crc(data, bit_count, width, polynomial, initial):
    """Direct CRC, MSB first. Cross-check each result by GF(2) long division."""
    mask = (1 << width) - 1
    state = initial
    for bit in range(bit_count - 1, -1, -1):
        feedback = ((state >> (width - 1)) ^ (data >> bit)) & 1
        state = (state << 1) & mask
        if feedback:
            state ^= polynomial

    divisor = (1 << width) | polynomial
    remainder = (initial << bit_count) ^ (data << width)
    while remainder.bit_length() > width:
        remainder ^= divisor << (remainder.bit_length() - width - 1)
    assert state == remainder
    return state


def spi_examples():
    # Table 68 addresses. Writes use reset data. Each row is an independent frame.
    transfers = (
        ('nop', 0, 0x32, 0), ('Conf_Gen_1', 0, 1, 0), ('Conf_Gen_2', 0, 2, 0),
        ('Conf_wwd', 0, 4, 0), ('Tl_vs', 0, 5, 0), ('Tl_vdh', 0, 6, 0),
        ('Tl_cbvcc', 0, 7, 0), ('Fm_4', 0, 0x0B, 0), ('Conf_Gen_1', 1, 1, 0x80),
        ('Conf_Gen_3', 1, 3, 0x1C), ('Conf_wwd', 1, 4, 0x56), ('Tl_vdh', 1, 6, 0xA0),
    )
    rows = []
    for n, (name, command, address, data) in enumerate(transfers, 1):
        payload = command << 20 | address << 13 | data << 5
        checksum = crc(payload, 21, 3, 0x3, 0b100)
        frame = (payload << 3) | checksum
        # Independent reception through the actual Figure 5 topology, seed 101.
        check = 0b101
        for bit in range(23, -1, -1):
            check = ((check << 1) & 7) ^ (3 if check & 4 else 0) ^ ((frame >> bit) & 1)
        assert check == 0
        rows.append((f'{n:02}', name, '1 · 写' if command else '0 · 读', f'0x{address:02X}',
                     f'0x{data:02X}', f'0x{payload:06X}', f'{checksum:03b}', f'0x{frame:06X}'))
    assert len({row[-2] for row in rows}) == 8
    return rows


def config_examples():
    # Each case starts from Table 68. All modified fields have specified encodings.
    changes = (
        (), ((0x01, 0x90),), ((0x01, 0x81),), ((0x02, 0x01),),
        ((0x0D, 0x00),), ((0x0D, 0xA5),), ((0x0E, 0x00),), ((0x0E, 0xA5),),
        ((0x13, 0x01),), ((0x13, 0x10),), ((0x13, 0x3F),),
        ((0x0D, 0x10), (0x0E, 0x10)),
    )
    rows = []
    for n, modifications in enumerate(changes, 1):
        data = bytearray(DEFAULT_CONFIG)
        for address, value in modifications:
            data[address - 1] = value
        checksum = crc(int.from_bytes(data, 'big'), len(data) * 8, 8, 0x4D, 0)
        label = '默认配置' if not modifications else ' / '.join(
            f'{address:02X}={value:02X}' for address, value in modifications)
        changed = dict(modifications)
        octets = [f'<b>{b:02X}</b>' if i in changed else f'{b:02X}' for i, b in enumerate(data, 1)]
        rows.append((f'{n:02}', label, ' '.join(octets), f'0x{checksum:02X}'))
    assert rows[0][-1] == '0xBA'
    return rows


def add_crc_examples(model, number):
    root = model.find('root')
    group_id = f'figure{number}-crc-examples'
    if root.find(f"mxCell[@id='{group_id}']") is not None:
        return
    if number == 5:
        title = 'CRC3 · SPI 帧'
        source = 'Rev. 1.21　§5.2、§5.4　·　Figure 35　·　Table 68'
        notes = (
            'G(x) = x³ + x + 1　　　完整多项式 0xB　　　反馈掩码 0x3',
            '图中移位器的 seed = 101₂。发送端直接处理 21 个信息位时，等效初值为 100₂。两者均按最高位先行。',
            'MOSI 帧从高位到低位依次为 [23] 命令 C、[22:16] 地址、[15:8] 数据、[7:3] 保留位（填 0）、[2:0] CRC。',
            '每行独立计算。信息位为 frame[23:3]，生成的 CRC 放入 frame[2:0]。用图中移位器接收完整帧，余数为 000₂。',
        )
        headers = ('序号', '寄存器', 'C', '地址', '数据', '21 位信息', 'CRC[2:0]', '完整 MOSI 帧')
        widths = (62, 192, 88, 90, 90, 165, 130, 205)
        rows = spi_examples()
        mono = {3, 4, 5, 6, 7}
    elif number == 29:
        title = 'CRC8 · 配置寄存器签名'
        source = 'Rev. 1.21　§10.5.17.1　·　Table 68　·　§15.1.1.1'
        notes = (
            'G(x) = x⁸ + x⁶ + x³ + x² + 1　　　完整多项式 0x14D　　　反馈掩码 0x4D',
            '初值 0x00。按地址 0x01 至 0x13 输入 19 个数据字节，每字节 bit 7 先行，无反射，输出异或值为 0x00。',
            '地址 0x00 保存 Conf_Sig。手册第 118 页给出的 0xBA 是默认配置的签名，对应表中第一行。',
            '每行均给出完整输入。粗体标出相对默认配置改写的字节，修改栏的地址与数据均为十六进制。',
        )
        headers = ('序号', '修改（地址=数据）', '输入的 19 个配置字节（0x01 → 0x13）', 'CRC8')
        widths = (62, 196, 645, 119)
        rows = config_examples()
        mono = {2, 3}
    else:
        raise ValueError(number)

    y_start = round(float(model.get('pageHeight')))
    row_height = 29
    table_y = 161
    bottom = table_y + row_height * (1 + len(rows))
    panel_height = bottom + (42 if number == 29 else 12)
    group = ET.SubElement(root, 'mxCell', id=group_id, parent='1', vertex='1', style='group;connectable=0;')
    ET.SubElement(group, 'mxGeometry', x='16', y=str(y_start), width=str(WIDTH),
                  height=str(panel_height), **{'as': 'geometry'})
    model.set('pageHeight', str(y_start + panel_height + 16))

    def cell(key, value, x, y, width, height, style):
        base = ('html=1;whiteSpace=nowrap;rounded=0;spacing=0;verticalAlign=middle;'
                'align=left;fontFamily=Arial;fontSize=15;fontColor=#182D40;'
                'fillColor=none;strokeColor=none;')
        item = ET.SubElement(root, 'mxCell', id=f'{group_id}-{key}', parent=group_id,
                             vertex='1', style=base + style, value=value)
        ET.SubElement(item, 'mxGeometry', x=str(x), y=str(y), width=str(width),
                      height=str(height), **{'as': 'geometry'})

    cell('title', title, 0, 0, 515, 34, 'fontSize=23;fontStyle=1;')
    cell('source', source, 515, 0, WIDTH-515, 34, 'fontSize=14;align=right;fontColor=#40576A;')
    for i, note in enumerate(notes):
        cell(f'note-{i}', note, 0, 37 + i*28, WIDTH, 26, 'fontStyle=1;' if i == 0 else '')
    for i, row in enumerate([headers, *rows]):
        x = 0
        for j, (value, width) in enumerate(zip(row, widths)):
            color = '#1F4058' if i == 0 else ('#FFFFFF' if i % 2 else '#F2F6F9')
            style = f'fillColor={color};strokeColor=#C3CED7;strokeWidth=0.7;align=center;'
            if i == 0:
                style += 'fontColor=#FFFFFF;fontStyle=1;'
            elif j in mono:
                style += 'fontFamily=Menlo;fontSize=15;'
            if number == 29 and j == 2:
                style += 'align=left;spacingLeft=14;'
            cell(f'r{i}-c{j}', value, x, table_y+i*row_height, width, row_height, style)
            x += width
        assert x == WIDTH
    if number == 29:
        cell('init-ref', f'初值与地址范围见 <a href="{SUPPORT}">Infineon 开发者社区 · TLE9180 CRC8 计算问题（已采纳答复）</a>。',
             0, bottom+7, WIDTH, 28, 'fontSize=14;')

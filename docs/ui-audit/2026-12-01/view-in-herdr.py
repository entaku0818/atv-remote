#!/usr/bin/env python3
"""Display saved proposal PNGs through Herdr's Kitty graphics support."""
import base64
import os
from pathlib import Path
import sys
import termios
import tty

ROOT = Path(__file__).resolve().parent

def out(s):
    sys.stdout.write(s)
    sys.stdout.flush()

def image(path, col, row, width, height, image_id):
    payload = base64.b64encode(path.read_bytes()).decode('ascii')
    out(f'\033[{row};{col}H')
    chunks = [payload[i:i + 4096] for i in range(0, len(payload), 4096)]
    for index, chunk in enumerate(chunks):
        more = int(index < len(chunks) - 1)
        control = f'a=T,f=100,t=d,q=2,i={image_id},c={width},r={height},m={more}' if index == 0 else f'm={more},q=2'
        out(f'\033_G{control};{chunk}\033\\')

def draw(selected):
    cols, rows = os.get_terminal_size()
    out('\033_Ga=d,d=A,q=2;\033\\\033[2J\033[H')
    out('Pocket Remote | UI proposals - NOT IMPLEMENTED\r\n')
    out('1 / 2 / 3: enlarge    a: compare all    q: exit\r\n')
    items = [selected] if selected else [1, 2, 3]
    slot = max(12, (cols - 4) // len(items))
    height = max(6, rows - 8)
    width = min(slot - 3, max(8, int(height * 0.91)))
    height = min(height, int(width / 0.91))
    for index, number in enumerate(items):
        left = 2 + index * slot + max(0, (slot - width) // 2)
        out(f'\033[4;{left}HPROPOSAL {number} / CONCEPT')
        image(ROOT / f'proposal-{number}.png', left, 5, width, height, number)
    out(f'\033[{rows - 1};1HRead-only image gallery. App source unchanged.')

fd = sys.stdin.fileno()
previous = termios.tcgetattr(fd)
try:
    tty.setraw(fd)
    out('\033[?25l')
    selected = None
    draw(selected)
    while True:
        key = sys.stdin.read(1)
        if key in ('q', '\x03', '\x04'):
            break
        if key in '123':
            selected = int(key)
        elif key == 'a':
            selected = None
        else:
            continue
        draw(selected)
finally:
    termios.tcsetattr(fd, termios.TCSADRAIN, previous)
    out('\033_Ga=d,d=A,q=2;\033\\\033[?25h\033[2J\033[H')

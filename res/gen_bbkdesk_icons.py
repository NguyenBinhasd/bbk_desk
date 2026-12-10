#!/usr/bin/env python3
"""Tạo toàn bộ icon BBKDesk (Windows, macOS, khay hệ thống, SVG trong app).

Chạy trên macOS (cần Pillow, iconutil):
    python3 res/gen_bbkdesk_icons.py                    # vẽ logo tạm (nền xanh Bamboo K, màn hình + con trỏ)
    python3 res/gen_bbkdesk_icons.py --master logo.png  # dùng logo thật, ảnh vuông >= 1024px

Logo tạm không có chữ để SVG hiển thị giống hệt PNG (flutter_svg không vẽ chữ ổn định).
"""
import argparse
import os
import shutil
import subprocess
import tempfile

from PIL import Image, ImageDraw

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
TEAL_DARK = (15, 118, 110)   # #0f766e - màu chính Bamboo K
TEAL_LIGHT = (20, 184, 166)  # #14b8a6

# Hình học trên khung 1024 x 1024, dùng chung cho bản PNG và SVG
BG_RADIUS = 230
MONITOR = (212, 250, 812, 650, 56)       # x0, y0, x1, y1, bo góc
SCREEN = (252, 290, 772, 610, 28)
NECK = (462, 646, 562, 724)
BASE = (352, 716, 672, 768, 26)
CURSOR = [(0, 0), (0, 170), (45, 128), (78, 200), (110, 186), (78, 116), (140, 116)]
CURSOR_AT = (448, 352)


def cursor_points(scale=1.0, offset=(0, 0)):
    ox, oy = offset
    return [((CURSOR_AT[0] + x) * scale + ox, (CURSOR_AT[1] + y) * scale + oy) for x, y in CURSOR]


def draw_glyph(draw, s, fill, screen_fill, cursor_fill):
    """Màn hình + chân đế + con trỏ, toạ độ nhân với hệ số s."""
    def box(b):
        return [v * s for v in b[:4]]
    draw.rounded_rectangle(box(MONITOR), MONITOR[4] * s, fill=fill)
    draw.rounded_rectangle(box(SCREEN), SCREEN[4] * s, fill=screen_fill)
    draw.rectangle(box(NECK), fill=fill)
    draw.rounded_rectangle(box(BASE), BASE[4] * s, fill=fill)
    draw.polygon(cursor_points(s), fill=cursor_fill)


def draw_logo(size=1024):
    ss = 4  # vẽ lớn rồi thu nhỏ để viền mịn
    n = size * ss
    s = n / 1024
    # nền gradient chéo (tính ở 256px rồi phóng to, gradient không cần chi tiết)
    g = 256
    grad = Image.new('RGBA', (g, g))
    px = grad.load()
    for y in range(g):
        for x in range(g):
            t = (x + y) / (2 * (g - 1))
            px[x, y] = tuple(round(TEAL_DARK[i] + (TEAL_LIGHT[i] - TEAL_DARK[i]) * t) for i in range(3)) + (255,)
    grad = grad.resize((n, n), Image.BICUBIC)
    mask = Image.new('L', (n, n), 0)
    ImageDraw.Draw(mask).rounded_rectangle([0, 0, n - 1, n - 1], BG_RADIUS * s, fill=255)
    img = Image.new('RGBA', (n, n), (0, 0, 0, 0))
    img.paste(grad, (0, 0), mask)
    draw_glyph(ImageDraw.Draw(img), s, (255, 255, 255, 255), TEAL_DARK + (255,), (255, 255, 255, 255))
    return img.resize((size, size), Image.LANCZOS)


def tray_glyph(size, color):
    """Icon khay macOS: một màu, nền trong suốt; màn hình rỗng để thấy con trỏ."""
    ss = 8
    n = size * ss
    # glyph chiếm vùng 212..812 ngang, 250..768 dọc -> phóng to cho vừa khung
    s = n / 640
    off = (-180 * s, -190 * s)
    img = Image.new('RGBA', (n, n), (0, 0, 0, 0))
    d = ImageDraw.Draw(img)

    def box(b):
        return [b[0] * s + off[0], b[1] * s + off[1], b[2] * s + off[0], b[3] * s + off[1]]
    d.rounded_rectangle(box(MONITOR), MONITOR[4] * s, fill=color)
    d.rounded_rectangle(box(SCREEN), SCREEN[4] * s, fill=(0, 0, 0, 0))
    d.rectangle(box(NECK), fill=color)
    d.rounded_rectangle(box(BASE), BASE[4] * s, fill=color)
    d.polygon(cursor_points(s, off), fill=color)
    return img.resize((size, size), Image.LANCZOS)


def svg_logo():
    def rect(b, fill):
        x0, y0, x1, y1 = b[:4]
        rx = f' rx="{b[4]}"' if len(b) > 4 else ''
        return f'<rect x="{x0}" y="{y0}" width="{x1 - x0}" height="{y1 - y0}"{rx} fill="{fill}"/>'
    pts = ' '.join(f'{x:g},{y:g}' for x, y in cursor_points())
    return f'''<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 1024 1024">
  <!-- BBKDesk - logo tạm, sinh bởi res/gen_bbkdesk_icons.py -->
  <defs>
    <linearGradient id="bg" x1="0" y1="0" x2="1" y2="1">
      <stop offset="0" stop-color="#0f766e"/>
      <stop offset="1" stop-color="#14b8a6"/>
    </linearGradient>
  </defs>
  <rect width="1024" height="1024" rx="{BG_RADIUS}" fill="url(#bg)"/>
  {rect(MONITOR, '#ffffff')}
  {rect(SCREEN, '#0f766e')}
  {rect(NECK, '#ffffff')}
  {rect(BASE, '#ffffff')}
  <polygon points="{pts}" fill="#ffffff"/>
</svg>
'''


def mac_icon(master):
    """macOS: biểu tượng chiếm khoảng 824/1024, chừa lề theo lưới icon của Apple."""
    canvas = Image.new('RGBA', (1024, 1024), (0, 0, 0, 0))
    inner = master.resize((824, 824), Image.LANCZOS)
    canvas.paste(inner, (100, 100), inner)
    return canvas


def write(path, img):
    full = os.path.join(ROOT, path)
    img.save(full)
    print('wrote', path)


def main():
    ap = argparse.ArgumentParser()
    ap.add_argument('--master', help='ảnh logo vuông (PNG, >= 1024px) thay cho logo tạm')
    args = ap.parse_args()

    if args.master:
        master = Image.open(args.master).convert('RGBA').resize((1024, 1024), Image.LANCZOS)
    else:
        master = draw_logo(1024)
        with open(os.path.join(ROOT, 'flutter/assets/icon.svg'), 'w') as f:
            f.write(svg_logo())
        shutil.copy(os.path.join(ROOT, 'flutter/assets/icon.svg'), os.path.join(ROOT, 'res/scalable.svg'))
        shutil.copy(os.path.join(ROOT, 'flutter/assets/icon.svg'), os.path.join(ROOT, 'res/logo.svg'))
        print('wrote flutter/assets/icon.svg, res/scalable.svg, res/logo.svg')

    write('res/icon.png', master)
    for size, name in [(32, '32x32.png'), (64, '64x64.png'), (128, '128x128.png'), (256, '128x128@2x.png')]:
        write(f'res/{name}', master.resize((size, size), Image.LANCZOS))

    ico_sizes = [(16, 16), (24, 24), (32, 32), (48, 48), (64, 64), (128, 128), (256, 256)]
    for path in ['res/icon.ico', 'flutter/windows/runner/resources/app_icon.ico']:
        master.save(os.path.join(ROOT, path), sizes=ico_sizes)
        print('wrote', path)
    master.save(os.path.join(ROOT, 'res/tray-icon.ico'), sizes=[(16, 16), (24, 24), (32, 32), (48, 48), (64, 64)])
    print('wrote res/tray-icon.ico')

    mac = mac_icon(master)
    write('res/mac-icon.png', mac)
    with tempfile.TemporaryDirectory() as tmp:
        iconset = os.path.join(tmp, 'AppIcon.iconset')
        os.mkdir(iconset)
        for base in [16, 32, 128, 256, 512]:
            mac.resize((base, base), Image.LANCZOS).save(os.path.join(iconset, f'icon_{base}x{base}.png'))
            mac.resize((base * 2, base * 2), Image.LANCZOS).save(os.path.join(iconset, f'icon_{base}x{base}@2x.png'))
        subprocess.run(['iconutil', '-c', 'icns', iconset, '-o',
                        os.path.join(ROOT, 'flutter/macos/Runner/AppIcon.icns')], check=True)
        print('wrote flutter/macos/Runner/AppIcon.icns')

    # Icon khay macOS: bản sáng (chữ đen) và tối (chữ trắng), giữ đúng kích thước file gốc
    write('res/mac-tray-light-x2.png', tray_glyph(48, (0, 0, 0, 255)))
    write('res/mac-tray-dark-x2.png', tray_glyph(60, (255, 255, 255, 255)))


if __name__ == '__main__':
    main()

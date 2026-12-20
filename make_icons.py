#!/usr/bin/env python3
"""生成 Flutter Android 各密度应用图标（纯标准库，无 PIL）。"""
import os
import struct
import zlib

GREEN = (30, 78, 140, 255)
WHITE = (255, 255, 255, 255)


def make_icon(W):
    H = W
    img = [[(0, 0, 0, 0) for _ in range(W)] for _ in range(H)]

    def rounded_rect(x0, y0, x1, y1, r, color):
        for y in range(max(0, y0), min(H, y1)):
            for x in range(max(0, x0), min(W, x1)):
                cx = min(max(x, x0 + r), x1 - r - 1)
                cy = min(max(y, y0 + r), y1 - r - 1)
                dx = x - cx
                dy = y - cy
                if dx * dx + dy * dy <= r * r:
                    img[y][x] = color

    s = W / 192.0

    def sc(v):
        return int(round(v * s))

    rounded_rect(0, 0, W, H, sc(42), GREEN)
    rounded_rect(sc(48), sc(88), sc(144), sc(104), sc(5), WHITE)
    rounded_rect(sc(26), sc(62), sc(48), sc(130), sc(9), WHITE)
    rounded_rect(sc(54), sc(76), sc(66), sc(116), sc(6), WHITE)
    rounded_rect(sc(144), sc(62), sc(166), sc(130), sc(9), WHITE)
    rounded_rect(sc(126), sc(76), sc(138), sc(116), sc(6), WHITE)

    raw = bytearray()
    for row in img:
        raw.append(0)
        for px in row:
            raw.extend(px)

    def chunk(tag, data):
        return (struct.pack(">I", len(data)) + tag + data +
                struct.pack(">I", zlib.crc32(tag + data) & 0xFFFFFFFF))

    png = b"\x89PNG\r\n\x1a\n"
    png += chunk(b"IHDR", struct.pack(">IIBBBBB", W, H, 8, 6, 0, 0, 0))
    png += chunk(b"IDAT", zlib.compress(bytes(raw), 9))
    png += chunk(b"IEND", b"")
    return png


BASE = os.path.join(os.path.dirname(os.path.abspath(__file__)),
                    "android", "app", "src", "main", "res")
DENSITIES = {
    "mipmap-mdpi": 48,
    "mipmap-hdpi": 72,
    "mipmap-xhdpi": 96,
    "mipmap-xxhdpi": 144,
    "mipmap-xxxhdpi": 192,
}
for folder, size in DENSITIES.items():
    d = os.path.join(BASE, folder)
    os.makedirs(d, exist_ok=True)
    path = os.path.join(d, "ic_launcher.png")
    with open(path, "wb") as f:
        f.write(make_icon(size))
    print("wrote", path, size)

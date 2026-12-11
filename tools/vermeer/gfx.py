"""Grafiken im AmigaBASIC-GET/PUT-Format.

Ein GET-Feld besteht aus: Breite (Wort), Höhe (Wort), Tiefe (Wort), danach
die Bitplanes nacheinander, jede Zeile auf 16 Bit aufgerundet. Die
Dateien in v.pic/ sind mehrere solcher Felder hintereinander.
"""
from __future__ import annotations

import struct
from dataclasses import dataclass

# Welche Palette (aus DATEN.VAM) zu welcher Datei gehört. Belegt durch die
# LoadRGB4-Aufrufe im Programm direkt vor dem Laden der jeweiligen Datei.
PALETTE_FOR_FILE = {
    "v_titel": 0,
    "v_put": 1,
    "karte": 1,
    "bilder.put": 2,
    "vico": 3,
    "vicor": 3,
}


@dataclass
class Bitmap:
    width: int
    height: int
    depth: int
    pixels: bytes  # ein Byte pro Pixel (Farbindex), zeilenweise

    def to_image(self, palette):
        from PIL import Image

        img = Image.frombytes("P", (self.width, self.height), self.pixels)
        flat = [v for rgb in palette for v in rgb]
        img.putpalette(flat + [0] * (768 - len(flat)))
        return img


def decode_one(data: bytes, offset: int = 0) -> tuple[Bitmap, int]:
    w, h, depth = struct.unpack_from(">HHH", data, offset)
    bpr = ((w + 15) // 16) * 2
    size = 6 + bpr * h * depth
    if not (0 < w <= 1024 and 0 < h <= 512 and 1 <= depth <= 6):
        raise ValueError(f"kein GET-Feld bei {offset}: {w}x{h}x{depth}")
    if offset + size > len(data):
        raise ValueError("abgeschnittenes GET-Feld")
    planes = data[offset + 6 : offset + size]
    px = bytearray(w * h)
    for b in range(depth):
        bit = 1 << b
        for y in range(h):
            row = planes[(b * h + y) * bpr : (b * h + y + 1) * bpr]
            base = y * w
            for x in range(w):
                if row[x >> 3] & (0x80 >> (x & 7)):
                    px[base + x] |= bit
    return Bitmap(w, h, depth, bytes(px)), offset + size


def decode_all(data: bytes) -> tuple[list[tuple[int, Bitmap]], int]:
    """Alle Felder einer Datei. Gibt [(offset, bitmap)] und Restbytes zurück."""
    out = []
    p = 0
    while p + 6 <= len(data):
        try:
            bm, nxt = decode_one(data, p)
        except ValueError:
            break
        out.append((p, bm))
        p = nxt
    return out, len(data) - p

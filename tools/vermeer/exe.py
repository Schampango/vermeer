"""Die Programmdatei `vermeer` in ihre Teile zerlegen.

Aufbau (vom BASIC-Compiler erzeugt, nicht vom Crack):

* Hunk-Header + kleiner Lader (608 Byte), danach eine Overlay-Tabelle.
* Zweiter Hunk-Header: CODE-Hunk mit dem compilierten Spiel (~140 KB).
  Er beginnt mit einem zweiten Lader, der die Laufzeitbibliothek
  (`bas.rl`) aus der eigenen Datei nachlädt.
* Nach HUNK_BREAK: Längenwort + rohe Laufzeitbibliothek (~43 KB). Sie
  beginnt mit einer Sprungtabelle (BRA.W-Einträge). Das Spiel ruft sie
  über `JSR d16(A4)` auf, A4 zeigt auf den Anfang der Bibliothek.
"""
from __future__ import annotations

import struct
from dataclasses import dataclass

HUNK_HEADER, HUNK_CODE, HUNK_DATA, HUNK_BSS = 0x3F3, 0x3E9, 0x3EA, 0x3EB
HUNK_END, HUNK_OVERLAY, HUNK_BREAK = 0x3F2, 0x3F5, 0x3F6


@dataclass
class VermeerExe:
    loader: bytes      # erster Lader (Root-Hunk)
    program: bytes     # compiliertes Spiel, Offset 0 = Hunk-Anfang
    runtime: bytes     # BASIC-Laufzeitbibliothek, Offset 0 = Sprungtabelle
    program_file_offset: int
    runtime_file_offset: int


def split(data: bytes) -> VermeerExe:
    p = 0

    def L() -> int:
        nonlocal p
        v = struct.unpack_from(">I", data, p)[0]
        p += 4
        return v

    def header():
        assert L() == HUNK_HEADER
        while L():
            pass
        L()
        first, last = L(), L()
        return [L() & 0x3FFFFFFF for _ in range(last - first + 1)]

    header()
    assert L() & 0x3FFFFFFF == HUNK_CODE
    n = L()
    loader = data[p : p + n * 4]
    p += n * 4
    assert L() == HUNK_END
    assert L() == HUNK_OVERLAY
    table_longs = L()  # erst lesen, dann p erhöhen
    p += (table_longs + 1) * 4
    while struct.unpack_from(">I", data, p)[0] == HUNK_END:  # Füllwörter
        p += 4
    sizes = header()
    assert L() & 0x3FFFFFFF == HUNK_CODE
    n = L()
    prog_off = p
    program = data[p : p + n * 4]
    p += n * 4
    if struct.unpack_from(">I", data, p)[0] == HUNK_END:
        p += 4
    assert L() == HUNK_BREAK
    rt_longs = L()
    assert rt_longs == sizes[1], (rt_longs, sizes)
    rt_off = p
    runtime = data[p : p + rt_longs * 4]
    return VermeerExe(loader, program, runtime, prog_off, rt_off)


def jump_table(runtime: bytes) -> list[int | None]:
    """Ziele der Sprungtabelle; None für unbenutzte Einträge."""
    out: list[int | None] = []
    i = 0
    while True:
        w = struct.unpack_from(">H", runtime, i)[0]
        if w == 0x6000:
            out.append(i + 2 + struct.unpack_from(">h", runtime, i + 2)[0])
        elif w == 0 and struct.unpack_from(">H", runtime, i + 2)[0] == 0x6BD8:
            out.append(None)
        else:
            return out
        i += 4

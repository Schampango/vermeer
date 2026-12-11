"""Disassembler für das compilierte Spiel mit Anmerkungen.

* `JSR d16(A4)` wird als Aufruf der Laufzeitbibliothek beschriftet.
* Textkonstanten erkennt er am Compiler-Muster `BSR.B über den Text`,
  gefolgt von `MOVE.W #länge,-(SP)`. Sie werden als Text ausgegeben
  statt als Unsinns-Befehle.
* `JSR -2(PC,D6.L)` mit vorherigem `MOVE.L #dist,D6` ist ein Aufruf
  innerhalb des Programms (GOSUB, SUB, eingebundene Routinen). Das Ziel
  wird ausgerechnet.
"""
from __future__ import annotations

import re
import struct

import capstone

from .runtime_map import name as rt_name

_md = capstone.Cs(capstone.CS_ARCH_M68K, capstone.CS_MODE_M68K_000)


def _inline_string(code: bytes, addr: int):
    """Erkennt `BSR.B` über einen Text. Gibt (text, neue_adresse) oder None."""
    op = code[addr]
    if op != 0x61 or code[addr + 1] in (0x00, 0xFF):
        return None
    disp = code[addr + 1]
    if disp & 0x80:
        return None
    start, end = addr + 2, addr + 2 + disp
    blob = code[start:end]
    text = blob.rstrip(b"\x00")
    if not text or sum(32 <= b < 127 or b >= 0xA0 for b in text) < len(text) * 0.9:
        return None
    return text.decode("latin-1"), end


def disassemble(code: bytes, start: int = 0, end: int | None = None):
    """Liefert Zeilen (adresse, hexbytes, text)."""
    end = len(code) if end is None else end
    a = start
    last_d6 = None
    while a < end:
        s = _inline_string(code, a)
        if s:
            text, nxt = s
            yield a, code[a:a + 2].hex(), f'bsr.b    ${nxt:x}   ; TEXT "{text}"'
            a = nxt
            continue
        ins = next(_md.disasm(code[a:min(end, a + 16)], a, 1), None)
        if ins is None:
            yield a, code[a:a + 2].hex(), f"dc.w     ${code[a:a+2].hex()}"
            a += 2
            continue
        txt = f"{ins.mnemonic:<8} {ins.op_str}"
        m = re.fullmatch(r"\$([0-9a-f]+)\(a4\)", ins.op_str)
        if ins.mnemonic == "jsr" and m:
            idx = int(m.group(1), 16) // 4
            txt += f"   ; {rt_name(idx)} (#{idx})"
        m6 = re.fullmatch(r"#\$([0-9a-f]+), d6", ins.op_str)
        if ins.mnemonic == "move.l" and m6:
            last_d6 = int(m6.group(1), 16)
        if ins.mnemonic == "jsr" and "(pc, d6.l)" in ins.op_str and last_d6 is not None:
            target = (ins.address + 2 + last_d6 - 2) & 0xFFFFFFFF
            txt += f"   ; CALL ${target:05x}"
        yield ins.address, ins.bytes.hex(), txt
        a = ins.address + ins.size


def listing(code: bytes, start=0, end=None) -> str:
    return "\n".join(f"{a:05x}  {h:<20} {t}" for a, h, t in disassemble(code, start, end))


def runtime_calls(code: bytes) -> dict[int, int]:
    """Häufigkeit der Laufzeitaufrufe (Index → Anzahl)."""
    out: dict[int, int] = {}
    for i in range(0, len(code) - 3, 2):
        if code[i:i + 2] == b"\x4e\xac":
            idx = struct.unpack_from(">h", code, i + 2)[0] // 4
            out[idx] = out.get(idx, 0) + 1
    return dict(sorted(out.items()))

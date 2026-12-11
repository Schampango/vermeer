#!/usr/bin/env python3
"""Alles aus einer Vermeer-ADF herausziehen.

    python3 tools/extract.py [ADF] [ZIELORDNER]

Standard: original/adf/vermeer_de_sca.adf → build/extracted/
Benötigt: pip install amitools capstone pillow
"""
from __future__ import annotations

import json
import sys
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parent))

from vermeer import adf, datenvam, decompile, disasm, exe, gfx, history  # noqa: E402

ROOT = Path(__file__).resolve().parent.parent


def main(argv: list[str]) -> int:
    src = Path(argv[1]) if len(argv) > 1 else ROOT / "original/adf/vermeer_de_sca.adf"
    out = Path(argv[2]) if len(argv) > 2 else ROOT / "build/extracted"
    disk = out / "disk"
    info = adf.extract(src, disk)
    print(f"{src.name}: Volume '{info['volume']}', {len(info['files'])} Dateien")
    for e in info["errors"]:
        print("  Fehler:", e)

    # Stammdaten
    daten = datenvam.parse((disk / "DATEN.VAM").read_bytes())
    (out / "daten.json").write_text(json.dumps(daten.__dict__, ensure_ascii=False, indent=1))
    ereignisse = {f.name: history.parse(f.read_bytes()) for f in sorted((disk / "v.his").iterdir())
                  if not f.name.startswith(".")}
    (out / "ereignisse.json").write_text(json.dumps(ereignisse, ensure_ascii=False, indent=1))

    # Grafiken
    png = out / "png"
    png.mkdir(parents=True, exist_ok=True)
    count = 0
    for f in sorted((disk / "v.pic").iterdir()):
        if f.name.startswith(".") or f.name not in gfx.PALETTE_FOR_FILE:
            continue
        pal = daten.palette_rgb(gfx.PALETTE_FOR_FILE[f.name])
        bitmaps, rest = gfx.decode_all(f.read_bytes())
        for i, (_, bm) in enumerate(bitmaps):
            bm.to_image(pal).save(png / f"{f.name.replace('.', '_')}_{i:02d}.png")
            count += 1
        if rest:
            print(f"  {f.name}: {rest} Restbytes nach {len(bitmaps)} Bildern")
    print(f"{count} Grafiken nach {png}")

    # Programm
    x = exe.split((disk / "vermeer").read_bytes())
    (out / "program.bin").write_bytes(x.program)
    (out / "runtime.bin").write_bytes(x.runtime)
    (out / "program.lst").write_text(disasm.listing(x.program), encoding="utf-8")
    (out / "program.bas").write_text(decompile.decompile(x.program), encoding="utf-8")
    calls = disasm.runtime_calls(x.program)
    (out / "runtime_calls.json").write_text(json.dumps(calls, indent=1))
    print(f"Programm {len(x.program)} Byte, Laufzeit {len(x.runtime)} Byte, "
          f"{sum(calls.values())} Laufzeitaufrufe → program.lst, program.bas")
    return 0


if __name__ == "__main__":
    raise SystemExit(main(sys.argv))

"""ADF-Images (Amiga OFS) auspacken.

Benutzt amitools. Fehlerhafte Einträge (z. B. auf der virusverseuchten
Butonic-Disk) werden übersprungen und gemeldet, statt abzubrechen.
"""
from __future__ import annotations

import os
from pathlib import Path

from amitools.fs.ADFSVolume import ADFSVolume
from amitools.fs.blkdev.BlkDevFactory import BlkDevFactory


def _safe_name(raw: bytes) -> str:
    name = raw.decode("latin-1")
    if not name.strip() or any(ord(c) < 32 or c in "/\\" for c in name):
        # unsichtbare oder unzulässige Namen sichtbar machen
        name = "_unnamed_" + raw.hex()
    return name


def extract(adf: str | os.PathLike, out: str | os.PathLike) -> dict:
    """Packt alle Dateien aus. Gibt {relpfad: bytes-länge} und Fehler zurück."""
    out = Path(out)
    blk = BlkDevFactory().open(str(adf), read_only=True)
    vol = ADFSVolume(blk)
    vol.open()
    files: dict[str, int] = {}
    errors: list[str] = []

    def walk(node, rel: Path):
        for e in node.get_entries():
            name = _safe_name(e.get_file_name().get_name().get_ami_str())
            path = rel / name
            try:
                if e.is_dir():
                    walk(e, path)
                else:
                    data = e.get_file_data()
                    (out / path).parent.mkdir(parents=True, exist_ok=True)
                    (out / path).write_bytes(data)
                    files[path.as_posix()] = len(data)
            except Exception as ex:  # noqa: BLE001 - kaputte Blöcke melden
                errors.append(f"{path.as_posix()}: {ex}")

    walk(vol.get_root_dir(), Path())
    label = vol.get_volume_name().get_unicode()
    vol.close()
    blk.close()
    return {"volume": label, "files": files, "errors": errors}


def bootblock(adf: str | os.PathLike) -> bytes:
    return Path(adf).read_bytes()[:1024]

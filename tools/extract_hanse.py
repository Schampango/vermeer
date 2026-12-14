"""Hanse-Disk auspacken: python3 tools/extract_hanse.py → build/hanse/disk"""
import sys
from pathlib import Path

sys.path.insert(0, str(Path(__file__).parent))
from vermeer import adf  # noqa: E402

root = Path(__file__).resolve().parent.parent
r = adf.extract(root / "original/hanse/adf/hanse_de.adf", root / "build/hanse/disk")
print(f"{r['volume']}: {len(r['files'])} Dateien, Fehler: {r['errors'] or 'keine'}")

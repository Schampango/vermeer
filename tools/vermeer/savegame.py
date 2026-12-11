"""Spielstände lesen (Vorlage `v.a` und gespeicherte Spiele).

Das Format ergibt sich aus der Speicherroutine im Spielcode (ab $1c062,
siehe docs/spielstand.md): OPEN "O", WRITE# in fester Reihenfolge, 806 Zeilen.
Die Feldnamen entsprechen tools/vermeer/names.py; Felder ohne gesicherte
Bedeutung tragen ihren Adressnamen (z. B. a_880).
"""
from __future__ import annotations

import csv
import io
from dataclasses import dataclass

LINES = 806

GLOBAL_FIELDS = ["tag", "spieler_anzahl", "tageslohn", "v_1072", "monat", "v_f96",
                 "tag_im_monat", "spieler", "stadt", "plantagenstadt", "plantage",
                 "jahr", "zinssatz", "v_f60"]


def _num(s: str):
    try:
        return int(s)
    except ValueError:
        try:
            return float(s)
        except ValueError:
            return s


def parse_line(line: str) -> list:
    """Eine WRITE#-Zeile: Zahlen ohne, Strings mit Anführungszeichen."""
    row = next(csv.reader(io.StringIO(line)), [])
    out = []
    for raw, val in zip(_raw_fields(line), row):
        out.append(val if raw.startswith('"') else _num(val))
    return out


def _raw_fields(line: str) -> list[str]:
    out, cur, q = [], "", False
    for ch in line:
        if ch == '"':
            q = not q
        if ch == "," and not q:
            out.append(cur)
            cur = ""
        else:
            cur += ch
    out.append(cur)
    return out


@dataclass
class Savegame:
    lines: list[str]

    def data(self) -> dict:
        it = iter(parse_line(l) for l in self.lines)
        one = lambda: next(it)[0]  # noqa: E731
        d: dict = {}
        d["spieler"] = []
        for _ in range(4):
            r = next(it)
            d["spieler"].append(dict(zip(
                ["geld", "ort", "a_880", "reisefaktor", "kredit_tag", "kredit",
                 "name", "reiseroute"], r)))
        d["a_ad6_slots"] = []
        for _ in range(8):
            r = next(it)
            d["a_ad6_slots"].append({"a_ad6": r[0], "reisezeit": r[1], "a_984": r[2],
                                     "a_8e8": [one(), one()]})
        d["plantagen"] = []
        for p in range(4):
            pl = {"felder": [], "lohn": [], "a_ba6": [], "a_936": [], "kursverlauf": [],
                  "letzter_besuch": []}
            for _ in range(12):
                pl["felder"].append([one(), one(), one()])
                pl["lohn"].append(one())
            for _ in range(5):
                pl["a_ba6"].append(one())
                pl["a_936"].append([one() for _ in range(14)])
            pl["kursverlauf"] = [one() for _ in range(15)]
            pl["letzter_besuch"] = [one() for _ in range(18)]
            d["plantagen"].append(pl)
        d["global"] = dict(zip(GLOBAL_FIELDS, next(it)))
        d["bilder"] = []
        for _ in range(41):
            r = next(it)
            d["bilder"].append(dict(zip(["wert", "ort", "tag", "x", "y", "epoche"], r)))
        d["a_8ce"] = [one() for _ in range(14)]
        d["kurse"] = []
        for _ in range(5):
            r = next(it)
            d["kurse"].append({"kurs": r[0], "a_a06": r[1]})
        d["arbeiter"] = [[one() for _ in range(12)] for _ in range(5)]
        d["a_a3a"] = [one() for _ in range(6)]
        d["dollarverlauf"] = [one() for _ in range(15)]
        d["a_7b0"] = [one() for _ in range(12)]
        rest = list(it)
        assert not rest, f"{len(rest)} Zeilen übrig"
        return d

    # Bequeme Abkürzungen
    def spieler(self) -> list[dict]:
        return self.data()["spieler"]

    def global_state(self) -> dict:
        return self.data()["global"]


def parse(raw: bytes) -> Savegame:
    lines = raw.decode("latin-1").split("\n")
    if lines and lines[-1] == "":
        lines.pop()
    if len(lines) != LINES:
        raise ValueError(f"{len(lines)} Zeilen statt {LINES}")
    return Savegame(lines)


def diff(a: Savegame, b: Savegame) -> list[tuple[int, str, str]]:
    return [(i, x, y) for i, (x, y) in enumerate(zip(a.lines, b.lines)) if x != y]

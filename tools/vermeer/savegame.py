"""Spielstände lesen (Vorlage `v.a` und gespeicherte Spiele).

Ein Spielstand besteht aus 806 Zeilen (LF), geschrieben mit WRITE#: Zahlen
und Texte in Anführungszeichen, durch Komma getrennt. Die Zeilenzahl ist
fest, Felder werden nur überschrieben.

Bisher verstanden (Zeilennummern ab 0):

* 0–3     Spieler 1–4: Geld, ?, ?, ?, Tag?, ?, Name, 8-stelliger Code
* 4–651   Felder je Spieler/Stadt – Aufbau noch offen. Enthält u. a.
          verschlüsselte Texte (Zeile 16 ist in der Vorlage die
          unverwürfelte Zeichenfolge "PQRS…", in Spielständen permutiert).
* 652     Globaler Zustand, z. B. "...,-1,1918,6.5,12": Jahr, Zinssatz?
* 653–693 41 Bilder: Wert?, Besitzer?, Preis?, x, y, Epoche
* 708–712 Kurse: 4 Reedereien + Dollar, je "Kurs,Wert"
* 794–805 12 Bitfelder als Text (Bytes 0/1/Ziffern)

Alles Weitere wird bei der Analyse des Programmcodes (WRITE#-Reihenfolge)
benannt.
"""
from __future__ import annotations

import csv
import io
from dataclasses import dataclass

LINES = 806


def _num(s: str):
    try:
        return int(s)
    except ValueError:
        try:
            return float(s)
        except ValueError:
            return s


def parse_line(line: str) -> list:
    row = next(csv.reader(io.StringIO(line)), [])
    return [_num(v) if not (line.startswith('"') and i == 0 and False) else v
            for i, v in enumerate(row)]


@dataclass
class Savegame:
    lines: list[str]

    @property
    def rows(self) -> list[list]:
        return [parse_line(l) for l in self.lines]

    def spieler(self) -> list[dict]:
        out = []
        for row in self.rows[0:4]:
            out.append({"geld": row[0], "werte": row[1:6], "name": row[6], "code": row[7]})
        return out

    def global_state(self) -> list:
        return self.rows[652]

    def bilder(self) -> list[dict]:
        out = []
        for i, row in enumerate(self.rows[653:694]):
            out.append({"nr": i, "a": row[0], "b": row[1], "c": row[2],
                        "x": row[3], "y": row[4], "epoche": row[5]})
        return out

    def kurse(self) -> list[list]:
        return self.rows[708:713]


def parse(raw: bytes) -> Savegame:
    lines = raw.decode("latin-1").split("\n")
    if lines and lines[-1] == "":
        lines.pop()
    if len(lines) != LINES:
        raise ValueError(f"{len(lines)} Zeilen statt {LINES}")
    return Savegame(lines)


def diff(a: Savegame, b: Savegame) -> list[tuple[int, str, str]]:
    return [(i, x, y) for i, (x, y) in enumerate(zip(a.lines, b.lines)) if x != y]

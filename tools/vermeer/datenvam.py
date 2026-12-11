"""DATEN.VAM lesen: die Stammdaten des Spiels.

Die Datei ist eine Folge von Zeilen (CR/LF, Latin-1), die das Programm
nacheinander mit INPUT# einliest. Aufbau, so weit bisher verstanden:

* 74 Texte: Städte und Menüs. Direkt danach folgen 16 Startindizes, die
  diese Texte in Gruppen teilen (Gruppe g = texte[idx[g]:idx[g+1]]).
* 41 Malernamen (Index 0–39 = Bild 0–39 in bilder.put, 40 = Fälschung?)
* 7 Stilepochen, 7 Wochentage, 12 Monate
* 5 Nutzungsarten für Land (Weide + 4 Waren)
* 4 Faktoren (Gleitkomma) und 12 ganze Zahlen – Bedeutung offen
* 108 Zahlen: Koordinaten (54 Paare, vermutlich 3 je Stadt)
* 64 Farbwerte im Amiga-RGB4-Format: 4 Paletten mit je 16 Farben
"""
from __future__ import annotations

from dataclasses import dataclass, field

# Namen der Textgruppen, abgeleitet aus dem Inhalt
GROUP_NAMES = [
    "staedte", "menue_plantagenstadt", "menue_kunststadt", "menue_plantage",
    "waren", "menue_bank", "reedereien", "menue_markt", "menue_arbeiter",
    "menue_sammlung_a", "menue_sammlung_b", "auktionsorte", "menue_kredit",
    "menue_uebersicht", "kurse",
]

PALETTE_USE = {0: "Titelbild", 1: "Spielgrafik (v_put, karte)",
               2: "Gemälde (bilder.put)", 3: "Vico (vico, vicor)"}


@dataclass
class Daten:
    texte: list[str]
    gruppen_index: list[int]
    gruppen: dict[str, list[str]]
    maler: list[str]
    epochen: list[str]
    wochentage: list[str]
    monate: list[str]
    landnutzung: list[str]
    faktoren: list[float]
    zahlen: list[int]
    koordinaten: list[tuple[int, int]]
    paletten_rgb4: list[list[int]] = field(default_factory=list)

    def palette_rgb(self, n: int) -> list[tuple[int, int, int]]:
        return [rgb4_to_rgb(c) for c in self.paletten_rgb4[n]]


def rgb4_to_rgb(c: int) -> tuple[int, int, int]:
    return ((c >> 8 & 15) * 17, (c >> 4 & 15) * 17, (c & 15) * 17)


def parse(raw: bytes) -> Daten:
    lines = raw.decode("latin-1").split("\r\n")
    if lines and lines[-1] == "":
        lines.pop()
    it = iter(lines)

    def take(n):
        out = [next(it) for _ in range(n)]
        return out

    texte = take(74)
    idx = [int(x) for x in take(16)]
    assert idx[0] == 0 and idx[-1] == len(texte)
    gruppen = {}
    for g in range(15):
        name = GROUP_NAMES[g] if g < len(GROUP_NAMES) else f"gruppe_{g}"
        gruppen[name] = [t.rstrip() for t in texte[idx[g] : idx[g + 1]]]
    d = Daten(
        texte=texte,
        gruppen_index=idx,
        gruppen=gruppen,
        maler=take(41),
        epochen=take(7),
        wochentage=take(7),
        monate=[m.rstrip() for m in take(12)],
        landnutzung=take(5),
        faktoren=[float(x) for x in take(4)],
        zahlen=[int(x) for x in take(12)],
        koordinaten=[],
    )
    co = [int(x) for x in take(108)]
    d.koordinaten = list(zip(co[0::2], co[1::2]))
    pal = [int(x) for x in take(64)]
    d.paletten_rgb4 = [pal[i * 16 : i * 16 + 16] for i in range(4)]
    rest = list(it)
    assert not rest, f"unerwartete Restzeilen: {rest[:5]}"
    return d

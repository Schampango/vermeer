"""Ereignisdateien v.his/A–N lesen.

Zeilenende ist hier LF (nicht CR/LF wie in DATEN.VAM). Umlaute sind
teils als Großbuchstaben kodiert ('verkÜndet'), vermutlich wegen des
Zeichensatzes im Spiel; das bleibt erst einmal roh erhalten.

Jede Datei enthält Paare/Tripel aus Text und Zahl. Aufbau je Datei:
4 historische Ereignisse (Zeile 1, Tag als Zahl, Zeile 2) und
4 Zufallsereignisse (Text, Betrag, Text). A = 1918, B = 1919 usw.
"""
from __future__ import annotations


def parse(raw: bytes) -> list[dict]:
    lines = raw.decode("latin-1").replace("\r\n", "\n").split("\n")
    if lines and lines[-1] == "":
        lines.pop()
    out = []
    for i in range(0, len(lines) - 2, 3):
        a, n, b = lines[i : i + 3]
        out.append({"text1": a.strip(), "zahl": int(n), "text2": b.strip()})
    return out

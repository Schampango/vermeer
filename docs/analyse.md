# Analyse von Vermeer (Phase 0)

Stand: 11.12.2026. Alle Offsets hexadezimal, sofern nicht anders angegeben.

## 1. Die Disk-Fassungen

| Datei | Bootblock | Änderungen gegenüber dem Original |
|---|---|---|
| `vermeer_de_sca.adf` | „Virus-Protector V1.0“ der Swiss Cracking Association | nur der Bootblock |
| `vermeer_de_qtx.adf` | Standard-Bootblock (Kickstart 1.x) | Startup-Sequence zeigt `s/Quartex` an, in `vermeer` ist `(C) 1988 ARIOLASOFT` durch `Released by QUARTEX` ersetzt (17 Byte) |
| `vermeer_de_qtx_a.adf` | wie QTX | zusätzlich zwei Spielstände (`SIMON`, `VERMEER1`) |
| Butonic (nicht im Repo) | Standard | gebrauchte Disk mit 14 Spielständen, **mit Butonic-Virus**: unsichtbare Datei (Name aus drei geschützten Leerzeichen, 2916 Byte), beschädigte Startup-Sequence |

**Ergebnis:** Die Programmdatei `vermeer` ist in allen Fassungen Byte für Byte
gleich, abgesehen vom Quartex-Schriftzug. Im Programm steckt kein Kopierschutz,
den jemand entfernt hätte. Die einzige Disk-Prüfung ist `Vermeerdisk fehlt!`,
die erscheint, wenn `v.pic/karte` nicht geöffnet werden kann. Falls das
Original einen Kopierschutz hatte, saß er im Disk-Format und ist beim
Kopieren auf eine normale AmigaDOS-Disk einfach weggefallen.

„Echter Vico Vermeer“ und „alias Vico Vermeer“ sind Spielinhalt. Vico ist ein
Fälscher, das Programm enthält Texte wie „Das Bild wird als Fälschung
entlarvt!“ und eine Signatur „gez. Walther von Grünschild“.

## 2. Dateien auf der Disk

| Datei | Inhalt |
|---|---|
| `vermeer` | das Programm (siehe 3.) |
| `DATEN.VAM` | Stammdaten: Städte, Menütexte, Maler, Monate, Koordinaten, Farbpaletten |
| `v.a` | Vorlage für einen neuen Spielstand |
| `v.his/A`–`N` | Ereignisse für die Jahre 1918–1931, eine Datei pro Jahr |
| `v.pic/v_titel` | Titelbild (Mädchen mit dem Perlenohrring) + Schriftzug |
| `v.pic/karte` | 5 Kartenausschnitte mit Städtenamen |
| `v.pic/v_put` | 55 Bedienelemente (Symbole, Ziffern, Galerie, Tresor, Hammer, Weltkarte …) |
| `v.pic/bilder.put` | 40 Gemälde |
| `v.pic/vico`, `vicor` | der Oldtimer von Vico Vermeer |
| `v_put`, `v_titel` (Hauptverzeichnis) | ältere Stände der gleichnamigen Dateien, vom Programm nicht benutzt |
| `b/*.bmap` | Funktionstabellen für LIBRARY-Aufrufe aus AmigaBASIC |

## 3. Die Programmdatei

Aufbau (erzeugt vom BASIC-Compiler, nicht vom Crack):

```
Hunk-Header
CODE   608 Byte    Lader 1: öffnet intuition/dos, liest Hunk 1 per Seek/Read
HUNK_OVERLAY       Overlay-Tabelle (19 Langworte)
Hunk-Header        2 Hunks: 140604 + 43264 Byte
CODE   140604 Byte Spielcode. Beginnt mit Lader 2: reserviert 0xBACA Byte und
                   liest die Laufzeitbibliothek ab Dateioffset 0x22844 ein.
                   Fehlermeldungen nennen "bas.dl"/"bas.rl".
HUNK_BREAK
       43264 Byte  BASIC-Laufzeitbibliothek ohne Hunk-Kopf
```

`tools/vermeer/exe.py` zerlegt die Datei in diese Teile.

### Wie der compilierte Code aussieht

- **A4** zeigt auf den Anfang der Laufzeitbibliothek. Dort steht eine
  Sprungtabelle mit 199 Einträgen (`BRA.W`, unbenutzte als `0000 6BD8`).
  Laufzeitaufrufe sind `JSR d16(A4)`, Index = d16/4. Es gibt 4249 Aufrufe auf
  72 verschiedene Einträge.
- **A2** zeigt auf die Variablen (`$f44(a2)` usw.).
- **Textkonstanten** stehen direkt im Code: `BSR.B` springt über den Text,
  dann folgen `MOVE.W #länge,-(SP)` und `JSR STRING_LITERAL`.
- **Programminterne Aufrufe** (GOSUB, SUBs, eingebundene Routinen am Ende des
  Programms) laufen über `MOVE.L #abstand,D6 / JSR -2(PC,D6.L)`, positionsunabhängig.
- **Betriebssystem-Aufrufe** laufen per LIBRARY/DECLARE FUNCTION über den
  Namen: `LOADRGB4`, `SETAPEN`, `SETBPEN`, `SETDRMD`, `RECTFILL`, `MOVE`,
  `TEXT`, `XOPEN`, `XREAD`, `XCLOSE`, `SEEK`, `VIEWPORTADDRESS`,
  `REFRESHWINDOWFRAME`.
- **DATA**-Zeilen stehen als Text im Code (Offset 1B0), es gibt aber nur eine
  kurze Zeile. Die meisten Daten liest das Programm mit `INPUT#` aus `DATEN.VAM`.

### Programmstart (ab Offset 0672)

```basic
SCREEN 1,640,204,4,2          ' Hires, 16 Farben
WINDOW 2,,,0,1
...  = WINDOW(7) / WINDOW(8)
CALL VIEWPORTADDRESS(...)
DIM ... (64), (16), (16), (643)
' DATEN.VAM einlesen, u. a. FOR i=0 TO 63: INPUT #1, farbe%(i): NEXT
CALL LOADRGB4(vp, VARPTR(farbe%(0)), 16)
' Titelbild laden, "Erweiterte Grafik an?", "Altes Spiel weiter?"
```

### Laufzeitfunktionen

Alle 72 vom Spiel benutzten Einträge sind in `tools/vermeer/runtime_map.py`
benannt, mit Aufrufkonvention und Sicherheitsgrad. Wichtige Erkenntnisse:

- **Gleitkomma ist IEEE**, nicht Motorola FFP: einfache Genauigkeit in D0
  (z. B. `$3F333333` = 0,7), doppelte in D0:D1 bzw. D2:D3. Für die Web-Version
  heißt das: `Math.fround` für einfache Genauigkeit genügt, es braucht keine
  FFP-Nachbildung.
- Strings laufen über einen eigenen Stack (A5) mit 6-Byte-Deskriptoren
  (Länge + Zeiger).
- Bibliotheken werden über `.bmap`-Dateien und Funktionsnamen aufgerufen
  (`CALL_LIBRARY`).
- Die Bildschirmausgabe des Spiels läuft fast nur über eigene SUBs der
  Entwickler (MOVE + TEXT), nicht über PRINT.

Der Decompiler nutzt diese Tabelle, siehe [decompiler.md](decompiler.md).

## 4. Farbpaletten

Die letzten 64 Zahlen in `DATEN.VAM` sind vier Paletten mit je 16 Farben im
Amiga-RGB4-Format (0–4095). Das Programm liest sie in ein Feld und setzt sie
mit `LOADRGB4`, der Index steht jeweils direkt vor dem Aufruf:

| Palette | benutzt für | belegt durch |
|---|---|---|
| 0 | Titelbild | LoadRGB4 bei 17D2, danach `v.pic/v_titel` (17FE) |
| 1 | Spielgrafik, Karte | LoadRGB4 bei 1DD8/5810/8FC8 |
| 2 | Gemälde | LoadRGB4 bei 16ECE/19182/1DD24, `v.pic/bilder.put` (1964E) |
| 3 | Vico | LoadRGB4 bei 8C2E, direkt danach `v.pic/vico` (8CDC) |

## 5. Grafikformat

AmigaBASIC GET/PUT-Felder: Breite, Höhe, Tiefe (je ein Wort), dann die
Bitplanes nacheinander, Zeilen auf 16 Bit aufgerundet. Die Dateien sind
mehrere Felder am Stück und gehen ohne Rest auf (105 Bilder).

## 6. DATEN.VAM

Zeilen mit CR/LF, Latin-1, gelesen mit `INPUT#`:

1. 74 Texte, gefolgt von 16 Startindizes, die sie in 15 Gruppen teilen:
   18 Städte, Menü Plantagenstadt (Reisen, Bank, Markt, Plantage, Arbeiter,
   Übersicht), Menü Kunststadt (… Auktion, Sammlung, Galerie …), Plantage
   (Anbau, Landkauf, Landverkauf, Landreform), Waren, Bank (Aktien, Dollar,
   Kredit, Öffnen, Schließen), Reedereien (Lloyd, Star, Hanse, Royal), Markt,
   Arbeiter (Einstellen, Entlassen, Lohnhöhe, Abwerben), Sammlung (Ankauf,
   Transport, Auspacken, Umhängen, Einpacken, Verkauf, Gutachten),
   Auktionsorte (London, New York), Kredit (Tilgen, Aufnehmen), Übersicht
   (Reiseroute, Börsenkurse, Abspeichern), Kursanzeige
2. 41 Malernamen: 5× Vermeer, 35 andere, zum Schluss noch einmal Vermeer
   (vermutlich die Fälschung)
3. 7 Epochen, 7 Wochentage, 12 Monate
4. Landnutzung: Weide, Kaffee, Tabak, Tee, Kakao
5. 4 Faktoren (0.821, 1.248, 0.961, 0.746) und 12 ganze Zahlen – Bedeutung offen
6. 54 Koordinatenpaare (3 je Stadt?)
7. 64 Farbwerte (siehe 4.)

## 7. Ereignisse (v.his)

Pro Jahr eine Datei (A = 1918 … N = 1931), je 8 Einträge aus drei Zeilen:
4 historische Ereignisse mit Tagesnummer seit 1.1.1918 (z. B. 4868 =
Eröffnung des Empire State Building im Mai 1931) und 4 Zufallsereignisse
(Enteignung, Erbschaft/Schenkung mit Betrag, Gewinn, Unwetter/Schädlinge).
Umlaute sind teils als Großbuchstaben gespeichert („verkÜndet“).

Das Spiel läuft also wahrscheinlich bis 1931.

## 8. Spielstände

806 Zeilen, geschrieben mit `WRITE#`. Sicher erkannt:

- Zeile 0–3: Spieler (Geld, …, Name, 8-stelliger Code). In `v.a` heißen sie
  `AAAAAAAA`–`DDDDDDDD` und haben je 50.000 Startkapital.
- Zeile 652: globaler Zustand. Feld 0 = vergangene Tage, Feld 1 = Anzahl
  Spieler, Feld 11 = Jahr, Feld 12 = Zinssatz (Start 6.5 %).
- Zeile 653–693: 41 Bilder mit Position (104,143 = Lager?, 700,145 = ?) und Epoche
- Zeile 708–712: Kurse der vier Reedereien und des Dollars (Start: 100 / 4.19)

Die gesicherten Spielstände zeigen, wie weit die Leute damals kamen:
ANDREAS schaffte 1928 über 12 Millionen. `SIMON` (POSEIDON, 10^17) ist
offensichtlich geschummelt.

**Inzwischen vollständig entschlüsselt:** siehe [spielstand.md](spielstand.md).

## Nächste Schritte

1. ~~Laufzeitbibliothek benennen~~ (erledigt)
2. ~~Decompiler~~ (erste Fassung erledigt, siehe decompiler.md)
3. Variablen sprechend benennen, IF/ELSE-Blöcke bilden
4. ~~Speicher- und Laderoutine finden → Spielstand vollständig benennen~~ (erledigt)
5. Spielregeln (Preise, Ernten, Streiks, Auktionen, Fälschungen, Spielende)
   herausschreiben

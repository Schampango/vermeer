# Vermeer – Web-Umsetzung

Ziel ist es, **Vermeer** (Ariolasoft 1988, Amiga, deutsche Version) als Web-Applikation
wiederzubeleben. Das Spiel ist eine Wirtschaftssimulation ab 1918: Man kauft
Plantagen in aller Welt, handelt mit Kaffee, Tabak, Tee und Kakao, spekuliert
an der Börse und ersteigert am Ende Gemälde – darunter die Vermeers, die es zu
sammeln gilt. Dabei muss man sich vor Fälschungen des Gauners „Vico Vermeer“ in
Acht nehmen.

Der Quellcode des Originals ist verloren. Das Programm liegt nur als
compiliertes AmigaBASIC vor (68000-Maschinencode). Die Spiellogik wird deshalb
aus dem Maschinencode zurückgewonnen.

## Stand

**Phase 0: Analyse** (läuft)

- [x] Disk-Images verglichen: Der Spielcode ist in allen bekannten Fassungen
      identisch, es wurde kein Kopierschutz im Programm entfernt
- [x] Programmdatei zerlegt: Lader, Spielcode (140 KB) und BASIC-Laufzeitbibliothek (43 KB)
- [x] Farbpaletten gefunden (in `DATEN.VAM`), alle 105 Grafiken in Originalfarben exportiert
- [x] Stammdaten (`DATEN.VAM`) und Ereignisse (`v.his/A–N`) lesbar
- [x] Spielstand-Format grob kartiert, 16 echte Spielstände von 1989–1995 gesichert
- [x] Alle 72 benutzten Funktionen der Laufzeitbibliothek benannt (Großteil sicher, Rest vermutet)
- [x] Decompiler: Maschinencode → BASIC-Pseudocode, siehe [docs/decompiler.md](docs/decompiler.md)
      und das Ergebnis [docs/decompiled/vermeer.bas](docs/decompiled/vermeer.bas)
- [x] Spielstand-Format vollständig aus der Speicherroutine gelesen, siehe [docs/spielstand.md](docs/spielstand.md)
- [x] Wichtigste Variablen und Unterprogramme sprechend benannt (`tools/vermeer/names.py`)
- [ ] Restliche Variablen benennen, IF/ELSE-Blöcke bilden
- [ ] Spielregeln dokumentieren

**Phase 1: Web-Version** (erste spielbare Fassung)

Der unveränderte Originalcode läuft in `web/` auf einem nachgebauten
68000-Prozessor mit einer kleinen AmigaOS-Nachbildung (exec, dos, graphics,
intuition, console.device) – ohne Kickstart-ROM. Ergebnis ist eine einzige
HTML-Datei: [`spielen/vermeer/index.html`](spielen/vermeer/index.html) herunterladen und im
Browser öffnen. Online: <https://vermeer.worstit.de> (Einrichtung des Webservers:
[deploy/README.md](deploy/README.md)).

- [x] Titelbild, Spielstart, Namenseingabe, Hauptbildschirm, Reisen getestet
- [x] Maus, Tastatur (deutsche Belegung), Spielstände im Browser, Import/Export
- [x] Ton (audio.device über WebAudio)
- [ ] Sprachausgabe (narrator.device)
- [ ] Alle Spielbereiche durchgetestet (Bank, Markt, Plantagen, Auktion, Galerie)

Selbst bauen: `cd web && npm install && npm run build` (vorher `python3 tools/extract.py`
und `python3 tools/extract_hanse.py`). Ergebnis: `web/dist/vermeer/index.html` und
`web/dist/hanse/index.html`.

Details zu allen Befunden: [docs/analyse.md](docs/analyse.md)

![Alle Grafiken des Spiels](docs/img/grafiken.png)

## Aufbau des Repositories

| Ordner | Inhalt |
|---|---|
| `original/adf/` | Disk-Images des Originals (Fassungen mit SCA-Bootblock und von Quartex) |
| `original/savegames/` | Echte Spielstände von Spielern aus 1989–1995 (Testmaterial) |
| `tools/` | Python-Werkzeuge zum Auspacken und Analysieren |
| `docs/` | Analyse und Dokumentation |
| `web/` | die Web-App: 68000-Emulator (`src/m68k.ts`), AmigaOS-Nachbildung (`src/amiga.ts`), Oberfläche (`src/main.ts`) |
| `spielen/` | fertige Web-Versionen, je Spiel ein Ordner mit einer einzigen `index.html` |
| `deploy/` | Apache-Konfiguration und Deploy-Skript für vermeer.worstit.de und hanse.worstit.de |
| `build/` | lokal erzeugte Dateien, nicht im Repository |

## Werkzeuge benutzen

```sh
pip install amitools capstone pillow
python3 tools/extract.py
```

Das erzeugt in `build/extracted/`:

- `disk/` – alle Dateien der Disk
- `png/` – alle Grafiken mit der richtigen Palette
- `daten.json`, `ereignisse.json` – Stammdaten und Ereignisse
- `program.bin`, `runtime.bin` – Spielcode und Laufzeitbibliothek
- `program.lst` – kommentiertes Disassembly des Spielcodes (Laufzeitaufrufe
  benannt, Texte im Klartext, interne Aufrufziele aufgelöst)
- `program.bas` – der decompilierte Pseudocode

## Rechte

Die Originaldateien werden mit Zustimmung eines Mitglieds des ursprünglichen
Entwicklerteams, das Rechte am Spiel hält, hier veröffentlicht.

**Achtung:** Eine im Umlauf befindliche Fassung („[v Butonic v3.00]“) ist mit dem
Amiga-Virus Butonic infiziert. Sie ist hier bewusst nicht enthalten, nur die
Spielstände daraus.

## Hanse (Ariolasoft 1988)

Das zweite Spiel von Ralf Glau (mit Thomas Heimen) ist ebenfalls kompiliertes
AmigaBASIC und enthält **dieselbe BASIC-Laufzeit** wie Vermeer. Es läuft deshalb auf
demselben Emulator, mit wenigen Ergänzungen (diskfont.library für die Schrift
„hanse.dick“, Preferences, Low-Res-Bildschirm 328×242).

- Disks: `original/hanse/adf/` (Original und zwei QUARTEX-Fassungen; der Crack ändert nur
  den Text „ Taste “ in „QUARTEX“ – das Original hat keinen Kopierschutz im Programm)
- Spielstände: `original/hanse/savegames/`
- Auspacken: `python3 tools/extract_hanse.py`, Bauen: `cd web && GAME=hanse node build.mjs`
- Spielbar: `spielen/hanse/index.html`, online: <https://hanse.worstit.de>

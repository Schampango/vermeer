# Der Decompiler

`tools/vermeer/decompile.py` übersetzt den compilierten 68000-Code zurück in
BASIC-artigen Pseudocode. Das Ergebnis liegt in
[decompiled/vermeer.bas](decompiled/vermeer.bas) und wird von
`python3 tools/extract.py` neu erzeugt (dauert etwa eine Sekunde).

Aus rund 44.000 Maschinenbefehlen werden etwa 4.500 Zeilen Pseudocode. 64
Befehle (gut 0,1 %) bleiben als `' asm: …` stehen, weil kein Muster passt.

## Wie er arbeitet

1. **Disassemblieren** mit capstone. Textkonstanten im Code werden erkannt
   (`BSR.B` über den Text).
2. **Symbolisch ausführen:** Register, Prozessorstack (A7) und String-Stack (A5)
   enthalten keine Zahlen, sondern Ausdrücke. Aus
   `move.w $f5a(a2),d0 / ext.l d0 / move.w d0,-(a7) / lea $866(a2),a1 / jsr ARRAY_INDEX`
   wird so `a_866%(v_f5a%)`.
3. **Laufzeitaufrufe** werden als BASIC-Befehle ausgegeben (Tabelle in
   `tools/vermeer/runtime_map.py`, alle 72 benutzten Einträge sind benannt).
4. **Compiler-Muster** werden zusammengefasst:
   - Prüfung „Feld schon angelegt?“ (`tst.l (a1) / bne / ERROR 5`) fällt weg
   - Gleitkomma-Vorzeichenwechsel, Gleitkomma-Vergleich, `ABS`
   - `x - x \ n * n` → `x MOD n`
   - `RT[$4b8]` als Ein-Zeichen-Puffer → `CHR$(…)`
   - FOR/NEXT-Schleifen
   - SUB-Rahmen (Rekursionssperre, `ERROR 36`/`ERROR 3`) → `SUB name(p1, p2…) STATIC`
5. **Typen:** Die Elementgröße jedes Feldes steht in den Initialisierungen am
   Programmanfang (`$a002` = Ganzzahl, `$a006` = String …). Bei einfachen
   Variablen schließt ein zweiter Durchlauf aus der Benutzung auf `!`
   (Gleitkomma) oder `$` (String).

## Namen lesen

| Name | Bedeutung |
|---|---|
| `v_f5a%` | Variable an Offset `$f5a` im Variablenbereich (A2), Typ Ganzzahl |
| `a_866%(i)` | Feld an Offset `$866` |
| `g_564` | Hilfsvariable des Compilers (A3), z. B. für `INPUT#` |
| `RT[$aa]` | Feld in den Daten der Laufzeitbibliothek (A0) |
| `SUB_22166` | Unterprogramm an Adresse `$22166` im Spielcode |
| `L_03666` | Sprungmarke, `' GOSUB-Ziel` = Ziel von GOSUB |
| `p1, p2 …` | Parameter eines SUB |

Die Adressen passen zu `build/extracted/program.lst`, dort kann man jede Zeile
im Maschinencode nachprüfen.

## Sprechende Namen

`tools/vermeer/names.py` ordnet gesicherten Variablen und SUBs Namen zu
(`v_f66` → `tageslohn`, `a_902` → `arbeiter`, `SUB_22166` → `TextAn` …). Die
Liste steht mit Bedeutung und Adresse auch im Kopf von `vermeer.bas`. Die
Speicherroutine hat dabei viel geholfen: Sie schreibt alle wichtigen Variablen
in fester Reihenfolge, und die alten Spielstände zeigen, welche Werte darin
stehen (siehe [spielstand.md](spielstand.md)).

## Was schon lesbar ist

Die wichtigsten Hilfsroutinen der Entwickler:

| SUB | Bedeutung |
|---|---|
| `SUB_22166(zeile, spalte, text$)` | Text an Position ausgeben (MOVE + TEXT) |
| `SUB_20cae(zeile)` | Text in `v_5a2$` zentriert ausgeben |
| `SUB_206c8(spalte, zeile)` | JA/NEIN-Abfrage mit Maus, Ergebnis in `v_f54%` |
| `SUB_20b08(x, y, b, h)` | Rechteck löschen (RECTFILL in Farbe 0) |

Beispiel aus dem Spiel, der **Streik** (ab `L_03666`), so wie ihn der
Decompiler jetzt ausgibt, ohne Nacharbeit von Hand:

```basic
L_03666:   ' GOSUB-Ziel
  IF NOT (0 <= plantage%) THEN GOTO L_0390a
  IF (0 < arbeiter%(spieler%, plantage%) AND lohn%(spieler%, plantage%) < INT(tageslohn!)) = 0 THEN GOTO L_0390a
  CLS
  zeile$ = "Streik !"
  CALL Zentriert(10)
  zeile$ = "Ihre Arbeiter fordern " + STR$(INT(tageslohn!)) + " Mark Tageslohn!"
  CALL Zentriert(12)
  zeile$ = "Sind Sie einverstanden ?"
  CALL Zentriert(14)
  v_f6c% = antwort%
  CALL JaNein(35, 16)
  IF NOT (0 = antwort%) THEN GOTO L_03880
  lohn%(spieler%, plantage%) = CINT(INT(tageslohn!))
  GOTO L_03900
L_03880:
  arbeiter%(4, plantage%) = arbeiter%(spieler%, plantage%) + arbeiter%(4, plantage%)
  arbeiter%(spieler%, plantage%) = 0
L_03900:
  antwort% = v_f6c%
L_0390a:
  RETURN
```

Also: Wenn auf der gewählten Plantage Arbeiter sind und ihr Lohn unter dem
aktuellen Tageslohn liegt, streiken sie. Wer zustimmt, zahlt künftig den
Tageslohn. Wer ablehnt, verliert alle Arbeiter dieser Plantage an den Pool
der freien Arbeiter (Spieler-Index 4).

Und die **Reise** (ab `L_02cba`, vorläufig gelesen): Die Entfernung ist der
Manhattan-Abstand der Stadtkoordinaten aus `DATEN.VAM` (`a_6c6%`, `a_6e0%`).
Der Faktor `a_832%` ist 5, wenn Start und Ziel beide in Europa (Stadtindex
0–5) oder beide in Nordamerika (15–17) liegen, sonst 1. Die Kosten sind
`(Faktor MOD 4) × Entfernung × 5 × Tageslohn`, die Reisedauer
`Faktor × Entfernung × 1,5` – was das genau bedeutet, klärt die weitere Analyse. Reicht das Geld nicht, fragt das Spiel „Ihr Geld reicht nicht!
Zurück?“. Bei „Nein“ kommt man trotzdem an, bekommt aber „14 Tage Aufenthalt“.

## Grenzen (Stand jetzt)

- Rund 40 Variablen sind benannt, viele weitere tragen noch ihre Adresse.
- Bedingungen stehen noch als `IF … THEN GOTO`; IF/ELSE-Blöcke werden noch nicht
  gebildet.
- Bibliotheksaufrufe mit Strings zeigen manchmal `PEEK(a5)` statt `LEN(…)`.
- Ein paar Laufzeitfunktionen sind nur vermutet (siehe `runtime_map.py`).

# Das Spielstand-Format

Quelle: die Speicherroutine im Spielcode (ab `$1c062`, im Pseudocode nach
`OPEN RT[$90], #1, dateiname$` mit `RT[$90] = 79` = „O“). Sie schreibt mit
`WRITE#` (`RT[$9e] = 119` = „w“) genau 806 Zeilen. Die Laderoutine (ab
`$1ce2e`) liest sie in derselben Reihenfolge (geprüft). `v.a` auf der Disk ist die
Vorlage für ein neues Spiel.

`tools/vermeer/savegame.py` liest das Format vollständig. Alle 16 gesicherten
Spielstände und `v.a` gehen ohne Rest auf.

Namen wie in [names.py](../tools/vermeer/names.py). Felder, deren Bedeutung
noch nicht gesichert ist, tragen ihren Adressnamen.

| Zeilen | Anzahl | Inhalt je Zeile |
|---|---|---|
| 0–3 | 4 Spieler | `geld, ort, a_880, reisefaktor, kredit_tag, kredit, name$, reiseroute$` |
| 4–27 | 8 × 3 | `a_ad6$(i), reisezeit(i), a_984(i)` und zwei Zeilen `a_8e8(i, 0..1)` |
| 28–651 | 4 × 156 | je Spieler: 12 Plantagen × (3 × `plantage_feld`, 1 × `lohn`), 5 × (`a_ba6`, 14 × `a_936`), 15 × `kursverlauf`, 18 × `letzter_besuch` |
| 652 | 1 | `tag, spieler_anzahl, tageslohn, v_1072, monat, v_f96, tag_im_monat, spieler, stadt, plantagenstadt, plantage, jahr, zinssatz, v_f60` |
| 653–693 | 41 Bilder | `bild_wert, bild_ort, bild_tag, bild_x, bild_y, bild_epoche` |
| 694–707 | 14 | `a_8ce(i)` |
| 708–712 | 5 | `kurs(i), a_a06(i)` – 4 Reedereien + Dollar |
| 713–772 | 5 × 12 | `arbeiter(spieler, plantage)`; Spieler 4 = freie Arbeiter |
| 773–778 | 6 | `a_a3a(i)` |
| 779–793 | 15 | `dollarverlauf(i)` |
| 794–805 | 12 | `a_7b0$(i)` – je 400 Zeichen (Bytes 0/1/Ziffern), beim Laden mit `INPUT$(400, #1)` gelesen |

## Startwerte (aus `v.a`)

- Jedes Spiel beginnt am 1.1.1918 mit Tag 0, Zinssatz 6,5 % und Tageslohn 1,0
- Jeder Spieler hat 50.000 Mark und sitzt in Stadt 0 (Berlin)
- Reedereikurse 100, Dollar 4,19

## Was die alten Spielstände zeigen

| Datei | Jahr | Spieler | Geld |
|---|---|---|---|
| ANDREAS | 1919 | ANDREAS | 255.487 |
| ANGM1 | 1923 | ANDREAS | 4.547.074 |
| ANGM3 | 1926 | ANDREAS | −60.058 |
| ANGM4 | 1927 | ANDREAS | 8.027.387 |
| 2 | 1928 | ANDREAS | 12.697.370 |
| JOSEF / JOSEFI | 1924 | JOSEF | 116.732 → −100.268 zwölf Tage später |
| WIESER | 1919 | WIESER, MICHAEL | 123.443 / 181 |
| SIMON | 1918 | POSEIDON | 10^17 (geschummelt) |

Der Tageslohn schwankt zwischen etwa 0,9 und 3,5. Er ist der zentrale
Preisindex des Spiels: Löhne, Reisekosten und Zinsen hängen an ihm.

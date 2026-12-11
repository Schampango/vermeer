"""Sprechende Namen für Variablen und Felder.

Schlüssel ist der Name, den der Decompiler vergibt (ohne Typzeichen).
Aufgenommen wird nur, was aus dem Code eindeutig hervorgeht. Die Quelle steht
jeweils in der Beschreibung. Die Speicherroutine (Spielstand schreiben, ab
$1c062) liefert die Reihenfolge der Felder, siehe docs/spielstand.md.
"""

NAMES: dict[str, tuple[str, str]] = {
    # --- Zeit ---
    "v_f6a": ("tag", "vergangene Tage seit Spielbeginn (1.1.1918)"),
    "v_fe6": ("tag_im_monat", "zählt bis 30, dann Monatsbericht"),
    "v_ff2": ("monat", "Monatszähler für den Monatsbericht"),
    "v_fee": ("jahr", "aktuelles Jahr, Start 1918"),
    # --- Wirtschaft allgemein ---
    "v_f66": ("tageslohn", "allgemeiner Tageslohn/Preisindex in Mark, Arbeiter fordern INT(tageslohn)"),
    "v_f88": ("zinssatz", "Zinssatz in %, = tageslohn + 5 + Zufall"),
    "a_9d2": ("kurs", "Kurse: 0–3 Reedereien Lloyd/Star/Hanse/Royal, 4 Dollar"),
    "a_aa2": ("kursverlauf", "Kursverlauf je Reederei, 15 Werte, wird nach links geschoben"),
    "a_a20": ("dollarverlauf", "Dollarkurs-Verlauf, 15 Werte"),
    # --- Spieler ---
    "v_f98": ("spieler_anzahl", "Anzahl der Spieler (1–4)"),
    "v_f5a": ("spieler", "Index des Spielers am Zug (0–3)"),
    "a_84c": ("spieler_name", "Name je Spieler"),
    "a_b8c": ("geld", "Geld je Spieler"),
    "a_866": ("ort", "Stadt, in der der Spieler ist (Index in a_678$)"),
    "a_caa": ("reiseroute", "letzte 8 besuchte Städte als Ziffernfolge CHR$(48+stadt)"),
    "a_832": ("reisefaktor", "5 innerhalb Europas/Nordamerikas, sonst 1"),
    "a_72e": ("reisezeit", "verbleibende Reisetage"),
    "a_99e": ("kredit", "Kreditsumme je Spieler"),
    "a_8b4": ("kredit_tag", "Tag der Kreditaufnahme; Zinsen = kredit*zinssatz/100*(tag-kredit_tag)/360"),
    "a_89a": ("letzter_besuch", "Tag des letzten Besuchs je (Stadt, Spieler)"),
    # --- Plantagen ---
    "v_f5c": ("stadt", "gerade gewählte Stadt"),
    "v_f80": ("plantagenstadt", "stadt - 4: Index der Plantagenstadt"),
    "v_f5e": ("plantage", "gewählte Plantage, -1 = keine"),
    "a_902": ("arbeiter", "Arbeiter je (Spieler, Plantage); Spieler 4 = freie Arbeiter"),
    "a_91c": ("lohn", "gezahlter Lohn je (Spieler, Plantage)"),
    "a_5f6": ("plantage_feld", "je (Spieler, Plantage, 0–2): Wert\\1000 und Wert MOD 1000 werden getrennt benutzt (Bedeutung vermutet: Nutzung und Menge)"),
    # --- Bilder ---
    "a_bf4": ("bild_wert", "Wert je Bild in 1000 Mark"),
    "a_c28": ("bild_ort", "Stadt, in der das Bild ist (Index in a_678$)"),
    "a_c0e": ("bild_tag", "Tag der letzten Änderung"),
    "a_bc0": ("bild_x", "Position an der Galeriewand, x"),
    "a_bda": ("bild_y", "Position an der Galeriewand, y"),
    "a_c76": ("bild_epoche", "Stilepoche je Bild"),
    # --- Stammdaten aus DATEN.VAM ---
    "a_678": ("text", "die 80 Texte aus DATEN.VAM (Städte, Menüs, Maler …)"),
    "a_6c6": ("stadt_x", "Kartenkoordinate x je Stadt (für Entfernung)"),
    "a_6e0": ("stadt_y", "Kartenkoordinate y je Stadt"),
    "a_610": ("palette", "64 Farbwerte, 4 Paletten à 16"),
    "a_b3e": ("monatsname", "Monatsnamen"),
    # --- Bildschirm-Hilfen ---
    "v_5a2": ("zeile", "Text für SUB_20cae (zentrierte Ausgabe)"),
    "v_f54": ("antwort", "Ergebnis der JA/NEIN-Abfrage: 0 = JA"),
    "v_f44": ("i", "Schleifenzähler"),
    "v_596": ("dateiname", "Name des Spielstands"),
    "v_58a": ("pfad", "Dateiname für XOPEN"),
}

SUBS: dict[str, tuple[str, str]] = {
    "SUB_22166": ("TextAn", "TextAn(zeile, spalte, text$) – MOVE + TEXT"),
    "SUB_20cae": ("Zentriert", "Zentriert(zeile) – gibt zeile$ zentriert aus"),
    "SUB_206c8": ("JaNein", "JaNein(spalte, zeile) – Mausabfrage, Ergebnis in antwort%"),
    "SUB_20b08": ("Loeschen", "Loeschen(x, y, b, h) – Rechteck in Farbe 0"),
}

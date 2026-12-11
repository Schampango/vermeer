"""Bekannte Einträge der Sprungtabelle der BASIC-Laufzeitbibliothek.

Der Index ist Offset/4 in `JSR d16(A4)`. "sicher" heißt: durch
Bibliotheksaufrufe in der Laufzeit UND passende Argumente im Spielcode
belegt. "vermutet" heißt: aus dem Zusammenhang erschlossen, noch zu prüfen.
"""
RUNTIME = {
    # --- Programmstruktur, Fehler ---
    1:   ("SUB_ENTER", "sicher", "Anfang eines SUB-Unterprogramms: D0 = Größe der lokalen Variablen, D2 = Parameterzahl"),
    3:   ("RAISE_ERROR", "sicher", "Laufzeitfehler auslösen, D1 = Fehlernummer (z. B. 5 bei nicht dimensioniertem Feld)"),
    # --- Dateien / Ein- und Ausgabe ---
    7:   ("PRINT_FILE", "vermutet", "PRINT#/WRITE#: D5 Einträge auf dem Stack als (Zeiger, Typ)-Paare, Kanal in RT[$aa]"),
    8:   ("INPUT_STR", "vermutet", "INPUT$(n, #kanal): D0 = Anzahl, D1 = Kanal, Ergebnis auf dem String-Stack"),
    9:   ("INKEY", "sicher", "INKEY$ – Ergebnis auf dem String-Stack; wird mit \"\" verglichen"),
    12:  ("OPEN", "sicher", "OPEN: Modus-Zeichen in RT[$90] ('I'/'O'), Kanal in RT[$aa], Dateiname auf dem String-Stack; ruft dos Open"),
    13:  ("CLOSE", "sicher", "CLOSE: D5 Kanalnummern auf dem String-Stack; ruft dos Close"),
    16:  ("INPUT_FILE", "sicher", "INPUT#: D5 Einträge (Zeiger, Typ)-Paare auf dem Stack; liest z. B. DATEN.VAM"),
    72:  ("LINE_INPUT_FILE", "vermutet", "LINE INPUT#, Zielvariable in A1"),
    # --- Ganzzahl- und Gleitkommaarithmetik (IEEE: einfach in D0, doppelt in D0:D1 bzw. D2:D3) ---
    18:  ("LONG_MUL", "sicher", "D0 = D0 * D1 (32 Bit, mit Vorzeichen)"),
    19:  ("LONG_DIV", "vermutet", "D0 = D0 / D1 (32 Bit, mit Vorzeichen)"),
    20:  ("SNG_ADD", "sicher", "D0 = D0 + D1 (einfache Genauigkeit)"),
    21:  ("SNG_SUB", "sicher", "D0 = D0 - D1"),
    22:  ("SNG_MUL", "sicher", "D0 = D0 * D1"),
    23:  ("SNG_DIV", "sicher", "D0 = D0 / D1"),
    24:  ("DBL_ADD", "sicher", "D0:D1 = D0:D1 + D2:D3 (doppelte Genauigkeit)"),
    25:  ("DBL_SUB", "sicher", "D0:D1 = D0:D1 - D2:D3"),
    26:  ("DBL_MUL", "sicher", "D0:D1 = D0:D1 * D2:D3"),
    27:  ("DBL_DIV", "sicher", "D0:D1 = D0:D1 / D2:D3"),
    28:  ("DBL_OP28", "unbekannt", ""),
    33:  ("LNG_TO_SNG", "sicher", "Ganzzahl D0 → einfach D0"),
    34:  ("LNG_TO_DBL", "vermutet", "Ganzzahl D0 → doppelt"),
    35:  ("SNG_TO_INT", "sicher", "einfach D0 → Ganzzahl (gerundet, wie CINT)"),
    36:  ("DBL_TO_INT", "vermutet", "doppelt → Ganzzahl"),
    37:  ("SNG_TO_DBL", "sicher", "einfach D0 → doppelt D0:D1"),
    38:  ("DBL_TO_SNG", "sicher", "doppelt D0:D1 → einfach D0"),
    40:  ("SNG_POW_INT", "vermutet", "D0 ^ D1 mit ganzzahligem Exponenten"),
    41:  ("SNG_POW", "vermutet", "D0 ^ D1"),
    46:  ("SNG_FIX", "vermutet", ""),
    50:  ("SNG_CINT", "vermutet", "Rundung (+0.5)"),
    66:  ("SNG_INT", "sicher", "INT() für einfache Genauigkeit"),
    67:  ("DBL_INT", "sicher", "INT() für doppelte Genauigkeit"),
    117: ("RND", "sicher", "RND(D0) → doppelt D0:D1; Startwert in RT[$d6c]"),
    # --- Strings (String-Stack über A5) ---
    5:   ("STR_PUSH", "sicher", "String ab A1 (Konstante oder Variable) auf den String-Stack legen"),
    6:   ("STR_ASSIGN", "sicher", "oberen String vom Stack in die Variable bei A1 schreiben"),
    74:  ("STR_OP74", "unbekannt", "durchsucht String"),
    83:  ("INSTR", "vermutet", "INSTR(D0, a$, b$)"),
    87:  ("STR_OP87", "unbekannt", "erzeugt String der Länge D0"),
    89:  ("STR_RELEASE", "vermutet", "Speicher des Strings bei A1 freigeben"),
    90:  ("STR_COMPARE", "sicher", "vergleicht die beiden oberen Strings, setzt Flags"),
    91:  ("STR_CONCAT", "sicher", "verkettet die beiden oberen Strings"),
    92:  ("LEFT", "vermutet", "LEFT$(s$, D0)"),
    93:  ("RIGHT", "vermutet", "RIGHT$(s$, D0)"),
    94:  ("MID", "vermutet", "MID$(s$, D0, D1)"),
    95:  ("MID_ASSIGN", "vermutet", "MID$(a$, D0, D1) = b$"),
    96:  ("STR_FROM_NUM", "sicher", "STR$(x): Wert in D0(/D1), Typ in D2"),
    99:  ("UCASE", "vermutet", "UCASE$ auf dem oberen String"),
    100: ("SPACE", "vermutet", "SPACE$(D0)"),
    101: ("STRING", "vermutet", "STRING$(D0, D1)"),
    104: ("VAL", "vermutet", "VAL(s$)"),
    105: ("SWAP_STR", "vermutet", "SWAP a$, b$"),
    # --- Felder ---
    106: ("ARRAY_INDEX", "sicher", "Feld bei A1, D5 Indizes (Worte) auf dem Stack → Offset in D4"),
    107: ("DIM", "sicher", "Feld anlegen; Größen als Worte auf dem Stack, Typ/Dimensionen in D5"),
    108: ("ERASE", "vermutet", ""),
    # --- Grafik, Bildschirm, Eingabegeräte ---
    124: ("LINE", "sicher", "LINE; Koordinaten als Worte auf dem Stack, D5 = Flags; ruft graphics Draw"),
    128: ("LIBRARY", "sicher", "LIBRARY \"…\" – öffnet Bibliothek, baut Pfad SYS:libs/"),
    130: ("CALL_LIBRARY", "sicher", "Bibliotheksfunktion über Namen aufrufen (LOADRGB4, SETAPEN …), D0 = Anzahl Argumente"),
    132: ("CLS", "sicher", "CLS; ruft graphics SetRast"),
    134: ("LOCATE", "sicher", "LOCATE D1, D0 (Zeile, Spalte); D5 = welche Argumente angegeben sind"),
    140: ("FN_WINDOW", "sicher", "WINDOW(n)"),
    141: ("PSET", "sicher", "PSET; ruft graphics WritePixel"),
    144: ("WINDOW", "sicher", "WINDOW-Anweisung"),
    149: ("FN_MOUSE", "vermutet", "MOUSE(n), n = 0..6"),
    154: ("PALETTE", "sicher", "ruft SetRGB4 – im Spiel nicht benutzt (Paletten via LoadRGB4)"),
    155: ("PATTERN", "vermutet", "PATTERN (z. B. &H5555)"),
    158: ("SCREEN", "sicher", "SCREEN 1,640,204,4,2 beim Programmstart"),
    161: ("FN_STICK", "vermutet", "liest JOY0DAT ($DFF00A)"),
    162: ("FN_STRIG", "vermutet", "liest Feuerknopf ($BFE0FF)"),
    164: ("SOUND", "vermutet", "Kanal 0–3, öffnet audio.device"),
    167: ("GET", "vermutet", "GET (x1,y1)-(x2,y2), feld"),
    168: ("PUT", "sicher", "PUT (x,y), feld – rechnet mit (Breite+15)/16 Worten je Zeile"),
    171: ("SAY", "vermutet", "Sprachausgabe"),
    178: ("PRESET", "sicher", "wie PSET, mit Hintergrundfarbe"),
}


def name(index: int) -> str:
    e = RUNTIME.get(index)
    return e[0] if e else f"RT_{index}"

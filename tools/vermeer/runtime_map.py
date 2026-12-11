"""Bekannte Einträge der Sprungtabelle der BASIC-Laufzeitbibliothek.

Der Index ist Offset/4 in `JSR d16(A4)`. "sicher" heißt: durch
Bibliotheksaufrufe in der Laufzeit UND passende Argumente im Spielcode
belegt. "vermutet" heißt: aus dem Zusammenhang erschlossen, noch zu prüfen.
"""
RUNTIME = {
    3:   ("ARRAY_AUTODIM", "vermutet", "wird vor Feldzugriff aufgerufen, wenn das Feld noch nicht angelegt ist"),
    5:   ("STRING_LITERAL", "sicher", "Textkonstante als String bereitstellen; der Text steht direkt im Code, übersprungen per BSR"),
    13:  ("CLOSE", "vermutet", "Argument Dateinummer"),
    16:  ("INPUT_FILE", "sicher", "INPUT# – liest z. B. die Paletten aus DATEN.VAM"),
    18:  ("INT_OP", "vermutet", "Ganzzahl-Hilfsroutine in Ausdrücken"),
    33:  ("RETURN_VALUE", "vermutet", "Ende einer Funktionsberechnung"),
    87:  ("STRING_TEMP", "vermutet", "temporären String anlegen"),
    89:  ("PRINT_ITEM", "vermutet", "nach Unterprogramm-Aufrufen mit Ausgabe"),
    106: ("ARRAY_INDEX", "vermutet", "Feldelement adressieren (häufigster Aufruf, 1008×)"),
    107: ("DIM", "sicher", "Feld anlegen; Größe als Wort auf dem Stack, Typ in D5"),
    130: ("CALL_LIBRARY", "vermutet", "Betriebssystem-Funktion über Namen aufrufen (LOADRGB4, SETAPEN …), D0 = Anzahl Argumente"),
    132: ("STRING_ASSIGN", "vermutet", ""),
    140: ("FN_WINDOW", "sicher", "WINDOW(n) – liefert u. a. Window-/RastPort-Zeiger"),
    144: ("WINDOW", "sicher", "WINDOW-Anweisung"),
    154: ("PALETTE", "sicher", "ruft SetRGB4 – im Spiel nicht benutzt (Paletten via LoadRGB4)"),
    158: ("SCREEN", "sicher", "SCREEN 1,640,204,4,2 beim Programmstart"),
}


def name(index: int) -> str:
    e = RUNTIME.get(index)
    return e[0] if e else f"RT_{index}"

' Vermeer – decompiliert mit tools/vermeer/decompile.py
' Automatisch erzeugt. Namen: v_XXX = Variable bei $XXX(a2), a_XXX = Feld,
' SUB_XXXXX / L_XXXXX = Adresse im Spielcode (siehe program.lst).
'
' Felder und Elementtypen:
'   a_5f6%  (Ganzzahl %)
'   a_610%  (Ganzzahl %)
'   a_62a%  (Ganzzahl %)
'   a_644%  (Ganzzahl %)
'   a_65e%  (Ganzzahl %)
'   a_678$  (String $)
'   a_692%  (Ganzzahl %)
'   a_6ac%  (Ganzzahl %)
'   a_6c6%  (Ganzzahl %)
'   a_6e0%  (Ganzzahl %)
'   a_6fa%  (Ganzzahl %)
'   a_714%  (Ganzzahl %)
'   a_72e%  (Ganzzahl %)
'   a_748$  (String $)
'   a_762%  (Ganzzahl %)
'   a_77c%  (Ganzzahl %)
'   a_796$  (String $)
'   a_7b0$  (String $)
'   a_7ca%  (Ganzzahl %)
'   a_7e4%  (Ganzzahl %)
'   a_7fe$  (String $)
'   a_818%  (Ganzzahl %)
'   a_832%  (Ganzzahl %)
'   a_84c$  (String $)
'   a_866%  (Ganzzahl %)
'   a_880%  (Ganzzahl %)
'   a_89a%  (Ganzzahl %)
'   a_8b4%  (Ganzzahl %)
'   a_8ce&  (Langwort/einfach)
'   a_8e8%  (Ganzzahl %)
'   a_902%  (Ganzzahl %)
'   a_91c%  (Ganzzahl %)
'   a_936&  (Langwort/einfach)
'   a_950$  (String $)
'   a_96a!  (Langwort/einfach)
'   a_984%  (Ganzzahl %)
'   a_99e%  (Ganzzahl %)
'   a_9b8%  (Ganzzahl %)
'   a_9d2!  (Langwort/einfach)
'   a_9ec%  (Ganzzahl %)
'   a_a06!  (Langwort/einfach)
'   a_a20!  (Langwort/einfach)
'   a_a3a%  (Ganzzahl %)
'   a_a54$  (String $)
'   a_a6e%  (Ganzzahl %)
'   a_a88%  (Ganzzahl %)
'   a_aa2!  (Langwort/einfach)
'   a_abc$  (String $)
'   a_ad6$  (String $)
'   a_af0$  (String $)
'   a_b0a%  (Ganzzahl %)
'   a_b24%  (Ganzzahl %)
'   a_b3e$  (String $)
'   a_b58!  (Langwort/einfach)
'   a_b72&  (Langwort/einfach)
'   a_b8c!  (Langwort/einfach)
'   a_ba6%  (Ganzzahl %)
'   a_bc0%  (Ganzzahl %)
'   a_bda%  (Ganzzahl %)
'   a_bf4&  (Langwort/einfach)
'   a_c0e%  (Ganzzahl %)
'   a_c28%  (Ganzzahl %)
'   a_c42%  (Ganzzahl %)
'   a_c5c%  (Ganzzahl %)
'   a_c76%  (Ganzzahl %)
'   a_c90%  (Ganzzahl %)
'   a_caa$  (String $)
'   a_cc4%  (Ganzzahl %)
'   a_cde%  (Ganzzahl %)
'   a_cf8%  (Ganzzahl %)
'   a_d12%  (Ganzzahl %)
'   a_d2c%  (Ganzzahl %)
'   a_d46%  (Ganzzahl %)
'   a_d60%  (Ganzzahl %)
'   a_d7a%  (Ganzzahl %)
'   a_d94%  (Ganzzahl %)
'   a_dae%  (Ganzzahl %)
'   a_dc8%  (Ganzzahl %)
'   a_de2%  (Ganzzahl %)
'   a_dfc%  (Ganzzahl %)
'   a_e16%  (Ganzzahl %)
'   a_e30%  (Ganzzahl %)
'   a_e4a%  (Ganzzahl %)
'   a_e64%  (Ganzzahl %)
'   a_e7e%  (Ganzzahl %)
'   a_e98%  (Ganzzahl %)
'   a_eb2%  (Ganzzahl %)
'   a_ecc%  (Ganzzahl %)
'   a_ee6%  (Ganzzahl %)

' Benannte Variablen (Name ← Adressname: Bedeutung):
'   tag              ← v_f6a   vergangene Tage seit Spielbeginn (1.1.1918)
'   tag_im_monat     ← v_fe6   zählt bis 30, dann Monatsbericht
'   monat            ← v_ff2   Monatszähler für den Monatsbericht
'   jahr             ← v_fee   aktuelles Jahr, Start 1918
'   tageslohn        ← v_f66   allgemeiner Tageslohn/Preisindex in Mark, Arbeiter fordern INT(tageslohn)
'   zinssatz         ← v_f88   Zinssatz in %, = tageslohn + 5 + Zufall
'   kurs             ← a_9d2   Kurse: 0–3 Reedereien Lloyd/Star/Hanse/Royal, 4 Dollar
'   kursverlauf      ← a_aa2   Kursverlauf je Reederei, 15 Werte, wird nach links geschoben
'   dollarverlauf    ← a_a20   Dollarkurs-Verlauf, 15 Werte
'   spieler_anzahl   ← v_f98   Anzahl der Spieler (1–4)
'   spieler          ← v_f5a   Index des Spielers am Zug (0–3)
'   spieler_name     ← a_84c   Name je Spieler
'   geld             ← a_b8c   Geld je Spieler
'   ort              ← a_866   Stadt, in der der Spieler ist (Index in a_678$)
'   reiseroute       ← a_caa   letzte 8 besuchte Städte als Ziffernfolge CHR$(48+stadt)
'   reisefaktor      ← a_832   5 innerhalb Europas/Nordamerikas, sonst 1
'   reisezeit        ← a_72e   verbleibende Reisetage
'   kredit           ← a_99e   Kreditsumme je Spieler
'   kredit_tag       ← a_8b4   Tag der Kreditaufnahme; Zinsen = kredit*zinssatz/100*(tag-kredit_tag)/360
'   letzter_besuch   ← a_89a   Tag des letzten Besuchs je (Stadt, Spieler)
'   stadt            ← v_f5c   gerade gewählte Stadt
'   plantagenstadt   ← v_f80   stadt - 4: Index der Plantagenstadt
'   plantage         ← v_f5e   gewählte Plantage, -1 = keine
'   arbeiter         ← a_902   Arbeiter je (Spieler, Plantage); Spieler 4 = freie Arbeiter
'   lohn             ← a_91c   gezahlter Lohn je (Spieler, Plantage)
'   plantage_feld    ← a_5f6   je (Spieler, Plantage, 0–2): Wert\1000 und Wert MOD 1000 werden getrennt benutzt (Bedeutung vermutet: Nutzung und Menge)
'   bild_wert        ← a_bf4   Wert je Bild in 1000 Mark
'   bild_ort         ← a_c28   Stadt, in der das Bild ist (Index in a_678$)
'   bild_tag         ← a_c0e   Tag der letzten Änderung
'   bild_x           ← a_bc0   Position an der Galeriewand, x
'   bild_y           ← a_bda   Position an der Galeriewand, y
'   bild_epoche      ← a_c76   Stilepoche je Bild
'   text             ← a_678   die 80 Texte aus DATEN.VAM (Städte, Menüs, Maler …)
'   stadt_x          ← a_6c6   Kartenkoordinate x je Stadt (für Entfernung)
'   stadt_y          ← a_6e0   Kartenkoordinate y je Stadt
'   palette          ← a_610   64 Farbwerte, 4 Paletten à 16
'   monatsname       ← a_b3e   Monatsnamen
'   zeile            ← v_5a2   Text für SUB_20cae (zentrierte Ausgabe)
'   antwort          ← v_f54   Ergebnis der JA/NEIN-Abfrage: 0 = JA
'   i                ← v_f44   Schleifenzähler
'   dateiname        ← v_596   Name des Spielstands
'   pfad             ← v_58a   Dateiname für XOPEN
'   TextAn           ← SUB_22166 TextAn(zeile, spalte, text$) – MOVE + TEXT
'   Zentriert        ← SUB_20cae Zentriert(zeile) – gibt zeile$ zentriert aus
'   JaNein           ← SUB_206c8 JaNein(spalte, zeile) – Mausabfrage, Ergebnis in antwort%
'   Loeschen         ← SUB_20b08 Loeschen(x, y, b, h) – Rechteck in Farbe 0

  RT[$d90] = 0
  RT[$52] = a7?
L_00264:
  POKE(a3) = 0
  IF d0? - 1 <> 0 THEN GOTO L_00264
  GOSUB L_0028a
  POKE(a1) = <(a1)+> OR 19
L_0028a:   ' GOSUB-Ziel
  [a6+$-4] = pop?
  GOSUB L_0029a
  ERROR 3
L_0029a:   ' GOSUB-Ziel
  SAY    ' 
  LIBRARY    ' 
  LIBRARY    ' 
  LIBRARY    ' 
  SAY    ' 
  GOTO L_00590

SUB_00542:
  RETURN
L_00590:
  GOTO L_00620

SUB_00594:
  RETURN
L_00620:
  GOTO L_00672
  RETURN
L_00672:
  SCREEN 1, 640, 204, 4, 2   ' d0=2
  WINDOW 2, 0, 1   ' d0=1 d5=192
  FN_WINDOW    ' d0=7 d5=192
  v_f38& = WINDOW(7)
  FN_WINDOW    ' d0=8 d5=192
  v_f3c& = WINDOW(8)
  v_f40& = VIEWPORTADDRESS&(v_f38&)
  v_f38& + 98 = 0
  v_f38& + 99 = 0
  v_f38& + 24 = PEEKL(v_f38& + 24) XOR 2048
  CALL REFRESHWINDOWFRAME()
  DIM palette%(63)
  DIM a_62a%(15)
  DIM a_644%(15)
  DIM a_65e%(642)
  v_584$ = "=I8:AFDGY?E5HCUSTP>9QXO@7MNKBJ2<V6;W4RL3"
  DIM text$(79)
  DIM a_692%(17)
  DIM a_6ac%(17)
  DIM stadt_x%(17)
  DIM stadt_y%(17)
  DIM a_6fa%(17)
  DIM a_714%(17)
  DIM reisezeit%(7)
  DIM a_748$(15)
  DIM a_762%(7)
  DIM a_77c%(16)
  DIM a_796$(18)
  DIM a_7b0$(11)
  DIM a_7ca%(2)
  DIM a_7e4%(2)
  DIM a_7fe$(6)
  DIM a_818%(11)
  DIM reisefaktor%(3)
  DIM spieler_name$(3)
  DIM ort%(3)
  DIM a_880%(3)
  DIM letzter_besuch%(17, 3)
  DIM kredit_tag%(3)
  DIM a_8ce&(13)
  DIM a_8e8%(7, 1)
  DIM arbeiter%(4, 11)
  DIM lohn%(3, 11)
  DIM a_936&(13, 4, 3)
  DIM a_950$(12)
  DIM a_96a!(2)
  DIM a_984%(7)
  DIM kredit%(3)
  DIM a_9b8%(1)
  DIM kurs!(4)
  DIM a_9ec%(4)
  DIM a_a06!(4)
  DIM dollarverlauf!(14)
  DIM a_a3a%(5)
  DIM a_a54$(4)
  DIM a_a6e%(14)
  DIM a_a88%(14)
  DIM kursverlauf!(3, 14)
  DIM a_abc$(40)
  DIM a_ad6$(7)
  DIM a_af0$(7)
  DIM a_b0a%(3)
  DIM a_b24%(7, 3)
  DIM monatsname$(12)
  DIM plantage_feld%(3, 11, 2)
  DIM a_b58!(4)
  DIM a_b72&(5)
  DIM geld!(3)
  DIM a_ba6%(3, 4)
  DIM bild_x%(40)
  DIM bild_y%(40)
  DIM bild_wert&(40)
  DIM bild_tag%(40)
  DIM bild_ort%(40)
  DIM a_c42%(5)
  DIM a_c5c%(5)
  DIM bild_epoche%(40)
  DIM a_c90%(3)
  DIM reiseroute$(3)
  DIM a_cc4%(35, 28)
  DIM a_cde%(1251)
  DIM a_cf8%(1251)
  DIM a_d12%(2115)
  DIM a_d2c%(99)
  DIM a_d46%(227)
  DIM a_d60%(327)
  DIM a_d7a%(327)
  DIM a_d94%(467)
  DIM a_dae%(15355)
  DIM a_dc8%(1376)
  DIM a_de2%(4147)
  DIM a_dfc%(1023)
  DIM a_e16%(59, 12)
  DIM a_e30%(315, 2)
  DIM a_e4a%(400, 3)
  CLS
  RT[$90] = 73
  OPEN RT[$90], #1, "daten.vam"
  FOR i% = 0 TO 73   ' v_4%, v_6%
    LINE INPUT #1, text$(i%)$
  NEXT i%
  FOR i% = 0 TO 15   ' v_c%, v_e%
    INPUT #1, g_564
    a_77c%(i%) = g_564%
  NEXT i%
  FOR i% = 0 TO 39   ' v_14%, v_16%
    RT[$aa] = 1
    g_564 = 0
    INPUT #RT[$aa], g_564
    SWAP_STR ?, g_564   ' d0=g_564 d1=9 d5=1
    g_564 = 0
  NEXT i%
  FOR i% = 0 TO 7   ' v_1c%, v_1e%
    RT[$aa] = 1
    g_564 = 0
    INPUT #RT[$aa], g_564
    SWAP_STR ?, g_564   ' d0=g_564 d1=9 d5=1
    g_564 = 0
  NEXT i%
  FOR i% = 0 TO 6   ' v_24%, v_26%
    RT[$aa] = 1
    g_564 = 0
    INPUT #RT[$aa], g_564
    SWAP_STR ?, g_564   ' d0=g_564 d1=9 d5=1
    g_564 = 0
  NEXT i%
  FOR i% = 1 TO 12   ' v_2c%, v_2e%
    RT[$aa] = 1
    g_564 = 0
    INPUT #RT[$aa], g_564
    SWAP_STR ?, g_564   ' d0=g_564 d1=9 d5=1
    g_564 = 0
  NEXT i%
  monatsname$(5) = monatsname$(5) + " "
  FOR i% = 0 TO 4   ' v_34%, v_36%
    RT[$aa] = 1
    g_564 = 0
    INPUT #RT[$aa], g_564
    SWAP_STR ?, g_564   ' d0=g_564 d1=9 d5=1
    g_564 = 0
  NEXT i%
  FOR i% = 1 TO 4   ' v_3c%, v_3e%
    INPUT #1, g_564
    a_b58!(i%) = g_564&
  NEXT i%
  FOR i% = 0 TO 11   ' v_44%, v_46%
    INPUT #1, g_564
    a_818%(i%) = g_564%
  NEXT i%
  FOR i% = 0 TO 17   ' v_4c%, v_4e%
    INPUT #1, g_564, g_566
    stadt_x%(i%) = g_564%
    stadt_y%(i%) = g_566%
  NEXT i%
  FOR i% = 0 TO 17   ' v_54%, v_56%
    INPUT #1, g_564, g_566
    a_692%(i%) = g_564%
    a_6ac%(i%) = g_566%
    a_692%(i%) = a_692%(i%) + 4
    a_6ac%(i%) = a_6ac%(i%) + 1
  NEXT i%
  FOR i% = 0 TO 17   ' v_5c%, v_5e%
    INPUT #1, g_564, g_566
    a_6fa%(i%) = g_564%
    a_714%(i%) = g_566%
  NEXT i%
  FOR i% = 0 TO 63   ' v_64%, v_66%
    INPUT #1, g_564
    palette%(i%) = g_564%
  NEXT i%
  CLOSE #1
  CALL LOADRGB4(VARPTR(palette%(0)), 16)
  pfad$ = "v.pic/v_titel" + CHR$(0)
  v_f46& = XOPEN&(SADD(pfad$), 1005)
  v_f4a& = XREAD&(v_f46&, VARPTR(a_dae%(0)), 30710)
  v_f4a& = XREAD&(v_f46&, VARPTR(a_dc8%(0)), 1910)
  CALL XCLOSE()
  PUT 297, 0, [a1+$4], v_dae, 0   ' d0=0 d5=0
  PUT 32, 100, [a1+$4], v_dc8, 0   ' d0=100 d5=0
  ERASE    ' d0=100 d5=0
  ERASE    ' d0=100 d5=0
  CALL SETAPEN&(13)
  CALL TextAn(19, 20, "von")
  CALL TextAn(21, 17, "Ralf Glau")
  CALL TextAn(23, 11, "(C) 1988 ARIOLASOFT")
  GOSUB L_01fd0
  GOSUB L_028a2
  FOR i% = 0 TO 15   ' v_6c%, v_6e%
    RT[$9e] = 114
    INPUT #RT[$aa], g_564
    a_62a%(i%) = g_564%
    a_644%(i%) = -1
  NEXT i%
  FOR i% = 1 TO 5   ' v_74%, v_76%
    RT[$9e] = 114
    INPUT #RT[$aa], g_564, g_566
    a_c42%(i%) = g_564%
    a_c5c%(i%) = g_566%
  NEXT i%
  RT[$d8c] = RT[$d88] + 103
  FOR i% = 0 TO 14   ' v_7c%, v_7e%
    a_a6e%(i%) = i% * 32 + 144
  NEXT i%
  a_a6e%(1) = 144
  a_a6e%(13) = 528
  v_f4e! = 2421594.5
  STR_OP87    ' d0=2 d5=1
  v_590 = 32
  v_590 = 77
  CALL SUB_102cc()
  CLS
  CALL LOADRGB4(VARPTR(palette%(16)), 16)
  CALL TextAn(8, 30, "Erweiterte Grafik an?")
  CALL JaNein(36, 10)
  v_f52% = 0
  IF NOT (0 = antwort%) THEN GOTO L_01eb4
  v_f52% = 1
  DIM a_e64%(2363)
L_01eb4:
  CALL TextAn(14, 30, " Altes Spiel weiter? ")
  antwort% = -1
  CALL JaNein(36, 16)
  IF antwort% = 0 THEN GOTO L_01f58
  STR_OP87    ' d0=3
  dateiname = 118
  dateiname = 46
  dateiname = 97
L_01f58:
  CALL SUB_1cd78()
  CALL SUB_1a4ac()
  IF antwort% = 0 THEN GOTO L_01fc8
  CLS
  CALL SUB_133fa()
  FOR v_f56% = 0 TO 11   ' v_84%, v_86%
    CALL SUB_114fa()
  NEXT v_f56%
L_01fc8:
  CLS
  GOSUB L_0579e
L_01fd0:   ' GOSUB-Ziel
  pfad$ = "v.pic/v_put" + CHR$(0)
  v_f46& = XOPEN&(SADD(pfad$), 1005)
  FOR i% = 0 TO 28   ' v_8c%, v_8e%
    v_f4a& = XREAD&(v_f46&, VARPTR(a_cc4%(0, i%)), 70)
  NEXT i%
  v_f4a& = XREAD&(v_f46&, VARPTR(a_d12%(0)), 4230)
  v_f4a& = XREAD&(v_f46&, VARPTR(a_d94%(0)), 934)
  v_f4a& = XREAD&(v_f46&, VARPTR(a_d60%(0)), 654)
  v_f4a& = XREAD&(v_f46&, VARPTR(a_d7a%(0)), 654)
  v_f4a& = XREAD&(v_f46&, VARPTR(a_cde%(0)), 2502)
  v_f4a& = XREAD&(v_f46&, VARPTR(a_cf8%(0)), 2502)
  v_f4a& = XREAD&(v_f46&, VARPTR(a_d2c%(0)), 198)
  v_f4a& = XREAD&(v_f46&, VARPTR(a_d46%(0)), 454)
  v_f4a& = XREAD&(v_f46&, VARPTR(a_dfc%(0)), 2046)
  FOR i% = 3 TO 11   ' v_94%, v_96%
    v_f4a& = XREAD&(v_f46&, VARPTR(a_e16%(0, i%)), 118)
  NEXT i%
  FOR i% = 0 TO 2   ' v_9c%, v_9e%
    v_f4a& = XREAD&(v_f46&, VARPTR(a_e16%(0, i%)), 118)
  NEXT i%
  v_f4a& = XREAD&(v_f46&, VARPTR(a_e16%(0, 12)), 118)
  FOR i% = 0 TO 2   ' v_a4%, v_a6%
    v_f4a& = XREAD&(v_f46&, VARPTR(a_e30%(0, i%)), 630)
  NEXT i%
  v_f4a& = XREAD&(v_f46&, VARPTR(a_de2%(0)), 8294)
  CALL XCLOSE()
  RETURN
L_028a2:   ' GOSUB-Ziel
  DIM a_dae%(1563)
  DIM a_dc8%(3611)
  DIM a_e7e%(2703)
  DIM a_e98%(7347)
  DIM a_eb2%(1507)
L_0291a:
  pfad$ = "v.pic/karte" + CHR$(0)
  CALL SUB_22054(pfad)
  IF NOT (0 = v_f58%) THEN GOTO L_02c7e
  v_f46& = XOPEN&(SADD(pfad$), 1005)
  v_f4a& = XREAD&(v_f46&, VARPTR(a_dae%(0)), 3126)
  v_f4a& = XREAD&(v_f46&, VARPTR(a_dc8%(0)), 7222)
  v_f4a& = XREAD&(v_f46&, VARPTR(a_e7e%(0)), 5406)
  v_f4a& = XREAD&(v_f46&, VARPTR(a_e98%(0)), 14694)
  v_f4a& = XREAD&(v_f46&, VARPTR(a_eb2%(0)), 3014)
  CALL XCLOSE()
  GOTO L_02cb8
L_02c7e:
  pfad$ = "Vermeerdisk fehlt!"
  GOSUB L_08ff8
  CALL SUB_102cc()
  GOTO L_0291a
L_02cb8:
  RETURN
L_02cba:   ' GOSUB-Ziel
  reisefaktor%(spieler%) = 1
  IF (14 < ort%(spieler%) AND 14 < stadt% OR (6 > ort%(spieler%) AND 6 > stadt%)) = 0 THEN GOTO L_02d6c
  reisefaktor%(spieler%) = 5
L_02d6c:
  IF (stadt% = v_f60% AND plantage% > -1) = 0 THEN GOTO L_02e76
  ort%(spieler%) = stadt%
  reisezeit%(spieler%) = CINT(INT(RND * 2.5) + reisefaktor%(spieler%) * 14 * 15)
  a_984%(spieler%) = 0
  v_f60% = CINT(INT(RND * 2.65625) + 2.25)
  GOSUB L_08ac6
  GOTO L_03500
L_02e76:
  IF NOT (stadt% = ort%(spieler%)) THEN GOTO L_02ea8
  GOSUB L_08562
  GOTO L_03500
L_02ea8:
  a_984%(spieler%) = 1
  reisezeit%(spieler%) = ABS(-stadt_y%(stadt%) + stadt_y%(ort%(spieler%))) + ABS(-stadt_x%(stadt%) + stadt_x%(ort%(spieler%)))
  v_f62! = (reisefaktor%(spieler%) MOD 4) * -reisezeit%(spieler%) * 5 * tageslohn!
  reisezeit%(spieler%) = CINT(reisefaktor%(spieler%) * reisezeit%(spieler%) * 1.5)
  reisezeit%(spieler% + 4) = reisezeit%(spieler%)
  CALL SUB_21808(-v_f62!, 6, 0)
  CALL SETBPEN&(7)
  CALL SETAPEN&(9)
  CALL TextAn(23, 57, v_59c$ + v_590$)
  IF NOT (geld!(spieler%) < -v_f62!) THEN GOTO L_0339a
  CALL TextAn(23, 44, "Ihr Geld reicht nicht! ZurÜck?")
  CALL JaNein(56, 24)
  IF NOT (0 = antwort%) THEN GOTO L_032b4
  GOTO L_035ee
L_032b4:
  ort%(spieler%) = stadt%
  reisezeit%(spieler%) = reisefaktor%(spieler%) * 14 * 15
  a_984%(spieler%) = 0
  a_984%(spieler% + 4) = 1
  CALL TextAn(24, 50, "14 Tage Aufenthalt")
  GOTO L_034ae
L_0339a:
  CALL SETBPEN&(0)
  geld!(spieler%) = geld!(spieler%) + v_f62!
  CALL SUB_21808(geld!(spieler%), 11, 2)
  CALL TextAn(4, 1, v_59c$ + v_590$)
L_034ae:
  CALL SETBPEN&(0)
L_03500:
  reiseroute$(spieler%) = RIGHT$(reiseroute$(spieler%), 7) + CHR$(ort%(spieler%) + 48)
  CALL SUB_102cc()
  GOSUB L_03666
  letzter_besuch%(a_880%(spieler%), spieler%) = tag%
  kredit_tag%(spieler%) = tag%
L_035ee:
  RETURN

SUB_035f0:
  LINE 120, 143, 512, 195, 0   ' d0=0 d5=454
  CALL SUB_20d4e(114, 139, 518, 199, 2)
  RETURN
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

SUB_0390c:
  IF (v_f70% = -1 AND (10 > v_f6e% AND 0 < v_f6e%)) = 0 THEN GOTO L_0394c
  v_f72% = 1
L_0394c:
  IF (v_f70% = -1 AND (v_f6e% <= v_f74% + 2 AND v_f74% <= v_f6e%)) = 0 THEN GOTO L_03998
  v_f76% = v_f6e%
L_03998:
  IF (v_f78% <> v_f6e% AND (0 = v_f70% AND (v_f6e% <= v_f74% + 2 AND v_f74% <= v_f6e%))) = 0 THEN GOTO L_03e62
  FOR i% = 1 TO 400   ' v_ac%, v_ae%
    IF NOT (v_f6e% = PEEK([a5+$2])) THEN GOTO L_03e34
    MID_ASSIGN    ' d0=1 d1=i% d5=1
    v_f7a% = v_f78% - v_f74%
    v_f7c% = CINT(plantage_feld%(spieler%, plantage%, v_f7a%) / 1000) - CINT(plantage_feld%(spieler%, plantage%, v_f7a%) / 1000) \ CINT(10) * CINT(10)
    v_f7e% = CINT(plantage_feld%(spieler%, plantage%, v_f6e% - v_f74%) / 1000) - CINT(plantage_feld%(spieler%, plantage%, v_f6e% - v_f74%) / 1000) \ CINT(10) * CINT(10)
    a_936&(plantagenstadt%, v_f7c%, spieler%) = CINT(a_936&(plantagenstadt%, v_f7c%, spieler%) + (plantage_feld%(spieler%, plantage%, v_f7a%) MOD 1000) * 0.7)
    a_936&(plantagenstadt%, v_f7e%, spieler%) = CINT(a_936&(plantagenstadt%, v_f7e%, spieler%) + (plantage_feld%(spieler%, plantage%, v_f6e% - v_f74%) MOD 1000) * 0.7)
    plantage_feld%(spieler%, plantage%, v_f7a%) = plantage_feld%(spieler%, plantage%, v_f7a%) + -((9999 < plantage_feld%(spieler%, plantage%, v_f6e% - v_f74%)) * 10000)
    plantage_feld%(spieler%, plantage%, v_f7a%) = (9999 < plantage_feld%(spieler%, plantage%, v_f7a%)) * 10000
    plantage_feld%(spieler%, plantage%, v_f6e% - v_f74%) = -1
L_03e34:
  NEXT i%
  v_f82% = -1
  CALL SUB_0c0a6()
L_03e62:
  RETURN
L_03e64:   ' GOSUB-Ziel
  v_f6e% = 0
  v_f74% = (spieler% + 1) * 10 + 40
  IF NOT (1 = a_984%(spieler% + 4)) THEN GOTO L_03f5a
  v_f6e% = CINT(INT(RND * 5.232422 * tageslohn!))
  zeile$ = "Ein Freund schickt Ihnen " + STR$(v_f6e%) + " Mark."
  CALL Zentriert(23)
  CALL SUB_102cc()
L_03f5a:
  v_f84! = kredit%(spieler%) * zinssatz! / 100 * (-kredit_tag%(spieler%) + v_f8c%) / 360
  geld!(spieler%) = geld!(spieler%) + v_f84! + v_f6e%
  a_984%(spieler% + 4) = 0
  CALL SUB_1117a()
  IF NOT (plantage% > -1) THEN GOTO L_04642
  IF NOT (14 <= v_f8e%) THEN GOTO L_0446a
  CALL SUB_10f76()
  IF v_f90! = 0 THEN GOTO L_04116
  v_f92! = 0
  IF NOT (v_f90! * 10 < arbeiter%(spieler%, plantage%)) THEN GOTO L_040d2
  v_f92! = 1
  GOTO L_04116
L_040d2:
  v_f92! = arbeiter%(spieler%, plantage%) / (v_f90! * 10)
L_04116:
  FOR i% = 0 TO 2   ' v_b4%, v_b6%
    GOSUB L_00594
    POKEW pop?, CINT(d0?)
    a_96a!(i%) = CINT(a_7ca%(i%) * a_b58!(a_7e4%(i%)) * (365 > v_f8e%) * v_f8e% * v_f92! / 12)
    a_96a!(i%) = CINT(a_96a!(i%) * ((CINT(a_818%(plantage%) * 2) AND CINT(2 ^ a_7e4%(i%))) / 2 ^ a_7e4%(i%) + 1036831949) * ((10000 < plantage_feld%(spieler%, plantage%, i%)) - 1))
    a_936&(plantagenstadt%, a_7e4%(i%), spieler%) = a_96a!(i%) + a_936&(plantagenstadt%, a_7e4%(i%), spieler%)
  NEXT i%
L_0446a:
  v_f96% = 0
  FOR i% = 0 TO spieler_anzahl% - 1   ' v_bc%, v_be%
    FOR v_f9a% = 0 TO 2   ' v_c4%, v_c6%
      GOSUB L_00594
      v_f96% = CINT(pop? + d0?)
    NEXT v_f9a%
  NEXT i%
  v_f9c& = v_f8e% * lohn%(spieler%, plantage%) * arbeiter%(spieler%, plantage%)
  geld!(spieler%) = geld!(spieler%) - v_f9c&
  FOR v_fa0% = 0 TO 1   ' v_cc%, v_ce%
    IF NOT (-1 = a_8ce&(v_fa0%)) THEN GOTO L_04626
    CALL SUB_19ae4()
L_04626:
  NEXT v_fa0%
L_04642:
  RETURN
L_04644:   ' GOSUB-Ziel
  IF NOT (2 > ort%(spieler%)) THEN GOTO L_046fc
  FOR i% = 6 TO 17   ' v_d4%, v_d6%
    a_796$(i%) = "/" + a_796$(i%)
  NEXT i%
  GOTO L_04ae0
L_046fc:
  IF NOT (15 < ort%(spieler%)) THEN GOTO L_047b4
  FOR i% = 0 TO 14   ' v_dc%, v_de%
    a_796$(i%) = "/" + a_796$(i%)
  NEXT i%
  GOTO L_04ae0
L_047b4:
  IF (15 > ort%(spieler%) AND 5 < ort%(spieler%)) = 0 THEN GOTO L_0494c
  a_796$(0) = "/" + a_796$(0)
  a_796$(1) = "/" + a_796$(1)
  a_796$(16) = "/" + a_796$(16)
  a_796$(17) = "/" + a_796$(17)
  GOTO L_04ae0
L_0494c:
  IF NOT (15 = ort%(spieler%)) THEN GOTO L_04a18
  a_796$(0) = "/" + a_796$(0)
  a_796$(1) = "/" + a_796$(1)
  GOTO L_04ae0
L_04a18:
  IF NOT (6 > ort%(spieler%)) THEN GOTO L_04ae0
  a_796$(16) = "/" + a_796$(16)
  a_796$(17) = "/" + a_796$(17)
L_04ae0:
  RETURN

SUB_04ae2:
  v_fa2% = -a_77c%(v_fa4%) + a_77c%(v_fa4% + 1) + v_fa6%
  FOR i% = 0 TO v_fa2% - v_fa6%   ' v_e4%, v_e6%
    a_796$(i%) = text$(a_77c%(v_fa4%) + i%)
  NEXT i%
  IF NOT (0 = v_fa4%) THEN GOTO L_04be4
  GOSUB L_04644
L_04be4:
  IF (plantage% = -1 AND 9 = v_fa4%) = 0 THEN GOTO L_04c42
  a_796$(0) = text$(49)
L_04c42:
  IF (4 > ort%(spieler%) AND 2 = v_fa4%) = 0 THEN GOTO L_04cb2
  a_796$(2) = "/Markt"
L_04cb2:
  IF (0 = PEEK(a5) AND 2 = v_fa4%) = 0 THEN GOTO L_04d34
  a_796$(5) = "/Galerie"
L_04d34:
  IF (1 = spieler_anzahl% AND 8 = v_fa4%) = 0 THEN GOTO L_04daa
  a_796$(3) = "/" + a_796$(3)
L_04daa:
  IF v_fa6% = 0 THEN GOTO L_04dee
  a_796$(v_fa2% - 1) = "Ausgang"
L_04dee:
  v_fa8% = v_faa% * 8
  v_fac% = (v_fae% - 1) * 8
  v_fb0% = v_fb2% * 8 + v_fa8%
  v_fb4% = v_fa2% * 8 + v_fac%
  FOR i% = 0 TO v_fa2% - 1   ' v_ec%, v_ee%
    a_796$(i%) = ? + STRING$(-PEEK(a5) + v_fb2%, 32)
    LOCATE v_fae% + i%, v_faa%
    IF NOT (48 > PEEK([a5+$2])) THEN GOTO L_05010
    CALL SETAPEN&(4)
    CALL TextAn(v_fae% + i%, v_faa, RIGHT$(4, PEEK(a5) - 1) + " ")
    GOTO L_050a8
L_05010:
    CALL SETAPEN&(9)
    CALL TextAn(v_fae% + i%, v_faa, a_796$(i%))
L_050a8:
  NEXT i%
  CALL SUB_20d4e(v_fa8% - 12, v_fac% - 4, v_fb0% + 3, v_fb4% + 4, 1)
  v_fb6% = -1
  v_fb8% = 0
  antwort% = 0
  v_f6c% = 0
  CALL SUB_223b2()
  IF NOT (0 = v_fa4%) THEN GOTO L_0515a
  GOSUB L_08114
L_0515a:
  GOSUB L_05514
L_0515e:
  IF NOT (0 = v_fb8%) THEN GOTO L_0544e
  v_fb8% = 0
  CALL SUB_211fc()
  IF (v_fb4% > v_fbc% AND (v_fac% < v_fbc% AND (v_fb0% > v_fba% AND v_fa8% < v_fba%))) = 0 THEN GOTO L_05298
  antwort% = v_fbc% \ 8 - v_fae% + 1
  IF (47 < PEEK([a5+$2]) AND v_f6c% <> antwort%) = 0 THEN GOTO L_05252
  GOSUB L_05514
L_05252:
  IF NOT (47 < PEEK([a5+$2])) THEN GOTO L_05298
  v_fb8% = v_fbe%
L_05298:
  IF (47 < PEEK([a5+$2]) AND (-2 = v_fbe% OR 13 = v_fc0%)) = 0 THEN GOTO L_05308
  v_fb8% = 1
  GOTO L_0544a
L_05308:
  IF (56 = v_fc0% OR (50 = v_fc0% OR (29 = v_fc0% OR 28 = v_fc0%))) = 0 THEN GOTO L_053be
  antwort% = (56 = v_fc0% OR 28 = v_fc0%) + (-(50 = v_fc0% OR (29 = v_fc0% OR 32 = v_fc0%)) + antwort%)
  GOSUB L_05514
  v_fc0% = 0
L_053be:
  IF (2 = v_fc2% OR 1 = v_fc2%) = 0 THEN GOTO L_05444
  antwort% = (2 = v_fc2%) + (antwort% + (1 = v_fc2%))
  GOSUB L_05514
  CALL SUB_2247a(150)
  v_fc2% = 0
L_05444:
  v_fb6% = -1
L_0544a:
  GOTO L_0515e
L_0544e:
  v_fb8% = 0
  CALL SUB_223b2()
  antwort% = antwort% + 1
  CALL SETAPEN&(9)
  CALL SETBPEN&(0)
  RETURN
L_05514:   ' GOSUB-Ziel
  IF NOT (0 > antwort%) THEN GOTO L_05534
  antwort% = v_fa2% - 1
L_05534:
  IF NOT (antwort% > v_fa2% - 1) THEN GOTO L_05552
  antwort% = 0
L_05552:
  IF NOT (48 > PEEK([a5+$2])) THEN GOTO L_055f0
  IF NOT (0 = v_fb6%) THEN GOTO L_055b0
  antwort% = v_f6c%
  GOTO L_055ec
L_055b0:
  antwort% = (antwort% >= v_f6c%) + (antwort% + (antwort% < v_f6c%))
  GOTO L_05514
L_055ec:
  GOTO L_05688
L_055f0:
  CALL SETAPEN&(10)
  CALL TextAn(antwort% + v_fae%, v_faa, a_796$(antwort%))
L_05688:
  IF (48 < PEEK([a5+$2]) AND v_f6c% <> antwort%) = 0 THEN GOTO L_0578e
  CALL SETAPEN&(9)
  CALL TextAn(v_f6c% + v_fae%, v_faa, a_796$(v_f6c%))
  IF NOT (0 = v_fa4%) THEN GOTO L_0578e
  GOSUB L_08114
L_0578e:
  v_fb6% = 0
  v_f6c% = antwort%
  RETURN
L_0579e:   ' GOSUB-Ziel
  antwort% = 0
L_057a2:
  IF NOT (1 = 1) THEN GOTO L_0658c
  CLS
  CALL LOADRGB4(VARPTR(palette%(16)), 16)
  zeile$ = spieler_name$(spieler%)
  CALL SUB_0fd24()
  CALL SUB_1000a()
  FOR i% = 1 TO 7   ' v_f4%, v_f6%
    v_fc4% = PEEK([a5+$2]) - 48
    v_fc6% = PEEK([a5+$2]) - 48
    LINE a_6fa%(v_fc4%), a_714%(v_fc4%), a_6fa%(v_fc6%), a_714%(v_fc6%), 10   ' d0=10 d1=48 d5=70
  NEXT i%
  PUT 401, 122, [a1+$4], v_de2, 4   ' d0=122 d5=0
  CALL SUB_20d4e(398, 119, 626, 195, 1)
  CALL TextAn(15, 1, "Vermögen: ")
  CALL SUB_21808(geld!(spieler%), 11, 2)
  CALL TextAn(16, 1, v_59c$ + v_590$)
  GOSUB L_0658e
  CALL SUB_20d4e(133, 77, 627, 114, 1)
  CALL SETAPEN&(13)
  CALL TextAn(11, 40, "Auktionstermine:")
  CALL SETAPEN&(9)
  FOR i% = 0 TO 2   ' v_fc%, v_fe%
    CALL SUB_21caa(a_a3a%(i%))
    CALL TextAn(i% + 12, 19, v_5a8$ + " " + text$(a_a3a%(i% + 3)))
    FOR v_fc8% = 1 TO 5   ' v_104%, v_106%
      CALL SUB_21be8(i% + 5, v_fc8)
      IF NOT (79 < v_fca%) THEN GOTO L_05dce
      PRINT #0, 3, a_abc$(v_fcc%)
L_05dce:
    NEXT v_fc8%
  NEXT i%
  IF NOT (plantage% > -1) THEN GOTO L_0633c
  CALL SETAPEN&(13)
  CALL TextAn(17, 18, "Plantagen:          Ernten:")
  CALL SETAPEN&(9)
  FOR i% = 0 TO 2   ' v_10c%, v_10e%
    GOSUB L_00594
    v_fce& = d0?
    CALL SUB_21808(v_fce, 3, 0)
    CALL TextAn(i% + 18, 18, "Plantage" + STR$(i% + 1) + ": " + v_59c$ + " ha ")
    IF NOT (0 < v_fce&) THEN GOTO L_06098
    v_fd2! = a_96a!(i%)
    CALL SUB_21808(v_fd2, 4, 0)
    GOTO L_060b2
L_06098:
    STR_OP87    ' d0=4
    v_59c = 32
    v_59c = 32
    v_59c = 32
    v_59c = 48
L_060b2:
    RT[$aa] = 0
    GOSUB L_00542
    PRINT #RT[$aa], a_a54$(CINT(d0?))
  NEXT i%
  v_fd2! = arbeiter%(spieler%, plantage%)
  CALL SUB_21808(v_fd2, 6, 0)
  CALL TextAn(22, 18, "Arbeiter: " + v_59c$)
  v_fd2! = v_f9c&
  CALL SUB_21808(v_fd2, 6, 0)
  CALL TextAn(23, 18, "Lohn    : " + v_59c$ + " " + v_590$)
  v_fa4% = 1
  v_faa% = 2
  v_fae% = 18
  v_fb2% = 11
  v_fa6% = 0
  v_fd6% = 0
  GOSUB L_04ae2
L_062e2:
  IF antwort% = 0 THEN GOTO L_06338
  IF flags_ge? THEN GOTO L_06300
  ERROR 5
L_06300:
  IF flags_eq? THEN GOTO L_06332
  IF d0? > 24 THEN GOTO L_06332
  ' asm: jmp      (a1)
L_06332:
  antwort% = 0
  GOTO L_062e2
L_06338:
  GOTO L_06588
L_0633c:
  CALL TextAn(17, 18, 17 + STR$(PEEK(a5)))
  v_fd8& = 0
  IF NOT (0 < PEEK(a5)) THEN GOTO L_0649c
  FOR i% = 1 TO PEEK(a5)   ' v_114%, v_116%
    CALL SUB_21be8(spieler, i)
    v_fd8& = bild_wert&(v_fcc%) + v_fd8&
  NEXT i%
L_0649c:
  CALL TextAn(18, 18, "Wert   :" + STR$(v_fd8& * 1000) + v_590$)
  v_fa4% = 2
  v_faa% = 2
  v_fae% = 18
  v_fb2% = 10
  v_fa6% = 0
  v_fd6% = 0
  GOSUB L_04ae2
L_0652e:
  IF antwort% = 0 THEN GOTO L_06588
  IF flags_ge? THEN GOTO L_0654c
  ERROR 5
L_0654c:
  IF flags_eq? THEN GOTO L_06582
  IF d0? > 28 THEN GOTO L_06582
  ' asm: jmp      (a1)
L_06582:
  antwort% = 0
  GOTO L_0652e
L_06588:
  GOTO L_057a2
L_0658c:
  RETURN
L_0658e:   ' GOSUB-Ziel
  CALL SETAPEN&(13)
  zeile$ = " Plantagenbesitz in"
  CALL Zentriert(3)
  CALL SETAPEN&(9)
  v_fc8% = 0
  FOR v_fdc% = 0 TO 11   ' v_11c%, v_11e%
    v_fb6% = 0
    FOR i% = 0 TO 2   ' v_124%, v_126%
      IF NOT (0 <= plantage_feld%(spieler%, v_fdc%, i%)) THEN GOTO L_06812
      v_fb6% = -1
      PUT (i% * 3 + 28 + -((5 < v_fc8%) * 26)) * 8, (v_fc8% + 3 + (5 < v_fc8%) * 6) * 8, a_cc4%(0, CINT(INT(plantage_feld%(spieler%, v_fdc%, i%) \ 1000)) - CINT(INT(plantage_feld%(spieler%, v_fdc%, i%) \ 1000)) \ CINT(10) * CINT(10)), v_cc4, 0   ' d0=CINT(INT(plantage_feld%(spieler%, v_fdc%, i%) \ 1000)) - CINT(INT(plantage_feld%(spieler%, v_fdc%, i%) \ 1000)) \ CINT(10) * CINT(10) d1=CINT(10) d5=0
      v_fde% = v_f6e% MOD 1000 + v_fde%
L_06812:
    NEXT i%
    IF NOT (v_fb6% = -1) THEN GOTO L_068e8
    CALL TextAn(v_fc8% + 4 + (5 < v_fc8%) * 6, -((5 < v_fc8%) * 26) + 18, text$(v_fdc% + 5 + (10 <= v_fdc%)))
    v_fc8% = v_fc8% + 1
L_068e8:
  NEXT v_fdc%
  RETURN
  FOR i% = 0 TO spieler_anzahl% - 1   ' v_12c%, v_12e%
    IF (0 = a_984%(i% + 4) AND (0 = a_984%(i%) AND ort%(i%) = a_a3a%(3))) = 0 THEN GOTO L_069fc
    reisezeit%(i%) = 0
    a_8ce&(4) = 0
L_069fc:
  NEXT i%
L_06a1a:   ' GOSUB-Ziel
  IF NOT (0 <> a_8ce&(4)) THEN GOTO L_06d1a
  FOR i% = 1 TO 4   ' v_134%, v_136%
    CALL SUB_21be8(5, i)
    IF NOT (79 < v_fca%) THEN GOTO L_06cf2
    bild_wert&(v_fcc%) = CINT(bild_wert&(v_fcc%) + INT(RND * 2.53125) + (119 < v_fca%) * 10)
    zeile$ = a_abc$(v_fcc%) + " verkauft fÜr " + STR$(bild_wert&(v_fcc%) * 1000) + v_590$
    CALL SUB_21a30(22)
    geld!(i% - 1) = geld!(i% - 1) + bild_wert&(v_fcc%) * 1000
    CALL SUB_21af4(24)
    GOSUB L_035f0
    MID_ASSIGN    ' d0=1 d1=i% d5=1
    a_ad6$(4) = a_ad6$(4) + CHR$(v_fca%)
L_06cf2:
  NEXT i%
  CALL SUB_1117a()
L_06d1a:
  RETURN
L_06d1c:   ' GOSUB-Ziel
  CLS
  GOSUB L_0761c
  IF NOT (tag% = a_a3a%(0)) THEN GOTO L_06d50
  GOSUB L_06a1a
L_06d50:
  v_fe0% = spieler% + 1 - (spieler% + 1) \ spieler_anzahl% * spieler_anzahl%
  v_fe2% = v_fe2% MOD 5
  CALL SETAPEN&(9)
L_06dd4:
  IF NOT (0 < reisezeit%(v_fe0%)) THEN GOTO L_07390
  v_fe4% = 1 = reisefaktor%(v_fe0%)
  v_f56% = 0
  FOR v_f56% = 0 TO reisefaktor%(v_fe0%) * 3 - 1   ' v_13c%, v_13e%
    IF (0 < a_984%(v_fe0%) AND 0 = reisezeit%(v_fe0%) MOD 2) = 0 THEN GOTO L_07008
    IF NOT (1 = v_fe4%) THEN GOTO L_06f72
    PUT CINT(1 + (-reisezeit%(v_fe0%) + reisezeit%(v_fe0% + 4)) * 0.65), v_fe0% * 32 + 15, [a1+$4], v_d2c, 0   ' d0=v_fe0% * 32 + 15 d1=15 d5=0
    GOTO L_07008
L_06f72:
    PUT CINT(1 + (-reisezeit%(v_fe0%) + reisezeit%(v_fe0% + 4)) * 0.65), v_fe0% * 32 + 15, [a1+$4], v_d46, 0   ' d0=v_fe0% * 32 + 15 d1=15 d5=0
L_07008:
    reisezeit%(v_fe0%) = reisezeit%(v_fe0%) - 1
  NEXT v_f56%
  v_fe2% = (0 = v_fe0%) + v_fe2%
  IF NOT (0 = v_fe2% MOD 5 + v_fe0%) THEN GOTO L_07370
  tag% = tag% + 1
  tag_im_monat% = tag_im_monat% + 1
  CALL SUB_20418(tag)
  v_fd2! = v_fe8%
  CALL SUB_21808(v_fd2, 2, 0)
  CALL TextAn(17, 28, "           ")
  CALL TextAn(17, 28, a_7fe$(v_fea%))
  CALL TextAn(17, 39, "den " + v_59c$ + "." + monatsname$(v_fec%) + STR$(jahr%) + "  ")
  FOR v_ff0% = 0 TO 9   ' v_144%, v_146%
    IF (0 < a_8ce&(v_ff0%) AND tag% >= a_8ce&(v_ff0%)) = 0 THEN GOTO L_07308
    IF v_ff0% + 1 >= 0 THEN GOTO L_072c6
    ERROR 5
L_072c6:
    IF flags_eq? THEN GOTO L_07308
    IF d0? > 40 THEN GOTO L_07308
    ' asm: jmp      (a1)
    ' asm: dc.w     $ffff
    ' asm: dc.w     $f618
L_07308:
  NEXT v_ff0%
  IF (monat% <> tag_im_monat% \ 30 AND 0 = tag_im_monat% MOD 30) = 0 THEN GOTO L_07370
  CALL SUB_118a6()
  monat% = monat% + 1
L_07370:
  v_fe0% = v_fe0% + 1 - (v_fe0% + 1) \ spieler_anzahl% * spieler_anzahl%
  GOTO L_06dd4
L_07390:
  spieler% = v_fe0%
  stadt% = ort%(spieler%)
  a_984%(spieler%) = 0
  plantage% = -1
  IF (15 > stadt% AND 4 < stadt%) = 0 THEN GOTO L_0740a
  plantage% = stadt% - 5
  GOTO L_0742a
L_0740a:
  IF NOT (15 < stadt%) THEN GOTO L_0742a
  plantage% = stadt% - 6
L_0742a:
  plantagenstadt% = stadt% - 4
  CALL SUB_20418(tag)
  v_f8e% = -letzter_besuch%(stadt%, spieler%) + tag%
  IF (0 < letzter_besuch%(stadt%, spieler%) AND v_f8e%) = 0 THEN GOTO L_07526
  zeile$ = "Letzter Besuch vor" + STR$(v_f8e%) + " Tagen"
  CALL Zentriert(21)
L_07526:
  v_5a8$ = STR$(v_fe8%) + "." + monatsname$(v_fec%) + STR$(jahr%)
  zeile$ = spieler_name$(spieler%) + " erreichte " + text$(stadt%)
  CALL Zentriert(20)
  CALL SUB_102cc()
  GOSUB L_03e64
  CLS
  RETURN

SUB_0761c:
  CALL SUB_20d4e(2, 139, 108, 199, 1)
  CALL SUB_20d4e(524, 139, 630, 199, 1)
  GOSUB L_035f0
  FOR i% = 0 TO spieler_anzahl% - 1   ' v_14c%, v_14e%
    CALL SETAPEN&(13)
    CALL SUB_22298(8, (i% * 4 + 2) * 8 - 4, spieler_name$(i%))
    CALL SETAPEN&(12)
    CALL SUB_22298(8, (i% * 4 + 4) * 8 - 1 + (3 = i%), text$(a_880%(i%)))
    v_fe4% = 1 = reisefaktor%(i%)
    v_ff4% = CINT(reisezeit%(i% + 4) * 0.65)
    IF NOT (96 > a_984%(i%) * reisezeit%(i% + 4)) THEN GOTO L_07900
    v_ff4% = 95
L_07900:
    CALL SUB_22298(v_ff4, (i% * 4 + 4) * 8 - 1 + (3 = i%), text$(ort%(i%)))
    IF NOT (1 = v_fe4%) THEN GOTO L_07a18
    LINE 1, i% * 32 + 15, v_ff4% + 1 + 100, i% * 32 + 22, 6   ' d0=6 d1=22 d5=454
    PUT v_ff4% + 1, i% * 32 + 15, [a1+$4], v_d60, 0   ' d0=i% * 32 + 15 d1=15 d5=0
    v_f6e% = 7
    GOTO L_07a90
L_07a18:
    LINE 1, i% * 32 + 15, v_ff4% + 1 + 100, i% * 32 + 22, 5   ' d0=5 d1=22 d5=454
    PUT v_ff4% + 1, i% * 32 + 15, [a1+$4], v_d7a, 0   ' d0=i% * 32 + 15 d1=15 d5=0
    v_f6e% = 6
L_07a90:
    LINE 1, i% * 32 + 23, v_ff4% + 1 + 100, i% * 32 + 23, v_f6e%   ' d0=v_f6e% d1=23 d5=70
  NEXT i%
  CALL SETAPEN&(9)
  RETURN
  CLS
  STR_OP87    ' d0=6
  zeile = 82
  zeile = 101
  zeile = 105
  zeile = 115
  zeile = 101
  zeile = 110
  CALL SUB_0fd24()
  CALL TextAn(3, 1, "Vermögen:")
  CALL SUB_21808(geld!(spieler%), 11, 2)
  CALL TextAn(4, 1, v_59c$ + v_590$)
L_07c40:
  LINE 122, 13, 624, 195, 7   ' d0=7 d5=454
  PUT 129, 13, [a1+$4], v_dae, 0   ' d0=13 d5=0
  PUT 153, 39, [a1+$4], v_dc8, 0   ' d0=39 d5=0
  PUT 229, 121, [a1+$4], v_e7e, 0   ' d0=121 d5=0
  PUT 356, 13, [a1+$4], v_e98, 0   ' d0=13 d5=0
  PUT 443, 121, [a1+$4], v_eb2, 0   ' d0=121 d5=0
  CALL SUB_20d4e(117, 10, 628, 198, 1)
  CALL SUB_20d4e(336, 173, 622, 195, 1)
  LINE a_692%(a_880%(spieler%)), a_6ac%(a_880%(spieler%)), a_692%(stadt%), a_6ac%(stadt%), 14   ' d0=14 d1=a_692%(a_880%(spieler%)) d5=70
  v_ff6% = stadt%
  CALL SETBPEN&(7)
  CALL TextAn(23, 44, "Reisekosten:")
  CALL SETBPEN&(0)
  v_fa4% = 0
  v_faa% = 2
  v_fae% = 6
  v_fb2% = 10
  v_fa6% = 1
  v_fd6% = 0
  GOSUB L_04ae2
  IF NOT (19 > antwort%) THEN GOTO L_08112
  a_880%(spieler%) = stadt%
  ort%(spieler%) = antwort% - 1
  LINE a_692%(a_880%(spieler%)), a_6ac%(a_880%(spieler%)), a_692%(ort%(spieler%)), a_6ac%(ort%(spieler%)), 14   ' d0=14 d1=a_692%(ort%(spieler%)) d5=70
  GOSUB L_02cba
  IF NOT (0 = antwort%) THEN GOTO L_0810e
  ort%(spieler%) = stadt%
  GOTO L_07c40
L_0810e:
  GOSUB L_06d1c
L_08112:
  RETURN
L_08114:   ' GOSUB-Ziel
  IF NOT (18 > antwort%) THEN GOTO L_08560
  CALL SETDRMD!(2)
  LINE a_692%(stadt%), a_6ac%(stadt%), a_692%(v_ff6%), a_6ac%(v_ff6%), 10   ' d0=10 d5=70
  reisefaktor%(spieler%) = 1
  IF (14 < ort%(spieler%) AND 14 < stadt% OR (6 > ort%(spieler%) AND 6 > stadt%)) = 0 THEN GOTO L_082a2
  reisefaktor%(spieler%) = 5
L_082a2:
  v_f62! = (reisefaktor%(spieler%) MOD 4) * (ABS(-stadt_y%(stadt%) + stadt_y%(antwort%)) + ABS(-stadt_x%(stadt%) + stadt_x%(antwort%))) * 5 * tageslohn!
  CALL SUB_21808(v_f62, 6, 0)
  LINE a_692%(stadt%), a_6ac%(stadt%), a_692%(antwort%), a_6ac%(antwort%), 10   ' d0=10 d1=tageslohn! d5=70
  CALL SETDRMD!(1)
  CALL SETBPEN&(7)
  CALL TextAn(23, 57, v_59c$ + v_590$)
  CALL SETBPEN&(0)
  v_ff6% = antwort%
L_08560:
  RETURN
L_08562:   ' GOSUB-Ziel
  CALL SETBPEN&(7)
  CALL TextAn(23, 44, "Aufenthalt    +      -")
  v_ff8% = 0
  LINE 452, 173, 532, 184, 0   ' d0=0 d5=134
  LINE 452, 173, 472, 184, 0   ' d0=0 d5=134
  LINE 512, 173, 532, 184, 0   ' d0=0 d5=134
  CALL SUB_20d4e(452, 173, 532, 195, 1)
  CALL SUB_22298(476, 191, "ENDE")
  CALL TextAn(23, 61, STR$(v_ff8%))
  v_fc0% = 0
  v_fbe% = 0
  CALL SUB_223b2()
L_08796:
  IF NOT (13 <> v_fc0%) THEN GOTO L_08a16
  CALL SUB_211fc()
  IF NOT (v_fbe% = -2) THEN GOTO L_087de
  v_fc0% = 13
L_087de:
  IF (0 <> v_fbe% AND (532 > v_fba% AND 452 < v_fba%)) = 0 THEN GOTO L_088bc
  IF (185 > v_fbc% AND 174 < v_fbc%) = 0 THEN GOTO L_08888
  v_ff8% = (472 > v_fba%) + (v_ff8% + (512 < v_fba%))
L_08888:
  IF (193 > v_fbc% AND 185 < v_fbc%) = 0 THEN GOTO L_088bc
  v_fc0% = 13
L_088bc:
  IF (31 = v_fc0% OR 30 = v_fc0%) = 0 THEN GOTO L_08916
  v_ff8% = (31 = v_fc0%) + (v_ff8% + (30 = v_fc0%))
L_08916:
  IF (8 = v_fc2% OR 4 = v_fc2%) = 0 THEN GOTO L_08970
  v_ff8% = (4 = v_fc2%) + (v_ff8% + (8 = v_fc2%))
L_08970:
  v_ff8% = ABS(v_ff8% MOD 100)
  v_fd2! = v_ff8%
  CALL SUB_21808(v_fd2, 2, 0)
  CALL TextAn(23, 61, v_59c)
  CALL SUB_2247a(120)
  GOTO L_08796
L_08a16:
  v_ffa% = 2
  reisezeit%(spieler%) = reisefaktor%(spieler%) * v_ff8% * 15
  a_984%(spieler%) = 0
  CALL SETBPEN&(0)
  RETURN
L_08ac6:   ' GOSUB-Ziel
  CLS
  IF NOT (0 = v_f52%) THEN GOTO L_08bae
  CALL SETAPEN&(9)
  CALL TextAn(12, 15, " Vico Vermeer lädt Sie zu einer Spazierfahrt ein! ")
  GOSUB L_102cc
  CLS
  GOTO L_08ff6
L_08bae:
  ERASE    ' 
  ERASE    ' 
  ERASE    ' 
  ERASE    ' 
  ERASE    ' 
  CALL LOADRGB4(VARPTR(palette%(48)), 16)
  CALL SETAPEN&(15)
  DIM a_ecc%(11019)
  DIM a_ee6%(12855)
  pfad$ = "v.pic/vico" + CHR$(0)
  v_f46& = XOPEN&(SADD(pfad$), 1005)
  v_f4a& = XREAD&(v_f46&, VARPTR(a_ecc%(0)), 22038)
  v_f4a& = XREAD&(v_f46&, VARPTR(a_ee6%(0)), 25710)
  CALL XCLOSE()
  PUT 11, 12, [a1+$4], v_ecc, 0   ' d0=12 d5=0
  PUT 290, 12, [a1+$4], v_ee6, 0   ' d0=12 d5=0
  ERASE    ' d0=12 d5=0
  ERASE    ' d0=12 d5=0
  CALL TextAn(22, 15, " Vico Vermeer lädt Sie zu einer Spazierfahrt ein! ")
  GOSUB L_102cc
  CLS
  CALL LOADRGB4(VARPTR(palette%(16)), 16)
  GOSUB L_028a2
L_08ff6:
  RETURN

SUB_08ff8:
  v_ffc% = PEEK(a5)
  v_ffe% = CINT(INT((79 - v_ffc%) / 2) + 1)
  GET (v_ffe% - 1) * 8 - 3, 181, (v_ffe% + v_ffc%) * 8 + 1, 194, [a1+$4], v_65e   ' d0=194 d1=1
  CALL SETAPEN&(13)
  CALL TextAn(24, v_ffe, pfad)
  SOUND 700, 1, 255, 0   ' d0=255 d1=1
  CALL SETAPEN&(9)
  CALL SUB_20d4e((v_ffe% - 1) * 8 - 3, 181, (v_ffe% + v_ffc%) * 8 + 1, 194, 1)
  FOR v_1000% = 0 TO 10   ' v_154%, v_156%
    FOR v_1002& = 0 TO -(v_1000% * 1000) + 11000   ' v_15c&, v_160&
    NEXT v_1002&
    CALL SETAPEN&(13 + (0 = v_1000% MOD 2) * 4)
    SOUND 350, 1, -(v_1000% * 10) + 255, 0   ' d0=-(v_1000% * 10) + 255 d1=255
    CALL TextAn(24, v_ffe, pfad)
  NEXT v_1000%
  PUT (v_ffe% - 1) * 8 - 3, 181, [a1+$4], v_65e, 0   ' d0=181 d1=3 d5=0
  CALL SETAPEN&(15)
  RETURN
  v_fa4% = 7
  v_faa% = 13
  v_fae% = 18
  v_fb2% = 7
  v_fa6% = 1
  v_fd6% = -1
  GOSUB L_04ae2
  IF NOT (3 > antwort%) THEN GOTO L_09720
  v_1006% = antwort% - 3 + antwort%
  v_fa4% = 6
  v_faa% = 22
  v_fae% = 18
  v_fb2% = 7
  v_fa6% = 1
  v_fd6% = -1
  GOSUB L_04ae2
  IF NOT (5 > antwort%) THEN GOTO L_09720
  v_1008% = antwort% - 1
  v_100a% = 28
  v_f9a% = 17
  CALL SUB_10550()
  v_100c& = CINT(a_ba6%(spieler%, v_1008%) + -(v_1010! * v_1006%))
  IF (0 > v_100c& OR 32000 < v_100c&) = 0 THEN GOTO L_09534
  pfad$ = " Irrtum! "
  GOSUB L_08ff8
  GOTO L_09720
L_09534:
  v_1014! = -v_1010! * v_1006%
  IF NOT (0 <= a_ba6%(spieler%, v_1008%) + v_1014!) THEN GOTO L_096fc
  v_1018! = kurs!(v_1008%) * v_1014! * tageslohn!
  IF (0 > v_1006% AND v_1018! > geld!(spieler%)) = 0 THEN GOTO L_0963c
  pfad$ = " Irrtum! "
  GOSUB L_08ff8
  v_fb6% = 0
  GOTO L_0967e
L_0963c:
  geld!(spieler%) = geld!(spieler%) - v_1018!
  v_fb6% = -1
L_0967e:
  IF NOT (v_fb6% = -1) THEN GOTO L_096f8
  a_ba6%(spieler%, v_1008%) = CINT(a_ba6%(spieler%, v_1008%) + v_1014!)
  v_101c% = v_1008%
  GOSUB L_09ebe
L_096f8:
  GOTO L_09720
L_096fc:
  pfad$ = " Irrtum! "
  GOSUB L_08ff8
L_09720:
  antwort% = 0
  RETURN
  v_fa4% = 7
  v_faa% = 13
  v_fae% = 18
  v_fb2% = 7
  v_fa6% = 1
  v_fd6% = -1
  GOSUB L_04ae2
  IF NOT (3 > antwort%) THEN GOTO L_099c0
  v_100a% = 19
  v_f9a% = 17
  CALL SUB_10550()
  v_1006% = antwort% - 3 + antwort%
  v_100c& = CINT(a_ba6%(spieler%, 4) + -(v_1010! * v_1006%))
  IF (0 > v_100c& OR 32000 < v_100c&) = 0 THEN GOTO L_09832
  pfad$ = " Irrtum! "
  GOSUB L_08ff8
  GOTO L_099c0
L_09832:
  v_f62! = kurs!(4) * (v_1010! * v_1006%) * tageslohn!
  v_1018! = v_f62!
  IF (0 > v_f62! AND 0 > geld!(spieler%) + v_f62!) = 0 THEN GOTO L_09908
  pfad$ = " Irrtum! "
  GOSUB L_08ff8
  GOTO L_099c0
L_09908:
  geld!(spieler%) = geld!(spieler%) + v_f62!
  v_f62! = 0
  a_ba6%(spieler%, 4) = CINT(a_ba6%(spieler%, 4) + -(v_1010! * v_1006%))
  v_101c% = 4
  GOSUB L_09ebe
L_099c0:
  RETURN
  v_fa4% = 12
  v_faa% = 13
  v_fae% = 18
  v_fb2% = 9
  v_fa6% = 1
  v_fd6% = -1
  GOSUB L_04ae2
  IF NOT (3 > antwort%) THEN GOTO L_09c86
  v_100a% = 21
  v_f9a% = 17
  CALL SUB_10550()
  v_100a% = antwort% - 3 + antwort%
  v_100c& = CINT(kredit%(spieler%) + v_1010! * v_100a%)
  IF (0 > v_100c& OR 32000 < v_100c&) = 0 THEN GOTO L_09ac2
  pfad$ = " Irrtum! "
  GOSUB L_08ff8
  GOTO L_09c86
L_09ac2:
  v_f62! = v_1010! * v_100a%
  v_1018! = v_f62!
  IF (0 > v_f62! AND 0 > geld!(spieler%) + v_f62!) = 0 THEN GOTO L_09b6c
  pfad$ = " Irrtum! "
  GOSUB L_08ff8
  GOTO L_09c86
L_09b6c:
  geld!(spieler%) = geld!(spieler%) + v_f62!
  v_f62! = 0
  kredit%(spieler%) = CINT(kredit%(spieler%) + v_1018!)
  v_fd2! = kredit%(spieler%)
  CALL SUB_21808(v_fd2, 6, 0)
  CALL TextAn(14, 66, v_59c$ + v_590$)
L_09c86:
  RETURN
L_09c88:   ' GOSUB-Ziel
  CALL SUB_21808(geld!(spieler%), 11, 2)
  CALL TextAn(16, 1, v_59c$ + v_590$)
  CALL Loeschen(13, 18, 30, 6)
  RETURN
L_09d44:   ' GOSUB-Ziel
  FOR i% = 0 TO 4   ' v_164%, v_166%
    CALL SETAPEN&(12)
    CALL TextAn(9, i% * 13 + 16, text$(i% + 69))
    CALL SETAPEN&(9)
    PUT i% * 104 + 124, 11, [a1+$4], v_cf8, 0   ' d0=11 d1=104 d5=0
    a_9ec%(i%) = 0
  NEXT i%
  antwort% = 0
  RETURN
L_09ebe:   ' GOSUB-Ziel
  IF NOT (-1 = a_9ec%(v_101c%)) THEN GOTO L_0a2b6
  v_101e% = v_101c% * 104 + 156
  FOR v_1020% = 3 TO 1 STEP -1   ' v_16c%, v_16e%
    v_ff4% = -(v_1020% * 16) + 66
    LINE v_101e%, v_ff4%, v_101e% + 42, v_ff4% + 9, 15   ' d0=15 d1=9 d5=454
  NEXT v_1020%
  v_fd2! = a_ba6%(spieler%, v_101c%)
  CALL SUB_21808(v_fd2, 8, 0)
  v_1020% = CINT(a_ba6%(spieler%, v_101c%) / 1000)
  IF NOT (3 < v_1020%) THEN GOTO L_0a034
  v_1020% = 3
L_0a034:
  v_fc8% = v_1020%
L_0a03e:
  IF NOT (0 < v_1020%) THEN GOTO L_0a0d0
  v_ff4% = -(v_1020% * 16) + 66
  LINE v_101e%, v_ff4%, v_101e% + 42, v_ff4% + 9, 15   ' d0=15 d1=9 d5=454
  LINE v_101e%, v_ff4%, v_101e% + 42, v_ff4% + 9, 6   ' d0=6 d1=9 d5=454
  v_1020% = v_1020% - 1
  GOTO L_0a03e
L_0a0d0:
  v_1020% = CINT(INT((a_ba6%(spieler%, v_101c%) MOD 1000) / 100))
  IF (0 < v_1020% AND 3 > v_fc8%) = 0 THEN GOTO L_0a1d6
  LINE v_101e%, -(v_fc8% * 16) + 50, v_101e% + 42, -(v_fc8% * 16) + 59, 15   ' d0=15 d1=59 d5=454
  LINE v_101e%, -(v_fc8% * 16) + (59 - v_1020%), v_101e% + 42, -(v_fc8% * 16) + 59, 6   ' d0=6 d1=59 d5=454
L_0a1d6:
  CALL SETDRMD&(0)
  CALL SUB_22298((v_101c% * 13 + 17) * 8, 27, v_59c)
  CALL SETDRMD&(1)
L_0a2b6:
  RETURN
L_0a2b8:   ' GOSUB-Ziel
  IF a_9ec%(v_101c%) = 0 THEN GOTO L_0a330
  PUT (v_101c% MOD 5) * 104 + 124, 11, [a1+$4], v_cf8, 0   ' d0=11 d1=104 d5=0
  a_9ec%(v_101c%) = 0
  GOTO L_0a38a
L_0a330:
  PUT (v_101c% MOD 5) * 104 + 124, 11, [a1+$4], v_cde, 0   ' d0=11 d1=104 d5=0
  a_9ec%(v_101c%) = -1
  GOSUB L_09ebe
L_0a38a:
  RETURN
L_0a38c:   ' GOSUB-Ziel
  IF (84 > v_f9a% AND (14 < v_f9a% AND 114 < v_100a%)) = 0 THEN GOTO L_0a3da
  v_101c% = (v_100a% - 114) \ 104
  GOSUB L_0a2b8
L_0a3da:
  RETURN
  v_f6c% = antwort%
  antwort% = 0
L_0a3ea:
  IF NOT (7 > antwort%) THEN GOTO L_0a4b8
  v_fa4% = 14
  v_faa% = 13
  v_fae% = 18
  v_fb2% = 7
  v_fa6% = 1
  v_fd6% = 0
  GOSUB L_04ae2
  IF NOT (7 > antwort%) THEN GOTO L_0a4b4
  IF NOT (1 < antwort%) THEN GOTO L_0a460
  v_101c% = antwort% - 2
  GOSUB L_0a2b8
  GOTO L_0a4b4
L_0a460:
  FOR v_101c% = 0 TO 4   ' v_174%, v_176%
    a_9ec%(v_101c%) = 0
    GOSUB L_0a2b8
  NEXT v_101c%
L_0a4b4:
  GOTO L_0a3ea
L_0a4b8:
  antwort% = 0
  RETURN
  CLS
  STR_OP87    ' d0=4
  zeile = 66
  zeile = 97
  zeile = 110
  zeile = 107
  GOSUB L_0fd24
  GOSUB L_1000a
  GOSUB L_09d44
  CALL SETAPEN&(13)
  CALL TextAn(11, 1, "Zinssatz:")
  CALL TextAn(15, 1, "Vermögen:")
  CALL TextAn(11, 29, "Aktiennotierungen:")
  CALL SETAPEN&(9)
  CALL SUB_21808(zinssatz, 4, 2)
  CALL TextAn(12, 1, v_59c$ + " %")
  CALL SUB_21808(-v_f84!, 6, 0)
  CALL TextAn(15, 58, "Zinsen: " + v_59c$ + v_590$)
  CALL SUB_21808(kurs!(4) * tageslohn!, 6, 2)
  CALL TextAn(12, 58, "Dollar: " + v_59c$ + v_590$)
  v_fd2! = kredit%(spieler%)
  CALL SUB_21808(v_fd2, 6, 0)
  CALL TextAn(14, 58, "Kredit: " + v_59c$ + v_590$)
  CALL SUB_20d4e(174, 76, 610, 122, 1)
  FOR i% = 0 TO 3   ' v_17c%, v_17e%
    CALL SUB_21808(kurs!(i%) * tageslohn!, 9, 2)
    CALL TextAn(i% + 12, 25, text$(i% + 44) + "-Linie")
    CALL TextAn(i% + 12, 37, v_59c$ + v_590$)
  NEXT i%
  GOSUB L_09c88
L_0aa64:
  IF NOT (6 > antwort%) THEN GOTO L_0ab08
  antwort% = 0
  v_fa4% = 5
  v_faa% = 2
  v_fae% = 18
  v_fb2% = 9
  v_fa6% = 1
  v_fd6% = -1
  GOSUB L_04ae2
  IF NOT (1 = v_1022%) THEN GOTO L_0aac0
  GOSUB L_0a38c
  GOTO L_0ab04
L_0aac0:
  IF flags_ge? THEN GOTO L_0aad2
  ERROR 5
L_0aad2:
  IF flags_eq? THEN GOTO L_0ab00
  IF d0? > 20 THEN GOTO L_0ab00
  ' asm: jmp      (a1)
  ' asm: dc.w     $ffff
  ' asm: dc.w     $e8f0
  ' asm: dc.w     $ffff
  ' asm: roxr.l   #$6, d6
  ' asm: dc.w     $ffff
  ' asm: dc.w     $eece
  ' asm: dc.w     $ffff
  ' asm: dc.w     $f8e4
  ' asm: dc.w     $ffff
  ' asm: dc.w     $f248
L_0ab00:
  GOSUB L_09c88
L_0ab04:
  GOTO L_0aa64
L_0ab08:
  antwort% = 0
  RETURN
L_0ab0e:   ' GOSUB-Ziel
  v_1024% = 0
  v_ffc% = 0
  IF v_1026% = 0 THEN GOTO L_0ac46
  v_1028% = a_936&(plantagenstadt%, v_102a%, spieler%) \ 10
  v_fc8% = 7
L_0ab5c:
  IF NOT (28 > v_ffc%) THEN GOTO L_0ac42
  v_1024% = v_1024% + 16
  v_ffc% = v_ffc% + 1
  IF NOT (v_ffc% < v_1028% + 1) THEN GOTO L_0ab9e
  v_102c% = 6
  GOTO L_0aba4
L_0ab9e:
  v_102c% = 1
L_0aba4:
  LINE (v_102a% - 1) * 88 + (v_1024% + 273), v_fc8% * 8 + 122, (v_102a% - 1) * 88 + (v_1024% + 283), v_fc8% * 8 + 126, v_102c%   ' d0=v_102c% d1=8 d5=454
  IF NOT (0 = v_ffc% MOD 4) THEN GOTO L_0ac3e
  v_fc8% = v_fc8% - 1
  v_1024% = 0
L_0ac3e:
  GOTO L_0ab5c
L_0ac42:
  v_ffc% = 0
L_0ac46:
  RETURN
  v_1026% = 0
  v_fa4% = 4
  v_faa% = 13
  v_fae% = 19
  v_fb2% = 8
  v_fa6% = 1
  v_fd6% = 0
  GOSUB L_04ae2
  IF NOT (5 > antwort%) THEN GOTO L_0afa0
  v_100a% = 20
  v_f9a% = 18
  GOSUB L_10550
  IF NOT (10 = v_102e%) THEN GOTO L_0ae20
  IF NOT (v_1010! > a_936&(plantagenstadt%, antwort%, spieler%)) THEN GOTO L_0ad54
  pfad$ = " zuwenig " + a_a54$(antwort%) + "! "
  GOSUB L_08ff8
  GOTO L_0ae20
L_0ad54:
  geld!(spieler%) = a_a06!(antwort%) * v_1010! + geld!(spieler%)
  a_936&(plantagenstadt%, antwort%, spieler%) = CINT(a_936&(plantagenstadt%, antwort%, spieler%) - v_1010!)
  v_1026% = -1
L_0ae20:
  IF NOT (17 = v_102e%) THEN GOTO L_0af92
  v_f62! = pop? * CINT(v_102e% / 10)
  IF NOT (v_f62! > geld!(spieler%)) THEN GOTO L_0aeec
  pfad$ = " Kein Geld !"
  GOSUB L_08ff8
  GOTO L_0af92
L_0aeec:
  geld!(spieler%) = geld!(spieler%) - v_f62!
  a_936&(plantagenstadt%, antwort%, spieler%) = CINT(a_936&(plantagenstadt%, antwort%, spieler%) + v_1010!)
  v_1026% = -1
L_0af92:
  v_102a% = antwort%
  GOSUB L_0ab0e
L_0afa0:
  CALL Loeschen(13, 18, 18, 6)
  antwort% = 0
  RETURN
  v_1026% = 0
  v_fa4% = 11
  v_faa% = 2
  v_fae% = 23
  v_fb2% = 9
  v_fa6% = 0
  v_fd6% = 0
  GOSUB L_04ae2
  v_1030% = antwort%
  v_fa4% = 4
  v_faa% = 13
  v_fae% = 19
  v_fb2% = 8
  v_fa6% = 0
  v_fd6% = 0
  GOSUB L_04ae2
  v_100a% = 20
  v_f9a% = 18
  GOSUB L_10550
  IF NOT (v_1010! > a_936&(plantagenstadt%, antwort%, spieler%)) THEN GOTO L_0b0ea
  pfad$ = " zuwenig " + a_a54$(antwort%) + "! "
  GOSUB L_08ff8
  GOTO L_0b364
L_0b0ea:
  IF NOT (geld!(spieler%) < a_9b8%(v_1030% - 1) * v_1010!) THEN GOTO L_0b17a
  pfad$ = "Kein Geld !"
  GOSUB L_08ff8
  GOTO L_0b364
L_0b17a:
  v_1032& = CINT(a_9b8%(v_1030% - 1) * v_1010!)
  geld!(spieler%) = geld!(spieler%) - v_1032&
  a_936&(plantagenstadt%, antwort%, spieler%) = CINT(a_936&(plantagenstadt%, antwort%, spieler%) - v_1010!)
  a_936&((v_1030% - 1) * 11, antwort%, spieler%) = CINT(a_936&((v_1030% - 1) * 11, antwort%, spieler%) + v_1010!)
  v_1026% = -1
  v_fd2! = v_1032&
  CALL SUB_21808(v_fd2, 6, 0)
  CALL TextAn(13, 5, "Gesamt: " + v_59c$ + v_590$)
L_0b364:
  v_102a% = antwort%
  GOSUB L_0ab0e
  CALL Loeschen(2, 23, 9, 2)
  CALL Loeschen(13, 18, 18, 6)
  GOSUB L_0b3e4
  antwort% = 0
  RETURN
L_0b3e4:   ' GOSUB-Ziel
  CALL SUB_21808(geld!(spieler%), 11, 2)
  CALL SETAPEN&(9)
  CALL TextAn(15, 12, v_59c$ + v_590$)
  FOR i% = 1 TO 4   ' v_184%, v_186%
    v_fd2! = a_936&(plantagenstadt%, i%, spieler%)
    CALL SUB_21808(v_fd2, 10, 0)
    CALL TextAn(i% + 8, 38, text$(i% + 34) + ": " + v_59c$ + " cwt")
    v_fd2! = CINT(a_a06!(i%) * v_102e%) \ CINT(10)
    CALL SUB_21808(v_fd2, 13, 2)
    PRINT #0, v_59c, v_590
  NEXT i%
  RETURN
  CLS
  STR_OP87    ' d0=5
  zeile = 77
  zeile = 97
  zeile = 114
  zeile = 107
  zeile = 116
  GOSUB L_0fd24
  GOSUB L_1000a
  CALL SUB_20d4e(126, 12, 611, 34, 1)
  CALL SETAPEN&(13)
  CALL TextAn(3, 18, "Termine:")
  FOR i% = 0 TO 1   ' v_18c%, v_18e%
    IF (0 < a_8ce&(i%) AND 0 < a_8ce&(i% + 10)) = 0 THEN GOTO L_0b9da
    v_fd2! = a_8e8%(spieler% + 4, i%)
    CALL SUB_21808(v_fd2, 5, 0)
    v_5ae$ = v_59c$
    v_fd2! = a_8ce&(i%) - tag%
    CALL SUB_21808(v_fd2, 3, 0)
    CALL TextAn(i% + 3, 28, v_5ae$ + " cwt " + text$(a_8ce&(i% + 10) + 34) + " in " + v_59c$ + " Tagen nach " + text$(i% + 61))
L_0b9da:
  NEXT i%
  v_102e% = -((11 <> plantagenstadt% AND 0 <> plantagenstadt%) * 7 AND -1 < plantage%) + 10
  zeile$ = "Saatgut"
  IF NOT (10 = v_102e%) THEN GOTO L_0ba92
  zeile$ = "Warenpreise"
L_0ba92:
  CALL TextAn(15, 2, "Vermögen:")
  CALL TextAn(8, 52, "Menge:")
  CALL TextAn(8, 67, "Preis:")
  CALL TextAn(10, 2, "Frachtkosten:")
  CALL TextAn(7, 38, zeile)
  CALL SUB_20d4e(284, 44, 611, 99, 1)
  CALL SUB_20d4e(0, 68, 212, 123, 1)
  CALL SETAPEN&(9)
  FOR i% = 0 TO 1   ' v_194%, v_196%
    a_9b8%(i%) = CINT((ABS(-stadt_y%(stadt%) + stadt_y%(i% * 11 + 4)) + ABS(-stadt_x%(stadt%) + stadt_x%(i% * 11 + 4))) * tageslohn! * 1036831949)
    v_fd2! = a_9b8%(i%)
    CALL SUB_21808(v_fd2, 4, 0)
    CALL TextAn(i% + 11, 5, text$(i% + 61))
    CALL TextAn(i% + 11, 13, ": " + v_59c$ + v_590$)
  NEXT i%
  FOR i% = 0 TO 3   ' v_19c%, v_19e%
    CALL TextAn(24, i% * 11 + 37, text$(i% + 35))
    PUT i% * 88 + 277, 104, [a1+$4], v_d12, 4   ' d0=104 d1=88 d5=0
    v_1026% = 0 < a_936&(plantagenstadt%, i% + 1, spieler%)
    v_102a% = i% + 1
    GOSUB L_0ab0e
  NEXT i%
  GOSUB L_0b3e4
  v_1036% = 0
L_0bfcc:
  IF NOT (3 > v_1036%) THEN GOTO L_0c052
  v_fa4% = 9
  v_faa% = 2
  v_fae% = 19
  v_fb2% = 9
  v_fa6% = 1
  v_fd6% = -1
  GOSUB L_04ae2
  v_1036% = antwort%
  IF flags_ge? THEN GOTO L_0c024
  ERROR 5
L_0c024:
  IF flags_eq? THEN GOTO L_0c046
  IF d0? > 8 THEN GOTO L_0c046
  ' asm: jmp      (a1)
  ' asm: dc.w     $ffff
  ' asm: dc.w     $ffff
  ' asm: rol.l    #$7, d0
L_0c046:
  GOSUB L_0b3e4
  antwort% = 0
  GOTO L_0bfcc
L_0c052:
  CALL SETAPEN&(9)
  RETURN

SUB_0c0a6:
  ERASE    ' 
  v_ff4% = 0
  v_1038& = SADD(a_7b0$(plantage%)$)
  FOR i% = 0 TO 19   ' v_1a4%, v_1a6%
    FOR v_fc8% = 1 TO 20   ' v_1ac%, v_1ae%
      v_f6e% = PEEK(v_1038& + v_ff4%)
      IF (v_f6e% <= v_f74% + 2 AND v_f74% <= v_f6e%) = 0 THEN GOTO L_0c246
      a_7ca%(v_f6e% - v_f74%) = a_7ca%(v_f6e% - v_f74%) + 1
      v_103c% = CINT(INT(plantage_feld%(spieler%, plantage%, v_f6e% - v_f74%) \ 1000)) - CINT(INT(plantage_feld%(spieler%, plantage%, v_f6e% - v_f74%) \ 1000)) \ CINT(10) * CINT(10)
      PUT v_fc8% * 16 + 288, i% * 8 + 16, a_cc4%(0, v_103c%), v_cc4, 0   ' d0=v_103c% d1=16 d5=0
L_0c246:
      v_ff4% = v_ff4% + 1
    NEXT v_fc8%
  NEXT i%
  FOR v_fb8% = 0 TO 2   ' v_1b4%, v_1b6%
    plantage_feld%(spieler%, plantage%, v_fb8%) = a_7ca%(v_fb8%) + plantage_feld%(spieler%, plantage%, v_fb8%) \ 1000 * 1000
    IF NOT (0 = a_7ca%(v_fb8%)) THEN GOTO L_0c37c
    plantage_feld%(spieler%, plantage%, v_fb8%) = -1
L_0c37c:
  NEXT v_fb8%
  RETURN
  v_f78% = PEEK([a5+$2])
  IF (v_f78% <= v_f74% + 2 AND v_f74% <= v_f78%) = 0 THEN GOTO L_0c766
  IF NOT (plantage_feld%(spieler%, plantage%, v_f78% - v_f74%) MOD 1000 <= a_936&(plantagenstadt%, antwort%, spieler%)) THEN GOTO L_0c702
  CALL SUB_00594(spieler%, plantage%, v_f78% - v_f74%)
  v_1042! = CINT(d0?)
  CALL SUB_00542(spieler%, plantage%, v_f78% - v_f74%)
  v_f6e% = CINT(d0?)
  a_936&(plantagenstadt%, v_f6e%, spieler%) = CINT(a_936&(plantagenstadt%, v_f6e%, spieler%) + v_1042! * 0.7)
  v_f7c% = plantage_feld%(spieler%, plantage%, v_f78% - v_f74%)
  plantage_feld%(spieler%, plantage%, v_f78% - v_f74%) = antwort% * 1000 + (v_f7c% MOD 1000 + v_f7c% \ 10000 * 10000)
  v_f7c% = plantage_feld%(spieler%, plantage%, v_f78% - v_f74%)
  a_936&(plantagenstadt%, antwort%, spieler%) = a_936&(plantagenstadt%, antwort%, spieler%) + -(plantage_feld%(spieler%, plantage%, v_f78% - v_f74%) MOD 1000)
  GOSUB L_0c0a6
  GOTO L_0c72a
L_0c702:
  pfad$ = "Nicht Möglich!"
  GOSUB L_08ff8
L_0c72a:
  CALL SUB_223b2()
  CALL SUB_2247a(150)
L_0c766:
  RETURN
  FOR v_f56% = 0 TO 2   ' v_1bc%, v_1be%
    IF NOT (0 <= plantage_feld%(spieler%, plantage%, v_f56%)) THEN GOTO L_0c952
    v_f78% = v_f56% + v_f74%
    v_ff4% = 0
    v_1038& = SADD(a_7b0$(plantage%)$)
    FOR v_103e% = 0 TO 19   ' v_1c4%, v_1c6%
      FOR v_1040% = 1 TO 20   ' v_1cc%, v_1ce%
        PUT v_1040% * 16 + 288, v_103e% * 8 + 16, a_cc4%(0, 14), v_cc4, 4   ' d0=v_103e% * 8 + 16 d1=16 d5=0
        v_f76% = PEEK(v_1038& + v_ff4%)
        v_f82% = 0
        IF NOT (v_f78% = v_f76%) THEN GOTO L_0c8a8
        v_f70% = 0
        GOSUB L_0cd26
L_0c8a8:
        PUT v_1040% * 16 + 288, v_103e% * 8 + 16, a_cc4%(0, 14), v_cc4, 4   ' d0=v_103e% * 8 + 16 d1=16 d5=0
        IF v_f82% = 0 THEN GOTO L_0c902
        GOTO L_0c952
L_0c902:
        v_ff4% = v_ff4% + 1
      NEXT v_1040%
      IF v_f82% = 0 THEN GOTO L_0c934
      GOTO L_0c952
L_0c934:
    NEXT v_103e%
L_0c952:
  NEXT v_f56%
  GOSUB L_0c0a6
  GOSUB L_0e292
  RETURN
L_0c97a:   ' GOSUB-Ziel
  PATTERN [a1+$4], v_62a   ' d5=2
  LINE 303, 15, 624, 176, 13   ' d0=13 d5=454
  PATTERN [a1+$4], v_644   ' d0=13 d5=2
  LINE 303, 15, 624, 176, 0   ' d0=0 d5=134
  LINE 303, 177, 624, 199, 0   ' d0=0 d5=134
  CALL SETAPEN&(10)
  CALL TextAn(24, 56, "ENDE")
  CALL SETAPEN&(13)
  v_ff4% = 0
  v_1038& = SADD(a_7b0$(plantage%)$)
  FOR v_103e% = 0 TO 19   ' v_1d4%, v_1d6%
    FOR v_1040% = 1 TO 20   ' v_1dc%, v_1de%
      v_f78% = PEEK(v_1038& + v_ff4%)
      IF NOT (0 < v_f78%) THEN GOTO L_0cce4
      IF NOT (9 < v_f78%) THEN GOTO L_0cc8a
      v_1044% = v_f78%
      v_f78% = CINT(INT(v_f78% / 10))
      v_103c% = 18
      IF (v_1044% <= v_f74% + 2 AND v_f74% <= v_1044%) = 0 THEN GOTO L_0cc86
      v_103c% = CINT(INT(plantage_feld%(spieler%, plantage%, v_1044% - v_f74%) / 1000)) - CINT(INT(plantage_feld%(spieler%, plantage%, v_1044% - v_f74%) / 1000)) \ CINT(10) * CINT(10)
L_0cc86:
      GOTO L_0cc96
L_0cc8a:
      v_103c% = v_f78% + 5
L_0cc96:
      PUT v_1040% * 16 + 288, v_103e% * 8 + 16, a_cc4%(0, v_103c%), v_cc4, 0   ' d0=v_103c% d1=16 d5=0
L_0cce4:
      v_ff4% = v_ff4% + 1
    NEXT v_1040%
  NEXT v_103e%
  RETURN
L_0cd26:   ' GOSUB-Ziel
  IF NOT (0 < v_103e%) THEN GOTO L_0cd92
  v_f6e% = PEEK([a5+$2])
  CALL SUB_0390c()
L_0cd92:
  IF NOT (19 > v_103e%) THEN GOTO L_0cdfe
  v_f6e% = PEEK([a5+$2])
  CALL SUB_0390c()
L_0cdfe:
  IF NOT (1 < v_1040%) THEN GOTO L_0ce6a
  v_f6e% = PEEK([a5+$2])
  CALL SUB_0390c()
L_0ce6a:
  IF NOT (20 > v_1040%) THEN GOTO L_0ced6
  v_f6e% = PEEK([a5+$2])
  CALL SUB_0390c()
L_0ced6:
  RETURN
  IF NOT (MID$(a_7b0$(plantage%), 1, v_103e% * 20 + v_1040%) = CHR$(0)) THEN GOTO L_0d4ce
  v_1046% = 0
  v_f72% = 0
  v_f76% = 0
  v_f70% = -1
  GOSUB L_0cd26
  v_1048% = -1 < plantage_feld%(spieler%, plantage%, 2) AND (-1 < plantage_feld%(spieler%, plantage%, 1) AND -1 < plantage_feld%(spieler%, plantage%, 0))
  IF (0 = v_1048% OR 0 < v_f76%) = 0 THEN GOTO L_0d098
  v_104a! = (200 + v_f96% * 5) * tageslohn!
  IF NOT (0 < geld!(spieler%) - v_104a!) THEN GOTO L_0d072
  v_1046% = -1
  GOTO L_0d098
L_0d072:
  pfad$ = " Kein Geld! "
  GOSUB L_08ff8
L_0d098:
  IF NOT (0 = v_f76%) THEN GOTO L_0d166
  v_1048% = -1
  FOR i% = 0 TO 2   ' v_1e4%, v_1e6%
    IF (0 > plantage_feld%(spieler%, plantage%, i%) AND v_1048%) = 0 THEN GOTO L_0d148
    v_f76% = i% + v_f74%
    plantage_feld%(spieler%, plantage%, i%) = 0
    v_1048% = 0
L_0d148:
  NEXT i%
L_0d166:
  IF v_1046% = 0 THEN GOTO L_0d37e
  v_f6e% = v_f76% - v_f74%
  IF v_f72% = 0 THEN GOTO L_0d22e
  plantage_feld%(spieler%, plantage%, v_f6e%) = plantage_feld%(spieler%, plantage%, v_f6e%) + -((10000 > plantage_feld%(spieler%, plantage%, v_f6e%)) * 10000)
L_0d22e:
  IF plantage_feld%(spieler%, plantage%, v_f6e%) \ 1000 - plantage_feld%(spieler%, plantage%, v_f6e%) \ 1000 \ 10 * 10 = 0 THEN GOTO L_0d37e
  v_f7c% = plantage_feld%(spieler%, plantage%, v_f6e%) \ 1000 - plantage_feld%(spieler%, plantage%, v_f6e%) \ 1000 \ 10 * 10
  IF NOT (0 < a_936&(plantagenstadt%, v_f7c%, spieler%)) THEN GOTO L_0d352
  a_936&(plantagenstadt%, v_f7c%, spieler%) = a_936&(plantagenstadt%, v_f7c%, spieler%) - 1
  GOTO L_0d37e
L_0d352:
  pfad$ = " Kein Saatgut "
  GOSUB L_08ff8
  v_1046% = 0
L_0d37e:
  IF v_1046% = 0 THEN GOTO L_0d4ce
  MID_ASSIGN    ' d0=1 d1=v_103e% * 20 + v_1040% d5=1
  v_f96% = v_f96% + 1
  geld!(spieler%) = geld!(spieler%) - v_104a!
  LINE v_1040% * 16 + 288, v_103e% * 8 + 16, v_1040% * 16 + 303, v_103e% * 8 + 23, 0   ' d0=0 d1=23 d5=134
  plantage_feld%(spieler%, plantage%, v_f6e%) = plantage_feld%(spieler%, plantage%, v_f6e%) + 1
  GOSUB L_0e292
L_0d4ce:
  RETURN
  v_f78% = PEEK([a5+$2])
  IF (v_f78% <= v_f74% + 2 AND v_f74% <= v_f78%) = 0 THEN GOTO L_0da26
  v_ff4% = 0
  v_1038& = SADD(a_7b0$(plantage%)$)
  FOR i% = 0 TO 19   ' v_1ec%, v_1ee%
    FOR v_fc8% = 1 TO 20   ' v_1f4%, v_1f6%
      v_1044% = PEEK(v_1038& + v_ff4%)
      IF NOT (v_f78% = v_1044%) THEN GOTO L_0d668
      MID_ASSIGN    ' d0=1 d1=v_ff4% + 1 d5=1
      PUT v_fc8% * 16 + 288, i% * 8 + 16, a_cc4%(0, 5), v_cc4, 0   ' d0=i% * 8 + 16 d1=16 d5=0
L_0d668:
      v_ff4% = v_ff4% + 1
    NEXT v_fc8%
  NEXT i%
  CALL SUB_00594(spieler%, plantage%, v_f78% - v_f74%)
  v_1042! = CINT(d0?)
  v_f96% = v_f96% - v_1042!
  v_f62! = v_1042! * v_104a! * 0.7
  geld!(spieler%) = geld!(spieler%) + v_f62!
  CALL SUB_20d4e(118, 148, 257, 180, 1)
  CALL TextAn(20, 17, "Verkaufserlös:")
  CALL SUB_21808(v_f62, 12, 2)
  CALL TextAn(21, 16, v_59c$ + v_590$)
  CALL TextAn(22, 20, ">Click<")
  CALL SUB_00542(spieler%, plantage%, v_f78% - v_f74%)
  v_f6e% = CINT(d0?)
  a_936&(plantagenstadt%, v_f6e%, spieler%) = CINT(a_936&(plantagenstadt%, v_f6e%, spieler%) + v_1042! * 0.7)
  plantage_feld%(spieler%, plantage%, v_f78% - v_f74%) = -1
  v_104a! = (200 + v_f96% * 5) * tageslohn!
  GOSUB L_0e292
  CALL SUB_223b2()
L_0d9c2:
  FN_MOUSE 0 = 0   ' d0=0
  IF (0 = MOUSE(0) AND 0 = 0) = 0 THEN GOTO L_0d9f8
  GOTO L_0d9c2
L_0d9f8:
  LINE 118, 148, 257, 180, 0   ' d0=0 d5=454
L_0da26:
  RETURN
  v_1036% = antwort%
  LINE 306, 179, 621, 197, 14   ' d0=14 d5=454
  CALL SETAPEN&(13)
  CALL TextAn(24, 56, "ENDE")
  IF NOT (1 = antwort%) THEN GOTO L_0db3a
  v_fa4% = 4
  v_faa% = 15
  v_fae% = 20
  v_fb2% = 8
  v_fa6% = 1
  v_fd6% = 0
  CALL SUB_04ae2()
L_0db3a:
  IF NOT (5 > antwort%) THEN GOTO L_0de8c
  v_104e% = 0
  v_1040% = 10
  v_103e% = 10
  v_100a% = 0
  v_f9a% = 0
  v_fbe% = 0
  PUT v_1040% * 16 + 288, v_103e% * 8 + 16, a_cc4%(0, 14), v_cc4, 4   ' d0=v_103e% * 8 + 16 d1=16 d5=0
  CALL SUB_223b2()
L_0dbcc:
  IF NOT (0 = v_104e%) THEN GOTO L_0de80
  v_fb8% = 0
  GOSUB L_0e036
  IF (v_100a% OR v_f9a%) = 0 THEN GOTO L_0dd72
  IF NOT (19 < v_103e% + v_f9a%) THEN GOTO L_0dc6e
  PUT v_1040% * 16 + 288, v_103e% * 8 + 16, a_cc4%(0, 14), v_cc4, 4   ' d0=v_103e% * 8 + 16 d1=16 d5=0
  v_104e% = 1
  v_f9a% = 0
  v_100a% = 0
L_0dc6e:
  IF (1 > v_1040% + v_100a% OR 20 < v_1040% + v_100a%) = 0 THEN GOTO L_0dca4
  v_100a% = 0
L_0dca4:
  IF NOT (0 > v_103e% + v_f9a%) THEN GOTO L_0dcc2
  v_f9a% = 0
L_0dcc2:
  PUT v_1040% * 16 + 288, v_103e% * 8 + 16, a_cc4%(0, 14), v_cc4, 4   ' d0=v_103e% * 8 + 16 d1=16 d5=0
  v_1040% = v_1040% + v_100a%
  v_103e% = v_103e% + v_f9a%
  PUT v_1040% * 16 + 288, v_103e% * 8 + 16, a_cc4%(0, 14), v_cc4, 4   ' d0=v_103e% * 8 + 16 d1=16 d5=0
  v_100a% = 0
  v_f9a% = 0
L_0dd72:
  IF (13 = v_fc0% OR 0 <> v_fbe%) = 0 THEN GOTO L_0de7c
  PUT v_1040% * 16 + 288, v_103e% * 8 + 16, a_cc4%(0, 14), v_cc4, 4   ' d0=v_103e% * 8 + 16 d1=16 d5=0
  CALL SUB_223b2()
  IF v_103e% * 8 + 16 >= 0 THEN GOTO L_0de0c
  ERROR 5
L_0de0c:
  IF flags_eq? THEN GOTO L_0de32
  IF d0? > 12 THEN GOTO L_0de32
  ' asm: jmp      (a1)
  ' asm: dc.w     $ffff
  ' asm: roxl.w   d2, d6
  ' asm: dc.w     $ffff
  ' asm: dc.w     $f0ae
  ' asm: dc.w     $ffff
  ' asm: dc.w     $f6a2
L_0de32:
  PUT v_1040% * 16 + 288, v_103e% * 8 + 16, a_cc4%(0, 14), v_cc4, 4   ' d0=v_103e% * 8 + 16 d1=16 d5=0
L_0de7c:
  GOTO L_0dbcc
L_0de80:
  GOSUB L_0c0a6
  GOSUB L_0e292
  v_104e% = 0
L_0de8c:
  CALL Loeschen(15, 20, 8, 5)
  antwort% = 0
  CALL SETAPEN!(0)
  CALL RECTFILL(306, 179, 621, 197)
  CALL SETAPEN&(10)
  CALL TextAn(24, 56, "ENDE")
  RETURN
L_0e036:   ' GOSUB-Ziel
  CALL SUB_211fc()
  IF (16 < v_fbc% AND (623 > v_fba% AND 304 < v_fba%)) = 0 THEN GOTO L_0e10a
  v_100a% = (v_1040% < v_fba% \ 16 - 18) + (v_1040% > v_fba% \ 16 - 18)
  v_f9a% = (v_103e% < v_fbc% \ 8 - 2) + (v_103e% > v_fbc% \ 8 - 2)
L_0e10a:
  IF NOT (0 <> v_fbe%) THEN GOTO L_0e122
  GOTO L_0e13e
L_0e122:
  IF NOT (13 = v_fc0%) THEN GOTO L_0e13a
  GOTO L_0e13e
L_0e13a:
  GOSUB L_0e140
L_0e13e:
  RETURN

SUB_0e140:
  IF NOT (0 < v_fc0%) THEN GOTO L_0e1ba
  v_100a% = (30 = v_fc0%) + (v_100a% + (31 = v_fc0%))
  v_f9a% = (28 = v_fc0%) + ((29 = v_fc0%) + v_f9a%)
  v_fc0% = 0
L_0e1ba:
  IF (8 = v_fc2% OR (4 = v_fc2% OR (2 = v_fc2% OR 1 = v_fc2%))) = 0 THEN GOTO L_0e290
  v_100a% = (8 = v_fc2%) + (v_100a% + (4 = v_fc2%))
  v_f9a% = (2 = v_fc2%) + (v_f9a% + (1 = v_fc2%))
  v_fc2% = 0
  CALL SUB_2247a(120)
L_0e290:
  RETURN
L_0e292:   ' GOSUB-Ziel
  CALL SETAPEN&(13)
  FOR i% = 0 TO 2   ' v_1fc%, v_1fe%
    CALL TextAn(i% + 4, 14, "              ")
    v_f6e% = plantage_feld%(spieler%, plantage%, i%) * (0 < plantage_feld%(spieler%, plantage%, i%))
    v_fd2! = v_f6e% MOD 1000
    CALL SUB_21808(v_fd2, 4, 0)
    CALL TextAn(i% + 4, 14, v_59c$ + " ha , " + a_a54$(v_f6e% \ 1000 - v_f6e% \ 1000 \ 10 * 10) + "  ")
  NEXT i%
  FOR i% = 0 TO 3   ' v_204%, v_206%
    v_fd2! = a_936&(plantagenstadt%, i% + 1, spieler%)
    CALL SUB_21808(v_fd2, 7, 0)
    CALL TextAn(i% + 12, 14, v_59c$ + " cwt")
  NEXT i%
  GOSUB L_10f76
  IF v_f90! = 0 THEN GOTO L_0e668
  v_fd2! = arbeiter%(spieler%, plantage%) / v_f90!
  CALL SUB_21808(v_fd2, 7, 2)
  CALL TextAn(9, 14, v_59c)
L_0e668:
  v_104a! = (200 + v_f96% * 5) * tageslohn!
  CALL SUB_21808(v_104a, 7, 2)
  CALL TextAn(10, 14, v_59c$ + " " + v_590$)
  CALL SUB_21808(geld!(spieler%), 11, 2)
  CALL TextAn(18, 1, v_59c$ + v_590$)
  RETURN
  CLS
  zeile$ = "Plantage"
  GOSUB L_0fd24
  CALL SETAPEN&(13)
  v_f74% = (spieler% + 1) * 10 + 40
  FOR i% = 1 TO 3   ' v_20c%, v_20e%
    CALL TextAn(i% + 3, 1, "Plantage" + STR$(i%) + ":")
  NEXT i%
  FOR i% = 0 TO 3   ' v_214%, v_216%
    PUT 1, (i% + 11) * 16 \ 2, a_cc4%(0, i% + 1), v_cc4, 0   ' d0=i% + 1 d1=1 d5=0
    CALL TextAn(i% + 12, 5, a_a54$(i% + 1))
  NEXT i%
  CALL TextAn(10, 1, "Landpreis:")
  CALL TextAn(17, 1, "Vermögen:")
  v_fd2! = arbeiter%(spieler%, plantage%)
  CALL SUB_21808(v_fd2, 7, 0)
  CALL TextAn(8, 1, "Arbeiter: " + v_59c$)
  CALL TextAn(9, 1, "pro ha  : ")
  GOSUB L_0c97a
  GOSUB L_0e292
L_0eb34:
  IF NOT (5 > antwort%) THEN GOTO L_0ebb2
  v_fa4% = 3
  v_faa% = 2
  v_fae% = 20
  v_fb2% = 11
  v_fa6% = 1
  v_fd6% = 0
  CALL SUB_04ae2()
  IF flags_ge? THEN GOTO L_0eb86
  ERROR 5
L_0eb86:
  IF flags_eq? THEN GOTO L_0ebb0
  IF d0? > 16 THEN GOTO L_0ebb0
  ' asm: jmp      (a1)
  ' asm: dc.w     $ffff
  ' asm: dc.w     $ffff
  ' asm: dc.w     $ffff
  ' asm: dc.w     $ffff
  ' asm: dc.w     $dbbc
L_0ebb0:
  GOTO L_0eb34
L_0ebb2:
  CALL SETAPEN&(9)
  RETURN
  v_100a% = 11
  v_f9a% = 18
  GOSUB L_10550
  IF NOT (0 <= arbeiter%(4, plantage%) - v_1010!) THEN GOTO L_0ed10
  arbeiter%(spieler%, plantage%) = CINT(arbeiter%(spieler%, plantage%) + v_1010!)
  arbeiter%(4, plantage%) = CINT(arbeiter%(4, plantage%) - v_1010!)
  v_1050% = spieler%
  GOSUB L_0f748
  GOTO L_0ed3a
L_0ed10:
  pfad$ = " Nicht Möglich! "
  GOSUB L_08ff8
L_0ed3a:
  GOSUB L_0f4bc
  RETURN
  v_100a% = 11
  v_f9a% = 18
  GOSUB L_10550
  IF NOT (0 <= arbeiter%(spieler%, plantage%) - v_1010!) THEN GOTO L_0efa6
  v_f62! = v_1010! * 30
  geld!(spieler%) = geld!(spieler%) - v_f62!
  CALL TextAn(16, 20, "             ")
  CALL TextAn(16, 20, "Abfindung:")
  CALL SUB_21808(v_f62, 9, 2)
  CALL TextAn(17, 20, v_59c$ + v_590$)
  arbeiter%(4, plantage%) = CINT(arbeiter%(4, plantage%) + v_1010!)
  arbeiter%(spieler%, plantage%) = CINT(arbeiter%(spieler%, plantage%) - v_1010!)
  v_1050% = spieler%
  GOSUB L_0f748
  GOTO L_0efd0
L_0efa6:
  pfad$ = " Nicht Möglich! "
  GOSUB L_08ff8
L_0efd0:
  GOSUB L_0f4bc
  RETURN
  v_100a% = 11
  v_f9a% = 18
  GOSUB L_10550
  IF NOT (10 < v_1010!) THEN GOTO L_0f010
  v_1010! = 10
L_0f010:
  lohn%(spieler%, plantage%) = CINT((0 = v_1010!) + v_1010!)
  GOSUB L_0f4bc
  RETURN
  v_fc8% = 0
  FOR i% = 0 TO spieler_anzahl% - 1   ' v_21c%, v_21e%
    IF NOT (spieler% <> i%) THEN GOTO L_0f0d8
    text$(v_fc8% + 74) = spieler_name$(i%)
    v_fc8% = v_fc8% + 1
L_0f0d8:
  NEXT i%
  a_77c%(16) = a_77c%(15) + spieler_anzahl% - 1
  v_fa4% = 15
  v_faa% = 14
  v_fae% = 19
  v_fb2% = 8
  v_fa6% = 1
  v_fd6% = 0
  CALL SUB_04ae2()
  IF NOT (spieler_anzahl% > antwort%) THEN GOTO L_0f4ba
  v_100a% = 21
  v_f9a% = 18
  GOSUB L_10550
  v_1052% = antwort% + (spieler% >= antwort%)
  IF NOT (v_1010! < arbeiter%(v_1052%, plantage%)) THEN GOTO L_0f424
  arbeiter%(v_1052%, plantage%) = CINT(arbeiter%(v_1052%, plantage%) - v_1010!)
  v_f62! = v_1010! * 30 * lohn%(v_1052%, plantage%)
  geld!(spieler%) = geld!(spieler%) - v_f62!
  arbeiter%(spieler%, plantage%) = CINT(arbeiter%(spieler%, plantage%) + v_1010!)
  CALL TextAn(16, 20, "             ")
  CALL TextAn(16, 20, "Abwerbesumme:")
  CALL SUB_21808(v_f62, 9, 2)
  CALL TextAn(17, 20, v_59c$ + v_590$)
  GOTO L_0f44e
L_0f424:
  pfad$ = " Nicht Möglich! "
  GOSUB L_08ff8
L_0f44e:
  CALL Loeschen(22, 19, 10, 6)
  GOSUB L_0f4bc
  v_1050% = spieler%
  GOSUB L_0f748
  v_1050% = antwort% + (spieler% >= antwort%)
  GOSUB L_0f748
L_0f4ba:
  RETURN
L_0f4bc:   ' GOSUB-Ziel
  CALL SETAPEN&(9)
  i% = 0
  v_fd2! = arbeiter%(spieler%, plantage%)
  CALL SUB_21808(v_fd2, 4, 0)
  CALL TextAn(11, 2, "Arbeiter:" + v_59c$)
  IF v_f90! = 0 THEN GOTO L_0f682
  CALL SUB_21808(arbeiter%(spieler%, plantage%) / v_f90!, 5, 2)
  CALL TextAn(12, 2, "pro ha: " + v_59c$)
L_0f682:
  v_fd2! = lohn%(spieler%, plantage%)
  CALL SUB_21808(v_fd2, 4, 0)
  CALL TextAn(14, 2, "Tageslohn :" + v_59c$ + v_590$)
  v_1050% = 4
  GOSUB L_0f748
  RETURN
L_0f748:   ' GOSUB-Ziel
  v_f9a% = (1 < v_1050%) * 128 + 144
  v_fd2! = arbeiter%(v_1050%, plantage%)
  CALL SUB_21808(v_fd2, 3, 0)
  IF NOT (4 = v_1050%) THEN GOTO L_0f876
  v_f9a% = 48
  zeile$ = "Arbeitsmarkt"
  v_101c% = 20
  v_f6e% = 1
  CALL TextAn(v_f9a% \ 16, 46, zeile$ + ": " + v_59c$)
  GOTO L_0f936
L_0f876:
  zeile$ = spieler_name$(v_1050%)
  v_101c% = 10
  v_f6e% = (v_1050% MOD 2) * 12
  CALL TextAn(v_f9a% \ 16, (v_1050% MOD 2) * 24 + 35, zeile$ + ": " + v_59c$)
L_0f936:
  FOR i% = 0 TO 59   ' v_224%, v_226%
    v_fc8% = 0
    v_fc8% = i% \ v_101c% * 16
    v_1054% = (i% MOD v_101c% + (v_f6e% + 17)) * 16
    v_1056% = (v_f9a% + v_fc8%) \ 2
    IF NOT (0 < arbeiter%(v_1050%, plantage%) \ 10 - i%) THEN GOTO L_0fa1c
    PUT v_1054%, v_1056%, a_cc4%(0, 17), v_cc4, 0   ' d0=v_1056% d5=0
    GOTO L_0fa52
L_0fa1c:
    PUT v_1054%, v_1056%, a_cc4%(0, 15), v_cc4, 0   ' d0=v_1056% d5=0
L_0fa52:
  NEXT i%
  RETURN
  CLS
  zeile$ = "Arbeiter"
  GOSUB L_0fd24
  GOSUB L_1000a
  GOSUB L_10f76
  FOR v_1050% = 0 TO spieler_anzahl% - 1   ' v_22c%, v_22e%
    GOSUB L_0f748
  NEXT v_1050%
  CALL SUB_20d4e(282, 13, 614, 51, 1)
  CALL TextAn(9, 2, "Plantagenland:" + STR$(v_f90!) + " ha")
  CALL TextAn(16, 2, "Vermögen:")
  CALL SUB_21808(geld!(spieler%), 11, 2)
  CALL TextAn(17, 2, v_59c$ + v_590$)
  GOSUB L_0f4bc
  antwort% = 0
L_0fc6e:
  IF NOT (5 > antwort%) THEN GOTO L_0fd22
  v_fa4% = 8
  v_faa% = 2
  v_fae% = 19
  v_fb2% = 10
  v_fa6% = 1
  v_fd6% = 0
  CALL SUB_04ae2()
  IF flags_ge? THEN GOTO L_0fcc0
  ERROR 5
L_0fcc0:
  IF flags_eq? THEN GOTO L_0fcea
  IF d0? > 16 THEN GOTO L_0fcea
  ' asm: jmp      (a1)
  ' asm: dc.w     $ffff
  ' asm: lsl.b    d7, d4
  ' asm: dc.w     $ffff
  ' asm: dc.w     $f062
  ' asm: dc.w     $ffff
  ' asm: dc.w     $f2f4
  ' asm: dc.w     $ffff
  ' asm: dc.w     $f374
L_0fcea:
  CALL Loeschen(14, 19, 11, 6)
  GOTO L_0fc6e
L_0fd22:
  RETURN

SUB_0fd24:
  LINE 0, 0, 20, 9, 13   ' d0=13 d5=454
  LINE 611, 0, 631, 9, 13   ' d0=13 d5=454
  LINE 22, 0, 609, 9, 5   ' d0=5 d5=454
  zeile$ = zeile$ + " in " + text$(stadt%)
  CALL SETDRMD&(0)
  CALL SETAPEN&(0)
  v_f6e% = PEEK(a5) * 4 + 4
  CALL SUB_22298(320 - v_f6e%, 8, zeile)
  CALL SETAPEN&(13)
  CALL SUB_22298(320 - v_f6e%, 7, zeile)
  CALL SETAPEN&(9)
  CALL SETDRMD&(1)
  RETURN

SUB_1000a:
  CALL SUB_20418(tag)
  PUT 0, 11, [a1+$4], v_dfc, 4   ' d0=11 d5=0
  CALL SETAPEN&(1)
  CALL SETBPEN&(8)
  zeile$ = STR$(v_fe8%) + "."
  CALL SUB_22298(16, 34, zeile)
  zeile$ = monatsname$(v_fec%)
  CALL SUB_22298(16, 42, zeile)
  CALL SETBPEN&(6)
  zeile$ = RIGHT$(STR$(jahr%), 4)
  CALL SUB_22298(16, 56, zeile)
  CALL SETBPEN&(0)
  CALL SETAPEN&(9)
  RETURN

SUB_102cc:
  CALL SETAPEN&(0)
  CALL SETBPEN&(13)
  LINE 299, 187, 340, 195, 13   ' d0=13 d5=198
  CALL SUB_22298(300, 194, "CLICK")
  CALL SETAPEN&(9)
  CALL SETBPEN&(0)
  CALL SUB_223b2()
L_104ac:
  FN_MOUSE 0 = 0   ' d0=0
  FN_STRIG 0 = MOUSE(0) AND 0 = 0   ' d0=2 d1=0
  IF (0 = STRIG(2) AND (0 = MOUSE(0) AND 0 = 0)) = 0 THEN GOTO L_10504
  v_1058! = RND
  GOTO L_104ac
L_10504:
  CALL SUB_223b2()
  LINE 299, 187, 340, 195, 0   ' d0=0 d5=454
  RETURN

SUB_10550:
  v_fc0% = 0
  CALL SETBPEN&(1)
  CALL SETAPEN&(13)
  v_fb0% = v_100a% * 8 + 29
  v_105c% = v_fb0% + 94
  v_fb4% = v_f9a% * 8
  v_105e% = v_fb4% + 64
  v_1060% = v_100a%
  v_1062% = v_f9a%
  v_1040% = 1
  v_103e% = 1
  v_1064& = 0
  LINE v_fb0% - 10, v_fb4% - 2, v_105c% - 20, v_105e% - 22, 1   ' d0=1 d1=22 d5=454
  CALL SUB_20d4e(v_fb0% - 14, v_fb4% - 4, v_105c% - 14, v_105e% - 20, 1)
  FOR i% = 0 TO 3   ' v_234%, v_236%
    FOR v_fc8% = 0 TO 2   ' v_23c%, v_23e%
      v_f9a% = (v_1062% + i%) * 8
      v_100a% = v_fc8% * 26 + (v_1060% + 3) * 8 - 2
      v_f78% = -(i% * 3) + 9 + v_fc8%
      PUT v_100a%, v_f9a%, a_e16%(0, v_f78%), v_e16, 0   ' d0=v_f78% d1=v_fc8% d5=0
    NEXT v_fc8%
  NEXT i%
  v_f78% = 1
  v_5b4 = 0
  v_fb6% = 0
  v_1068% = 0
  CALL SUB_223b2()
L_10804:
  IF NOT (0 = v_1068%) THEN GOTO L_10dd0
  v_106a% = 0
  v_106c% = 0
  CALL SUB_211fc()
  IF (v_fbe% = -2 OR 13 = v_fc0%) = 0 THEN GOTO L_10876
  v_1040% = 3
  v_103e% = 4
  v_106c% = 1
  GOTO L_10aa6
L_10876:
  IF v_fc0% = 0 THEN GOTO L_10a12
  IF (59 > v_fc0% AND 47 < v_fc0%) = 0 THEN GOTO L_10908
  v_106c% = 1
  IF NOT (48 = v_fc0%) THEN GOTO L_108d2
  v_1040% = 1
  v_103e% = 4
  GOTO L_10908
L_108d2:
  v_1040% = v_fc0% - 49 - (v_fc0% - 49) \ 3 * 3 + 1
  v_103e% = -((v_fc0% - 49) \ 3) + 3
L_10908:
  IF (99 = v_fc0% OR 67 = v_fc0%) = 0 THEN GOTO L_1094a
  v_1040% = 2
  v_103e% = 4
  v_106c% = 1
  v_5b4 = 0
L_1094a:
  IF (8 = v_fc0% AND PEEK(a5)) = 0 THEN GOTO L_10a0a
  v_5b4$ = LEFT$(?, PEEK(a5) - 1)
  CALL SUB_22298((v_1060% + 4) * 8, (v_1062% + 5) * 8, v_5b4$ + " ")
L_10a0a:
  v_fc0% = 0
  GOTO L_10aa6
L_10a12:
  IF (v_fbc% < v_105e% - 32 AND (v_fb4% < v_fbc% AND (v_fba% < v_105c% - 16 AND v_fb0% < v_fba%))) = 0 THEN GOTO L_10aa6
  v_1040% = (v_fba% - v_fb0%) \ 26 + 1
  v_103e% = (v_fbc% - v_fb4% - 1) \ 8 + 1
  v_106a% = 1
L_10aa6:
  v_f78% = -((v_103e% - 1) * 3) + 9 + v_1040%
  IF (1 = v_106a% AND 0 <> v_fbe% OR 1 = v_106c%) = 0 THEN GOTO L_10b58
  PUT v_1040% * 26 + v_1060% * 8 - 2, (v_103e% + v_1062% - 1) * 8, a_e16%(0, 12), v_e16, 4   ' d0=(v_103e% + v_1062% - 1) * 8 d1=8 d5=0
  v_106a% = 2
L_10b58:
  IF (2 = v_106a% AND 0 = v_1068%) = 0 THEN GOTO L_10dc6
  IF (6 > PEEK(a5) AND 3 < v_f78%) = 0 THEN GOTO L_10c2a
  v_5b4$ = v_5b4$ + RIGHT$(STR$(v_f78% - 3 - (v_f78% - 3) \ 10 * 10), 1)
  CALL SUB_22298((v_1060% + 4) * 8, (v_1062% + 5) * 8, v_5b4)
L_10c2a:
  IF (6 > PEEK(a5) AND 1 = v_f78%) = 0 THEN GOTO L_10cc4
  v_5b4$ = v_5b4$ + "0"
  CALL SUB_22298((v_1060% + 4) * 8, (v_1062% + 5) * 8, v_5b4)
L_10cc4:
  IF NOT (2 = v_f78%) THEN GOTO L_10d3c
  v_5b4 = 0
  CALL SUB_22298((v_1060% + 4) * 8, (v_1062% + 5) * 8, "      ")
L_10d3c:
  IF NOT (3 = v_f78%) THEN GOTO L_10d56
  v_1068% = -1
L_10d56:
  CALL SUB_223b2()
  PUT v_1040% * 26 + v_1060% * 8 - 2, (v_103e% + v_1062% - 1) * 8, a_e16%(0, 12), v_e16, 4   ' d0=(v_103e% + v_1062% - 1) * 8 d1=8 d5=0
L_10dc6:
  v_fb6% = -1
  GOTO L_10804
L_10dd0:
  v_1010! = VAL(v_5b4$)
  v_5b4 = 0
  CALL SETAPEN!(0)
  CALL RECTFILL(v_fb0% - 15, v_fb4% - 4, v_105c% - 10, v_105e% - 20)
  CALL SETAPEN&(9)
  CALL SETBPEN&(0)
  RETURN

SUB_10f76:
  v_f90! = 0
  FOR i% = 0 TO 2   ' v_244%, v_246%
    CALL SUB_00542(spieler%, plantage%, i%)
    a_7e4%(i%) = CINT(d0?)
    CALL SUB_00594(spieler%, plantage%, i%)
    v_f90! = CINT(v_f90! + d0?)
  NEXT i%
  RETURN
L_1104e:   ' GOSUB-Ziel
  FOR i% = 0 TO 3   ' v_24c%, v_24e%
    FOR v_f9a% = 1 TO 13   ' v_254%, v_256%
      kursverlauf!(i%, v_f9a% - 1) = kursverlauf!(i%, v_f9a%)
    NEXT v_f9a%
  NEXT i%
  FOR v_f9a% = 1 TO 13   ' v_25c%, v_25e%
    dollarverlauf!(v_f9a% - 1) = dollarverlauf!(v_f9a%)
  NEXT v_f9a%
  RETURN

SUB_1117a:
  IF NOT (tag% > a_a3a%(0)) THEN GOTO L_114f8
  GOSUB L_1258c
  FOR i% = 1 TO 5   ' v_264%, v_266%
    CALL SUB_21be8(5, i)
    IF NOT (79 < v_fca%) THEN GOTO L_1124c
    a_ad6$(4) = a_ad6$(4) + CHR$(v_fca%)
L_1124c:
  NEXT i%
  FOR i% = 1 TO 2   ' v_26c%, v_26e%
    a_a3a%(i% - 1) = a_a3a%(i%)
    a_ad6$(i% + 4) = a_ad6$(i% + 5)
    a_a3a%(i% + 2) = a_a3a%(i% + 3)
  NEXT i%
  a_a3a%(2) = CINT(INT(RND * 2.4375) + a_a3a%(1) + 2.625)
  a_a3a%(5) = CINT(INT(RND * 2.375))
  a_a3a%(5) = (5 = a_a3a%(5)) * 10 + a_a3a%(5)
  a_8ce&(4) = a_a3a%(0)
  CALL SUB_1f9e4()
  MID_ASSIGN    ' d0=1 d1=5 d5=1
  GOTO L_1117a
L_114f8:
  RETURN

SUB_114fa:
  v_106e! = (RND / (v_1072% * 1036831949) - 1.45) * tageslohn!
  tageslohn! = tageslohn! + v_106e!
  POKEL pop?, CINT(-kurs!(4) * tageslohn! * 10)
  FOR i% = 0 TO 3   ' v_274%, v_276%
    v_f92! = (RND / 2.5625 - 1.325) * (v_f90! / 5 + kurs!(i%)) + v_f90! * 1045220557
    kurs!(i%) = kurs!(i%) + v_f92!
    IF NOT (5 > kurs!(i%) * tageslohn!) THEN GOTO L_11732
    kurs!(i%) = 5 / tageslohn!
L_11732:
    POKEL pop?, CINT(-kurs!(i%) * tageslohn! / 20)
    v_f90! = 0
  NEXT i%
  FOR i% = 0 TO 3   ' v_27c%, v_27e%
    v_f92! = (RND / 2.3125 - 1.45) * a_a06!(i% + 1) / 2.5625
    a_a06!(i% + 1) = a_a06!(i% + 1) + v_f92!
  NEXT i%
  GOSUB L_1104e
  RETURN

SUB_118a6:
  v_106e! = (RND / (v_1072% * 1036831949) - 1.45) * tageslohn!
  tageslohn! = tageslohn! + v_106e!
  CALL SUB_1bc30()
  CALL SUB_035f0()
  zeile$ = "Monatsbericht " + monatsname$(monat% + 13 - (monat% + 13) \ 12 * 12)
  CALL SUB_21a30(19)
  CALL SUB_21808(v_106e! * 100, 6, 2)
  zeile$ = "Inflation: " + v_59c$ + " %"
  CALL Zentriert(20)
  CALL SUB_21808(zinssatz, 6, 2)
  zeile$ = "Zinssatz : " + v_59c$ + " %"
  CALL Zentriert(21)
  CALL SUB_21808(kurs!(4) * tageslohn!, 6, 2)
  zeile$ = "Dollar   : " + v_59c$ + v_590$
  CALL Zentriert(22)
  CALL SUB_21af4(24)
  CALL SUB_035f0()
  dollarverlauf!(13) = CINT(-kurs!(4) * tageslohn! * 10)
  v_f60% = CINT(INT(RND * 2.65625) + 2.25)
  zeile$ = "Monatsbericht " + monatsname$(monat% + 13 - (monat% + 13) \ 12 * 12)
  CALL Zentriert(19)
  FOR i% = 0 TO 3   ' v_284%, v_286%
    v_100a% = i% * 3
    FOR v_1074% = 0 TO 2   ' v_28c%, v_28e%
      FOR v_1076% = 0 TO spieler_anzahl% - 1   ' v_294%, v_296%
        FOR v_ff4% = 0 TO 2   ' v_29c%, v_29e%
          v_f90! = plantage_feld%(v_1076%, v_1074% + v_100a%, v_ff4%) MOD 1000 + v_f90!
        NEXT v_ff4%
      NEXT v_1076%
    NEXT v_1074%
    v_f92! = (RND / 2.5625 - 1.325) * (v_f90! / 5 + kurs!(i%)) + v_f90! * 1045220557
    kurs!(i%) = kurs!(i%) + v_f92!
    IF NOT (5 > kurs!(i%) * tageslohn!) THEN GOTO L_11f10
    kurs!(i%) = 5 / tageslohn!
L_11f10:
    kursverlauf!(i%, 13) = CINT(-kurs!(i%) * tageslohn!) \ CINT(20)
    v_f90! = 0
    CALL SUB_21808(kurs!(i%) * tageslohn!, 10, 2)
    v_5ba$ = v_59c$
    ' asm: bclr.b   #$1f, d0
    CALL SUB_21808(kurs!(i%) * v_106e! + v_f92!, 6, 2)
    IF NOT (0 > kurs!(i%) * v_106e! + v_f92!) THEN GOTO L_120a4
    v_59c$ = "-" + v_59c$
    GOTO L_120c8
L_120a4:
    v_59c$ = "+" + v_59c$
L_120c8:
    zeile$ = text$(i% + 44) + v_5ba$ + " M   " + v_59c$ + v_590$
    CALL Zentriert(i% + 20)
  NEXT i%
  CALL SUB_21af4(24)
  CALL SUB_035f0()
  zeile$ = "Monatsbericht " + monatsname$(monat% + 13 - (monat% + 13) \ 12 * 12)
  CALL Zentriert(19)
  FOR i% = 0 TO 3   ' v_2a4%, v_2a6%
    v_f92! = (RND / 2.3125 - 1.45) * a_a06!(i% + 1) / 2.5625
    a_a06!(i% + 1) = a_a06!(i% + 1) + v_f92!
    CALL SUB_21808(a_a06!(i% + 1) * tageslohn!, 10, 2)
    v_5ba$ = v_59c$
    ' asm: bclr.b   #$1f, d0
    CALL SUB_21808(a_a06!(i% + 1) * v_106e! + v_f92!, 6, 2)
    IF NOT (0 > a_a06!(i% + 1) * v_106e! + v_f92!) THEN GOTO L_12426
    v_59c$ = "-" + v_59c$
    GOTO L_1244a
L_12426:
    v_59c$ = "+" + v_59c$
L_1244a:
    zeile$ = text$(i% + 35) + v_5ba$ + " M   " + v_59c$ + v_590$
    CALL Zentriert(i% + 20)
  NEXT i%
  GOSUB L_1104e
  IF NOT (0 = monat% MOD 6) THEN GOTO L_12560
  zinssatz! = tageslohn! + 5 + (RND / 2.3125 - 1.45)
L_12560:
  CALL SUB_21af4(24)
  CALL SUB_035f0()
  RETURN
L_1258c:   ' GOSUB-Ziel
  FOR i% = 1 TO 4   ' v_2ac%, v_2ae%
    CALL SUB_21be8(5, i)
    IF NOT (79 < v_fca%) THEN GOTO L_12842
    bild_wert&(v_fcc%) = CINT(bild_wert&(v_fcc%) + INT(RND * 2.53125) + (119 < v_fca%) * 10)
    zeile$ = a_abc$(v_fcc%) + " verkauft fÜr " + STR$(bild_wert&(v_fcc%) * 1000) + v_590$
    CALL SUB_21a30(22)
    geld!(i% - 1) = geld!(i% - 1) + bild_wert&(v_fcc%) * 1000
    CALL SUB_21af4(24)
    CALL SUB_035f0()
    MID_ASSIGN    ' d0=1 d1=i% d5=1
    a_ad6$(4) = a_ad6$(4) + CHR$(v_fca%)
L_12842:
  NEXT i%
  RETURN
L_12862:   ' GOSUB-Ziel
  CALL Loeschen(2, 2, 20, 39)
  CALL Loeschen(57, 2, 24, 39)
  CALL TextAn(1, 2, "Plantagen:")
  LINE 8, 8, 88, 8, 0   ' d0=0 d5=6
  v_1078% = 3
  FOR i% = 0 TO 11   ' v_2b4%, v_2b6%
    v_f6e% = 0
    v_ff4% = a_8ce&(v_fa0% + 10)
    FOR v_fc8% = 0 TO 2   ' v_2bc%, v_2be%
      CALL SUB_00542(v_ffc%, i%, v_fc8%)
      IF NOT (v_ff4% = d0?) THEN GOTO L_12a28
      CALL SUB_00594(v_ffc%, i%, v_fc8%)
      v_f6e% = CINT(v_f6e% + d0?)
L_12a28:
    NEXT v_fc8%
    IF NOT (0 < v_f6e%) THEN GOTO L_12b3a
    v_1078% = v_1078% + 2
    CALL TextAn(v_1078% - 1, 1, text$(i% + 5 + (10 <= i%)))
    CALL TextAn(v_1078, 1, STR$(v_f6e%) + " ha " + text$(v_ff4% + 34))
L_12b3a:
  NEXT i%
  CALL TextAn(1, 58, "Lager:")
  LINE 456, 8, 504, 8, 0   ' d0=0 d5=6
  v_1078% = 3
  FOR i% = 0 TO 13   ' v_2c4%, v_2c6%
    IF NOT (0 < a_936&(i%, v_ff4%, v_ffc%)) THEN GOTO L_12d0e
    v_1078% = v_1078% + 2
    CALL TextAn(v_1078% - 1, 58, text$(i% + 4))
    CALL TextAn(v_1078, 58, STR$(a_936&(i%, v_ff4%, v_ffc%)) + " cwt " + text$(v_ff4% + 34))
L_12d0e:
  NEXT i%
  RETURN
  zeile$ = "Termingeschäft " + text$(a_8ce&(v_ff0% + 10) + 34)
  CALL SUB_21a30(19)
  FOR i% = 0 TO spieler_anzahl% - 1   ' v_2cc%, v_2ce%
    v_107a! = 0
    IF NOT (v_ff0% = a_8e8%(i%, v_ff0%)) THEN GOTO L_13162
    v_107e& = a_936&(v_ff0% * 11, a_8ce&(v_ff0% + 10), i%)
    v_1082& = a_8e8%(i% + 4, v_ff0%)
    zeile$ = spieler_name$(i%)
    v_1086! = a_8ce&(v_ff0% + 12) * v_1082&
    IF NOT (v_1082& <= v_107e&) THEN GOTO L_13032
    IF NOT (0 < v_107e&) THEN GOTO L_1302e
    CALL SUB_21808(v_1086, 8, 0)
    zeile$ = zeile$ + " Erlös" + v_59c$ + " M"
    CALL SUB_21a30(i% + 20)
    v_107a! = 1
    a_936&(v_ff0% * 11, a_8ce&(v_ff0% + 10), i%) = v_107e& - v_1082&
    a_8e8%(i%, v_ff0%) = -1
L_1302e:
    GOTO L_1311a
L_13032:
    v_107a! = -0.25
    ' asm: bclr.b   #$1f, d0
    CALL SUB_21808(v_1086! * v_107a!, 8, 0)
    zeile$ = zeile$ + " es fehlen" + STR$(v_1082& - v_107e&) + " cwt! Prämie " + v_59c$ + " M"
    CALL SUB_21a30(i% + 20)
L_1311a:
    geld!(i%) = v_1086! * v_107a! + geld!(i%)
L_13162:
  NEXT i%
  CALL SUB_21af4(24)
  CALL SUB_035f0()
  a_8ce&(v_ff0%) = -1
  RETURN
  zeile$ = "Meldung"
  CALL SUB_21a30(19)
  zeile$ = a_748$(a_762%(0))
  CALL SUB_21a30(21)
  zeile$ = a_748$(a_762%(0) + 8)
  CALL SUB_21a30(22)
  CALL SUB_21af4(24)
  CALL SUB_035f0()
  a_762%(0) = a_762%(0) + 1
  a_8ce&(2) = a_762%(a_762%(0) * (4 > a_762%(0)))
  IF NOT (4 = a_8ce&(2)) THEN GOTO L_133f8
  a_8ce&(2) = -1
L_133f8:
  RETURN

SUB_133fa:
  CALL SETAPEN&(9)
  CALL TextAn(14, 37, "Wieviele")
  CALL TextAn(15, 37, "Spieler?")
  CALL TextAn(17, 36, "1  2  3  4")
  LINE 299, 125, 323, 139, 0   ' d0=0 d5=134
  LINE 347, 125, 347, 139, 0   ' d0=0 d5=6
  CALL SETAPEN&(10)
  CALL TextAn(17, spieler_anzahl% * 3 + 36, RIGHT$(STR$(spieler_anzahl% + 1), 1))
  CALL SUB_20d4e(272, 123, 374, 141, 1)
  CALL SUB_223b2()
  v_fc0% = 0
  v_108a% = spieler_anzahl%
L_1368e:
  IF NOT (13 <> v_fc0%) THEN GOTO L_139cc
  CALL SUB_211fc()
  IF NOT (spieler_anzahl% <> (v_fba% - 272) \ 24) THEN GOTO L_1374a
  IF (138 > v_fbc% AND (126 < v_fbc% AND (372 > v_fba% AND 276 < v_fba%))) = 0 THEN GOTO L_1374a
  spieler_anzahl% = (v_fba% - 276) \ 24
L_1374a:
  IF NOT (0 <> v_fbe%) THEN GOTO L_13764
  v_fc0% = 13
L_13764:
  IF (30 = v_fc0% OR 31 = v_fc0%) = 0 THEN GOTO L_137d0
  spieler_anzahl% = ABS((31 = v_fc0%) + ((30 = v_fc0%) + spieler_anzahl%)) - ABS((31 = v_fc0%) + ((30 = v_fc0%) + spieler_anzahl%)) \ 4 * 4
L_137d0:
  IF (8 = v_fc2% OR 4 = v_fc2%) = 0 THEN GOTO L_13860
  spieler_anzahl% = ABS((4 = v_fc2%) + ((8 = v_fc2%) + spieler_anzahl%)) - ABS((4 = v_fc2%) + ((8 = v_fc2%) + spieler_anzahl%)) \ 4 * 4
  CALL SUB_2247a(150)
L_13860:
  IF NOT (spieler_anzahl% <> v_108a%) THEN GOTO L_139c8
  CALL SETAPEN&(9)
  CALL TextAn(17, v_108a% * 3 + 36, RIGHT$(STR$(v_108a% + 1), 1))
  CALL SETAPEN&(10)
  CALL TextAn(17, spieler_anzahl% * 3 + 36, RIGHT$(STR$(spieler_anzahl% + 1), 1))
  v_108a% = spieler_anzahl%
L_139c8:
  GOTO L_1368e
L_139cc:
  FOR i% = 0 TO spieler_anzahl%   ' v_2d4%, v_2d6%
    CALL SETAPEN!(0)
    CALL RECTFILL(128, 34, 518, 87)
    GOSUB L_13f62
    spieler_name$(i%) = 0
L_13ae8:
    IF NOT (0 = 0) THEN GOTO L_13c16
    CALL TextAn(6, 27, "Name Spieler" + STR$(i% + 1) + ": ")
    v_5c0$ = "          "
    CALL SUB_21350(6, 44, 8, v_5c0, 1)
    spieler_name$(i%) = UCASE$(v_5c6$)
    GOTO L_13ae8
L_13c16:
    antwort% = -1
L_13c1c:
    IF NOT (-1 = antwort%) THEN GOTO L_13f20
    CALL SETAPEN&(9)
    antwort% = 0
    v_fe8% = 0
    v_108c% = 0
    CALL TextAn(7, 25, "Ihr Geburtstag (TT.MM): ")
    STR_OP87    ' d0=5
    v_5c0 = 84
    v_5c0 = 84
    v_5c0 = 46
    v_5c0 = 77
    v_5c0 = 77
    CALL SUB_21350(7, 50, 5, v_5c0, 1)
    v_5cc$ = v_5c6$
    INSTR    ' d0=1
    v_f6e% = 1
    IF NOT (0 < v_f6e%) THEN GOTO L_13dc6
    v_108c% = CINT(VAL(RIGHT$(v_5cc$, v_f6e% - 1)))
    v_fe8% = CINT(VAL(LEFT$(v_5cc$, v_f6e%)))
    GOTO L_13dcc
L_13dc6:
    antwort% = -1
L_13dcc:
    IF (13 > v_108c% AND (0 < v_108c% AND (32 > v_fe8% AND 0 < v_fe8%))) = 0 THEN GOTO L_13f16
    CALL TextAn(9, 19, spieler_name$(i%) + " hat Geburtstag am" + STR$(v_fe8%) + ". " + monatsname$(v_108c%) + " Richtig?")
    CALL JaNein(36, 11)
    GOTO L_13f1c
L_13f16:
    antwort% = -1
L_13f1c:
    GOTO L_13c1c
L_13f20:
    CALL SUB_20236(i)
  NEXT i%
  spieler_anzahl% = spieler_anzahl% + 1
  RETURN
L_13f62:   ' GOSUB-Ziel
  CALL SETAPEN&(9)
  LINE 111, 28, 127, 36, 0   ' d0=0 d5=390
  LINE 519, 28, 535, 36, 0   ' d0=0 d5=390
  LINE 111, 88, 127, 96, 0   ' d0=0 d5=390
  LINE 519, 88, 535, 96, 0   ' d0=0 d5=390
  LINE 129, 28, 517, 36, 0   ' d0=0 d5=134
  LINE 313, 36, 319, 30, 0   ' d0=0 d5=6
  LINE 319, 30, 325, 36, 0   ' d0=0 d5=6
  LINE 325, 36, 319, 34, 0   ' d0=0 d5=6
  LINE 319, 34, 313, 36, 0   ' d0=0 d5=6
  LINE 129, 88, 517, 96, 0   ' d0=0 d5=134
  LINE 313, 96, 319, 90, 0   ' d0=0 d5=6
  LINE 319, 90, 325, 96, 0   ' d0=0 d5=6
  LINE 325, 96, 319, 94, 0   ' d0=0 d5=6
  LINE 319, 94, 313, 96, 0   ' d0=0 d5=6
  LINE 111, 38, 115, 86, 0   ' d0=0 d5=134
  LINE 117, 38, 121, 86, 0   ' d0=0 d5=134
  LINE 123, 38, 127, 86, 0   ' d0=0 d5=134
  LINE 519, 38, 523, 86, 0   ' d0=0 d5=134
  LINE 525, 38, 529, 86, 0   ' d0=0 d5=134
  LINE 531, 38, 535, 86, 0   ' d0=0 d5=134
  RETURN
L_142b6:   ' GOSUB-Ziel
  CALL Loeschen(12, 6, 60, 18)
  FOR i% = 0 TO 12   ' v_2dc%, v_2de%
    LINE i% * 32 + 144, 41, i% * 32 + 144, 125, 14   ' d0=14 d1=32 d5=70
  NEXT i%
  FOR i% = 0 TO 10   ' v_2e4%, v_2e6%
    LINE 142, i% * 8 + 44, 528, i% * 8 + 44, 14   ' d0=14 d1=8 d5=70
    zeile$ = STR$(-(i% * 2 * v_f6e%) + v_f6e% * 20) + v_590$
    CALL TextAn(i% + 6, -PEEK(a5) + 6 + 11, zeile)
  NEXT i%
  CALL SUB_21eac(14, 0, 125)
  CALL TextAn(17, 12, monatsname$(monat% MOD 12 + 1) + STR$(jahr% + (0 <= monat%)))
  CALL TextAn(17, 62, monatsname$(monat% + 11 - (monat% + 11) \ 12 * 12 + 1) + STR$(jahr% + (0 = monat%)))
  RETURN
L_145a2:   ' GOSUB-Ziel
  dollarverlauf!(0) = 0
  dollarverlauf!(13) = 0
  FOR i% = 0 TO 13   ' v_2ec%, v_2ee%
    a_a88%(i%) = CINT(INT(dollarverlauf!(i%) * 1056964608 + 8))
  NEXT i%
  v_f6e% = 1
  GOSUB L_142b6
  zeile$ = " Dollar "
  CALL Zentriert(4)
  RETURN
  CLS
  zeile$ = "Börsenkurse"
  GOSUB L_0fd24
  GOSUB L_145a2
  antwort% = 0
L_146d6:
  IF NOT (5 > antwort%) THEN GOTO L_148ce
  v_fa4% = 6
  v_faa% = 2
  v_fae% = 19
  v_fb2% = 7
  v_fa6% = 1
  v_fd6% = 0
  CALL SUB_04ae2()
  IF NOT (5 > antwort%) THEN GOTO L_148ca
  kursverlauf!(antwort% - 1, 0) = 0
  kursverlauf!(antwort% - 1, 13) = 0
  FOR i% = 0 TO 13   ' v_2f4%, v_2f6%
    a_a88%(i%) = CINT(kursverlauf!(antwort% - 1, i%) * 1056964608 - 3)
    IF NOT (-100 > a_a88%(i%)) THEN GOTO L_1482c
    a_a88%(i%) = -100
L_1482c:
  NEXT i%
  v_f6e% = 100
  GOSUB L_142b6
  zeile$ = "  " + text$(antwort% + 43) + "  "
  CALL Zentriert(4)
L_148ca:
  GOTO L_146d6
L_148ce:
  antwort% = 0
  RETURN
  CLS
  zeile$ = "ReiseÜbersicht"
  GOSUB L_0fd24
  LINE 64, 13, 570, 196, 7   ' d0=7 d5=454
  PUT 74, 13, [a1+$4], v_dae, 0   ' d0=13 d5=0
  PUT 98, 39, [a1+$4], v_dc8, 0   ' d0=39 d5=0
  PUT 174, 121, [a1+$4], v_e7e, 0   ' d0=121 d5=0
  PUT 301, 13, [a1+$4], v_e98, 0   ' d0=13 d5=0
  PUT 418, 121, [a1+$4], v_eb2, 0   ' d0=121 d5=0
  CALL SUB_20d4e(60, 10, 572, 199, 1)
  FOR i% = 1 TO 7   ' v_2fc%, v_2fe%
    v_fc4% = PEEK([a5+$2]) - 48
    v_fc6% = PEEK([a5+$2]) - 48
    LINE a_692%(v_fc4%) - 55, a_6ac%(v_fc4%), a_692%(v_fc6%) - 55, a_6ac%(v_fc6%), 0   ' d0=0 d1=55 d5=6
  NEXT i%
  GOSUB L_102cc
  RETURN
L_14b6c:   ' GOSUB-Ziel
  CALL SUB_20d4e(2, 18, 394, 142, 1)
  CALL SETAPEN&(13)
  CALL TextAn(4, 3, "Plantagen:  Anbau:  Fläche:  Arbeiter:  Lohn:")
  FOR v_fdc% = 0 TO 11   ' v_304%, v_306%
    v_fde% = 0
    CALL TextAn(v_fdc% + 6, 3, text$(v_fdc% + 5 + (10 <= v_fdc%)))
    FOR i% = 0 TO 2   ' v_30c%, v_30e%
      IF NOT (0 <= plantage_feld%(spieler%, v_fdc%, i%)) THEN GOTO L_14dfa
      v_f6e% = plantage_feld%(spieler%, v_fdc%, i%)
      PUT (i% * 3 + 12) * 8, (v_fdc% + 5) * 8, a_cc4%(0, v_f6e% \ 1000 - v_f6e% \ 1000 \ 10 * 10), v_cc4, 4   ' d0=v_f6e% \ 1000 - v_f6e% \ 1000 \ 10 * 10 d1=10 d5=0
      v_fde% = v_f6e% MOD 1000 + v_fde%
L_14dfa:
    NEXT i%
    v_fd2! = v_fde%
    CALL SUB_21808(v_fd2, 3, 0)
    v_5ae$ = v_59c$
    v_fd2! = arbeiter%(spieler%, v_fdc%)
    CALL SUB_21808(v_fd2, 10, 0)
    v_5d2$ = v_59c$
    v_fd2! = lohn%(spieler%, v_fdc%)
    CALL SUB_21808(v_fd2, 4, 0)
    CALL TextAn(v_fdc% + 6, 24, v_5ae$ + " ha " + v_5d2$ + " " + v_59c$ + v_590$)
  NEXT v_fdc%
  RETURN
L_14fcc:   ' GOSUB-Ziel
  v_108e% = 0
  v_fc8% = 0
  CALL SUB_20d4e(414, 18, 632, 142, 1)
  CALL SETAPEN&(13)
  CALL TextAn(4, 58, "Warenmärkte")
  GOSUB L_154f4
  v_108e% = 6
  v_fc8% = 11
  GOSUB L_154f4
  CALL SUB_20d4e(162, 146, 632, 198, 1)
  CALL TextAn(20, 22, "Termingeschäfte:")
  FOR i% = 0 TO 1   ' v_314%, v_316%
    IF (0 < a_8ce&(i%) AND 0 <= a_8e8%(spieler%, i%)) = 0 THEN GOTO L_154d4
    v_1090% = CINT(INT(a_8ce&(i%)))
    CALL SUB_21caa(v_1090)
    v_fd2! = a_8e8%(spieler% + 4, i%)
    CALL SUB_21808(v_fd2, 6, 0)
    v_5ae$ = v_59c$
    v_fd2! = a_8ce&(i%) - tag%
    CALL SUB_21808(v_fd2, 3, 0)
    CALL TextAn(i% * 2 + 21, 22, text$(i% + 61) + " am " + v_5a8$ + " in " + v_59c$ + " Tagen")
    v_fd2! = a_8ce&(i% + 12)
    CALL SUB_21808(v_fd2, 5, 0)
    CALL TextAn(i% * 2 + 22, 22, v_5ae$ + " cwt " + text$(a_8ce&(i% + 10) + 34) + " zum Preis von " + v_59c$ + v_590$)
L_154d4:
  NEXT i%
  RETURN
L_154f4:   ' GOSUB-Ziel
  CALL TextAn(v_108e% + 6, 61, text$((9 < v_fc8%) + 61))
  FOR i% = 1 TO 4   ' v_31c%, v_31e%
    v_fd2! = a_936&(v_fc8%, i%, spieler%)
    CALL SUB_21808(v_fd2, 6, 0)
    CALL TextAn(i% + 6 + v_108e%, 57, text$(i% + 34) + ": " + v_59c$ + " cwt")
  NEXT i%
  RETURN
  antwort% = 0
L_1567a:
  IF NOT (4 > antwort%) THEN GOTO L_15778
  CLS
  zeile$ = "Übersicht"
  GOSUB L_0fd24
  GOSUB L_14fcc
  GOSUB L_14b6c
  CALL SETAPEN&(9)
  v_fa4% = 13
  v_faa% = 2
  v_fae% = 20
  v_fb2% = 11
  v_fa6% = 1
  v_fd6% = 0
  CALL SUB_04ae2()
  IF flags_ge? THEN GOTO L_1574e
  ERROR 5
L_1574e:
  IF flags_eq? THEN GOTO L_15774
  IF d0? > 12 THEN GOTO L_15774
  ' asm: jmp      (a1)
  ' asm: dc.w     $ffff
  ' asm: dc.w     $f16c
  ' asm: dc.w     $ffff
  ' asm: rol.b    d7, d0
L_15774:
  GOTO L_1567a
L_15778:
  RETURN

SUB_1577a:
  v_1092% = PEEK(a5)
  a_b0a%(v_1094%) = 0
  ERASE    ' d0=v_1094% d5=1
  i% = 1
L_157cc:
  IF NOT (v_1092% >= i%) THEN GOTO L_15860
  CALL SUB_21be8(v_1094, i)
  a_b24%(v_fcc% \ 5, v_1094%) = a_b24%(v_fcc% \ 5, v_1094%) + 1
  i% = i% + 1
  GOTO L_157cc
L_15860:
  FOR i% = 0 TO 7   ' v_324%, v_326%
    a_b0a%(v_1094%) = CINT(a_b0a%(v_1094%) + INT(a_b24%(i%, v_1094%) ^ 1.5))
  NEXT i%
  a_b0a%(v_1094%) = a_b0a%(v_1094%) + v_1092%
  RETURN
  CLS
  zeile$ = "Sammlung"
  GOSUB L_0fd24
  CALL TextAn(3, 3, "Katalog")
  v_1094% = spieler%
  GOSUB L_1577a
  FOR i% = 0 TO 7   ' v_32c%, v_32e%
    CALL TextAn(i% + 4, 24, a_af0$(i%))
    CALL TextAn(i% + 4, 44, STR$(a_b24%(i%, spieler%)))
  NEXT i%
  CALL TextAn(13, 15, "erworben am:         Ort:             Preis:")
  PRINT #0, <$0.w>
  FOR i% = 1 TO v_1092%   ' v_334%, v_336%
    CALL SUB_21be8(spieler, i)
    CALL SUB_21caa(bild_tag%(v_fcc%))
    PRINT #0, a_abc$(v_fcc%), 15, v_5a8, 35, text$(bild_ort%(v_fcc%)), 52, bild_wert&(v_fcc%) * 1000, v_590
    IF NOT (0 = i% MOD 10) THEN GOTO L_15d40
    GOSUB L_102cc
    LINE 0, 96, 631, 199, 0   ' d0=0 d5=454
    LOCATE 13, 1
    PRINT #0, <$0.w>
L_15d40:
  NEXT i%
  GOSUB L_102cc
  RETURN
L_15d64:   ' GOSUB-Ziel
  v_1096% = 0 < v_1096%
  IF NOT (0 > v_1098%) THEN GOTO L_15d98
  v_1098% = v_109a% - 1
L_15d98:
  v_1098% = v_1098% MOD v_109a%
  CALL TextAn(18, 37, "          ")
  CALL TextAn(18, 37, text$(v_1098% + 74))
  CALL TextAn(13, 36, "          ")
  IF NOT (4000 > v_ffc%) THEN GOTO L_15eaa
  v_109c% = 1
  GOSUB L_16d52
L_15eaa:
  v_ffc% = 5400
  RETURN
L_15eb2:   ' GOSUB-Ziel
  MID_ASSIGN    ' d0=1 d1=v_109e% d5=1
  CALL SETAPEN&(13)
  INSTR 119 < v_fca%   ' d0=1 d1=80 d5=1
  IF (0 = 1 AND 119 < v_fca%) = 0 THEN GOTO L_16010
  zeile$ = "    Das Bild wird als Fälschung entlarvt !   "
  CALL Zentriert(16)
  GOTO L_16596
L_16010:
  IF NOT (v_109a% = v_10a0%) THEN GOTO L_16030
  v_1098% = 4
  GOTO L_1630c
L_16030:
  v_1098% = a_c90%(v_10a0%)
  IF NOT (120 > v_fca%) THEN GOTO L_160e6
  FOR i% = 4 TO 7   ' v_33c%, v_33e%
    INSTR v_10a2%   ' d0=1 d1=40 d5=1
    v_10a2% = 1 + v_10a2%
  NEXT i%
L_160e6:
  geld!(v_1098%) = geld!(v_1098%) + -(bild_wert&(v_fcc%) * 1000)
  bild_tag%(v_fcc%) = tag%
  bild_ort%(v_fcc%) = stadt%
  IF NOT (0 = v_10a2%) THEN GOTO L_1630c
  FOR v_10a4% = 0 TO v_109a% - 1   ' v_344%, v_346%
    INSTR    ' d0=1 d1=40 d5=1
    IF 1 = 0 THEN GOTO L_162ee
    INSTR    ' d0=1 d1=40 d5=1
    i% = 1
    zeile$ = "Fälschung bei Spieler " + spieler_name$(v_10a4%)
    CALL Zentriert(16)
    CALL SUB_21dac(v_10a4, i)
L_162ee:
  NEXT v_10a4%
L_1630c:
  CALL TextAn(16, 5, STRING$(70, PEEK([a5+$2])))
  zeile$ = "Der " + a_abc$(v_fcc%) + " geht fÜr " + STR$(bild_wert&(v_fcc%) * 1000) + v_590$ + " an " + text$(v_10a0% + 74)
  CALL Zentriert(16)
  CALL SETAPEN&(9)
  a_ad6$(v_1098%) = a_ad6$(v_1098%) + CHR$(v_fca%)
  IF NOT (5 > v_109e%) THEN GOTO L_16596
  geld!(v_109e% - 1) = geld!(v_109e% - 1) + bild_wert&(v_fcc%) * 1000
L_16596:
  bild_x%(v_10a6%) = 700
  bild_y%(v_10a6%) = 145
  GOSUB L_102cc
  RETURN
L_165d0:   ' GOSUB-Ziel
  v_109a% = 0
  FOR i% = 0 TO spieler_anzahl% - 1   ' v_34c%, v_34e%
    IF (0 = a_984%(i%) AND stadt% = ort%(i%)) = 0 THEN GOTO L_166ac
    text$(v_109a% + 74) = spieler_name$(i%)
    a_c90%(v_109a%) = i%
    v_109a% = v_109a% + 1
L_166ac:
  NEXT i%
  text$(v_109a% + 74) = "Vico      "
  text$(78) = "Vico      "
  CALL TextAn(19, 2, "Anwesend:    Gebot:")
  FOR i% = 0 TO v_109a%   ' v_354%, v_356%
    CALL TextAn(i% + 20, 2, text$(i% + 74))
  NEXT i%
  GOSUB L_16816
  RETURN
L_16816:   ' GOSUB-Ziel
  i% = 0
  CALL TextAn(19, 56, "Angebot:        Wert:")
  FOR v_fc8% = 1 TO 5   ' v_35c%, v_35e%
    CALL SUB_21be8(5, v_fc8)
    IF NOT (79 < v_fca%) THEN GOTO L_169b2
    v_fd2! = bild_wert&(v_fcc%) * 1000
    CALL SUB_21808(v_fd2, 8, 0)
    CALL TextAn(i% + 20, 56, a_abc$(v_fcc%))
    CALL TextAn(i% + 20, 68, v_59c$ + v_590$)
    i% = i% + 1
L_169b2:
  NEXT v_fc8%
  RETURN
L_169d2:   ' GOSUB-Ziel
  bild_x%(v_10a6%) = 160
  bild_y%(v_10a6%) = 14
  IF NOT (1 = v_f52%) THEN GOTO L_16a68
  GOSUB L_1964c
  GOSUB L_196ee
  CALL XCLOSE()
  GOTO L_16b2e
L_16a68:
  CALL SUB_1fb5e(152, 10, a_c42%(bild_epoche%(v_10a6%)) + 160, a_c5c%(bild_epoche%(v_10a6%)) + 14, 2)
L_16b2e:
  RETURN
L_16b30:   ' GOSUB-Ziel
  CALL SUB_20d4e(238, 132, 412, 195, 1)
  LINE 244, 161, 406, 161, 6   ' d0=6 d5=198
  LINE 244, 145, 406, 145, 6   ' d0=6 d5=198
  CALL TextAn(18, 32, "<                >")
  CALL TextAn(18, 37, text$(v_109a% + 74))
  CALL TextAn(20, 32, "+ Gebot:         +")
  FOR i% = 0 TO v_109a%   ' v_364%, v_366%
    CALL TextAn(i% + 20, 13, "          ")
  NEXT i%
  RETURN
L_16d52:   ' GOSUB-Ziel
  IF NOT (1 = v_109c%) THEN GOTO L_16dc0
  PUT 480, 72, a_e30%(0, 1), v_e30, 0   ' d0=72 d5=0
  CALL SUB_2247a(20)
  GOTO L_16e6c
L_16dc0:
  PUT 480, 72, a_e30%(0, 2), v_e30, 0   ' d0=72 d5=0
  CALL SUB_2247a(20)
  PUT 480, 72, a_e30%(0, 1), v_e30, 0   ' d0=72 d5=0
  CALL SUB_2247a(20)
L_16e6c:
  v_109c% = 0
  RETURN
  CLS
  CALL LOADRGB4(VARPTR(palette%(32)), 16)
  zeile$ = "Auktion"
  GOSUB L_0fd24
  IF (stadt% <> a_a3a%(3) OR tag% <> a_a3a%(0)) = 0 THEN GOTO L_16ff8
  CALL TextAn(10, 28, " Zur Zeit keine Auktion ")
  LINE 214, 70, 409, 81, 10   ' d0=10 d5=198
  GOSUB L_102cc
  GOTO L_17ddc
L_16ff8:
  GOSUB L_165d0
  PUT 480, 72, a_e30%(0, 0), v_e30, 0   ' d0=72 d5=0
  LINE 480, 98, 504, 98, 9   ' d0=9 d5=70
  LINE 270, 93, 369, 105, 10   ' d0=10 d5=198
  GOSUB L_16816
  FOR v_109e% = 1 TO 5   ' v_36c%, v_36e%
    GOSUB L_16b30
    CALL SUB_21be8(5, v_109e)
    IF NOT (79 < v_fca%) THEN GOTO L_17da2
    v_10a8% = a_c42%(bild_epoche%(v_10a6%))
    bild_y%(v_10a6%) = 20
    GOSUB L_169d2
    CALL TextAn(8, 48, SPACE$(20))
    CALL TextAn(8, 47, STR$(v_10a6%) + " " + a_abc$(v_fcc%))
    v_f6e% = 1
    v_fd2! = bild_wert&(v_fcc%) * 1000
    CALL TextAn(20, 40, STR$(v_fd2!))
    v_1096% = 2
    v_1098% = v_109a%
    CALL SUB_21808(v_fd2, 8, 0)
    CALL TextAn(v_1098% + 20, 13, v_59c$ + v_590$ + " ")
    v_10a0% = v_1098%
    FOR v_10aa% = 1 TO 3   ' v_374%, v_376%
      PUT 480, 72, a_e30%(0, 0), v_e30, 0   ' d0=72 d5=0
      v_ffc% = 5400
L_17352:
      IF NOT (3800 < v_ffc%) THEN GOTO L_179ee
      CALL SUB_211fc()
      IF (0 <> v_fbe% AND (145 > v_fbc% AND (135 < v_fbc% AND (400 > v_fba% AND 238 < v_fba%)))) = 0 THEN GOTO L_1746a
      v_10ac% = v_1098%
      v_1098% = (270 > v_fba%) + ((370 < v_fba%) + v_1098%)
      GOSUB L_15d64
      CALL SUB_223b2()
      CALL SUB_2247a(10)
L_1746a:
      IF (2 > v_1096% AND (0 <> v_fbe% AND (161 > v_fbc% AND (145 < v_fbc% AND (400 > v_fba% AND 238 < v_fba%))) OR (1 = v_fc2% OR 28 = v_fc0%))) = 0 THEN GOTO L_1765e
      v_10aa% = 1
      bild_wert&(v_fcc%) = bild_wert&(v_fcc%) + 1
      v_fd2! = bild_wert&(v_fcc%) * 1000
      CALL TextAn(20, 40, STR$(v_fd2!))
      CALL SUB_21808(v_fd2, 8, 0)
      CALL TextAn(v_1098% + 20, 13, v_59c$ + v_590$)
      IF NOT (4000 > v_ffc%) THEN GOTO L_1764e
      v_109c% = 1
      GOSUB L_16d52
L_1764e:
      v_ffc% = 5400
      v_10a0% = v_1098%
L_1765e:
      IF (31 = v_fc0% OR 30 = v_fc0%) = 0 THEN GOTO L_176c0
      v_10ac% = v_1098%
      v_1098% = (31 = v_fc0%) + ((30 = v_fc0%) + v_1098%)
      GOSUB L_15d64
L_176c0:
      IF (4 = v_fc2% OR 8 = v_fc2%) = 0 THEN GOTO L_17746
      v_10ac% = v_1098%
      v_1098% = (4 = v_fc2%) + ((8 = v_fc2%) + v_1098%)
      GOSUB L_15d64
      CALL SUB_2247a(150)
L_17746:
      v_100a% = 38
      v_f9a% = 22
      GOSUB L_17dde
      v_ffc% = v_ffc% - 80
      IF NOT (4000 > v_ffc%) THEN GOTO L_1777e
      v_109c% = 1
      GOSUB L_16d52
L_1777e:
      IF (v_109a% > v_10a0% AND (0 < v_1096% AND 4000 >= v_ffc%)) = 0 THEN GOTO L_179ea
      DBL_OP28    ' d0=RND * 2.125 * tageslohn!
      IF NOT flags_lt? THEN GOTO L_179e6
      v_1098% = v_109a%
      v_fc8% = CINT(INT(RND * 2.71875) + 1.875)
      CALL TextAn(18, 37, text$(v_1098% + 74))
      FOR v_108e% = 0 TO v_fc8%   ' v_37c%, v_37e%
        bild_wert&(v_fcc%) = bild_wert&(v_fcc%) + 1
        v_fd2! = bild_wert&(v_fcc%) * 1000
        CALL TextAn(20, 40, STR$(v_fd2!))
        CALL SUB_21808(v_fd2, 8, 0)
        CALL TextAn(v_1098% + 20, 13, v_59c$ + v_590$)
      NEXT v_108e%
      v_ffc% = 5400
      v_1096% = 2
      v_10a0% = v_1098%
      GOTO L_179ea
L_179e6:
      v_1096% = 0
L_179ea:
      GOTO L_17352
L_179ee:
      CALL SETAPEN&(13)
      CALL TextAn(13, 36, 13 + STRING$(v_10aa%, PEEK([a5+$2])) + ".  ")
      GOSUB L_16d52
      SOUND 246, 1, 255, 0   ' d0=255
      v_109c% = 1
      zeile$ = "    Letztes Gebot von " + text$(v_10a0% + 74) + " " + STR$(bild_wert&(v_fcc%) * 1000) + v_590$ + "    "
      CALL Zentriert(16)
      CALL SETAPEN&(9)
    NEXT v_10aa%
    PUT 480, 72, a_e30%(0, 0), v_e30, 0   ' d0=72 d5=0
    GOSUB L_15eb2
    zeile$ = STRING$(60, 32)
    CALL Zentriert(16)
    CALL Zentriert(17)
    LINE 152, 10, a_c42%(bild_epoche%(v_10a6%)) + 160, a_c5c%(bild_epoche%(v_10a6%)) + 14, 0   ' d0=0 d1=14 d5=454
L_17da2:
  NEXT v_109e%
  a_a3a%(0) = -1
  GOSUB L_1117a
L_17ddc:
  RETURN
L_17dde:   ' GOSUB-Ziel
  v_fd2! = (5600 - v_ffc%) * 3.14 / 1800
  IF NOT (5400 > v_ffc%) THEN GOTO L_17e72
  PSET v_100a% * 8 + 16, v_f9a% * 8 + 16, 34, 10, 3.14 - v_fd2!, 3.14, 1055100473   ' d0=1055100473 d1=v_fd2! d5=112
  GOTO L_17eba
L_17e72:
  PSET v_100a% * 8 + 16, v_f9a% * 8 + 16, 34, 0, 0, 3.14, 1055100473   ' d0=1055100473 d1=16 d5=112
L_17eba:
  LINE v_100a% * 8 + 15, v_f9a% * 8 + 31, v_100a% * 8 + 17, v_f9a% * 8 + 33, 0   ' d0=0 d1=33 d5=6
  RETURN
L_17f02:   ' GOSUB-Ziel
  v_10ae% = 1
  CALL SETBPEN&(14)
  CALL SUB_22298(104, 145, SPACE$(16))
  CALL SUB_22298(104, 145, a_abc$(v_fcc%))
  CALL SETBPEN&(0)
  PUT v_1040% * 16, v_103e% * 8, a_cc4%(0, 14), v_cc4, 4   ' d0=v_103e% * 8 d1=8 d5=0
  v_fbe% = 0
  v_f6e% = bild_epoche%(v_10a6%)
  CALL SUB_223b2()
L_180a2:
  IF NOT (0 = v_fbe%) THEN GOTO L_18140
  v_fb8% = 0
  GOSUB L_181ae
  IF (138 < a_c5c%(v_f6e%) + v_103e% * 8 OR 623 < a_c42%(v_f6e%) + v_1040% * 16) = 0 THEN GOTO L_1813c
  v_fbe% = 0
L_1813c:
  GOTO L_180a2
L_18140:
  CALL SUB_223b2()
  v_fb8% = 0
  bild_x%(v_10a6%) = v_1040% * 16
  bild_y%(v_10a6%) = v_103e% * 8
  GOSUB L_19362
  v_10ae% = 0
  RETURN
L_181ae:   ' GOSUB-Ziel
  v_fbe% = 0
  CALL SUB_211fc()
  IF (0 <> v_fbe% OR 13 = v_fc0%) = 0 THEN GOTO L_181fa
  v_fbe% = -1
  GOTO L_183e8
L_181fa:
  IF NOT (136 > v_fbc%) THEN GOTO L_18284
  v_100a% = (v_1040% < v_fba% \ 16) + (v_1040% > v_fba% \ 16)
  v_f9a% = (v_103e% < v_fbc% \ 8) + (v_103e% > v_fbc% \ 8)
  v_fb8% = 1
L_18284:
  CALL SUB_0e140()
  IF (0 <> v_fb8% OR (0 <> v_f9a% OR 0 <> v_100a%)) = 0 THEN GOTO L_183e8
  IF (0 > v_1040% + v_100a% OR (39 < v_1040% + v_100a% OR (2 > v_103e% + v_f9a% OR 15 < v_103e% + v_f9a%))) = 0 THEN GOTO L_18350
  IF NOT (15 < v_103e% + v_f9a%) THEN GOTO L_18348
  v_1068% = 1
L_18348:
  v_f9a% = 0
  v_100a% = 0
L_18350:
  PUT v_1040% * 16, v_103e% * 8, a_cc4%(0, 14), v_cc4, 4   ' d0=v_103e% * 8 d1=8 d5=0
  v_1040% = v_1040% + v_100a%
  v_103e% = v_103e% + v_f9a%
  PUT v_1040% * 16, v_103e% * 8, a_cc4%(0, 14), v_cc4, 4   ' d0=v_103e% * 8 d1=8 d5=0
  v_100a% = 0
  v_f9a% = 0
L_183e8:
  RETURN
  v_1040% = 10
  v_103e% = 10
  v_100a% = 0
  v_f9a% = 0
  v_fbe% = 0
  FOR v_fc8% = 1 TO PEEK(a5)   ' v_384%, v_386%
    CALL SUB_21be8(spieler, v_fc8)
    IF NOT (700 = bild_x%(v_10a6%)) THEN GOTO L_1849a
    GOSUB L_17f02
    GOSUB L_18f9e
L_1849a:
  NEXT v_fc8%
  IF NOT (1 = v_10b0%) THEN GOTO L_1850c
  PUT v_1040% * 16, v_103e% * 8, a_cc4%(0, 14), v_cc4, 4   ' d0=v_103e% * 8 d1=8 d5=0
  v_10b0% = 0
L_1850c:
  RETURN
  v_1040% = 10
  v_103e% = 10
  v_100a% = 0
  v_f9a% = 0
  v_fbe% = 0
  CALL SUB_223b2()
  PUT v_1040% * 16, v_103e% * 8, a_cc4%(0, 14), v_cc4, 4   ' d0=v_103e% * 8 d1=8 d5=0
  v_1068% = 0
L_18580:
  IF NOT (0 = v_1068%) THEN GOTO L_188ae
  v_fb8% = 0
  GOSUB L_181ae
  IF NOT (0 <> v_fbe%) THEN GOTO L_188aa
  FOR i% = 1 TO PEEK(a5)   ' v_38c%, v_38e%
    CALL SUB_21be8(spieler, i)
    v_10b2% = (v_103e% = bild_y%(v_10a6%) \ 8) + (v_1040% = bild_x%(v_10a6%) \ 16)
    IF NOT (2 = v_10b2%) THEN GOTO L_1888c
    IF NOT (2 = antwort%) THEN GOTO L_187ee
    LINE bild_x%(v_10a6%) - 8, bild_y%(v_10a6%) - 4, a_c42%(bild_epoche%(v_10a6%)) + bild_x%(v_10a6%), a_c5c%(bild_epoche%(v_10a6%)) + bild_y%(v_10a6%), 10   ' d0=10 d1=bild_y%(v_10a6%) d5=454
    GOSUB L_17f02
    GOSUB L_192c4
    PUT v_1040% * 16, v_103e% * 8, a_cc4%(0, 14), v_cc4, 4   ' d0=v_103e% * 8 d1=8 d5=0
L_187ee:
    IF NOT (4 = antwort%) THEN GOTO L_18844
    GOSUB L_1899a
    PUT v_1040% * 16, v_103e% * 8, a_cc4%(0, 14), v_cc4, 4   ' d0=v_103e% * 8 d1=8 d5=0
L_18844:
    IF NOT (5 = antwort%) THEN GOTO L_1885c
    GOSUB L_18be8
L_1885c:
    i% = PEEK(a5)
    GOTO L_1888c
L_1888c:
  NEXT i%
L_188aa:
  GOTO L_18580
L_188ae:
  v_1068% = 0
  PUT v_1040% * 16, v_103e% * 8, a_cc4%(0, 14), v_cc4, 4   ' d0=v_103e% * 8 d1=8 d5=0
  RETURN
  GOSUB L_18c7e
  i% = 0
  FOR v_fc8% = 1 TO PEEK(a5)   ' v_394%, v_396%
    CALL SUB_21be8(spieler, v_fc8)
    bild_x%(v_10a6%) = 700
  NEXT v_fc8%
  GOSUB L_18f9e
  RETURN
L_1899a:   ' GOSUB-Ziel
  v_10b4% = PEEK([a5+$2])
  IF NOT (55 > v_10b4%) THEN GOTO L_18be6
  LINE bild_x%(v_10a6%) - 8, bild_y%(v_10a6%) - 4, a_c42%(bild_epoche%(v_10a6%)) + bild_x%(v_10a6%), a_c5c%(bild_epoche%(v_10a6%)) + bild_y%(v_10a6%), 10   ' d0=10 d1=bild_y%(v_10a6%) d5=454
  CALL TextAn(24, 43, SPACE$(26))
  CALL TextAn(24, 43, a_abc$(v_fcc%))
  MID_ASSIGN    ' d0=1 d1=spieler% + 1 d5=1
  CALL SUB_21dac(spieler, i)
  GOSUB L_18f9e
  GOSUB L_192c4
L_18be6:
  RETURN
L_18be8:   ' GOSUB-Ziel
  zeile$ = "    Original        "
  IF NOT (119 < v_fca%) THEN GOTO L_18c50
  zeile$ = "Echter Vico Vermeer"
L_18c50:
  CALL TextAn(21, 43, zeile)
  RETURN
L_18c7e:   ' GOSUB-Ziel
  LINE 0, 12, 631, 137, 10   ' d0=10 d5=454
  LINE 96, 139, 631, 146, 14   ' d0=14 d5=454
  CALL SETBPEN&(14)
  CALL SUB_22298(332, 145, "ENDE")
  LINE 96, 149, 228, 196, 13   ' d0=13 d5=198
  LINE 232, 149, 631, 196, 13   ' d0=13 d5=198
  LINE 232, 171, 631, 171, 13   ' d0=13 d5=70
  CALL SETAPEN&(9)
  CALL SUB_22298(96, 155, "     Magazin    ")
  CALL SETBPEN&(0)
  LOCATE 20, 47
  PRINT #0, 9
  LOCATE 23, 48
  PRINT #0, 7
  RETURN
L_18f9e:   ' GOSUB-Ziel
  v_1092% = 0
  LINE 97, 160, 227, 195, 0   ' d0=0 d5=454
  FOR i% = 1 TO PEEK(a5)   ' v_39c%, v_39e%
    CALL SUB_21be8(spieler, i)
    IF NOT (700 = bild_x%(v_10a6%)) THEN GOTO L_19106
    LOCATE v_1092% + 21, 14
    PRINT #0, a_abc$(v_fcc%)
    v_1092% = v_1092% + 1
    IF NOT (4 = v_1092%) THEN GOTO L_19106
    i% = PEEK(a5)
L_19106:
  NEXT i%
  RETURN
  CLS
  CALL LOADRGB4(VARPTR(palette%(32)), 16)
  zeile$ = "Galerie"
  CALL SUB_0fd24()
  GOSUB L_18c7e
  GOSUB L_18f9e
  GOSUB L_192c4
  v_1068% = 0
  antwort% = 0
L_191e8:
  IF NOT (6 > antwort%) THEN GOTO L_1926c
  v_fa4% = 10
  v_faa% = 2
  v_fae% = 19
  v_fb2% = 9
  v_fa6% = 1
  v_fd6% = 0
  CALL SUB_04ae2()
  IF flags_ge? THEN GOTO L_1923a
  ERROR 5
L_1923a:
  IF flags_eq? THEN GOTO L_19268
  IF d0? > 20 THEN GOTO L_19268
  ' asm: jmp      (a1)
  ' asm: dc.w     $ffff
  ' asm: dc.w     $f196
  ' asm: dc.w     $ffff
  ' asm: dc.w     $f2b6
  ' asm: dc.w     $ffff
  ' asm: dc.w     $f696
  ' asm: dc.w     $ffff
  ' asm: dc.w     $f2ae
  ' asm: dc.w     $ffff
  ' asm: dc.w     $f2aa
L_19268:
  GOTO L_191e8
L_1926c:
  IF NOT (1 = v_f52%) THEN GOTO L_192c2
  CALL XCLOSE()
L_192c2:
  RETURN
L_192c4:   ' GOSUB-Ziel
  IF NOT (1 = v_f52%) THEN GOTO L_192dc
  GOSUB L_1964c
L_192dc:
  FOR v_fc8% = 1 TO PEEK(a5)   ' v_3a4%, v_3a6%
    CALL SUB_21be8(spieler, v_fc8)
    GOSUB L_19362
  NEXT v_fc8%
  RETURN
L_19362:   ' GOSUB-Ziel
  IF NOT (700 > bild_x%(v_10a6%)) THEN GOTO L_1964a
  IF NOT (1 = v_f52%) THEN GOTO L_193aa
  GOSUB L_196ee
  GOTO L_1964a
L_193aa:
  CALL SETAPEN&(9)
  CALL SETBPEN&(3)
  CALL SUB_1fb5e(bild_x%(v_10a6%) - 8, bild_y%(v_10a6%) - 4, a_c42%(bild_epoche%(v_10a6%)) + bild_x%(v_10a6%), a_c5c%(bild_epoche%(v_10a6%)) + bild_y%(v_10a6%), 2)
  LOCATE bild_y%(v_10a6%) \ 8 + 1, bild_x%(v_10a6%) \ 8 + 2
  PRINT #0, RIGHT$(STR$(v_10a6%), 2)
  CALL SETBPEN&(0)
L_1964a:
  RETURN
L_1964c:   ' GOSUB-Ziel
  pfad$ = "v.pic/bilder.put" + CHR$(0)
  v_f46& = XOPEN&(SADD(pfad$), 1005)
  v_10b6& = -1
  RETURN
L_196ee:   ' GOSUB-Ziel
  IF NOT (0 = v_f46&) THEN GOTO L_1974a
  PRINT #0, 12
  GOTO L_19ae2
L_1974a:
  CALL SUB_1fb5e(bild_x%(v_10a6%) - 8, bild_y%(v_10a6%) - 4, a_c42%(bild_epoche%(v_10a6%)) + bild_x%(v_10a6%), a_c5c%(bild_epoche%(v_10a6%)) + bild_y%(v_10a6%), 2)
  v_10ba% = PEEK([a5+$2]) - 50
  IF NOT (24 > v_10ba%) THEN GOTO L_198ba
  v_10bc& = v_10ba% * 4614
L_198ba:
  IF (26 > v_10ba% AND 23 < v_10ba%) = 0 THEN GOTO L_198fe
  v_10bc& = (v_10ba% - 24) * 4518 + 110736
L_198fe:
  IF (29 > v_10ba% AND 25 < v_10ba%) = 0 THEN GOTO L_19942
  v_10bc& = (v_10ba% - 26) * 4326 + 119772
L_19942:
  IF (31 > v_10ba% AND 28 < v_10ba%) = 0 THEN GOTO L_19986
  v_10bc& = (v_10ba% - 29) * 4646 + 132750
L_19986:
  IF (40 > v_10ba% AND 30 < v_10ba%) = 0 THEN GOTO L_199ca
  v_10bc& = (v_10ba% - 31) * 4726 + 142042
L_199ca:
  v_f4a& = SEEK(v_f46&, v_10bc&, v_10b6&)
  v_f4a& = XREAD&(v_f46&, VARPTR(a_e64%(0)), 4726)
  PUT bild_x%(v_10a6%), bild_y%(v_10a6%), [a1+$4], v_e64, 0   ' d0=bild_y%(v_10a6%) d5=0
L_19ae2:
  RETURN

SUB_19ae4:
  CALL SETAPEN&(9)
  a_8ce&(v_fa0%) = CINT(tag% + 52 + INT(RND * 2.828125))
  a_8ce&(v_fa0% + 10) = CINT(INT(RND * 2.25) + 1.875)
  IF NOT (a_8ce&(v_fa0% + 10) = a_8ce&(v_fa0% + 1 - (v_fa0% + 1) \ 2 * 2 + 10)) THEN GOTO L_19c98
  a_8ce&(v_fa0% + 10) = a_8ce&(v_fa0% + 1 - (v_fa0% + 1) \ 2 * 2) + 10 - (a_8ce&(v_fa0% + 1 - (v_fa0% + 1) \ 2 * 2) + 10) \ 4 * 4 + 1
L_19c98:
  v_1090% = CINT(INT(a_8ce&(v_fa0%)))
  CALL SUB_21caa(v_1090)
  CLS
  zeile$ = "Termingeschäft"
  v_ff4% = CINT(INT(a_8ce&(v_fa0% + 10)))
  FOR i% = 0 TO 14   ' v_3ac%, v_3ae%
    PUT (i% + 12) * 16, 0, a_cc4%(0, v_ff4%), v_cc4, 0   ' d0=v_ff4% d1=16 d5=0
    PUT (i% + 12) * 16, 72, a_cc4%(0, v_ff4%), v_cc4, 0   ' d0=v_ff4% d1=16 d5=0
    IF NOT (9 > i%) THEN GOTO L_19e62
    PUT 192, i% * 8, a_cc4%(0, v_ff4%), v_cc4, 0   ' d0=v_ff4% d1=8 d5=0
    PUT 416, i% * 8, a_cc4%(0, v_ff4%), v_cc4, 0   ' d0=v_ff4% d1=8 d5=0
L_19e62:
  NEXT i%
  CALL SUB_21a30(3)
  LOCATE 5, 29
  PRINT #0, 8, text$(v_ff4% + 34)
  LOCATE 6, 29
  PRINT #0, 8, v_5a8
  LOCATE 7, 29
  PRINT #0, 8, text$(v_fa0% * 11 + 4)
  a_8ce&(v_fa0% + 12) = CINT(a_a06!(v_ff4%) * 1.8 * tageslohn!)
  LOCATE 8, 29
  PRINT #0, 8, a_8ce&(v_fa0% + 12), 2
  FOR v_ffc% = 0 TO spieler_anzahl% - 1   ' v_3b4%, v_3b6%
    GOSUB L_12862
    zeile$ = spieler_name$(v_ffc%) + " bieten Sie an ?"
    zeile$ = STRING$(PEEK(a5) - 1, PEEK([a5+$2]))
    CALL Zentriert(v_ffc% + 13)
    zeile$ = spieler_name$(v_ffc%) + " bieten Sie an ?"
    CALL SUB_21a30(v_ffc% + 13)
    CALL JaNein(35, 17)
    a_8e8%(v_ffc%, v_fa0%) = -1
    a_8e8%(v_ffc% + 4, v_fa0%) = 0
    IF NOT (0 = antwort%) THEN GOTO L_1a48c
L_1a286:
    LINE 194, 136, 430, 198, 0   ' d0=0 d5=454
    v_100a% = 32
    v_f9a% = 18
    CALL SUB_10550()
    IF NOT (32000 < v_1010!) THEN GOTO L_1a2f8
    v_1010! = 32000
L_1a2f8:
    LINE 194, 136, 430, 198, 0   ' d0=0 d5=454
    zeile$ = STR$(v_1010!) + " cwt"
    CALL Zentriert(20)
    CALL JaNein(35, 22)
    CALL SETAPEN&(9)
    IF NOT (antwort% = -1) THEN GOTO L_1a404
    GOTO L_1a286
L_1a404:
    a_8e8%(v_ffc% + 4, v_fa0%) = CINT(v_1010!)
    a_8e8%(v_ffc%, v_fa0%) = v_fa0%
    LINE 194, 136, 430, 198, 0   ' d0=0 d1=4 d5=454
L_1a48c:
  NEXT v_ffc%
  RETURN

SUB_1a4ac:
  pfad$ = "v.his/" + CHR$(jahr% - 1853) + CHR$(0)
  CALL SUB_22054(pfad)
  IF NOT (0 = v_f58%) THEN GOTO L_1a66e
  RT[$90] = 73
  OPEN RT[$90], #1, pfad$
  FOR i% = 0 TO 7   ' v_3bc%, v_3be%
    LINE INPUT #1, a_748$(i%)$
    INPUT #1, g_564
    a_762%(i%) = g_564%
    LINE INPUT #1, a_748$(i% + 8)$
  NEXT i%
  CLOSE #1
  GOTO L_1a6ae
L_1a66e:
  pfad$ = "Vermeerdisk fehlt!"
  CALL SUB_08ff8()
  CALL SUB_102cc()
  GOTO L_1a4ac
L_1a6ae:
  v_fc8% = -1
  FOR i% = 0 TO 3   ' v_3c4%, v_3c6%
    IF NOT (tag% < a_762%(i%)) THEN GOTO L_1a700
    i% = 4
L_1a700:
    v_fc8% = v_fc8% + 1
  NEXT i%
  IF NOT (3 > v_fc8%) THEN GOTO L_1a784
  a_8ce&(2) = a_762%(v_fc8%)
  a_762%(0) = v_fc8%
L_1a784:
  IF NOT (3 = v_fc8%) THEN GOTO L_1a7ca
  a_762%(0) = 4
  a_8ce&(2) = -1
L_1a7ca:
  RETURN
L_1a7cc:   ' GOSUB-Ziel
  LINE 21, 0, 608, 10, 6   ' d0=6 d5=454
  v_10c0% = 0
  GOSUB L_1a806
  v_10c0% = 609
  GOSUB L_1a806
  RETURN
L_1a806:   ' GOSUB-Ziel
  LINE v_10c0% + 1, 0, v_10c0% + 21, 10, 10   ' d0=10 d1=21 d5=454
  LINE v_10c0% + 4, 8, v_10c0% + 6, 9, 0   ' d0=0 d1=6 d5=454
  LINE v_10c0% + 10, 8, v_10c0% + 12, 9, 0   ' d0=0 d1=12 d5=454
  LINE v_10c0% + 16, 8, v_10c0% + 18, 9, 0   ' d0=0 d1=18 d5=454
  LINE v_10c0% + 2, 11, v_10c0% + 6, 170, 8   ' d0=8 d1=6 d5=198
  LINE v_10c0% + 9, 11, v_10c0% + 13, 180, 8   ' d0=8 d1=13 d5=198
  LINE v_10c0% + 16, 11, v_10c0% + 20, 170, 8   ' d0=8 d1=20 d5=198
  LINE v_10c0% + 4, 160, v_10c0% + 4, 169, 9   ' d0=9 d1=4 d5=70
  LINE v_10c0% + 11, 165, v_10c0% + 11, 179, 9   ' d0=9 d1=11 d5=70
  LINE v_10c0% + 18, 160, v_10c0% + 18, 169, 9   ' d0=9 d1=18 d5=70
  PRESET v_10c0% + 4, 172, 9   ' d0=9 d1=4 d5=8
  PRESET v_10c0% + 11, 182, 9   ' d0=9 d1=11 d5=8
  PRESET v_10c0% + 18, 172, 9   ' d0=9 d1=18 d5=8
  RETURN
  CALL SUB_21caa(tag% + 5)
  CLS
  GOSUB L_1a7cc
  CALL SETDRMD&(0)
  CALL SETAPEN&(0)
  CALL SUB_22298(241, 8, "Neujahrstombola" + STR$(jahr%))
  CALL SETAPEN&(13)
  CALL SUB_22298(240, 7, "Neujahrstombola" + STR$(jahr%))
  CALL SETAPEN&(10)
  CALL SETDRMD&(1)
  GOSUB L_1a4ac
  a_8ce&(5) = CINT((jahr% - 1917) * 365.25 + 1056964608)
  v_10c2% = (-((spieler_anzahl% - 1) * 15) + 71) \ 2
  FOR v_1094% = 0 TO spieler_anzahl% - 1   ' v_3cc%, v_3ce%
    GOSUB L_1577a
    v_10c4% = (v_1094% * 15 + v_10c2%) * 8
    v_f6e% = (-PEEK(a5) + 10) * 4
    CALL SUB_22298(v_10c4% + v_f6e%, 120, spieler_name$(v_1094%))
    CALL SUB_1fb5e(v_10c4% - 6, 110, v_10c4% + 85, 124, 1)
    GET v_10c4% - 6, 110, v_10c4% + 85, 125, a_e4a%(0, v_1094%), v_e4a   ' d0=v_1094% d1=85 d5=2
  NEXT v_1094%
  FOR v_f9a% = 100 TO 10 STEP -1   ' v_3d4%, v_3d6%
    FOR v_ffc% = 0 TO spieler_anzahl% - 1   ' v_3dc%, v_3de%
      IF NOT (0 < a_b0a%(v_ffc%) - 100 + v_f9a%) THEN GOTO L_1b00e
      v_f6e% = v_ffc% MOD spieler_anzahl%
      v_10c4% = v_f6e% * 15 + v_10c2%
      LINE v_10c4% * 8 + 6, 11, v_10c4% * 8 + 6, v_f9a% + 8, 8   ' d0=8 d1=8 d5=70
      LINE v_10c4% * 8 + 74, 11, v_10c4% * 8 + 74, v_f9a% + 8, 8   ' d0=8 d1=8 d5=70
      PUT v_10c4% * 8 - 6, v_f9a% + 9, a_e4a%(0, v_f6e%), v_e4a, 0   ' d0=v_f6e% d1=9 d5=0
      CALL SUB_2247a(20)
L_1b00e:
    NEXT v_ffc%
  NEXT v_f9a%
  GOSUB L_1f9e4
L_1b04e:
  INSTR 119 < v_fca%   ' d0=1 d1=80 d5=1
  IF (0 = 1 AND 119 < v_fca%) = 0 THEN GOTO L_1b0b6
  GOSUB L_1f9e4
  GOTO L_1b04e
L_1b0b6:
  CALL SUB_20d4e(61, 139, 579, 199, 2)
  CALL SETAPEN&(13)
  zeile$ = "Preis der Tombola: Ein " + a_abc$(v_fcc%)
  CALL Zentriert(19)
  CALL SETAPEN&(9)
  FOR i% = 0 TO spieler_anzahl% - 1   ' v_3e4%, v_3e6%
    v_10c4% = i% * 15 + v_10c2%
    CALL SUB_20d4e(v_10c4% * 8 - 18, 172, v_10c4% * 8 + 89, 186, 1)
    CALL TextAn(23, v_10c4, spieler_name$(i%))
  NEXT i%
  v_10c6% = CINT(INT(RND * 2.8125) + 3.0625)
  CALL SUB_102cc()
  FOR v_100a% = 0 TO v_10c6%   ' v_3ec%, v_3ee%
    SOUND 220, 1, v_100a% + 180, 0   ' d0=v_100a% + 180 d1=180
    v_ffc% = v_100a% MOD spieler_anzahl%
    v_10c4% = v_ffc% * 15 + v_10c2%
    CALL SETAPEN&(10)
    CALL TextAn(23, v_10c4, spieler_name$(v_ffc%))
    CALL SUB_2247a(v_100a% * 10)
    CALL SETAPEN&(9)
    CALL TextAn(23, v_10c4, spieler_name$(v_ffc%))
  NEXT v_100a%
  CALL SETAPEN&(10)
  CALL TextAn(23, v_10c4, spieler_name$(v_ffc%))
  CALL SETAPEN&(9)
  a_ad6$(v_ffc%) = a_ad6$(v_ffc%) + CHR$(v_fca%)
  bild_tag%(v_fcc%) = tag%
  bild_ort%(v_fcc%) = 4
  bild_x%(v_10a6%) = 700
  tag_im_monat% = 1
  monat% = 0
  zeile$ = "Gewinner der Tombola ist " + spieler_name$(v_ffc%)
  CALL Zentriert(21)
  CALL SUB_102cc()
  CLS
  CALL SUB_0761c()
  RETURN
  a_8ce&(v_ff0%) = a_8ce&(v_ff0%) + 365
  IF NOT (0 = jahr% + 1 - (jahr% + 1) \ 4 * 4) THEN GOTO L_1b7d2
  a_8ce&(v_ff0%) = a_8ce&(v_ff0%) + 1
L_1b7d2:
  v_fd2! = PEEK(a5) * 1000 + INT(RND * tag%) + tag% + 4.476562
  zeile$ = "Geburtstag von " + spieler_name$(v_ff0% - 6)
  CALL SUB_21a30(19)
  PUT 270, 154, [a1+$4], v_d94, 0   ' d0=154 d1=PEEK(a5) * 1000 + INT(RND * tag%) + tag% + 4.476562 d5=0
  LINE 178, 162, 186, 181, 0   ' d0=0 d1=PEEK(a5) * 1000 + INT(RND * tag%) + tag% + 4.476562 d5=390
  LINE 445, 162, 453, 181, 0   ' d0=0 d1=PEEK(a5) * 1000 + INT(RND * tag%) + tag% + 4.476562 d5=390
  LINE 170, 182, 461, 182, 7   ' d0=7 d1=PEEK(a5) * 1000 + INT(RND * tag%) + tag% + 4.476562 d5=70
  FOR v_f9a% = 0 TO 15   ' v_3f4%, v_3f6%
    FOR v_10c8% = 0 TO 10   ' v_3fc%, v_3fe%
      PUT 174, v_f9a% + 158, a_cc4%(0, v_10c8% + 18), v_cc4, 0   ' d0=v_10c8% + 18 d1=18 d5=0
      PUT 441, v_f9a% + 158, a_cc4%(0, v_10c8% + 18), v_cc4, 0   ' d0=v_10c8% + 18 d1=18 d5=0
    NEXT v_10c8%
    LINE 174, v_f9a% + 157, 190, v_f9a% + 157, 0   ' d0=0 d1=157 d5=70
    LINE 441, v_f9a% + 157, 457, v_f9a% + 157, 0   ' d0=0 d1=157 d5=70
  NEXT v_f9a%
  CALL TextAn(22, 25, "Geschenk")
  CALL SUB_21808(v_fd2, 6, 0)
  zeile$ = v_59c$ + v_590$
  CALL TextAn(22, 46, zeile)
  geld!(v_ff0% - 6) = geld!(v_ff0% - 6) + v_fd2!
  CALL SUB_21af4(24)
  CALL SUB_035f0()
  RETURN

SUB_1bc30:
  IF NOT (4 < tageslohn!) THEN GOTO L_1bdac
  zeile$ = "Währungsreform !"
  CALL SUB_21a30(21)
  zeile$ = "Alle Vermögen werden auf 1/5 entwertet"
  CALL SUB_21a30(22)
  v_106e! = 1 - tageslohn!
  tageslohn! = 1
  FOR v_ffc% = 0 TO spieler_anzahl% - 1   ' v_404%, v_406%
    geld!(v_ffc%) = geld!(v_ffc%) * 1045220557
  NEXT v_ffc%
  CALL SUB_21af4(24)
L_1bdac:
  IF NOT (0.6 > tageslohn!) THEN GOTO L_1be96
  zeile$ = "Bankenkonkurs !"
  CALL SUB_21a30(21)
  zeile$ = "Inflationsschub"
  CALL SUB_21a30(22)
  v_106e! = 1 - tageslohn!
  tageslohn! = 1
  CALL SUB_21af4(24)
L_1be96:
  RETURN
L_1be98:   ' GOSUB-Ziel
  dateiname = 0
L_1bea2:
  IF NOT (0 = PEEK(a5)) THEN GOTO L_1c022
  CLS
  LOCATE 10, 28
  PRINT #0, 10
  v_5d8$ = "DF0:          "
  CALL SUB_21350(10, 40, 16, v_5d8, 5)
  dateiname$ = v_5c6$
  CALL TextAn(5, 30, "Daten-Disk einlegen!")
  CALL SUB_102cc(?)
  CALL SUB_2247a(4000)
  WINDOW ?, 2, 31, 0   ' d0=2 d1=10 d5=0
  GOTO L_1bea2
L_1c022:
  RETURN
  CALL SUB_20418(tag)
  GOSUB L_1be98
  IF NOT (1 = v_f52%) THEN GOTO L_1c062
  ERASE    ' 
L_1c062:
  RT[$90] = 79
  OPEN RT[$90], #1, dateiname$
  FOR i% = 0 TO 3   ' v_40c%, v_40e%
    RT[$9e] = 119
    PRINT #1, geld!(i%), ort%(i%), a_880%(i%), reisefaktor%(i%), kredit_tag%(i%), kredit%(i%), spieler_name$(i%), reiseroute$(i%)
  NEXT i%
  FOR i% = 0 TO 7   ' v_414%, v_416%
    RT[$9e] = 119
    PRINT #1, a_ad6$(i%), reisezeit%(i%), a_984%(i%)
    FOR v_fc4% = 0 TO 1   ' v_41c%, v_41e%
      RT[$9e] = 119
      PRINT #1, a_8e8%(i%, v_fc4%)
    NEXT v_fc4%
  NEXT i%
  FOR v_fc4% = 0 TO 3   ' v_424%, v_426%
    FOR v_fc6% = 0 TO 11   ' v_42c%, v_42e%
      FOR v_109e% = 0 TO 2   ' v_434%, v_436%
        RT[$9e] = 119
        PRINT #1, plantage_feld%(v_fc4%, v_fc6%, v_109e%)
      NEXT v_109e%
      RT[$9e] = 119
      PRINT #1, lohn%(v_fc4%, v_fc6%)
    NEXT v_fc6%
    FOR i% = 0 TO 4   ' v_43c%, v_43e%
      RT[$9e] = 119
      PRINT #1, a_ba6%(v_fc4%, i%)
      FOR v_10ca% = 0 TO 13   ' v_444%, v_446%
        RT[$9e] = 119
        PRINT #1, a_936&(v_10ca%, i%, v_fc4%)
      NEXT v_10ca%
    NEXT i%
    FOR i% = 0 TO 14   ' v_44c%, v_44e%
      RT[$9e] = 119
      PRINT #1, kursverlauf!(v_fc4%, i%)
    NEXT i%
    FOR i% = 0 TO 17   ' v_454%, v_456%
      RT[$9e] = 119
      PRINT #1, letzter_besuch%(i%, v_fc4%)
    NEXT i%
  NEXT v_fc4%
  RT[$9e] = 119
  PRINT #1, tag, spieler_anzahl, tageslohn, v_1072, monat, v_f96, tag_im_monat, spieler, stadt, plantagenstadt, plantage, jahr, zinssatz, v_f60
  FOR i% = 0 TO 40   ' v_45c%, v_45e%
    RT[$9e] = 119
    PRINT #1, bild_wert&(i%), bild_ort%(i%), bild_tag%(i%), bild_x%(i%), bild_y%(i%), bild_epoche%(i%)
  NEXT i%
  FOR i% = 0 TO 13   ' v_464%, v_466%
    RT[$9e] = 119
    PRINT #1, a_8ce&(i%)
  NEXT i%
  FOR i% = 0 TO 4   ' v_46c%, v_46e%
    RT[$9e] = 119
    PRINT #1, kurs!(i%), a_a06!(i%)
  NEXT i%
  FOR i% = 0 TO 4   ' v_474%, v_476%
    FOR v_fc4% = 0 TO 11   ' v_47c%, v_47e%
      RT[$9e] = 119
      PRINT #1, arbeiter%(i%, v_fc4%)
    NEXT v_fc4%
  NEXT i%
  FOR i% = 0 TO 5   ' v_484%, v_486%
    RT[$9e] = 119
    PRINT #1, a_a3a%(i%)
  NEXT i%
  FOR i% = 0 TO 14   ' v_48c%, v_48e%
    RT[$9e] = 119
    PRINT #1, dollarverlauf!(i%)
  NEXT i%
  FOR v_fb8% = 0 TO 11   ' v_494%, v_496%
    RT[$9e] = 119
    PRINT #1, a_7b0$(v_fb8%)
  NEXT v_fb8%
  CLOSE #1
  CLS
  WINDOW 2, 31, 0   ' d0=2 d5=0
  CALL TextAn(6, 35, "Spielende ?")
  antwort% = 0
  CALL JaNein(36, 8)
  IF NOT (0 = antwort%) THEN GOTO L_1ccc0
  ' asm: jmp      $10(a4)
L_1ccc0:
  CLS
  LOCATE 10, 30
  PRINT #0, 20
  CALL SUB_102cc(?)
  CALL SUB_2247a(4000)
  IF NOT (1 = v_f52%) THEN GOTO L_1cd76
  DIM a_e64%(2363)
L_1cd76:
  RETURN

SUB_1cd78:
  IF NOT (0 = antwort%) THEN GOTO L_1cd90
  GOSUB L_1be98
L_1cd90:
  IF NOT (1 = v_f52%) THEN GOTO L_1cdac
  ERASE    ' 
L_1cdac:
  pfad$ = dateiname$ + CHR$(0)
  CALL SUB_22054(pfad)
  IF NOT (0 = v_f58%) THEN GOTO L_1dbae
  RT[$90] = 73
  OPEN RT[$90], #1, dateiname$
  FOR i% = 0 TO 3   ' v_49c%, v_49e%
    RT[$aa] = 1
    g_572 = 0
    g_578 = 0
    INPUT #RT[$aa], g_564, g_568, g_56a, g_56c, g_56e, g_570, g_572, g_578
    geld!(i%) = g_564&
    ort%(i%) = g_568%
    a_880%(i%) = g_56a%
    reisefaktor%(i%) = g_56c%
    kredit_tag%(i%) = g_56e%
    kredit%(i%) = g_570%
    SWAP_STR ?, g_572   ' d0=g_572 d1=g_570% d5=1
    g_572 = 0
    SWAP_STR ?, g_578   ' d0=g_578 d1=g_572 d5=1
    g_578 = 0
  NEXT i%
  FOR i% = 0 TO 7   ' v_4a4%, v_4a6%
    RT[$aa] = 1
    g_564 = 0
    INPUT #RT[$aa], g_564, g_56a, g_56c
    SWAP_STR ?, g_564   ' d0=g_564 d1=9 d5=1
    g_564 = 0
    reisezeit%(i%) = g_56a%
    a_984%(i%) = g_56c%
    FOR v_fc4% = 0 TO 1   ' v_4ac%, v_4ae%
      INPUT #1, g_564
      a_8e8%(i%, v_fc4%) = g_564%
    NEXT v_fc4%
  NEXT i%
  FOR v_fc4% = 0 TO 3   ' v_4b4%, v_4b6%
    FOR v_fc6% = 0 TO 11   ' v_4bc%, v_4be%
      FOR v_109e% = 0 TO 2   ' v_4c4%, v_4c6%
        INPUT #1, g_564
        plantage_feld%(v_fc4%, v_fc6%, v_109e%) = g_564%
      NEXT v_109e%
      INPUT #1, g_564
      lohn%(v_fc4%, v_fc6%) = g_564%
    NEXT v_fc6%
    FOR i% = 0 TO 4   ' v_4cc%, v_4ce%
      INPUT #1, g_564
      a_ba6%(v_fc4%, i%) = g_564%
      FOR v_10ca% = 0 TO 13   ' v_4d4%, v_4d6%
        INPUT #1, g_564
        a_936&(v_10ca%, i%, v_fc4%) = g_564&
      NEXT v_10ca%
    NEXT i%
    FOR i% = 0 TO 14   ' v_4dc%, v_4de%
      INPUT #1, g_564
      kursverlauf!(v_fc4%, i%) = g_564&
    NEXT i%
    FOR i% = 0 TO 17   ' v_4e4%, v_4e6%
      INPUT #1, g_564
      letzter_besuch%(i%, v_fc4%) = g_564%
    NEXT i%
  NEXT v_fc4%
  INPUT #1, g_564, g_566, g_568, g_56c, g_56e, g_570, g_572, g_574, g_576, g_578, g_57a, g_57c, g_57e, g_582
  tag = g_564%
  spieler_anzahl = g_566%
  tageslohn = g_568&
  v_1072 = g_56c%
  monat = g_56e%
  v_f96 = g_570%
  tag_im_monat = g_572%
  spieler = g_574%
  stadt = g_576%
  plantagenstadt = g_578%
  plantage = g_57a%
  jahr = g_57c%
  zinssatz = g_57e&
  v_f60 = g_582%
  FOR i% = 0 TO 40   ' v_4ec%, v_4ee%
    INPUT #1, g_564, g_568, g_56a, g_56c, g_56e, g_570
    bild_wert&(i%) = g_564&
    bild_ort%(i%) = g_568%
    bild_tag%(i%) = g_56a%
    bild_x%(i%) = g_56c%
    bild_y%(i%) = g_56e%
    bild_epoche%(i%) = g_570%
  NEXT i%
  FOR i% = 0 TO 13   ' v_4f4%, v_4f6%
    INPUT #1, g_564
    a_8ce&(i%) = g_564&
  NEXT i%
  FOR i% = 0 TO 4   ' v_4fc%, v_4fe%
    INPUT #1, g_564, g_568
    kurs!(i%) = g_564&
    a_a06!(i%) = g_568&
  NEXT i%
  FOR i% = 0 TO 4   ' v_504%, v_506%
    FOR v_fc4% = 0 TO 11   ' v_50c%, v_50e%
      INPUT #1, g_564
      arbeiter%(i%, v_fc4%) = g_564%
    NEXT v_fc4%
  NEXT i%
  FOR i% = 0 TO 5   ' v_514%, v_516%
    INPUT #1, g_564
    a_a3a%(i%) = g_564%
  NEXT i%
  FOR i% = 0 TO 14   ' v_51c%, v_51e%
    INPUT #1, g_564
    dollarverlauf!(i%) = g_564&
  NEXT i%
  FOR v_fb8% = 0 TO 11   ' v_524%, v_526%
    v_5de$ = INPUT$(1, #1)
    a_7b0$(v_fb8%) = INPUT$(400, #1)
    v_5de$ = INPUT$(2, #1)
  NEXT v_fb8%
  CLOSE #1
  GOTO L_1dbe4
L_1dbae:
  pfad$ = "Vermeerdisk fehlt!"
  CALL SUB_08ff8()
  GOTO L_1cd78
L_1dbe4:
  IF NOT (0 = antwort%) THEN GOTO L_1dc9a
  WINDOW 2, 31, 0   ' d0=2 d5=0
  CLS
  LOCATE 10, 30
  PRINT #0, 20
  CALL SUB_102cc(?)
  CALL SUB_2247a(4000)
L_1dc9a:
  IF NOT (1 = v_f52%) THEN GOTO L_1dcc6
  DIM a_e64%(2363)
L_1dcc6:
  RETURN
L_1dcc8:   ' GOSUB-Ziel
  CLS
  CALL LOADRGB4(VARPTR(palette%(32)), 16)
  LINE 23, 9, 616, 10, 5   ' d0=5 d5=198
  v_10c0% = 0
  GOSUB L_1a806
  v_10c0% = 617
  GOSUB L_1a806
  LINE 314, 5, 320, 3, 14   ' d0=14 d5=70
  LINE 320, 3, 326, 5, 14   ' d0=14 d5=70
  LINE 326, 5, 320, 7, 14   ' d0=14 d5=70
  LINE 320, 7, 314, 5, 14   ' d0=14 d5=70
  v_10cc% = 0
  IF NOT (1 < spieler_anzahl%) THEN GOTO L_1defc
  v_10cc% = spieler%
  v_1094% = spieler%
  CALL SUB_1577a()
  FOR i% = 0 TO spieler_anzahl% - 2   ' v_52c%, v_52e%
    v_1094% = i%
    CALL SUB_1577a()
    IF NOT (a_b0a%(i%) > a_b0a%(v_10cc%)) THEN GOTO L_1dede
    v_10cc% = i%
L_1dede:
  NEXT i%
L_1defc:
  CALL SETAPEN&(4)
  zeile$ = "Mein Testament"
  CALL SUB_21a30(4)
  zeile$ = "Aus dem Kreise meiner Nachkommen bestimme ich"
  CALL SUB_21a30(6)
  zeile$ = "Zum alleinigen Erben und wÜrdigen Nachfolger"
  CALL SUB_21a30(8)
  zeile$ = spieler_name$(v_10cc%)
  CALL SUB_21a30(10)
  zeile$ = "Weiter bestimme ich, da" + CHR$(223) + " ein Drittel meines Nachlasses"
  CALL SUB_21a30(12)
  zeile$ = "dazu verwendet wird, alle Kunstwerke meiner"
  CALL SUB_21a30(14)
  zeile$ = "verschwundenen Sammlung an einem Ort"
  CALL SUB_21a30(16)
  zeile$ = "der Nachwelt zu erhalten."
  CALL SUB_21a30(18)
  CALL TextAn(21, 45, "gez. Walther von GrÜnschild")
  CALL TextAn(23, 45, "alias Vico Vermeer")
  CALL SUB_102cc()
  v_10aa% = 1
L_1e302:
  IF NOT (1 = 1) THEN GOTO L_1e36e
  v_10aa% = CINT(RND * 2.71875)
  PRESET CINT(RND * 4.124023), CINT(RND * 3.638672), v_10aa%   ' d0=v_10aa% d5=8
  GOTO L_1e302
L_1e36e:
  RETURN
  v_10ce% = CINT(INT(RND * 2.828125))
  a_8ce&(3) = a_8ce&(3) + v_10ce% + 12
  zeile$ = "Telegramm"
  CALL SUB_21a30(19)
  IF v_10ce% + 1 >= 0 THEN GOTO L_1e422
  ERROR 5
L_1e422:
  IF flags_eq? THEN GOTO L_1e494
  IF d0? > 88 THEN GOTO L_1e494
  ' asm: jmp      (a1)
L_1e494:
  CALL SUB_21af4(24)
  CALL SUB_035f0()
  RETURN
  v_10c6% = CINT(INT(RND * 2.53125))
  zeile$ = a_748$(v_10ce% + 4) + text$(v_10c6% + 5)
  CALL SUB_21a30(21)
  zeile$ = a_748$(v_10ce% + 12)
  CALL SUB_21a30(22)
  zeile$ = "Etwas Geduld!"
  CALL SUB_21a30(23)
  FOR v_fc8% = 0 TO spieler_anzahl% - 1   ' v_534%, v_536%
    FOR i% = 0 TO 2   ' v_53c%, v_53e%
      IF NOT (3 = v_10ce%) THEN GOTO L_1e6ca
      v_ffc% = plantage_feld%(v_fc8%, v_10c6%, i%)
      plantage_feld%(v_fc8%, v_10c6%, i%) = (10000 < v_ffc%) * 10000 + (v_ffc% MOD 1000)
      GOTO L_1e82e
L_1e6ca:
      v_f74% = (v_fc8% + 1) * 10 + 40
      FOR v_f56% = 0 TO 19   ' v_544%, v_546%
        FOR v_108e% = 1 TO 20   ' v_54c%, v_54e%
          v_1044% = PEEK([a5+$2])
          IF NOT (9 < v_1044%) THEN GOTO L_1e7c8
          MID_ASSIGN    ' d0=1 d1=v_f56% * 20 + v_108e% d5=1
L_1e7c8:
        NEXT v_108e%
      NEXT v_f56%
      plantage_feld%(v_fc8%, v_10c6%, i%) = -1
L_1e82e:
    NEXT i%
  NEXT v_fc8%
  RETURN
  v_5e4 = 0
  v_5ea = 0
  v_10c6% = CINT(INT(RND * 2))
  IF NOT (1 = v_10c6%) THEN GOTO L_1e8b8
  v_10c6% = 11
L_1e8b8:
  IF NOT (0 = tag% MOD 2) THEN GOTO L_1e930
  zeile$ = "Lagerhausbrand in " + text$(v_10c6% + 4)
  GOTO L_1e992
L_1e930:
  zeile$ = "Raub im " + text$(v_10c6% + 4) + "er Lager"
L_1e992:
  CALL SUB_21a30(20)
  v_1050% = CINT(INT(RND * spieler_anzahl%))
  v_10d0! = RND / 2
  v_10d4% = 0
  FOR i% = 1 TO 4   ' v_554%, v_556%
    IF NOT (0 < a_936&(v_10c6%, i%, v_1050%)) THEN GOTO L_1ec0c
    v_10d4% = 1
    v_10d6& = CINT(a_936&(v_10c6%, i%, v_1050%) * v_10d0!)
    IF NOT (3 > i%) THEN GOTO L_1eb2e
    v_5e4$ = v_5e4$ + "  " + text$(i% + 34) + " " + STR$(v_10d6&) + " cwt"
    GOTO L_1ebb4
L_1eb2e:
    v_5ea$ = v_5ea$ + "  " + text$(i% + 34) + " " + STR$(v_10d6&) + " cwt"
L_1ebb4:
    a_936&(v_10c6%, i%, v_1050%) = a_936&(v_10c6%, i%, v_1050%) - v_10d6&
L_1ec0c:
  NEXT i%
  IF NOT (1 = v_10d4%) THEN GOTO L_1ed02
  zeile$ = spieler_name$(v_1050%) + " hat verloren:"
  CALL SUB_21a30(21)
  zeile$ = v_5e4$
  CALL SUB_21a30(22)
  zeile$ = v_5ea$
  CALL SUB_21a30(23)
L_1ed02:
  RETURN
  v_10c6% = CINT(INT(RND * 2))
  zeile$ = "Verunsicherung am " + text$(v_10c6% + 4 + -((0 < v_10c6%) * 10)) + "er Terminmarkt"
  CALL SUB_21a30(21)
  IF (0 < a_8ce&(v_10c6% + 10) AND 0 < a_8ce&(v_10c6%)) = 0 THEN GOTO L_1eee8
  zeile$ = text$(34 + a_8ce&(v_10c6% + 10)) + "-Termingeschäft geplatzt"
  CALL SUB_21a30(22)
  a_8ce&(v_10c6%) = -1
L_1eee8:
  RETURN
  v_ffc% = CINT(INT(RND * 2.59375))
  zeile$ = "Unruhen in " + text$(v_ffc% + 5 + (9 < v_ffc%))
  CALL SUB_21a30(21)
  v_f9a% = CINT(INT(RND * spieler_anzahl%))
  IF arbeiter%(v_f9a%, v_ffc%) = 0 THEN GOTO L_1f0e2
  zeile$ = "Arbeiter von " + spieler_name$(v_f9a%) + " streiken"
  CALL SUB_21a30(23)
  arbeiter%(4, v_ffc%) = arbeiter%(v_f9a%, v_ffc%) + arbeiter%(4, v_ffc%)
  arbeiter%(v_f9a%, v_ffc%) = 0
L_1f0e2:
  RETURN
  v_ffc% = CINT(INT(RND * 2.25))
  v_f62! = kurs!(v_ffc%) * 1045220557
  zeile$ = "Hohe Verluste der " + text$(v_ffc% + 44) + "-Linie!"
  CALL SUB_21a30(21)
  CALL SUB_21808(v_f62, 5, 2)
  zeile$ = "Aktie fällt um " + v_59c$ + v_590$
  CALL SUB_21a30(22)
  kurs!(v_ffc%) = kurs!(v_ffc%) - v_f62!
  RETURN
  IF NOT (35 > v_1072%) THEN GOTO L_1f31c
  v_1072% = CINT(45 + INT(RND * 2.3125) - 2.5625)
  zeile$ = "Inflationberuhigung"
  CALL SUB_21a30(21)
  GOTO L_1f3ba
L_1f31c:
  v_1072% = 25
  zeile$ = "Steigerung der Inflation"
  CALL SUB_21a30(21)
  zeile$ = "von Banken erwartet"
  CALL SUB_21a30(22)
L_1f3ba:
  RETURN
  v_10c6% = CINT(INT(RND * spieler_anzahl%))
  zeile$ = "Spende fÜr Gemäldesammlung"
  CALL SUB_21a30(20)
  IF NOT (0 < PEEK(a5)) THEN GOTO L_1f5be
  zeile$ = "Die Sammlung von " + spieler_name$(v_10c6%)
  CALL SUB_21a30(21)
  v_ffc% = CINT(INT(RND * 2.4375 + 2.125) * 4.476562)
  zeile$ = "erhält eine Spende von " + STR$(v_ffc%) + v_590$
  CALL SUB_21a30(22)
  geld!(v_10c6%) = geld!(v_10c6%) + v_ffc%
L_1f5be:
  RETURN
  v_10c6% = CINT(INT(RND * spieler_anzahl%))
  zeile$ = a_748$(v_10ce%) + " " + spieler_name$(v_10c6%)
  CALL SUB_21a30(21)
  zeile$ = a_748$(v_10ce% + 8) + STR$(a_762%(v_10ce%)) + v_590$
  CALL SUB_21a30(22)
  geld!(v_10c6%) = geld!(v_10c6%) + a_762%(v_10ce%)
  RETURN
  v_10c6% = CINT(INT(RND * spieler_anzahl%))
  zeile$ = "Wertvolles Gemälde gestohlen!"
  CALL SUB_21a30(21)
  IF NOT (jahr% - 1915 < PEEK(a5)) THEN GOTO L_1f9e2
  zeile$ = "Aus der Sammlung von " + spieler_name$(v_10c6%)
  CALL SUB_21a30(22)
  CALL SUB_21be8(v_10c6, PEEK(a5))
  CALL SUB_21dac(v_10c6, PEEK(a5))
  a_ad6$(4) = a_ad6$(4) + CHR$(v_fca%)
  zeile$ = "wurde ein " + a_abc$(v_fcc%) + " gestohlen"
  CALL SUB_21a30(23)
L_1f9e2:
  RETURN

SUB_1f9e4:
  v_f6e% = 0
  FOR i% = 80 TO 119   ' v_55c%, v_55e%
    INSTR    ' d0=1 d5=1
    v_f6e% = (0 < 1) + v_f6e%
  NEXT i%
  IF (5110 < tag% OR 0 = v_f6e%) = 0 THEN GOTO L_1faa2
  GOSUB L_1dcc8
L_1faa2:
  v_f6e% = CINT(INT(RND * (PEEK(a5) - 1)) + 1.875)
  CALL SUB_21be8(4, v_f6e)
  CALL SUB_21dac(4, v_f6e)
  RETURN
  ' asm: jmp      $10(a4)

SUB SUB_1fb5e(p1, p2, p3, p4, p5) STATIC
  PATTERN -1   ' d0=-1 d5=1
  FOR g_c$ = 1 TO p5   ' g_4$, g_6!
    PATTERN 21845   ' d0=21845 d5=1
    LINE g_c$ * 2 + p1, p2 + g_c$, g_c$ * 2 + p1, p4 - g_c$, 12   ' d0=12 d1=g_c$ d5=-65466
    LINE -(g_c$ * 2) + p3, p2 + g_c$, -(g_c$ * 2) + p3, p4 - g_c$, 12   ' d0=12 d1=g_c$ d5=-65466
    LINE g_c$ * 2 + p1 + 1, p2 + g_c$, g_c$ * 2 + p1 + 1, p4 - g_c$, 12   ' d0=12 d1=g_c$ d5=-65466
    LINE -(g_c$ * 2) + p3 - 1, p2 + g_c$, -(g_c$ * 2) + p3 - 1, p4 - g_c$, 12   ' d0=12 d1=g_c$ d5=-65466
    PATTERN -13108   ' d0=-13108 d1=g_c$ d5=1
    LINE g_c$ * 2 + p1 - 2, p2 + g_c$, -(g_c$ * 2) + p3 + 2, p2 + g_c$, 12   ' d0=12 d1=g_c$ d5=-65466
    LINE g_c$ * 2 + p1 - 2, p4 - g_c$, -(g_c$ * 2) + p3 + 2, p4 - g_c$, 12   ' d0=12 d1=g_c$ d5=-65466
  NEXT g_c$
  IF NOT (0 = v_f52%) THEN GOTO L_1feb8
  LINE g_c$ * 2 + p1 - 2, p2 + g_c$, -(g_c$ * 2) + p3 + 2, p4 - g_c$, 3   ' d0=3 d1=g_c$ d5=-65082
L_1feb8:
  PATTERN -1   ' d0=-1 d5=1
  LINE p3, p2, p3, p4, 5   ' d0=5 d5=-65466
  LINE p3 - 1, p2, p3 - 1, p4, 5   ' d0=5 d1=1 d5=-65466
  LINE p1, p2, p1, p4, 9   ' d0=9 d1=1 d5=-65466
  LINE p1 + 1, p2, p1 + 1, p4, 9   ' d0=9 d1=1 d5=-65466
  LINE g_c$ * 2 + p1, p2 + g_c$, g_c$ * 2 + p1, p4 - g_c$, 5   ' d0=5 d1=g_c$ d5=-65466
  LINE g_c$ * 2 + p1 + 1, p2 + g_c$, g_c$ * 2 + p1 + 1, p4 - g_c$, 5   ' d0=5 d1=g_c$ d5=-65466
  LINE -(g_c$ * 2) + p3, p2 + g_c$, -(g_c$ * 2) + p3, p4 - g_c$, 9   ' d0=9 d1=g_c$ d5=-65466
  LINE -(g_c$ * 2) + p3 - 1, p2 + g_c$, -(g_c$ * 2) + p3 - 1, p4 - g_c$, 9   ' d0=9 d1=g_c$ d5=-65466
  LINE p1, p4, p3, p4, 5   ' d0=5 d1=g_c$ d5=-65466
  LINE p1, p2, p3, p2, 9   ' d0=9 d1=g_c$ d5=-65466
  LINE g_c$ * 2 + p1 + 1, p2 + g_c$, -(g_c$ * 2) + p3 - 1, p2 + g_c$, 5   ' d0=5 d1=g_c$ d5=-65466
  LINE g_c$ * 2 + p1 + 1, p4 - g_c$, -(g_c$ * 2) + p3 - 1, p4 - g_c$, 9   ' d0=9 d1=g_c$ d5=-65466
  RETURN
END SUB

SUB SUB_20236(p1) STATIC
  g_4$ = 1918
  IF NOT (2 >= v_108c%) THEN GOTO L_202aa
  v_108c% = v_108c% + 12
  g_4$ = 1917
L_202aa:
  g_6! = INT(g_4$ / 100)
  g_a! = g_6! / 4 + (2 - g_6!)
  g_e! = INT((v_108c% + 1) * 30.6001)
  g_12$ = INT(g_4$ / 4)
  a_8ce&(p1 + 6) = CINT(INT(g_12$ + g_e! + g_a! + v_fe8% - 530 + (g_4$ - 1918) * 365))
  IF NOT (0 = a_8ce&(p1 + 6)) THEN GOTO L_2040a
  a_8ce&(p1 + 6) = 365
L_2040a:
  RETURN
END SUB

SUB SUB_20418(p1) STATIC
  v_fea% = CINT(2 + p1) - CINT(2 + p1) \ CINT(7) * CINT(7)
  g_4$ = v_f4e! + 1056964608 + p1
  g_8! = INT((g_4$ - 11.780716) / 7.057316)
  g_c$ = -INT(g_8! / 4) + (g_4$ + 1 + g_8!)
  g_10! = g_c$ + 1524
  g_14! = INT((g_10! - 122.099998) / 365.25)
  g_18! = INT(g_14! * 365.25)
  g_1c! = INT((g_10! - g_18!) / 30.6001)
  v_fe8% = CINT(-INT(g_1c! * 30.6001) + (g_10! - g_18!))
  IF NOT (13.5 > g_1c!) THEN GOTO L_20606
  g_1c! = g_1c! - 1
L_20606:
  IF NOT (13.5 < g_1c!) THEN GOTO L_2063a
  g_1c! = g_1c! - 13
L_2063a:
  v_fec% = CINT(g_1c!)
  IF NOT (2.5 < g_1c!) THEN GOTO L_2067a
  g_14! = g_14! - 4716
L_2067a:
  IF NOT (2.5 > g_1c!) THEN GOTO L_206ae
  g_14! = g_14! - 4715
L_206ae:
  jahr% = CINT(g_14!)
  RETURN
END SUB

SUB JaNein(p1, p2) STATIC
  v_fc0% = 0
  g_8! = antwort%
  CALL SUB_223b2()
  CALL TextAn(p2, p1, " JA \NEIN")
  GOSUB L_2090e
L_2077e:
  IF (0 = g_a! AND 13 <> v_fc0%) = 0 THEN GOTO L_2090a
  CALL SUB_211fc()
  g_a! = v_fbe%
  IF (v_fbc% < p2 * 8 AND (v_fbc% > (p2 - 1) * 8 AND (v_fba% < (p1 + 10) * 8 AND (v_fba% > p1 * 8 AND 0 = g_a!)))) = 0 THEN GOTO L_2087e
  antwort% = v_fba% > (p1 + 4) * 8
  IF NOT (antwort% <> g_8!) THEN GOTO L_20874
  GOSUB L_2090e
L_20874:
  g_8! = antwort%
L_2087e:
  IF NOT (13 < v_fc0%) THEN GOTO L_208ac
  antwort% = 30 = v_fc0%
  GOSUB L_2090e
  v_fc0% = 0
L_208ac:
  IF (4 = v_fc2% OR 8 = v_fc2%) = 0 THEN GOTO L_20906
  antwort% = 8 = v_fc2%
  GOSUB L_2090e
  CALL SUB_2247a(150)
L_20906:
  GOTO L_2077e
L_2090a:
  GOTO L_20a54
L_2090e:   ' GOSUB-Ziel
  CALL SETAPEN&((0 = antwort%) + 9)
  CALL TextAn(p2, p1, " JA ")
  CALL SETAPEN&((0 <> antwort%) + 9)
  CALL TextAn(p2, p1 + 5, "NEIN")
  RETURN
L_20a54:
  CALL SUB_223b2()
  g_a! = 0
  CALL SETAPEN&(9)
  CALL TextAn(p2, p1, "         ")
  RETURN
END SUB

SUB Loeschen(p1, p2, p3, p4) STATIC
  CALL SETAPEN!(0)
  CALL RECTFILL(p1 * 8 - 12, p2 * 8 - 12, (p3 + p1) * 8 + 7, (p2 + p4) * 8 + 4)
  CALL SETAPEN!(9)
  RETURN
END SUB

SUB Zentriert(p1) STATIC
  CALL TextAn(p1, (-PEEK(a5) + 79) \ 2, zeile)
  RETURN
END SUB

SUB SUB_20d4e(p1, p2, p3, p4, p5) STATIC
  LINE p3, p2, p3, p4, 5   ' d0=5 d5=-65466
  LINE p3 - 1, p2, p3 - 1, p4, 5   ' d0=5 d1=1 d5=-65466
  LINE p1, p2, p3, p2, 9   ' d0=9 d1=1 d5=-65466
  LINE p1, p2, p1, p4, 9   ' d0=9 d1=1 d5=-65466
  LINE p1 + 1, p2, p1 + 1, p4, 9   ' d0=9 d1=1 d5=-65466
  LINE p1, p4, p3, p4, 5   ' d0=5 d1=1 d5=-65466
  FOR g_c$ = 1 TO p5   ' g_4$, g_6!
    LINE g_c$ * 2 + p1, p2 + g_c$, -(g_c$ * 2) + p3, p4 - g_c$, 6   ' d0=6 d1=g_c$ d5=-65338
    LINE g_c$ * 2 + p1 + 1, p2 + g_c$, -(g_c$ * 2) + p3 - 1, p4 - g_c$, 6   ' d0=6 d1=g_c$ d5=-65338
  NEXT g_c$
  LINE g_c$ * 2 + p1 + 1, p2 + g_c$, -(g_c$ * 2) + p3 - 1, p2 + g_c$, 5   ' d0=5 d1=g_c$ d5=-65466
  LINE g_c$ * 2 + p1, p2 + g_c$, g_c$ * 2 + p1, p4 - g_c$, 5   ' d0=5 d1=g_c$ d5=-65466
  LINE g_c$ * 2 + p1 + 1, p2 + g_c$, g_c$ * 2 + p1 + 1, p4 - g_c$, 5   ' d0=5 d1=g_c$ d5=-65466
  LINE g_c$ * 2 + p1 + 1, p4 - g_c$, -(g_c$ * 2) + p3 - 1, p4 - g_c$, 9   ' d0=9 d1=g_c$ d5=-65466
  LINE -(g_c$ * 2) + p3, p2 + g_c$, -(g_c$ * 2) + p3, p4 - g_c$, 9   ' d0=9 d1=g_c$ d5=-65466
  LINE -(g_c$ * 2) + p3 - 1, p2 + g_c$, -(g_c$ * 2) + p3 - 1, p4 - g_c$, 9   ' d0=9 d1=g_c$ d5=-65466
  RETURN
END SUB

SUB SUB_211fc() STATIC
  v_fc0% = 0
  v_5f0$ = INKEY$
  IF PEEK(a5) = 0 THEN GOTO L_21298
  v_fc0% = PEEK([a5+$2])
L_21298:
  FN_MOUSE    ' d0=1
  v_fba% = MOUSE(1)
  FN_MOUSE    ' d0=2
  v_fbc% = MOUSE(2)
  FN_MOUSE    ' d0=0
  v_fbe% = MOUSE(0)
  FN_STICK    ' d0=3
  FN_STICK -1 = STICK(3)   ' d0=3 d1=-1
  FN_STICK -((1 = STICK(3)) * 2) + (-1 = STICK(3))   ' d0=2 d1=2
  FN_STICK -((-1 = STICK(2)) * 4) + (-((1 = STICK(3)) * 2) + (-1 = STICK(3)))   ' d0=2 d1=4
  v_fc2% = -((1 = STICK(2)) * 8) + (-((-1 = STICK(2)) * 4) + (-((1 = STICK(3)) * 2) + (-1 = STICK(3))))
  FN_STRIG v_fbe%   ' d0=2 d1=8
  v_fbe% = STRIG(2) * 2 + v_fbe%
  RETURN
END SUB

SUB SUB_21350(p1, p2, p3, p4, p5) STATIC
  g_c = LEFT$([a6+$c], p3 + 1)
  LOCATE p1, p2
  PRINT #0, g_c
  LOCATE p1, p2 - 1 + p5
  PRINT #0, CHR$(95)
L_21478:
  IF NOT (CHR$(13) <> g_12) THEN GOTO L_216f4
  g_12 = 0
L_214b0:
  IF NOT (0 = 0) THEN GOTO L_214e4
  g_12 = UCASE$(INKEY$)
  GOTO L_214b0
L_214e4:
  IF (1 < p5 AND CHR$(8) = g_12) = 0 THEN GOTO L_21602
  LOCATE p1, p2
  POKEW [a6+$8], p5 - 1
  MID_ASSIGN    ' d0=2 d1=g_c d5=-65533
  PRINT #0, LEFT$(g_c, p5), CHR$(8), CHR$(95), 1
L_21602:
  IF (p3 >= p5 AND CHR$(32) > g_12) = 0 THEN GOTO L_216f0
  LOCATE p1, p2
  MID_ASSIGN    ' d0=1 d1=p5 d5=-65533
  PRINT #0, LEFT$(g_c, p5), CHR$(95)
  POKEW [a6+$8], p5 + 1
L_216f0:
  GOTO L_21478
L_216f4:
  PRINT #0, CHR$(8)
  v_5c6 = 0
  FOR g_18! = 1 TO p3   ' g_4$, g_6!
    g_12 = MID$(g_c, 1, g_18!)
    IF (p5 <> g_18! AND g_12 <> " ") = 0 THEN GOTO L_217dc
    v_5c6$ = v_5c6$ + g_12
L_217dc:
  NEXT g_18!
  RETURN
END SUB

SUB SUB_21808(p1, p2, p3) STATIC
  v_59c$ = STRING$(p2, 32)
  IF NOT (0 = p3) THEN GOTO L_2189e
  POKEL [a6+$10], FIX(p1)
L_2189e:
  g_4 = STR$(p1)
  IF NOT (0 <= p1) THEN GOTO L_21900
  g_4 = RIGHT$(?, PEEK(a5) - 1)
L_21900:
  INSTR    ' d0=1
  g_a! = 1
  IF (0 < p3 AND 0 = g_a!) = 0 THEN GOTO L_219ce
  g_4 = ? + STRING$(p3, PEEK([a5+$2]))
  INSTR    ' d0=1 d1=PEEK([a5+$2])
  g_a! = 1
L_219ce:
  IF (0 = p3 AND 0 = g_a!) = 0 THEN GOTO L_21a02
  g_a! = p2
L_21a02:
  STR_OP74    ' d0=g_a! + p3 d1=p3
  RETURN
END SUB

SUB SUB_21a30(p1) STATIC
  LOCATE p1, (-PEEK(a5) + 80) \ 2
  PRINT #0, zeile
  RETURN
END SUB

SUB SUB_21af4(p1) STATIC
  STR_OP87    ' d0=6
  zeile = 45
  zeile = 83
  zeile = 84
  zeile = 79
  zeile = 80
  zeile = 45
  CALL SUB_21a30(p1)
  CALL SUB_223b2()
L_21b90:
  FN_MOUSE 0 = 0   ' d0=0
  FN_STRIG 0 = MOUSE(0) AND 0 = 0   ' d0=2 d1=0
  IF (0 = STRIG(2) AND (0 = MOUSE(0) AND 0 = 0)) = 0 THEN GOTO L_21bda
  GOTO L_21b90
L_21bda:
  RETURN
END SUB

SUB SUB_21be8() STATIC
  v_fca% = PEEK([a5+$2])
  v_fcc% = v_fca% MOD 40
  v_10a6% = v_fcc% + 1
  RETURN
END SUB

SUB SUB_21caa(p1) STATIC
  CALL SUB_20418(p1)
  g_4$ = v_fe8%
  CALL SUB_21808(g_4, 2, 0)
  v_5a8$ = v_59c$ + ". " + monatsname$(v_fec%) + STR$(jahr%)
  RETURN
END SUB

SUB SUB_21dac(p1, p2) STATIC
  a_ad6$(p1) = ? + RIGHT$(?, PEEK(a5) - p2)
  RETURN
END SUB

SUB SUB_21eac(p1, p2, p3) STATIC
  CALL SETAPEN&(13)
  FOR g_10! = 2 TO p1 - 2   ' g_4$, g_6!
    LINE a_a6e%(g_10! - 1) + p2, a_a88%(g_10! - 1) + p3, a_a6e%(g_10!) + p2, a_a88%(g_10!) + p3, 0   ' d0=0 d1=p3 d5=6
  NEXT g_10!
  RETURN
END SUB

SUB SUB_22054(p1) STATIC
  v_f58% = 1
  g_8! = XOPEN&(SADD(p1$), 1005)
  IF NOT (0 < g_8!) THEN GOTO L_22158
  CALL XCLOSE()
  v_f58% = 0
L_22158:
  RETURN
END SUB

SUB TextAn(p1, p2, p3) STATIC
  CALL MOVE(p2 * 8 - 4, p1 * 8 - 2)
  CALL TEXT(SADD(p3$), PEEK(a5))
  RETURN
END SUB

SUB SUB_22298(p1) STATIC
  CALL MOVE()
  CALL TEXT(SADD(p1$), PEEK(a5))
  RETURN
END SUB

SUB SUB_223b2() STATIC
  FN_MOUSE    ' d0=0
  FN_STRIG 0 <> MOUSE(0) OR PEEK(a5)   ' d0=2 d1=PEEK(a5)
  IF (0 <> STRIG(2) OR (0 <> MOUSE(0) OR PEEK(a5))) = 0 THEN GOTO L_22454
  g_4 = INKEY$
  GOTO L_22400
L_22454:
  FN_STRIG    ' d0=3
  IF NOT (0 <> STRIG(3)) THEN GOTO L_2246c
  GOTO L_22454
L_2246c:
  RETURN
END SUB

SUB SUB_2247a(p1) STATIC
  FOR g_c$ = 0 TO p1   ' g_4$, g_6!
    g_e! = p1 / 100 * 100
  NEXT g_c$
  RETURN
END SUB
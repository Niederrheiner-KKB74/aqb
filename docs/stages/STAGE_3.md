# AQB Stage 3 – Priorisierter Prüfplan

**Stand 13. Dezember 2026.** Ausgangspunkt ist `master` nach dem Stage-2-Abschluss in `db9456edba233db2df5b4fa5ecf877458a0e5b0d`. Stage 2 hat die Korrekturen mit den jeweiligen Phasenpaketen bestätigt. Stage 3 prüft ihre gemeinsame Wirkung mit einem einzigen Build des Abschlussstands unter WinUAE 6.0.0 und untersucht danach gezielte Randfälle. [Stage-2-Abschlussbericht](STAGE_2_ABSCHLUSS.md)

## P0 – Gemeinsamer Regressionstest

1. **Ein geprüftes LHA und wiederholbare Gastläufe bereitstellen.** Aus dem Ausgangscommit sauber bauen und CLI-Smoke-Tests sowie Archivprüfung ausführen. Die vorhandenen BASIC-Proben, Profile und Sollwerte aus Stage 2 wiederverwenden. Gastläufe erhalten frische QA-Volumes und eigene Protokolle für Kompilierung, Ausführung und Soll-Ist-Vergleich. Interaktive Fälle behalten ihre belegbaren Zwischenzustände. Für den ersten Lauf den geprüften WinUAE-6.0.0-Build aus Stage 2 verwenden. **Abnahme:** Build-Commit, LHA-SHA-256, Emulator-SHA-256, Gastprofil und Sollwertsatz sind für jeden Lauf nachvollziehbar. [Referenzprofil und Artefakte](STAGE_2_P0_WINUAE6.md)
2. **Die Korrekturen mit demselben Paket gemeinsam absichern.** Zuerst AmigaOS 3.2/68060 mit I/D-Caches und High Fast RAM, AmigaOS 3.1/68000 mit OCS und AmigaOS 3.1/68040 mit Picasso96 prüfen. Danach den Referenzsatz in allen acht Profilen, den erweiterten Debugger-Retest in allen sieben Konfigurationen und die FFP-Proben in allen vier OS-/FPU-Kombinationen wiederholen. Die RTG-Matrix umfasst `WBStartup` mit 8 und 16 Bit, `SetRGB32` und `POINT` in RGB555/RGB565, RGB-XOR in den 115 TrueColor-Modi und die OCS-/CLUT8-Kontrollen. Die P2-Kurzfälle für Sprite, Eingabe, ILBM, Host-Audio und den bereits bestätigten seriellen Loopback ergänzen den Lauf. **Abnahme:** Die Stage-2-Fälle behalten ihre belegten Ergebnisse auf dem gemeinsamen Build. Neue Abstürze, blockierende Dialoge und falsche Referenzwerte werden vor der Ausweitung aufgeklärt. [Debugger-Retest](STAGE_2_P0_2_F9.md) · [FFP-Retest](STAGE_2_P1_FFP_DEZIMAL.md) · [RTG-Matrix](STAGE_2_P1_TRUECOLOR_XOR.md) · [P2-Prüfungen](STAGE_2_P2_INTERACTIVE_DEVICES.md)

**P0 abgeschlossen am 13. Dezember 2026.** Der gemeinsame Build bestätigte die Referenzläufe, Debugger- und FFP-Matrix, RTG und P2-Kurzfälle unter WinUAE 6.0.0. Der Ergebnisbericht erfasst die bekannten OS-FFP-Abweichungen und die Beobachtung beim zweiten 8-Bit-Kaltstart. [P0-Regressionsbericht](STAGE_3_P0_REGRESSION.md)

## P1 – Randfälle mit Auswirkung auf Start, Daten und Debugger

3. **`WBStartup`-Fallbacks und Debugger-Folgeläufe prüfen.** Für `WBStartup` die Fälle ohne `ScreenMode.prefs`, mit nicht verfügbarer Display-ID und mit verspätetem Moduswechsel gezielt auslösen. Auf 68060 mit Caches an und aus sowie auf 68000 zusätzlich wiederholt am Editor-Breakpoint entfernen, abbrechen und dasselbe Programm neu starten. Nach einem getrennten Laufzeitfehler einen neuen Debugger-Lauf beginnen. **Abnahme:** AQB öffnet den vorgesehenen oder den dokumentierten Ersatzbildschirm. Der Editor bleibt bedienbar, und ein nachfolgender Lauf zeigt die erwarteten Breakpoint-Adressen und Programmmarker. [`WBStartup`-Korrektur](STAGE_2_P1_WBSTARTUP.md) · [Debugger-Retest](STAGE_2_P0_2_F9.md)
4. **AQB-Numerik und OS-Bibliotheksbefunde getrennt nachprüfen.** Die 14 Abweichungen der direkten MathFFP-/MathTrans-Messungen auf beiden OS-Versionen mit ihren Rohworten reproduzieren. Je einen unmittelbar benachbarten darstellbaren Wert ergänzen. Dieselben Grenzwerte über die entsprechenden AQB-Ausdrücke prüfen, etwa per Literal, `VAL`, arithmetischer Operation oder `VAL(STR$(x))`. Pro Fall vorab den exakten FFP-Wert oder die zulässige Toleranz festlegen. **Abnahme:** Jede Messung ist dem direkten OS-Aufruf oder dem AQB-Pfad zugeordnet. Korrekturen werden anhand einer belegten Abweichung im AQB-Pfad priorisiert. [FFP-Rohwortprüfung](STAGE_2_P1_FFP_DEZIMAL.md#abweichungen-bei-direkten-os-bibliotheksaufrufen)

**P1.3 geprüft am 13. Dezember 2026.** Die Debugger-Folgeläufe bestanden auf 68060 mit I/D-Caches an und aus sowie auf 68000. Zwei Workbench-Fälle mit stehenbleibendem Intuition-Dialog sind dokumentiert. Die FFP-Prüfung aus P1.4 steht noch aus. [P1.3-Ergebnisbericht](STAGE_3_P1_WORKBENCH_DEBUGGER.md)

**P1.3-Korrektur geprüft am 14. Dezember 2026.** Der eigene AQB-Ersatzbildschirm erlaubt Intuition, die Workbench nach ungültiger Display-ID oder Ablauf der Wartezeit unabhängig zurückzusetzen. In zwölf Kaltstarts blieb kein Intuition-Dialog stehen. [Korrektur und Retest](STAGE_3_WBSTARTUP_FALLBACK.md)

**P1.4 geprüft am 14. Dezember 2026.** Der erweiterte Lauf reproduzierte die 14 bekannten direkten OS-Abweichungen. Die Nachbarwerte zeigen offene Abweichungen beim `STR$`-Rundlauf und bei gebrochenen Exponenten im MathTrans-Pfad des AQB-Potenzoperators. [FFP-Nachbarwerte und Rohwortvergleich](STAGE_3_P1_FFP_NEIGHBORS.md)

**P1.4-Korrektur geprüft am 14. Dezember 2026.** Alle 320 erweiterten AQB-FFP-Prüfungen bestanden auf AmigaOS 3.1 und 3.2 mit und ohne emulierte 68882. Die direkten OS-Abweichungen wurden mit identischen Rohwörtern reproduziert. [Korrektur und FFP-Retest](STAGE_3_P1_FFP_FIX.md)

## P2 – RTG-Abdeckung ergänzen

5. **Die zusätzliche Picasso-IV-Testmatrix entfällt.** Der Projektverantwortliche hat P2 am 14. Dezember 2026 aus dem Prüfumfang genommen. Die bisherigen Emulatorergebnisse reichen für den alltäglichen Einsatz aus. Die Ergebnisse der bereits geprüften Picasso-IV-Modi bleiben dokumentiert. [Bisherige Picasso-IV-Prüfungen](STAGE_2_RTG_XOR_PICASSO_IV_P2.md)

Die akzeptierten Abweichungen bei BOBs mit zusätzlicher Ziel-Bitplane und bei `INTERNAL_SERIAL` zwischen zwei WinUAE-Instanzen bleiben als bekannte Befunde im Ergebnisprotokoll. Die Stage-3-Abnahme verwendet dafür die bereits bestandenen Vergleichsfälle. [P2-Befunde](STAGE_2_P2_INTERACTIVE_DEVICES.md) · [Freigabe der Befunde](https://github.com/Niederrheiner-KKB74/aqb/pull/24)

## P2.8 – Echte Hardware, offen bis zur Verfügbarkeit

Die Hardwareprüfung aus Stage 2 wird übernommen. Solange geeignete Amiga-Rechner fehlen, laufen die Prüfungen im Emulator. Der offene Hardwarepunkt hindert den Emulatorabschluss nicht. Sobald Rechner verfügbar sind, zuerst auf 68000/OCS und danach auf 68060 mit AmigaOS 3.2 den CLI- und Workbench-Start, einen FFP-Referenzlauf, einen Grafiktest und einen kurzen Debugger-Lauf mit F9, F10 und Fortsetzen prüfen. Unter 68060 die Cache-Einstellung und Lage des Fast RAM erfassen. Bei verfügbarer RTG-Hardware zusätzlich Treiber, Pixelformat und aktive Display-ID protokollieren. [Offene Hardwarelaufmatrix](STAGE_2_ABSCHLUSS.md#offene-prüfung-auf-echter-hardware)

**Emulatorprüfungen abgeschlossen am 14. Dezember 2026.** Der Abschlussbericht dokumentiert P0, die P1-Korrekturen und die Entscheidung zu P2. Die Hardwareprüfung P2.8 bleibt offen. [Stage-3-Abschlussbericht](STAGE_3_ABSCHLUSS.md)

## Abschlusskriterien

Der Emulatorabschnitt kann abgeschlossen werden, wenn P0 mit dem gemeinsamen Build bestanden ist und die P1-Fälle einen belegten Status haben. Nach einem Fix den betroffenen Fall und mindestens ein Kontrollprofil erneut ausführen. Der Abschlussbericht verweist auf Build, Matrix, Messwerte, akzeptierte Befunde und fehlende Hardware. Für Hardware wird je Rechner ein eigener Ergebnisnachweis ergänzt.

# AQB Stage 3 – Abschlussbericht der Emulatorprüfungen

**Stand 14. Dezember 2026.** Der freigegebene Emulator-Prüfumfang von Stage 3 ist abgeschlossen. P0 bestand mit dem gemeinsamen Build. Die in P1 gefundenen AQB-Fehler beim Workbench-Autostart und in der FFP-Laufzeit wurden korrigiert und mit den betroffenen Gastprofilen erneut geprüft. Die zusätzliche Picasso-IV-Testmatrix P2 entfällt auf Entscheidung des Projektverantwortlichen. P2.8 bleibt offen, bis geeignete Amiga-Rechner verfügbar sind. [Prüfplan](STAGE_3.md) · [FFP-Korrektur](https://github.com/Niederrheiner-KKB74/aqb/pull/32) · [Freigabe des Prüfumfangs](https://github.com/Niederrheiner-KKB74/aqb/pull/33)

## Getestete Builds

Alle Stage-3-Gastläufe in diesem Bericht verwendeten WinUAE 6.0.0 x64 mit SHA-256 `d365aa5a45476a400a0d4ec85332efe500a5ad11c1b418af9f5877d3ee477c13`. Der Ausgangspunkt dieses Abschlussberichts ist `master` bei `7f4f94f31dc851e33dc1e2e5cc81ca83fbc78bb5`.

| Prüfung | Build-Commit | LHA-SHA-256 |
| --- | --- | --- |
| P0, gemeinsamer Regressionstest, sowie P1.3-Erstlauf | `db9456edba233db2df5b4fa5ecf877458a0e5b0d` | `907a3609c46969d774d6e5b4eb0b364455741bb52ba2c0cbe4aafbde2f2d25e3` |
| P1.3, `WBStartup`-Retest, sowie P1.4-Erstlauf | `5bc0f80367376be736aa09ca335cc1352648f3c0` | `61ab94420e02392c4b1f72c9070c0686fe83f594b9519fcc2a2353f12d9a9f45` |
| P1.4, FFP-Retest | `318b50e324b5ac030b7361d0da2b81f982360be3` | `61d460514859017f9463cb5f4e023350f4685ca8d031a495bd582ebdf8ffd113` |

P0 lief einmal vollständig mit dem ersten Paket. Die beiden Folgepakete wurden mit den jeweils betroffenen P1-Proben und ihren Kontrollfällen geprüft.

## P0 – Gemeinsamer Regressionstest

- **Referenzmatrix.** 81 Kompilierungen und 81 Programmläufe in acht Profilen bestanden. Die 107 funktionalen Ergebnisdateien stimmten nach Normalisierung mit Stage 2 überein. Die Matrix umfasste AmigaOS 3.2 auf 68060 mit I/D-Caches und High Fast RAM sowie AmigaOS 3.1 auf 68000 bis 68040 mit OCS, ECS, AGA und Picasso96. [P0-Profilmatrix](STAGE_3_P0_REGRESSION.md#referenzmatrix)
- **Debugger und Speicher.** Der erweiterte Debugger-Lauf bestand in sieben Konfigurationen. Darin enthalten waren F9 am aktiven Halt, F10, Fortsetzen, Abbruch, Laufzeitfehler und Neustart. Die Speicher- und Opcode-Proben bestätigten Stackwechsel und Wiederherstellung sowie Zeigerzugriffe im High Fast RAM. [P0-Detailergebnisse](STAGE_3_P0_REGRESSION.md#debugger-speicher-und-ffp)
- **Workbench und Grafik.** `WBStartup` wurde mit Picasso96 bei 8 und 16 Bit sowie mit OCS geprüft. Die `SetRGB32`- und Pixelproben bestanden in RGB555 und RGB565. Die 115 TrueColor-Modi umfassten 108 uaegfx-Modi und sieben Picasso-IV-BGR24-Modi. Hinzu kamen OCS- und CLUT8-Kontrollen. Die TrueColor-Matrix bestätigte 3.220 XOR-Prüfungen. [P0-Grafikergebnisse](STAGE_3_P0_REGRESSION.md#workbench-und-grafik)
- **Geräte und Eingabe.** Die Kurztests für Sprite, Maus, Tastatur, ILBM, Host-Audio und seriellen Loopback bestanden. [P0-Kurzfälle](STAGE_3_P0_REGRESSION.md#p2-kurzfälle-und-offene-punkte)

## P1 – Randfälle und Korrekturen

| Prüfpunkt | Ergebnis |
| --- | --- |
| Debugger-Folgeläufe | Je drei Zyklen mit F9 am aktiven Halt, Abbruch und Neustart bestanden auf 68060 mit I/D-Caches an und aus sowie auf 68000. In allen drei Profilen traf der Folgelauf nach `ERROR 5` den neu gesetzten Breakpoint und erreichte nach F10 und Fortsetzen den erwarteten Abschlussmarker. |
| Workbench-Autostart | Bei ungültiger Display-ID und nach Ablauf der Wartezeit öffnet AQB den Editor auf einem eigenen Hi-Res-Bildschirm. In zwölf Kaltstarts blieb kein Intuition-Dialog stehen. Beim späten Wechsel erreichte die Workbench ihren 8- bzw. 16-Bit-RTG-Modus, während der AQB-Editor geöffnet blieb. |
| FFP-Grenzen und Nachbarwerte | `STR$` erzeugt die Dezimalstellen aus dem FFP-Rohwort. Für gebrochene Exponenten berechnet AQB Potenzen positiver Basen intern mit IEEE-Doppelpräzisions-Grundrechenarten. Alle 244 bisherigen und 320 erweiterten AQB-Prüfungen bestanden auf AmigaOS 3.1 und 3.2, jeweils mit und ohne emulierte 68882. Alle 16 Prüfungen gebrochener Potenzen lieferten das exakte Sollwort. Zusätzlich bestanden 6.096 Rundläufe mit `VAL(STR$(x))`. |

[Debugger-Folgeläufe](STAGE_3_P1_WORKBENCH_DEBUGGER.md#debugger-folgeläufe) · [Workbench-Korrektur und zwölf Kaltstarts](STAGE_3_WBSTARTUP_FALLBACK.md) · [FFP-Korrektur und Rohwortvergleich](STAGE_3_P1_FFP_FIX.md)

## Akzeptierte Befunde und offener Hardwarepunkt

- **Direkte OS-FFP-Aufrufe.** Die ursprünglichen 14 Abweichungen und die 40 Abweichungen in der erweiterten direkten Matrix wurden mit denselben Rohwörtern reproduziert. Die AQB-Prüfungen erfüllten ihre Sollwerte. [FFP-Retest](STAGE_3_P1_FFP_FIX.md)
- **BOBs und serielle Verbindung.** Die akzeptierten Befunde mit zusätzlicher Ziel-Bitplane und beim `INTERNAL_SERIAL`-Timeout zwischen zwei WinUAE-Instanzen bleiben dokumentiert. Die Vergleichsfälle mit gleicher Bitplane-Zahl und der serielle Loopback bestanden in P0. [Details und Freigabe](STAGE_2_P2_INTERACTIVE_DEVICES.md)
- **Picasso IV.** Die zusätzlich geplante Matrix für 35 CLUT8- und HiColor-Display-IDs entfällt. Die bereits ausgeführten Picasso-IV-Prüfungen bleiben Teil der Nachweise. [Bisherige Picasso-IV-Prüfungen](STAGE_2_RTG_XOR_PICASSO_IV_P2.md)
- **Echte Hardware, P2.8.** Sobald geeignete Rechner verfügbar sind, beginnt die Prüfung auf 68000/OCS und danach auf 68060 mit AmigaOS 3.2. Sie umfasst den CLI- und Workbench-Start, einen FFP-Referenzlauf, Grafik und einen kurzen Debugger-Lauf mit F9, F10 und Fortsetzen. Auf 68060 werden Cache-Einstellung und Lage des Fast RAM erfasst. Bei verfügbarer RTG-Hardware kommen Treiber, Pixelformat und aktive Display-ID hinzu. [Offene Hardwarelaufmatrix](STAGE_2_ABSCHLUSS.md#offene-prüfung-auf-echter-hardware)

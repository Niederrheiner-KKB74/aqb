# AQB Stage 1b – Abschlussbericht

**Stand 13. Dezember 2026.** Die beauftragte WinUAE-Validierung ist abgeschlossen. PR #6 wurde mit `8d6bf5f42902680ebe86b5434a71538a08e8069a` in `master` gemergt. Die Regressionstests für die festgestellten FFP- und 16-Bit-RTG-Fehler bestanden im abschließenden Build. Der F10-Fix wurde zuvor separat am Editor-Breakpoint auf dem primären 68060-Profil verifiziert. [Merge von PR #6](https://github.com/Niederrheiner-KKB74/aqb/pull/6)

## Getestete WinUAE-Matrix

| AmigaOS | CPU | Grafik | Nachweis |
| --- | --- | --- | --- |
| 3.2, Kickstart 47.115, Workbench 47.2 | 68060 Rev. 6 mit MMU | AGA, zusätzlich Workbench-Ausgabe im letzten Wiederholungslauf | CLI und Workbench, BASIC-Lauf, Editor-Debugger, FFP, Grafik und Geräte in den jeweiligen Prüfphasen |
| 3.1, Kickstart 40.63, Workbench 40.42 | 68000 | OCS, 512 KiB Chip RAM | Grundprüfung und abschließender Regressionstest bestanden |
| 3.1, Kickstart 40.63, Workbench 40.42 | 68010 | ECS | Grundprüfung und abschließender Regressionstest bestanden |
| 3.1, Kickstart 40.68, Workbench 40.42 | 68020 | AGA | Grundprüfung und abschließender Regressionstest bestanden |
| 3.1, Kickstart 40.63, Workbench 40.42 | 68030 | ECS | Grundprüfung und abschließender Regressionstest bestanden |
| 3.1, Kickstart 40.68, Workbench 40.42 | 68040 | AGA | Grundprüfung und abschließender Regressionstest bestanden |
| 3.1, Kickstart 40.68, Workbench 40.42 | 68040 | Picasso96/uaegfx, 640 × 480 × 8 Bit | Grundprüfung und abschließender `POINT`-Regressionstest bestanden |
| 3.1, Kickstart 40.68, Workbench 40.42 | 68040 | Picasso96/uaegfx, 800 × 600 × 16 Bit | Grundprüfung bestanden. Pixelrücklesen im abschließenden Regressionstest korrigiert und bestätigt |

Die Grundprüfungen liefen unter WinUAE **6.0.0** ohne JIT. Die 68000-, 68010-, 68020- und 68030-Profile liefen ohne konfigurierte FPU. Die 68040-Profile verwendeten das interne FPU-Modell. Die primäre Erstprüfung verwendete deaktivierte WinUAE-Datencache-Emulation. Die anschließende Editor-Debugger-Prüfung verwendete aktivierte I/D-Caches und 32 MiB Zorro-III-Fast-RAM ab `0x40000000`. Die sieben AmigaOS-3.1-Profile bestanden ihre Grundprüfungen für CLI, BASIC, DOS-Dateizugriff, Timer, Audio-Geräteanforderung und `BREAK`/F5. Der erweiterte Editor-Test mit F9 und F10 lief auf dem 68060. [Erstprüfung](https://github.com/Niederrheiner-KKB74/aqb/blob/8d6bf5f42902680ebe86b5434a71538a08e8069a/docs/stages/STAGE_1B.md) · [Editor-Debugger](https://github.com/Niederrheiner-KKB74/aqb/blob/8d6bf5f42902680ebe86b5434a71538a08e8069a/docs/stages/STAGE_1B_F10.md) · [Sekundärmatrix](https://github.com/Niederrheiner-KKB74/aqb/blob/8d6bf5f42902680ebe86b5434a71538a08e8069a/docs/stages/STAGE_1B_MATRIX.md)

Unter AmigaOS 3.2 öffnete der Workbench-API-Aufruf die IDE. Unter AmigaOS 3.1 öffnete sie auch ein `WBStartup`-Eintrag, worauf Workbench mit der unveränderten Tool-Ikone einen Wartedialog zeigte. Grafikprüfungen deckten klassische Zeichenprimitive, Offscreen-Bitmaps, `PUT`, ByteRun1-ILBM und die gezielte RTG-Pixelrückgabe ab. Der Audio-Nachweis umfasst die Geräteantwort und den Abschluss der Anforderung. [Laufzeitprotokoll](https://github.com/Niederrheiner-KKB74/aqb/blob/8d6bf5f42902680ebe86b5434a71538a08e8069a/docs/stages/STAGE_1B_RUNTIME.md) · [Sekundärmatrix](https://github.com/Niederrheiner-KKB74/aqb/blob/8d6bf5f42902680ebe86b5434a71538a08e8069a/docs/stages/STAGE_1B_MATRIX.md)

Für die abschließende Wiederholung übernahm die separat installierte Amiga-Forever-Ausgabe von WinUAE **5.3.1** die sieben 3.1-Profile und die 3.2-/68060-Kontrolle. Die Logs belegen **81 Kompilierungen und 81 Programmläufe mit Exitcode `0`**. Dieser Lauf deckte die betroffenen FFP- und Grafikpfade ab und ergänzte die früheren Start-, Debugger- und Gerätenachweise. [Abschließende Wiederholungsprüfung](https://github.com/Niederrheiner-KKB74/aqb/blob/8d6bf5f42902680ebe86b5434a71538a08e8069a/docs/stages/STAGE_1B_OS31_FIX.md)

## Korrekturen und bestätigte Ergebnisse

| Änderung | Bestätigung |
| --- | --- |
| [PR #2 – F10 am Editor-Breakpoint](https://github.com/Niederrheiner-KKB74/aqb/pull/2) | Der Debugger stellt das Originalwort vor dem Trace wieder her und aktualisiert nach dem erneuten Setzen die Caches. Zwei Schritte führten im High Fast RAM von `0x404A51F2` über `0x404A51F8` nach `0x404A51FA`. Auch Fortsetzen, erneutes Auslösen und Entfernen im Editor nach Programmende bestanden. |
| [PR #4 – FFP-Laufzeit](https://github.com/Niederrheiner-KKB74/aqb/pull/4) | Dezimalformatierung und wissenschaftliche Schreibweise verwenden getrennte MathFFP-/MathTrans-Aufrufe. Bei benachbarten FFP-Werten liefert AQB die exakte Differenz von ±2⁻²⁵. Der Produktvergleich erlaubt eine darstellbare FFP-Stufe. Der PR enthielt auch die erste Vorzeichenkorrektur für Potenzen mit negativer Basis. |
| [PR #6 – FFP unter 3.1 und `POINT` auf Picasso96](https://github.com/Niederrheiner-KKB74/aqb/pull/6) | Der Compiler rundet Binär64 direkt nach FFP. `0.5` und `3.14e+2` ergeben die erwarteten Rohwörter. Ganzzahlige Potenzen werden durch Quadrieren und Multiplizieren berechnet. `(-2)^3` ergibt exakt −8. `POINT` ordnet HiColor-Pixel anhand der gespeicherten Farbpräzision einem Palettenstift zu. Der 16-Bit-Test lieferte `2 3 1 2 3` und außerhalb des Fensters `-1`. |

## Offene Prüfungen

- **Debugger und Speicher.** F9/F10 auf den sekundären CPUs und mit weiteren Cache-Konfigurationen. Breakpoint-Entfernung am aktiven Halt, Abbruch, unerwartete Laufzeitfehler und weitere Exception-Frames. Tiefe Aufrufketten, Stackwechsel, Alignment und vollständige Opcode-Abdeckung der 68000-Pfade.
- **Plattformen und Workbench.** Echte Hardware, weitere CPU-/Chipset-Kombinationen sowie manuelle Icon-Starts und der unbeaufsichtigte `WBStartup`-Ablauf. Der abschließende FFP-/RTG-Build wurde in WinUAE 5.3.1 geprüft. Ein gleichartiger Wiederholungslauf in 6.0.0 steht aus.
- **Grafik und Geräte.** Systematische RTG-Prüfungen mit weiteren Farbtiefen, Pixelformaten und Treibern. IDE-Refresh, Scrollen und Fenstergrößenwechsel sowie Sprites, Animationen, Gadgets und weitere IFF-Varianten. Hörbare Host-Audioausgabe sowie Eingabe- und serielle Geräte über die bereits geprüften Pfade hinaus.
- **Numerik.** FFP-Grenzwerte, Über- und Unterlauf, weitere Math-Bibliotheken und FPU-Konfigurationen. Die ausgeführten Regressionen decken die beobachteten Fehlerfälle und die protokollierten Referenzwerte ab.

## Reproduzierbare Nachweise

Der geprüfte Build ist AQB `0.9.0alpha1` aus `aqb-0.9.0alpha1-stage1b-os31-ffp-rtg.lha` mit SHA-256 `500636d6df8e34594e15bb5cccb3b5cf11a49e8219ebb641e2e97ef43882a99a`. Die Prüfsumme wurde beim Abschluss erneut am vorhandenen Archiv geprüft. Das Nachweisarchiv `AQB-Stage-1b-OS31-FFP-RTG-Nachweise.zip` enthält Build- und Gastlogs, Testquellen und Profileinstellungen. Für die früheren Prüfphasen gelten die jeweiligen Build- und Nachweisarchive. [FFP-Nachweise zur 68060-Prüfung](https://github.com/Niederrheiner-KKB74/aqb/blob/8d6bf5f42902680ebe86b5434a71538a08e8069a/docs/stages/STAGE_1B_FFP.md) · [Nachweise zum abschließenden Build](https://github.com/Niederrheiner-KKB74/aqb/blob/8d6bf5f42902680ebe86b5434a71538a08e8069a/docs/stages/STAGE_1B_OS31_FIX.md)

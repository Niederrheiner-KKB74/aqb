# AQB Stage 1b – Sekundäre WinUAE-Testmatrix

Am 13. Dezember 2026 liefen unter AmigaOS 3.1 der AQB-CLI-Start, ein kompiliertes BASIC-Programm, der DOS-Dateitest sowie Timer- und Audioanforderungen auf allen fünf geprüften CPU-Stufen. OCS, ECS, AGA und Picasso96 mit acht Bit bestanden die Grafikprüfungen. Picasso96 mit 16 Bit stellte die Testgrafik dar, lieferte an mehreren Stellen aber abweichende Werte beim Pixelrücklesen. Drei FFP-Programme scheiterten in allen Profilen an denselben Assertions.

Dieses Protokoll dokumentiert den Ausgangsstand. Die behobenen FFP- und 16-Bit-RTG-Fälle wurden in der [Wiederholungsprüfung](STAGE_1B_OS31_FIX.md) bestätigt.

## Teststand

- WinUAE `6.0.0`, Workbench `40.42`, `workbench.library 40.5`, `graphics.library 40.24`, `mathffp.library 40.1` und `mathtrans.library 37.1`. Die Gäste verwendeten separate beschreibbare Kopien einer lokal vorhandenen Workbench-3.1-Installation und ein eigenes Testvolume. [Workbench-Versionen](https://www.amigawiki.org/doku.php?id=en%3Asystem%3Aoverview_workbench_versions)
- Getestet wurde AQB `0.9.0alpha1` aus dem freigegebenen FFP-Archiv mit SHA-256 `90d2e656622162ea270a6e9cc94bb2a069c642d8baff5ed27555996dcb16566b`. Der Compiler im Gast hat SHA-256 `fb201fc4760f31a9642bec76acbc4021b16e4b5b4c29f7cd03909231259e776b`, die Runtime `_brt.a` hat `ce4f234eecb3ec1513302302721e8403d5cf93d998e99165c582b8fd2c73989e`. Der Merge `3260921afa58ad2fee8c1d7800f67c2eb946d3c4` hat denselben Quell- und Testbaum wie der freigegebene Kopf von PR #4. [Merge von PR #4](https://github.com/Niederrheiner-KKB74/aqb/pull/4)
- WinUAE lief ohne JIT. Auf 68000, 68010, 68020 und 68030 war keine FPU konfiguriert. Die 68040-Profile verwendeten das interne FPU-Modell. Die Matrix kombiniert CPU und Grafikpfad in sieben Profilen.

## Matrix

| CPU | Kickstart | Grafik | CLI, BASIC, DOS, Timer, Audio | Grafiktest | FFP-Suite |
| --- | --- | --- | --- | --- | --- |
| 68000 | 40.63 | OCS, 512 KiB Chip RAM | Bestanden | Bestanden | 3 Assertionsfehler |
| 68010 | 40.63 | ECS | Bestanden | Bestanden | 3 Assertionsfehler |
| 68020 | 40.68 | AGA | Bestanden | Bestanden | 3 Assertionsfehler |
| 68030 | 40.63 | ECS | Bestanden | Bestanden | 3 Assertionsfehler |
| 68040 | 40.68 | AGA | Bestanden | Bestanden | 3 Assertionsfehler |
| 68040 | 40.68 | Picasso96/uaegfx, 640 × 480 × 8 Bit | Bestanden | Bestanden | 3 Assertionsfehler |
| 68040 | 40.68 | Picasso96/uaegfx, 800 × 600 × 16 Bit | Bestanden | Abweichende Pixelrückgabe | 3 Assertionsfehler |

Der Amiga-Gast kompilierte sämtliche Matrixprogramme mit Exitcode `0`. Der BASIC-Test berechnete die Quadratsumme `385` und schrieb sie auf das Testvolume. `io5.bas` las Ganzzahlen, `SINGLE` und Text zurück. Die 150-ms-Anforderung an `timer.device` dauerte je nach Profil zwischen 150.024 und 150.121 µs. `audio.device` meldete auf allen Profilen den erfolgreichen Abschluss der DMA-Anforderung aus Chip RAM. [Timer Device](https://developer.amigaos3.net/autodocs/timer.device/), [Audio Device](https://wiki.amigaos.net/wiki/Audio_Device)

## Grafik und Workbench

- **OCS, ECS und AGA.** Der Test öffnete einen klassischen 320 × 200-Screen mit drei Bitplanes. `POINT` bestätigte Zeichenprimitive sowie die Offscreen-Bitmap vor und nach `PUT`. Die ByteRun1-ILBM-Quadranten lieferten `1 2 3 0`. Fenster und Screen schlossen regulär.
- **8-Bit-RTG.** `GetVPModeID` meldete `0x50031000`, Picasso96 bestätigte acht Bit. `POINT` las im Workbench-Fenster die erwarteten Stifte `2 3 1 2 3` für Fläche, Punkt und Bitmap. Die Darstellung war in WinUAE sichtbar, und nach `WINDOW CLOSE` schrieb das Testprogramm seinen Abschlussmarker. Für diesen Modus waren in den ScreenMode-Voreinstellungen die expliziten Maße 640 × 480 erforderlich. Mit automatischer Größe fiel Workbench auf den klassischen Modus zurück. [AmigaOS Display Database](https://wiki.amigaos.net/wiki/Display_Database)
- **16-Bit-RTG.** `GetVPModeID` meldete `0x50041100`, Picasso96 bestätigte 16 Bit. Der Pixeltest erwartete `2 3 1 2 3`. `POINT` meldete im Diagnoselauf `26208 3 28672 26208 3`. Der direkte Aufruf von `graphics.library/ReadPixel` am selben RastPort lieferte ebenfalls abweichende Werte, während `p96ReadPixel` die Farben `0xF8FCF8 0x6088B8 0x0 0xF8FCF8 0x6088B8` las. Derselbe Diagnosetest auf dem 68040 mit klassischer Anzeige lieferte die erwarteten Stifte. Der Befund betrifft das Rücklesen im getesteten 16-Bit-Modus. [Graphics Primitives](https://wiki.amigaos.net/wiki/Graphics_Primitives), [Picasso96 API](https://www.freepascal.org/daily/packages/amunits/picasso96api/index-8.html)
- **Workbench- und Debugger-Start.** Im separaten Workbench-Startversuch öffnete der Eintrag in `WBStartup` den AQB-Editor. Die unveränderte Tool-Ikone führte dabei zum Workbench-Wartedialog, weil der Editor geöffnet blieb. Die regulären Matrixläufe starteten den Editor aus der Shell auf der jeweiligen Workbench. Der Debugger-Kontrolltest verwendete ein eingebautes `BREAK` und zwei F5-Ereignisse über `input.device`. Halt und Fortsetzen wurden im abgeschlossenen Lauf auf allen fünf CPU-Stufen durch die beiden getrennten Dateimarker belegt.

## FFP unter AmigaOS 3.1

`opsingle1.bas`, `opsingle2.bas` und `ffp_regression.bas` endeten auf allen Profilen mit Exitcode `20`. Die Prüfungen brachen beim ersten Fehler ab.

| Befund | Messung |
| --- | --- |
| Subtraktionsvergleich in `opsingle1.bas:19` | `(a - b) = -310.86` scheiterte. Die separat kompilierte Diagnose speicherte für `3.14 - 314` und das Literal `-310.86` jeweils `0x9B6E14C9`. Der Unterschied zwischen den beiden Testkontexten bleibt offen. |
| Potenz in `opsingle2.bas:19` und `ffp_regression.bas:4` | `mathtrans.library 37.1` lieferte direkt `0x80000144` (+8,000000954) für `SPPow` mit Basis −2 und Exponent 3. AQB setzte das richtige Vorzeichen, erhielt aber `0x800001C4` (−8,000000954). Daher rundet `INT` auf −9 und der exakte Vergleich mit −8 scheitert. Der konstante Ausdruck ergab −8. |
| Literal `0.5` und Subtraktion im Rohworttest | Der Amiga-Compiler erzeugte unter OS 3.1 für das Literal `0.5` das Rohwort `0xFFFFFF3F`. Mit explizit gesetzten Operanden `0x80000040` und `0xFFFFFF3F` lieferte der korrigierte AQB-Helfer auf 68010 und 68040 die exakten Differenzen `0x80000028` und `0x800000A8`. Der direkte OS-3.1-Aufruf von `SPSub` lieferte `0x80000029` und `0x800000A9`, also den doppelten Betrag. |
| Dezimalausgabe und weitere Rechenfälle | Der Dateitest `io5.bas` bestand in allen Profilen. Trigonometrie, Exponentialfunktion, Logarithmus, Skalierung und der Dezimaltext-Rücklauf bestanden die Toleranzprüfungen der Diagnoseprogramme. |

Die Prüfgrenzen dieser Matrix sind die genannten CPU-/Chipset-Kombinationen und Bibliotheksversionen. Der Debugger-Smoke-Test erfasst das eingebaute `BREAK` und Fortsetzen. Die F9-/F10-Editorprüfung bleibt für das primäre 68060-Profil im [Stage-1b-Debuggerprotokoll](https://github.com/Niederrheiner-KKB74/aqb/blob/3260921afa58ad2fee8c1d7800f67c2eb946d3c4/docs/stages/STAGE_1B_F10.md) dokumentiert.

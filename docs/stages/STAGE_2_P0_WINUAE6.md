# AQB Stage 2 · P0-Referenzvergleich unter WinUAE 6.0.0

**Stand 13. Dezember 2026. Ergebnis: bestanden.** Alle acht Profile lieferten unter WinUAE 6.0.0 dieselben Referenzergebnisse wie unter 5.3.1. Je Emulatorversion endeten 81 Kompilierungen und 81 Programmläufe mit Exitcode 0. Die beobachteten Abweichungen betreffen freie Speicherblöcke, freie Bytes und die in ganzen Sekunden gemeldete Kompilierzeit.

## Testbasis

- Ausgangspunkt war `master` nach dem Merge von PR #8, Commit `26856055f2fa706ec5eb4b09c2e965bc217301a7`. Der Vergleich nutzte das archivierte AQB 0.9.0alpha1 aus Stage 1b. `src` und `tests` stimmten mit dem getesteten Stand aus PR #6, Commit `62e208bb661ac49c65e87326c4a054083ffcfee9`, überein. [Stage-2-Prüfplan](https://github.com/Niederrheiner-KKB74/aqb/blob/26856055f2fa706ec5eb4b09c2e965bc217301a7/docs/stages/STAGE_2.md) · [Stage-1b-Referenzlauf](https://github.com/Niederrheiner-KKB74/aqb/blob/26856055f2fa706ec5eb4b09c2e965bc217301a7/docs/stages/STAGE_1B_OS31_FIX.md)
- Das LHA `aqb-0.9.0alpha1-stage1b-os31-ffp-rtg.lha` hatte die SHA-256 `500636d6df8e34594e15bb5ccb3b5cf11a49e8219ebb641e2e97ef43882a99a`. Die SHA-256 des Compilers sowie von `_brt.a` und `_aqb.a` stimmten in allen acht QA-Volumes mit dem archivierten Build überein. Referenzquellen und Gastskripte stammten aus `AQB-Stage-1b-OS31-FFP-RTG-Nachweise.zip`.
- Der Lauf verwendete die portable x64-Ausgabe von WinUAE 6.0.0, Dateiversion `6.0.0.0`, SHA-256 des Programms `d365aa5a45476a400a0d4ec85332efe500a5ad11c1b418af9f5877d3ee477c13`. Sie lief mit normalen Windows-Benutzerrechten. Die gespeicherten CPU-, Speicher- und Grafikparameter der Profile stimmen mit der Referenz überein. [Offizielles WinUAE-Archiv für 6.0.0 x64](https://download.abime.net/winuae/releases/WinUAE6000_x64.zip)

## Matrix

Die Zahlen gelten jeweils für 5.3.1 und 6.0.0. Alle BASIC-Programme wurden im jeweiligen Gast kompiliert und ausgeführt. Die ersten drei Profile liefen zuerst.

| Gastprofil | Workbench-Anzeige | Kompiliert | Ausgeführt | Referenzwerte |
| --- | --- | ---: | ---: | --- |
| AmigaOS 3.2 · 68060 · AGA/Picasso96 | `0x50051303`, 1024 × 768 | 11/11 | 11/11 | identisch |
| AmigaOS 3.1 · 68000 · OCS | `0x8000`, 640 × 256 | 10/10 | 10/10 | identisch |
| AmigaOS 3.1 · 68040 · RTG16 | `0x50041100`, 800 × 600 × 16 Bit | 10/10 | 10/10 | identisch |
| AmigaOS 3.1 · 68010 · ECS | `0x8000`, 640 × 256 | 10/10 | 10/10 | identisch |
| AmigaOS 3.1 · 68020 · AGA | `0x8000`, 640 × 256 | 10/10 | 10/10 | identisch |
| AmigaOS 3.1 · 68030 · ECS | `0x8000`, 640 × 256 | 10/10 | 10/10 | identisch |
| AmigaOS 3.1 · 68040 · AGA | `0x8000`, 640 × 256 | 10/10 | 10/10 | identisch |
| AmigaOS 3.1 · 68040 · RTG8 | `0x50031000`, 640 × 480 × 8 Bit | 10/10 | 10/10 | identisch |
| **Gesamt** | | **81/81** | **81/81** | **bestanden** |

Der 68060 lief mit Kickstart 47.115, Workbench 47.2, aktiven Instruktions- und Datencaches sowie 32 MiB Zorro-III-Fast-RAM ab `0x40000000`. Die 3.1-Profile meldeten Workbench 40.42 und Kickstart 40.63 oder 40.68. MathFFP/MathTrans meldeten unter 3.2 die Versionen 46.1/47.1 und unter 3.1 die Versionen 40.1/37.1.

- **BASIC und Datei-I/O.** Ausgabe, Exitcodes und der Inhalt der Testdatei `hubba.txt` stimmen in allen Profilen überein.
- **FFP.** Die Rohwörter und Dezimalausgaben stimmen pro Profil überein. Beide negativen Potenzpfade ergeben `-8` mit Rohwort `$800000c4`. Die Dezimalausgabe von `-12.375` und beide Subtraktionsrichtungen bei benachbarten Werten bleiben stabil. Unter AmigaOS 3.1 lauten die Rohwörter der Subtraktion `$80000028` und `$800000a8`.
- **`POINT`.** In allen Profilen ergeben die Offscreen-Abfragen `2 3`, die fünf Abfragen im Workbench-Fenster `2 3 1 2 3` und die Abfrage außerhalb des Fensters `-1`. Das gilt auch für beide bestätigten Picasso96-Tiefen.
- **Nativer Grafiklauf auf 68060.** Der eigene Screen mit 320 × 200 Pixeln und drei Bitplanes liefert für Grafikprimitive `4 1 3 5 0`, für Offscreen-Bitmap und Blit je `4 2` und für die ILBM-Quadranten `1 2 3 0`. `GRAPHICS PIXELS PASS` und `GRAPHICS CLOSE PASS` liegen aus beiden Versionen vor.

## Abweichungen gegenüber 5.3.1

`Avail` meldete in jedem Profil mindestens einen unterschiedlich großen zusammenhängenden freien Block. Die insgesamt verfügbare Fast-RAM-Menge wich nur auf 68060, RTG16 (je −16 Byte) und RTG8 (+8 Byte) ab. Die gemeldeten Maximalgrößen von Chip- und Fast-RAM blieben gleich. Die Tabelle nennt für jeden betroffenen Profiltyp die beobachteten Werte in Byte.

| Profil | `Avail`-Feld | 5.3.1 | 6.0.0 |
| --- | --- | ---: | ---: |
| 68000 OCS | Größter Fast-RAM-Block | 8 188 952 | 8 185 624 |
| 68010 ECS | Größter Fast-RAM-Block | 8 188 936 | 8 187 832 |
| 68020 AGA | Größter Fast-RAM-Block | 8 179 704 | 8 182 376 |
| 68030 ECS | Größter Chip-/Fast-RAM-Block | 1 971 816 / 8 188 280 | 1 970 968 / 8 187 712 |
| 68040 AGA | Größter Chip-RAM-Block | 1 967 904 | 2 007 520 |
| 68040 RTG16 | Größter Chip-RAM-Block | 2 011 592 | 1 966 440 |
| 68040 RTG8 | Größter Chip-RAM-Block | 2 011 592 | 1 966 440 |
| 68060 | Größter Fast-RAM-Block | 28 668 096 | 28 671 152 |

In 45 der 81 Kompilierlogs änderten sich ausschließlich die Meldungen zu freien Bytes oder zur Dauer. Acht Kompilierungen meldeten eine zusätzliche ganze Sekunde. Beispiele sind `opsingle1` auf 68010 (0 → 1 s) und auf 68030 (1 → 2 s). Bei `ffp_regression` auf 68060 meldete der Compiler beim Start 29 972 048 → 29 996 728 freie Byte. Aus den auf ganze Sekunden aufgelösten Einzelmessungen lässt sich keine Leistungsaussage ableiten. Die Ursache der Speicherabweichungen blieb bei diesem Lauf offen.

## Nachweise und Status

Das lokale Archiv `AQB-Stage-2-P0-WinUAE6-Nachweise.zip` enthält die Vergleichsübersicht, Eingaben, Profilparameter und die relevanten Gastprotokolle beider Emulatorversionen. Der Vergleich normalisierte Amiga-Konsolensteuersequenzen und Zeilenenden. Zusätzlich zu Exitcodes, Laufzeitausgaben und erfassten Grafikmessungen stimmten die beiden archivierten Assemblerausgaben pro Profil überein.

P0.1 ist damit abgeschlossen. Der erweiterte interaktive Debugger-Test aus P0.2 steht gemäß Prüfplan noch aus.

# Stage 2 – Picasso IV, RTG-XOR und P2-Grafikauftakt

Am 13. Dezember 2026 wurde [PR #21](https://github.com/Niederrheiner-KKB74/aqb/pull/21) in `master` gemergt (`bceda3ad95f79c96fb35b1120093daa2512db04c`). Die Prüfungen verwendeten das Paket des [ARGB32-/ABGR32-Retests](STAGE_2_P1_RTG_ARGB_ABGR.md) mit Laufzeitcommit `55272a37dcdfc8941d11a6e8bb714626c5ba96bb`. LHA-SHA-256 `4bd003cf3f5e0c4543819d9997f343cced69e787fda019c34234c17587c479cf`. Emulator war WinUAE 6.0.0.

## P1 – XOR mit planarem und gepacktem Quellbitmap

Die Probe ruft `graphics.library/ClipBlit` mit Minterm `$60` direkt auf. Beide Pfade verwenden dieselbe Zielfarbe `$D02010` (Stift 1) und Quellfarbe `$1050E8` (Stift 2). Die planare Quelle enthält den Stiftindex. Die gepackte Quelle verwendet ein Picasso96-Bitmap im aktiven Zielformat. Das Ergebnis wird als unabhängiger RGB-Wert mit `p96ReadPixel` gelesen.

| Quelle | Palette für Stift 3 | RGB nach erstem XOR | RGB nach zweitem XOR | `POINT` nach zweitem XOR |
| --- | --- | --- | --- | ---: |
| Planar | `$3078C0` | `$3078C0` | `$D02010` | 1 |
| Gepackt | `$3078C0` | `$C070F8` | `$D02010` | 1 |
| Planar | `$4966BB` | `$4966BB` | `$D02010` | 1 |
| Gepackt | `$4966BB` | `$C070F8` | `$D02010` | 1 |

Die Tabelle gilt für beide Profile bei 800 × 600. `uaegfx` lief im BGRA32-Modus `50041303` und die emulierte Picasso IV im BGR24-Modus `50021201`. Der planare Pfad folgt bei diesen Werten dem XOR der Stiftindizes `1 XOR 2 = 3`. Beim gepackten Quellbitmap ergibt dieselbe Operation das bitweise RGB-XOR `$C070F8`. Damit ist die Abweichung im planaren Picasso96-Blit unabhängig von AQB `PUT` und mit beiden emulierten Karten reproduziert. Beide Karten verwenden `rtg.library` 40.3994. Die [P96-Treiberdokumentation](https://wiki.icomp.de/wiki/P96_Driver_Development#BlitPlanar2Direct) verortet Minterm 6 außerhalb der für `BlitPlanar2Direct` an den Kartentreiber weitergereichten Operationen.

Die Diagnose ändert das Laufzeitverhalten nicht. Für eine Angleichung von `PUT` mit `$60` zwischen den Formaten bleibt festzulegen, ob AQB bei planaren Quellen die Stiftindex-Semantik oder generell RGB-XOR auf TrueColor-Zielen liefern soll. Die Wahl ist für bestehende Programme sichtbar.

## P1 – Zweiter RTG-Treiber

AmigaOS 3.1 mit Kickstart 40.68 und Workbench 40.42 lief auf 68040 mit emulierter Picasso IV (4 MiB, Zorro III). Der Gast meldete `PicassoIV.card` 6.1093, `CirrusGD5446.chip` 6.550 und `rtg.library` 40.3994. Die Modusinventur meldete 47 verfügbare Display-IDs in sechs Formaten. Geprüft wurden alle sieben verfügbaren BGR24-Modi sowie je ein Modus der übrigen Formate bei 800 × 600. Die Picasso-IV-Inventur lieferte keinen 32-Bit-Modus.

| Format | Geprüfte Modi | Pixelvergleiche | Palettenvergleiche | Framebuffer-Proben |
| --- | ---: | ---: | ---: | ---: |
| BGR24 | 7/7 | 364/364 | 336/336 | 28/28 |
| 15-Bit RGB555, beide Bytefolgen | 2/2 | 104/104 | 96/96 |  |
| 16-Bit RGB565, beide Bytefolgen | 2/2 | 104/104 | 96/96 |  |
| CLUT8 | 1/1 | 42/42 | 48/48 |  |
| **Gesamt** | **12/12** | **614/614** | **576/576** | **28/28** |

`PSET`, `PUT`, `POINT`, Teilbild- und Fenster-Clipping, Offscreen-Wechsel und gleich kodierte Paletteinträge bestanden in allen ausgewählten Modi. Alle regulären Gastläufe endeten mit Exitcode 0. Die 35 weiteren CLUT8-/HiColor-Auflösungen wurden inventarisiert. Der zweite RTG-Treiber ist geprüft. Die 32-Bit-Abdeckung bleibt bei `uaegfx`.

## P2 – Erster Grafiklauf auf OCS

AmigaOS 3.1 mit Kickstart 40.63 und Workbench 40.42 lief auf 68000/OCS. Drei BASIC-Proben wurden auf dem Gast kompiliert und ausgeführt. Alle drei Kompilierungen und Läufe lieferten im verifizierten Testbatch Exitcode 0.

| Probe | Beobachtung |
| --- | --- |
| ILBM | Ein 16 × 2 großes Zweiebenen-Testbild mit unkomprimiertem und ByteRun1-kodiertem BODY lieferte bei beiden Dateien die erwarteten Metadaten und Pixel in Bitmap und Fenster. |
| Hardware-Sprite | Die Ebenenwörter entsprachen dem Quellbitmap. Zwei Positionen erzeugten verschiedene Sprite-Steuerwörter (`$444E4C01` und `$525A5A01`). Ausblenden und Freigabe liefen durch. |
| BOB-Animation | Sichtbarkeit, Verschieben, Wiederherstellen des alten Hintergrunds und Ausblenden wurden durch `POINT` auf dem 2-Bit-Ziel bestätigt. |
| GadTools | Button 117 erschien in der nativen Gadget-Liste. Deaktivieren und Aktivieren änderten sowohl die AQB-Eigenschaft als auch das native Gadget-Flag. |

Im ersten P2-Lauf scheiterte die ILBM-Protokollierung beim Anhängen an eine fehlende Datei. Das Protokoll wurde im Retest vorab geöffnet. Die erste BOB-Probe prüfte einen 2-Ebenen-BOB auf einem 3-Ebenen-Ziel und verfehlte den ersten Pixelsollwert. Der verifizierte Lauf verwendet gleiche Ebenenzahl und zeigt den BOB vor dem ersten Verschieben an. Die erste Kombination bleibt ungeklärt und die Logs bleiben im Nachweis erhalten.

Offen in P2 sind die visuelle Sprite-Ausgabe, interaktive Gadget-Ereignisse, weitere ILBM-/Animationsfälle, hörbare Audioausgabe, Maus und Tastatur, serielle Übertragung mit Rückkanal sowie echte Hardware. Der [Stage-2-Prüfplan](STAGE_2.md#p2--weitere-grafikfälle-geräte-und-echte-hardware) führt die verbleibenden Prüfungen.

Das Nachweisarchiv enthält die BASIC-Proben, Moduslisten, Soll-Ist-Tabellen, Gastprotokolle und die beiden kleinen synthetischen ILBM-Testdateien.

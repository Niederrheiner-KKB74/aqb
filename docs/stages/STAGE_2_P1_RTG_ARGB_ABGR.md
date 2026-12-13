# Stage 2 P1 – Korrektur für ARGB32 und ABGR32

Am 13. Dezember 2026 wurde [PR #20](https://github.com/Niederrheiner-KKB74/aqb/pull/20) mit `831eeec7cad4a996968873ef5e53f2e4489cb6ad` in `master` gemergt. Der Retest mit dem Korrekturcommit `55272a37dcdfc8941d11a6e8bb714626c5ba96bb` bestand in allen 34 betroffenen Display-IDs.

## Ursache und Korrektur

Der [Erstlauf](STAGE_2_P1_RTG_24_32.md) zeigte die Vertauschung schon in den geschriebenen Pixelbytes. Stift 2 hatte den RGB-Wert `$1050E8`. `PSET` und `PUT` schrieben in ARGB32 `00 E8 50 10` und in ABGR32 `00 10 50 E8`. `p96ReadPixel` meldete in beiden Fällen `$E85010`, und `POINT` lieferte Stift 9. Ein unabhängiger Test mit `p96WritePixel` und `p96WritePixelArray` ergab schon mit dem alten AQB-Build `$1050E8` und `POINT = 2`, sobald die RGB-Farbe direkt an Picasso96 übergeben oder im richtigen Zielformat bereitgestellt wurde.

`PSET` liest in den beiden Formaten die Stiftfarbe über `GetRGB32` und schreibt sie mit `p96WritePixel` in den Fenster-RastPort. `PUT` wandelt die planaren Stiftindizes mit der aktuellen Palette in einen temporären Picasso96-Puffer im Zielformat um. Der Blit in den Fenster-RastPort verwendet weiterhin die Grafikfunktionen für Clipping, Minterm und Bitmapmaske. Die Zuordnung von RGB-Werten zu Stiftindizes bei `POINT` bleibt fachlich unverändert. [Picasso96-API-Deklarationen](https://fossies.org/linux/fpcbuild/fpcsrc/packages/amunits/src/otherlibs/picasso96api.pas) · [P96-Treiberdokumentation](https://wiki.icomp.de/wiki/P96_Driver_Development#BlitPlanar2Direct)

## Retest unter WinUAE 6.0.0

Die RTG-Läufe verwendeten AmigaOS 3.1 mit Kickstart 40.68, Workbench 40.42 und 68040, 32 MiB Zorro-III-Fast-RAM und 8 MiB Zorro-III-RTG mit `uaegfx.card` 0.9, `Picasso96API.library` 2.300 und `rtg.library` 40.3994. Die OCS-Kontrolle verwendete AmigaOS 3.1 mit Kickstart 40.63 und 68000. Für jede TrueColor-Display-ID prüfte der Gast das tatsächlich aktive Format und protokollierte die Display-ID. Die Referenzprobe wurde je Profil einmal kompiliert und je Display-ID ausgeführt.

| Format | Display-IDs bestanden | Pixelvergleiche | Palettenwerte | Framebuffer-Proben |
| --- | ---: | ---: | ---: | ---: |
| ARGB32 | 17/17 | 884/884 | 816/816 | 68/68 |
| ABGR32 | 17/17 | 884/884 | 816/816 | 68/68 |
| RGB24 | 20/20 | 1.040/1.040 | 960/960 | 80/80 |
| BGR24 | 20/20 | 1.040/1.040 | 960/960 | 80/80 |
| RGBA32 | 17/17 | 884/884 | 816/816 | 68/68 |
| BGRA32 | 17/17 | 884/884 | 816/816 | 68/68 |
| **TrueColor gesamt** | **108/108** | **5.616/5.616** | **5.184/5.184** | **432/432** |

CLUT8 bestand 42/42 Vergleiche, OCS 30/30. Alle regulären Gastläufe endeten mit Exitcode 0. Geprüft wurden unter anderem absolute und relative `PSET`-Koordinaten, rechte und untere Fenstergrenzen, `PUT`-Teilbereiche, der Wechsel zwischen Fenster und Offscreen-Bitmap, identische Paletteinträge und `POINT = -1` außerhalb der Fensterfläche.

| Format | Pixelbytes für Stift 2 vorher | Pixelbytes nachher bei `PSET` und `PUT` | `p96ReadPixel` nachher | `POINT` nachher |
| --- | --- | --- | --- | ---: |
| ARGB32 | `00 E8 50 10` | `00 10 50 E8` | `$1050E8` | 2 |
| ABGR32 | `00 10 50 E8` | `00 E8 50 10` | `$1050E8` | 2 |

Die Zusatzprobe bei 800 × 600 bestand in ARGB32 und ABGR32 je 61/61 Vergleiche. Darin enthalten sind neun zusätzliche Prüfungen zum impliziten und wiederhergestellten Stift, dem maskierten `PUT` eines ungerade breiten Bitmap-Teilbereichs über mehrere Zeilen und `PUT` mit XOR-Minterm `$60`. Der transparente Pixel behielt Stift 1. Das erste XOR ergab `$C070F8`, das zweite stellte Stift 1 wieder her.

Die reguläre BGRA32-Matrix bestand. In der zusätzlichen BGRA32-XOR-Probe ergaben sowohl der alte als auch der neue Build beim ersten XOR `$3078C0` bei erwartetem `$C070F8`. In beiden Läufen stellte das zweite XOR Stift 1 wieder her. Die Zusatzprobe endete dadurch jeweils mit 60/61 und Exitcode 20. Die Abweichung bleibt offen. Ein weiterer RTG-Treiber und reale Hardware bleiben ebenfalls offen.

## Build und Nachweise

Der Linux-Crossbuild mit GCC 13.3.0 und m68k-amigaos-gcc 6.5.0b lief einschließlich Linux-CLI-Smoke-Tests und Archivprüfung mit `lha` und `lhasa` durch. Der WinUAE-Retest verwendete das aus dem geprüften LHA extrahierte AQB-Paket.

| Datei | SHA-256 |
| --- | --- |
| `aqb-0.9.0alpha1-stage2-rtg-argb.lha` | `4bd003cf3f5e0c4543819d9997f343cced69e787fda019c34234c17587c479cf` |
| `lib/_aqb.a` | `13b15d9906cf95231a0fa0d2ef3f8a3a941957713406d99fe5a88f18e5c7674a` |
| `winuae64.exe` | `d365aa5a45476a400a0d4ec85332efe500a5ad11c1b418af9f5877d3ee477c13` |

`AQB-Stage-2-P1-RTG-ARGB-ABGR-Nachweise.zip` enthält die BASIC-Quellen, Build- und Gastprotokolle, aktiven Modus-IDs, Pixel- und Palettentabellen, gepackten Framebuffer-Werte und den Vergleich der Zusatzprobe mit dem vorherigen Build.

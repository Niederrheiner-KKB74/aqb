# AQB Stage 2 · P1 RTG-Pixeltests für RGB555 und RGB565

**Stand 13. Dezember 2026.** PR #17 wurde in `master` gemergt (`131b53159d1068bea3f3605550738875ed3d30d8`). Unter WinUAE 6.0.0 bestanden **52 von 52 Prüfungen je Pixelformat**. Die beiden Kontrollprofile bestanden ebenfalls. Für RGB555 und RGB565 waren die Gast-Ergebnisdateien nach einem zweiten Kaltstart bytegleich. [PR #17](https://github.com/Niederrheiner-KKB74/aqb/pull/17)

## Testbasis und aktive Modi

Getestet wurde der freigegebene LHA-Build aus dem WBStartup-Retest (`69a55f3833760b7fefe9b738d3deb028671795e7`). Der Merge ergänzt gegenüber diesem Quellstand nur Dokumentation. LHA, Compiler und Runtime-Archive wurden vor dem Test anhand ihrer SHA-256 geprüft. Alle Gäste liefen unter AmigaOS 3.1 und WinUAE 6.0.0 x64. Die Picasso96-Profile verwendeten 68040, Kickstart 40.68, Workbench 40.42 und `rtg.library` 40.3994. Die OCS-Kontrolle verwendete 68000, Kickstart 40.63 und Workbench 40.42.

| Gastprofil | `GetVPModeID` | Desktop und Farbtiefe | Format am RastPort-Bitmap | Geprüfte Werte |
| --- | --- | --- | --- | ---: |
| Picasso96/uaegfx · RGB555 | `$50041101` | 800 × 600 × 15 Bit | `RGBFB_R5G5B5PC` (5) | **52/52** |
| Picasso96/uaegfx · RGB565 | `$50041100` | 800 × 600 × 16 Bit | `RGBFB_R5G6B5PC` (4) | **52/52** |
| Picasso96/uaegfx · 8-Bit-Kontrolle | `$50031000` | 640 × 480 × 8 Bit | `RGBFB_CLUT` (1) | **42/42** |
| Klassische OCS-Kontrolle | `$8000` | 640 × 256 × 2 Bit | Planar | **30/30** |

Die Picasso96-Probe las die Farbtiefe über `p96GetModeIDAttr` und den Formatcode über `p96GetBitMapAttr(P96BMA_RGBFORMAT)` am Bitmap des AQB-Fensters. Die WinUAE-Masken waren `rtg_modes=0x22` für RGB555 und `0x12` für RGB565 sowie für die CLUT-Kontrolle. Bei RGB555 führte die zuerst übernommene RGB565-Display-ID zum klassischen Bildschirm. Die Modusabfrage im Gast meldete `$50041101` als verfügbaren 15-Bit-Modus. Mit diesem Eintrag in den Bildschirmvoreinstellungen lief der vollständige RGB555-Test. [Picasso96-API und Formatkonstanten](https://build.alb42.de/fpcbin/docu/amiga/picasso96api/index-8.html) · [P96-Treiberdokumentation zu direkt kodierten Farben](https://wiki.icomp.de/wiki/P96_Driver_Development#BlitPlanar2Direct)

## Pixelpfade und Grenzen

- **`PSET` und `POINT`.** Absolute und relative Koordinaten sowie der erste und letzte sichtbare Pixel lieferten die vorgesehenen Stifte. `POINT` meldete an allen vier Außengrenzen `-1`, sowohl im rahmenlosen 160 × 120-Fenster als auch für die 152 × 107 große Zeichenfläche des gerahmten Fensters.
- **`PUT`.** Das vollständige planare 8 × 8-Bitmap und ein 4 × 4-Quellausschnitt lieferten die erwarteten Stifte. Beim teilweise überstehenden Blit blieb der letzte Innenpixel korrekt, der benachbarte Innenpixel blieb erhalten und zwei unabhängig gelesene Bildschirmpixel rechts und unterhalb des Fensters behielten ihren Ausgangswert.
- **Ausgabeziel.** Die Probe wechselte von der Fensterzeichnung zum planaren Offscreen-Bitmap, zurück ins Fenster für `PUT` und danach noch einmal zwischen beiden Zielen. Die gesetzten Pixel ließen sich auf beiden Zielen unverändert zurücklesen. In den RTG-Gästen enthielt die Quelle drei Bitplanes, in der OCS-Kontrolle zwei.
- **Unabhängige RGB-Messung.** Je zehn direkte `p96ReadPixel`-Abfragen bestätigten in den beiden HiColor-Profilen die Farben nach `PSET` und `PUT` in der jeweiligen Formatpräzision. Der Beispielstift 2 ergab in beiden Pfaden `$1050E8`.

## Mehrdeutige Paletteinträge

Die Probe lud die Palette über `graphics.library/LoadRGB32` und las die Grünanteile mit `GetRGB32` zurück. Die Stifte 4, 5 und 6 haben gleiche Rot- und Blauanteile und unterscheiden sich im Grünanteil. Die Tabelle gilt jeweils für `PSET` im Fenster und für `PUT` aus dem planaren Bitmap. [AmigaOS-Autodoc zu `LoadRGB32`](https://amigadev.elowar.com/read/ADCD_2.1/Includes_and_Autodocs_3._guide/node02FB.html)

| Geschriebener Stift | Sollfarbe | RGB555 · gelesene Farbe / `POINT` | RGB565 · gelesene Farbe / `POINT` | CLUT8 · `POINT` |
| ---: | --- | --- | --- | ---: |
| 4 | `$A04020` | `$A04020` / 4 | `$A04020` / 4 | 4 |
| 5 | `$A04420` | `$A04020` / 4 | `$A04420` / 5 | 5 |
| 6 | `$A04220` | `$A04020` / 4 | `$A04020` / 4 | 6 |

RGB555 quantisiert alle drei Farben auf denselben Wert. RGB565 erhält für Stift 5 das zusätzliche Grünbit. Bei identischer Kodierung lieferten beide Formate den niedrigsten Stiftindex. In der planaren Quelle blieben die Indizes 4, 5 und 6 einzeln lesbar.

## Nachweise und nächste Prüfplanfälle

Die vier ausgewerteten Gastläufe und die zwei zusätzlichen HiColor-Kaltstarts endeten bei Kompilierung und Ausführung jeweils mit Status 0. Die Hostauswertung bestätigt **176 von 176** Prüfergebnissen in der Matrix. Das Nachweisarchiv enthält die Testquelle, Soll-Ist-Tabelle, beide HiColor-Läufe, Gast- und Compilerlogs sowie die ausgewählten Emulatorparameter.

Die erste Testhilfe zum Setzen der Palette verwendete einen BASIC-`DECLARE EXTERN`-Aufruf mit fünf Registerargumenten für `SetRGB32`. In der dabei erzeugten Assemblerdatei überschreibt der Compiler das Indexregister `D0` bei der Übergabe des Viewport-Zeigers. Die ausgewertete Testhilfe verwendet den blockweisen `LoadRGB32`-Aufruf und prüft die geladenen Werte zurück. Der Befund zum Registeraufruf steht als separater Nachweis im Archiv.

Die 24-/32-Bit-Modi und der weitere RTG-Treiber bleiben die nächsten Fälle aus P1.

| Geprüftes Artefakt | SHA-256 |
| --- | --- |
| `aqb-0.9.0alpha1-stage2-wbstartup.lha` | `efe6e0a9d72d0b1b08cbca5719b548181b16c9e86653e371dad160f69c759a1e` |
| AQB-Compiler | `6894e6d5e630daa780d3f98322fb2c932a0e158d9d355f815e13e776a7f693dd` |
| `_aqb.a` | `8501a02d6beb9bd9aac242f6ac233dea4718bdda48d351b26d2a7ec1a47c5686` |
| `_brt.a` | `6f59a63ddfc82dae181a1e8a6b9be6c725d059471d55d92cb46209d13a36767d` |
| WinUAE 6.0.0 x64 | `d365aa5a45476a400a0d4ec85332efe500a5ad11c1b418af9f5877d3ee477c13` |

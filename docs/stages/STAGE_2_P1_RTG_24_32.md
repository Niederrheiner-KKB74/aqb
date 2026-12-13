# AQB Stage 2 · P1 RTG-Pixeltests mit 24 und 32 Bit

**Stand 13. Dezember 2026.** PR #19 wurde in `master` gemergt (`5f45da65d61b166b66714e1ce70500e0b83fabe9`). Unter WinUAE 6.0.0 wurden alle **108 verfügbaren Display-IDs** der sechs TrueColor-Formate im eingesetzten Picasso96/uaegfx-Profil ausgeführt. **74 Modi bestanden.** In den 34 ARGB32- und ABGR32-Modi waren Rot und Blau bei `PSET` und `PUT` bereits im Bildspeicher vertauscht. [PR #19](https://github.com/Niederrheiner-KKB74/aqb/pull/19)

## Testbasis und Matrix

Verwendet wurde der AQB-Build aus dem `SetRGB32`-Retest (`cf9a6f024c9abf4038f47167cbbd45d51df0f46c`). Der Merge ergänzt gegenüber diesem Stand Dokumentation. Die RTG-Gäste liefen mit AmigaOS 3.1, 68040, Kickstart 40.68, Workbench 40.42 und `rtg.library` 40.3994. LHA, Compiler und Laufzeitarchive wurden anhand ihrer SHA-256 geprüft.

Pro Format war neben CLUT genau ein TrueColor-Format in WinUAE aktiviert. `NextDisplayInfo`, `p96GetModeIDAttr` und `ModeNotAvailable` lieferten das Inventar. Sechs weitere Einträge meldeten den Verfügbarkeitscode `8192`. Für jeden verfügbaren Eintrag wurde die Display-ID über die Workbench-Bildschirmvoreinstellungen aktiviert. Der Gast bestätigte anschließend die Display-ID, Farbtiefe, Formatnummer und Bytes pro Pixel am AQB-Fenster. Bei den 18 nominell 320 Pixel breiten Modi meldete die Workbench eine virtuelle Breite von 640 Pixeln. Die erwarteten Display-IDs waren auch dort aktiv. [Picasso96-API und Formatattribute](https://build.alb42.de/fpcbin/docu/amiga/picasso96api/index-8.html)

| Picasso96-Format | Code / Bytes je Pixel | Display-ID bei 800 × 600 | Bestandene Modi | Pixelprüfwerte | Direkt gelesene Speicherwerte |
| --- | --- | --- | ---: | ---: | ---: |
| RGB24 (`R8G8B8`) | 2 / 3 | `$50041200` | **20/20** | 1.040/1.040 | 80/80 |
| BGR24 (`B8G8R8`) | 3 / 3 | `$50041201` | **20/20** | 1.040/1.040 | 80/80 |
| ARGB32 (`A8R8G8B8`) | 6 / 4 | `$50041300` | **0/17** | 374/884 | 0/68 |
| ABGR32 (`A8B8G8R8`) | 7 / 4 | `$50041301` | **0/17** | 374/884 | 0/68 |
| RGBA32 (`R8G8B8A8`) | 8 / 4 | `$50041302` | **17/17** | 884/884 | 68/68 |
| BGRA32 (`B8G8R8A8`) | 9 / 4 | `$50041303` | **17/17** | 884/884 | 68/68 |

Insgesamt entsprachen 4.596 von 5.616 Pixelprüfwerten, 296 von 432 direkten Speichermessungen und alle 5.184 Palettenprüfwerte dem Soll. Die beiden Kontrollprofile bestanden auf 8-Bit-Picasso96 mit **42/42** und auf klassischer OCS-Anzeige mit **30/30** Pixelprüfwerten. Alle Probeprogramme wurden erfolgreich kompiliert. Die 34 betroffenen Modusläufe lieferten über die Testassertion den Exitcode 20. Die übrigen 74 Läufe und die Kontrollen endeten mit Exitcode 0.

## Pixelpfade und Fehlerbild

- **Zeichnen, Blitten und Zielwechsel.** Geprüft wurden absolute und relative `PSET`-Koordinaten, Anfang und Ende des Fensters, `PUT` eines planaren 8 × 8-Bitmaps und eines 4 × 4-Ausschnitts sowie der wiederholte Wechsel zwischen Offscreen-Bitmap und Fenster. Das planare Bitmap lieferte seine ursprünglichen Stifte in allen 108 Modi.
- **Fenstergrenzen.** `POINT` lieferte an allen vier Außengrenzen `-1`, im rahmenlosen Fenster und in der Zeichenfläche eines gerahmten Fensters. Beim überstehenden `PUT` behielten die unabhängig gelesenen Bildschirmpixel rechts und unter dem Fenster ihren Ausgangswert.
- **Palette.** Die Stifte 4 und 6 wurden beide auf `$A04020` gesetzt, Stift 5 auf `$A04120`. In den vier bestandenen Formaten lieferte `POINT` jeweils 4, 5 und 4. `SetRGB32` und `GetRGB32` bestätigten die Palette einschließlich Nachbarstiften und Wiederherstellung auch in ARGB32 und ABGR32.

In ARGB32 und ABGR32 wichen je Display-ID dieselben 30 Ergebnisse ab. Das waren 20 Stiftvergleiche und alle zehn direkten `p96ReadPixel`-RGB-Vergleiche. Für den Beispielstift 2 mit Sollfarbe `$1050E8` lieferten `PSET` und `PUT` im nativen Aufruf `$E85010`. `POINT` ergab bei 800 × 600 jeweils Stift 9 statt 2.

| Format | Erwartete Bytes für Stift 2 | Bytes nach `PSET` und `PUT` | `p96ReadPixel` nach direktem Schreiben der Sollbytes | `POINT` nach direktem Schreiben |
| --- | --- | --- | --- | ---: |
| ARGB32 | `00 10 50 E8` | `00 E8 50 10` | `$1050E8` | 2 |
| ABGR32 | `00 E8 50 10` | `00 10 50 E8` | `$1050E8` | 2 |
| BGRA32 · Kontrolle | `E8 50 10 00` | `E8 50 10 00` | `$1050E8` | 2 |

Die Probe las zur Kontrolle die Bytes über `p96LockBitMap`. Ein zweiter Test schrieb die Sollbytes bei 800 × 600 direkt in einen einzelnen Fensterpixel. Beide Lesewege lieferten daraufhin die Sollwerte. Damit ist die Kanalvertauschung bereits beim Schreiben über die Stiftpfade sichtbar. Welche Komponente die Umwandlung verursacht, bleibt offen. [Picasso96-Schnittstelle für Bitmapzugriff](https://build.alb42.de/fpcbin/docu/amiga/picasso96api/p96lockbitmap.html) · [P96-Treiberdokumentation für planare Blits in direkt kodierte Formate](https://wiki.icomp.de/wiki/P96_Driver_Development#BlitPlanar2Direct)

## Nachweise

Das lokale Archiv `AQB-Stage-2-P1-RTG-24-32-Bit-Nachweise.zip` enthält das Modusinventar, die Matrix aller 108 Läufe, die 1.020 abweichenden Pixel-Messwerte, die Rohbytes aus dem Bildspeicher, die BASIC-Testquellen und die Gastprotokolle. Der weitere RTG-Treiber bleibt ein offener P1-Prüfpunkt.

| Geprüftes Artefakt | SHA-256 |
| --- | --- |
| `aqb-0.9.0alpha1-stage2-setrgb32.lha` | `fce68f921addf0d7d1b51736c4523c34ba7b9fb67763f0f5e230b4e2107b04cf` |
| AQB-Compiler | `dadf5b18bc749930d46355d8a9e76b32df155773ba3b18a9ba051b2b8acd7a06` |
| `_aqb.a` | `8501a02d6beb9bd9aac242f6ac233dea4718bdda48d351b26d2a7ec1a47c5686` |
| `_brt.a` | `6f59a63ddfc82dae181a1e8a6b9be6c725d059471d55d92cb46209d13a36767d` |
| WinUAE 6.0.0 x64 | `d365aa5a45476a400a0d4ec85332efe500a5ad11c1b418af9f5877d3ee477c13` |

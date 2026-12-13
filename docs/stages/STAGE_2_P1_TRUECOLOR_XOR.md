# Stage 2 P1 – RGB-XOR für `PUT` auf TrueColor

Am 13. Dezember 2026 wurde die Semantik für `PUT` mit Minterm `&H60` auf 24- und 32-Bit-Picasso96-Zielen festgelegt. AQB liest die RGB-Farbe des Quellstifts aus der aktuellen Fensterpalette und XOR-verknüpft die RGB-Kanäle mit den vorhandenen Zielkanälen. Bei 32 Bit behält jedes Zielpixel sein Alpha-Byte. Klassische planare Ziele, Offscreen-Bitmaps und CLUT8 verwenden weiterhin XOR auf Stiftbits. RGB555 und RGB565 verwenden weiterhin ihren bisherigen Pfad.

Die [frühere Diagnose](STAGE_2_RTG_XOR_PICASSO_IV_P2.md#p1--xor-mit-planarem-und-gepacktem-quellbitmap) hatte für dieselbe Quelle und dasselbe Ziel abhängig vom Blitpfad unterschiedliche Ergebnisse gezeigt. Programme, die sich auf das bisherige Stiftindex-XOR in betroffenen TrueColor-Modi stützen, können jetzt eine andere Farbe erhalten. Die Semantik steht auch in der [BASIC-Sprachreferenz](../../help/RefAmiga.md#put).

## Umsetzung

AQB wandelt den angeforderten Ausschnitt der planaren Quelle in einen temporären Picasso96-Puffer im Zielformat um. Der Quell-Alphawert ist null, damit das XOR die Zielbits des Alpha-Bytes erhält. Bei einer Bitmapmaske erhalten transparente Pixel den XOR-Wert null, auch wenn der aktuelle Paletteneintrag 0 eine andere Farbe hat oder ein Quellpixel seit dem Erzeugen der Maske geändert wurde. `ClipBlit` übernimmt das Clipping des Fenster-RastPorts. Die Sonderbehandlung für gewöhnliches Zeichnen in ARGB32 und ABGR32 bleibt aktiv.

## WinUAE-Retest

Der Quellcode für das getestete Paket steht in `766ccf514ec4e2fea3d394e8139e2f8e00f4ae8a`. Getestet wurde mit WinUAE 6.0.0 unter AmigaOS 3.1. Die RTG-Profile verwendeten 68040, Kickstart 40.68 und `rtg.library` 40.3994 mit `uaegfx.card` 0.9 oder `PicassoIV.card` 6.1093. Die OCS-Kontrolle verwendete 68000 und Kickstart 40.63.

| Format und Treiber | Auswahl bestanden | XOR-Prüfwerte | Referenz-Pixelprüfwerte |
| --- | ---: | ---: | ---: |
| RGB24, `uaegfx` | 20/20 | 560/560 | 1.040/1.040 |
| BGR24, `uaegfx` | 20/20 | 560/560 | 1.040/1.040 |
| ARGB32, `uaegfx` | 17/17 | 476/476 | 884/884 |
| ABGR32, `uaegfx` | 17/17 | 476/476 | 884/884 |
| RGBA32, `uaegfx` | 17/17 | 476/476 | 884/884 |
| BGRA32, `uaegfx` | 17/17 | 476/476 | 884/884 |
| BGR24, Picasso IV | 7/7 | 196/196 | 364/364 |
| **TrueColor gesamt** | **115/115** | **3.220/3.220** | **5.980/5.980** |
| CLUT8 | 1/1 | 5/5 | 42/42 |
| OCS | 1/1 | 5/5 | 30/30 |

Die 3.220 TrueColor-XOR-Prüfwerte umfassen 1.495 Rohwertprüfungen, davon 884 auf 32-Bit-Modi mit expliziten Alpha-Sollwerten. Die bisherige Referenzprobe bestätigte zusätzlich 460 unabhängige Framebuffer-Messungen für `PSET` und gewöhnliches `PUT` in TrueColor. Der alte Build verfehlte im Vorher-Vergleich 116 von 196 XOR-Prüfwerten in sieben repräsentativen TrueColor-Modi. Beide indizierten Kontrollen bestanden bereits vor der Änderung.

Die Gastprobe setzte vor dem Blit unter anderem den Zielwert `$D02010` mit Alpha `$5A`. Das erste `PUT` mit Quelle `$1050E8` ergab `$C070F8`. Nach dem zweiten `PUT` waren Farbe und Alpha wieder wie beim Ausgangspixel. Ein Wechsel der Farbe von Stift 3 beeinflusste das Ergebnis nicht. Ein Wechsel der Farbe des Quellstifts wirkte beim nächsten `PUT` sofort.

| Format | Bytes nach dem ersten XOR mit Ziel-Alpha `$5A` |
| --- | --- |
| RGB24 | `C0 70 F8` |
| BGR24 | `F8 70 C0` |
| ARGB32 | `5A C0 70 F8` |
| ABGR32 | `5A F8 70 C0` |
| RGBA32 | `C0 70 F8 5A` |
| BGRA32 | `F8 70 C0 5A` |

Die Proben deckten außerdem den Blit am unteren rechten Fensterrand, unveränderte Pixel außerhalb des Fensters, einen maskierten Ausschnitt über eine Wortgrenze hinweg sowie relative Zielkoordinaten ab. Alle Retest-Läufe endeten mit Exitcode 0. Der Retest fand ausschließlich im Emulator statt.

## Build und Nachweise

Der Linux-Crossbuild mit GCC 13.3.0 und m68k-amigaos-gcc 6.5.0b bestand einschließlich Linux-CLI-Smoke-Tests und Archivprüfung mit `lha` und `lhasa`.

| Datei | SHA-256 |
| --- | --- |
| `aqb-0.9.0alpha1-stage2-rgb-xor.lha` | `2b9033fc1b32056b1b89ab76c21e53257a4f1b95591c65f5e28a48010638a73e` |
| `lib/_aqb.a` | `529ccb210ae52afa7ab126b6f53010016773ef30cdc4c72665715d890f7a74d6` |
| `winuae64.exe` | `d365aa5a45476a400a0d4ec85332efe500a5ad11c1b418af9f5877d3ee477c13` |

`AQB-Stage-2-P1-TrueColor-XOR-Nachweise.zip` enthält die BASIC-Proben, Moduslisten, Soll-Ist-Tabellen, gepackte Pixelwerte sowie Build- und Gastprotokolle.

# AQB Stage 2 · P1 Registerkorrektur für SetRGB32

**Stand 13. Dezember 2026.** PR #18 wurde in `master` gemergt (`cd9f8d3a064502443f4ab3949682f857f184ba9f`). Der korrigierte AQB-Compiler führt `SetRGB32` unter WinUAE 6.0.0 in beiden Picasso96-Profilen mit den vorgesehenen Argumentregistern aus. Der Pixel-Retest lieferte dieselben Ergebnisdateien wie die vorherige Prüfung mit `LoadRGB32`. [PR #18](https://github.com/Niederrheiner-KKB74/aqb/pull/18)

## Ursache und Korrektur

`SetRGB32` erwartet den Viewport in `A0`, den Stiftindex in `D0` und Rot, Grün, Blau in `D1`, `D2`, `D3`. In der alten Assemblerausgabe überschrieb ein Nachladen über `D0` den bereits gesetzten Stiftindex. Außerdem wurde das Rot-Argument bei der Belegung von `D3` mit dem Blau-Argument überschrieben, bevor es nach `D1` kopiert werden konnte. Für den geprüften Aufruf mit Index 1 enthielt `D0` den Viewport-Zeiger und `D1` den Blauwert `$10101010`. [AmigaOS-Autodoc zu `SetRGB32`](https://d0.se/autodocs/graphics.library/SetRGB32)

Bei einem Registeraufruf mit callee-saved Argumentregistern sichert AQB deren alte Werte und legt die Argumente auf dem Stack ab, bevor es die festen Register belegt. Nach dem Aufruf stellt es die gesicherten Werte wieder her. Eine ausgelagerte Langwort-Kopie in ein bereits zugewiesenes Register lädt der Compiler direkt in dieses Ziel. Die Assemblerprüfung bestätigte für den korrigierten Aufruf `A0 = Viewport`, `D0 = 1`, `D1 = $D0D0D0D0`, `D2 = $20202020`, `D3 = $10101010` sowie die Wiederherstellung von `D2`, `D3` und Stackstand.

## Retest unter WinUAE 6.0.0

Die beiden Picasso96-Gäste liefen auf AmigaOS 3.1 mit 68040 und derselben Bildschirmkonfiguration wie in PR #18. Die Kontrollkonfiguration verwendete AmigaOS 3.1 mit 68000 und OCS. Der Gast bestätigte die Display-ID und das aktive Pixelformat am Bitmap des AQB-Fensters. Die Testquelle setzt die ursprünglichen sechs Stifte direkt über `SetRGB32` und stellt sie über denselben Aufruf mit variablen Argumenten wieder her.

| Gastprofil | Aktiver Modus | Palettenprüfwerte | Pixelprüfwerte | ABI-Kontrollen `extcall2` / `string1` |
| --- | --- | ---: | ---: | ---: |
| Picasso96/uaegfx · RGB555 | `$50041101`, 800 × 600 × 15 Bit, Format 5 | **48/48** | **52/52** | **2/2** |
| Picasso96/uaegfx · RGB565 | `$50041100`, 800 × 600 × 16 Bit, Format 4 | **48/48** | **52/52** | **2/2** |
| Klassische OCS-Kontrolle | `$8000`, 640 × 256 × 2 Bit | — | **30/30** | **2/2** |

Pro HiColor-Profil verifizierte `GetRGB32` beim Setzen und Wiederherstellen jeweils alle drei 32-Bit-Kanäle der sechs geschriebenen Stifte und der beiden unbeteiligten Nachbarstifte. `PSET`, `PUT` und `POINT` bestanden einschließlich Fensterrändern, Offscreen-Wechsel und gleich kodierter Paletteinträge. Die drei Pixel-Ergebnisdateien stimmten bytegleich mit den Referenzdateien aus PR #18 überein. Alle neun Gastkompilierungen und neun Gastprogrammläufe endeten mit Status 0.

## Build und Nachweise

Getesteter Quellstand `cf9a6f024c9abf4038f47167cbbd45d51df0f46c`. Der saubere Linux- und m68k-Build mit GCC 13.3.0 und m68k-amigaos-gcc 6.5.0b bestand die CLI- und Compiler-Smoke-Tests. `lha`, `lhasa` und 7-Zip prüften das Archiv erfolgreich. Das lokale Nachweisarchiv enthält die Testquellen, die Gast- und Buildprotokolle, die Referenzdateien, die erzeugte Assemblerausgabe und deren Vorher-nachher-Prüfung.

| Geprüftes Artefakt | SHA-256 |
| --- | --- |
| `aqb-0.9.0alpha1-stage2-setrgb32.lha` | `fce68f921addf0d7d1b51736c4523c34ba7b9fb67763f0f5e230b4e2107b04cf` |
| AQB-Compiler | `dadf5b18bc749930d46355d8a9e76b32df155773ba3b18a9ba051b2b8acd7a06` |
| `_aqb.a` | `8501a02d6beb9bd9aac242f6ac233dea4718bdda48d351b26d2a7ec1a47c5686` |
| `_brt.a` | `6f59a63ddfc82dae181a1e8a6b9be6c725d059471d55d92cb46209d13a36767d` |
| WinUAE 6.0.0 x64 | `d365aa5a45476a400a0d4ec85332efe500a5ad11c1b418af9f5877d3ee477c13` |

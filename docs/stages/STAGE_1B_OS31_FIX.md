# AQB Stage 1b – FFP unter AmigaOS 3.1 und POINT auf Picasso96

Am 13. Dezember 2026 bestanden die zuvor fehlschlagenden FFP-Tests unter AmigaOS 3.1 auf allen fünf CPU-Stufen. `POINT` lieferte auf dem 16-Bit-Picasso96-Screen die erwarteten Stifte. Die Korrekturen basieren auf dem Merge von PR #5 (`a7e893f875691552154b746b0e6318791f601907`). [Ausgangsbefund der sekundären Matrix](https://github.com/Niederrheiner-KKB74/aqb/blob/a7e893f875691552154b746b0e6318791f601907/docs/stages/STAGE_1B_MATRIX.md)

## Korrekturen

- **FFP-Literale.** Der Scanner liest Nachkommastellen als Zähler und Nenner und bildet den Bruch mit einer Division. Ganzzahlige Radixexponenten werden durch Multiplikation und Division angewendet. Der Compiler rundet anschließend die Binär64-Mantisse direkt auf die 24 FFP-Bits, bei einem Gleichstand auf die gerade Mantisse. Damit entfällt die von der AmigaOS-Version abhängige Zwischenkonvertierung in IEEE-Single. `0.5` wird als `0x80000040`, `3.14e+2` als `0x9D000049` ausgegeben. Letzteres ist exakt `314`; der Zwischenbuild hatte `0x9CFFFF49` erzeugt und scheiterte weiterhin bei der Subtraktions-Assertion in `opsingle1.bas`.
- **FFP-Potenzen.** Die Runtime berechnet ganzzahlige Exponenten im `LONG`-Bereich durch Quadrieren und Multiplizieren. Bei negativem Exponenten bildet sie zuerst den Kehrwert. `mathtrans.library 37.1` lieferte im Ausgangstest für Basis −2 und Exponent 3 einen Betrag von etwa 8,000000954. Der neue Pfad ergibt exakt −8. Nicht ganzzahlige Exponenten verwenden weiterhin `SPPow`. [AmigaOS Math Libraries](https://wiki.amigaos.net/wiki/Math_Libraries)
- **`POINT` auf Picasso96.** Bei einem Hi- oder Truecolor-Picasso96-Fenster liest AQB den RGB-Wert über `p96ReadPixel`. Es vergleicht die Palette in der tatsächlichen Farbpräzision des Bitmaps, etwa RGB565. Bei identischen kodierten Farben gewinnt der niedrigste Stiftindex. Für Farben ohne exakten Palettentreffer verwendet AQB `FindColor`. Planare Bitmaps und der 8-Bit-Pfad verwenden `ReadPixel`. [Picasso96-Pixelformate](https://wiki.icomp.de/wiki/P96_Driver_Development), [AmigaOS Grafikprimitive](https://wiki.amigaos.net/wiki/Graphics_Primitives)

## Wiederholungsprüfung

Die Tests liefen in der lokal installierten Amiga-Forever-Ausgabe von WinUAE `5.3.1`. Für den Start der separaten WinUAE-6.0-Installation war eine Windows-Freigabe erforderlich. Die sieben AmigaOS-3.1-Profile übernehmen CPU, Chipsatz und Workbench-Modus aus der sekundären Matrix. Sie meldeten Workbench `40.42`, `mathffp.library 40.1` und `mathtrans.library 37.1`.

| Ziel | Geprüfte Grafik | FFP und POINT |
| --- | --- | --- |
| AmigaOS 3.1 / 68000, 68010, 68020, 68030, 68040 | OCS, ECS, AGA | Bestanden |
| AmigaOS 3.1 / 68040 | Picasso96 640 × 480 × 8 Bit, Modus `0x50031000` | Bestanden |
| AmigaOS 3.1 / 68040 | Picasso96 800 × 600 × 16 Bit, Modus `0x50041100` | Bestanden |
| AmigaOS 3.2 / 68060 | Workbench und eigener AGA-Screen mit drei Bitplanes | Bestanden |

- `opsingle1.bas`, `opsingle2.bas`, `io5.bas`, `ffp_regression.bas` und die separaten FFP-Proben kompilierten und liefen in allen acht Profilen mit Exitcode `0`. Die Tests prüfen unter anderem `(-2)^3=-8`, `(-2)^(-3)=-0.125`, die exakten FFP-Rohwörter der Differenzen benachbarter Operanden und das Rücklesen von Dezimaltext.
- `point_rtg.bas` lieferte im Offscreen-Bitmap `2 3`, im Workbench-Fenster nach Zeichnen und `PUT` die Stifte `2 3 1 2 3` und außerhalb der Fenstergrenze `-1`. Das Programm endete in allen Profilen mit Exitcode `0`. Die 68060-Kontrolle umfasste außerdem den AGA- und ByteRun1-ILBM-Test.
- Der vollständige Cross-Build, die Linux-CLI-Smoke-Tests sowie die Archivprüfungen mit LHa, Lhasa und 7-Zip bestanden. Das geprüfte Archiv `aqb-0.9.0alpha1-stage1b-os31-ffp-rtg.lha` hat SHA-256 `500636d6df8e34594e15bb5cccb3b5cf11a49e8219ebb641e2e97ef43882a99a`. Die SHA-256 der Gastdateien lauten `655ca94bb7dfcb8783e232f1fd873a9f87f450f53056db3e045ebe21d4060b02` (Compiler), `1653656e589a75edec2aa56efd8ccb03b21168f0a7048771387e1b52351a4321` (`_brt.a`) und `8501a02d6beb9bd9aac242f6ac233dea4718bdda48d351b26d2a7ec1a47c5686` (`_aqb.a`).

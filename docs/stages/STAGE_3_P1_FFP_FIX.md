# AQB Stage 3 – FFP-Korrektur und P1.4-Retest

**Stand 14. Dezember 2026.** [PR #31](https://github.com/Niederrheiner-KKB74/aqb/pull/31) wurde als `3770b467038b018f5899f2f22a20083b6399bf58` in `master` gemergt. Die Korrektur aus `318b50e324b5ac030b7361d0da2b81f982360be3` besteht alle AQB-Prüfungen aus P1.4 unter WinUAE 6.0.0. [Ursprüngliche Befunde und Prüfregeln](STAGE_3_P1_FFP_NEIGHBORS.md)

## Korrekturen

- **`STR$`.** Die Laufzeit erzeugt die Dezimalziffern direkt aus FFP-Mantisse und -Exponent mit Ganzzahlarithmetik. Die Ausgabe rundet auf bis zu neun signifikante Stellen und entfernt abschließende Nullen. Die bestehende `VAL`-Konvertierung liest die Werte wieder ein. Die interne Formatierung wird auch von der numerischen `PRINT`-Ausgabe verwendet.
- **Potenzen.** Für positive Basen berechnet AQB den Logarithmus und die Exponentialfunktion für gebrochene Exponenten aus IEEE-Doppelpräzisions-Grundrechenarten und rundet das Ergebnis erst für die Rückgabe auf FFP. Der Übergang erhält Rundungsgleichstände, kanonische Null bei Unterlauf und Sättigung bei Überlauf gemäß den bestehenden FFP-Regeln. Die Lösung verwendet die reguläre `mathieeedoubbas.library`, Version 38.1 unter AmigaOS 3.1 und 47.2 unter 3.2. Bei fehlender Bibliothek greift der bisherige MathTrans-Pfad. Ein Zwischenstand mit dem direkten IEEE-Transzendenzaufruf zeigte auf 3.1 mit emulierter 68882 noch zwei Abweichungen und wurde durch die eigene Berechnung ersetzt.
- **Regression.** `ffp_regression.bas` prüft zusätzlich die Nachbarn des Minimums und Maximums im Dezimalrundlauf sowie die Potenz mit dem Exponenten unmittelbar unter −19.

## Build und Testmatrix

Linux- und m68k-Build, CLI-Smoke-Tests sowie Archivprüfung mit `lha` und `lhasa` waren erfolgreich. Die ersten Linkversuche zeigten einen vom Cross-Compiler erzeugten `memcpy`-Aufruf, den AQBs Runtime-Linker nicht auflösen konnte. Der geprüfte Stand verwendet für diese Kopien Exec `CopyMem`. Vor dem Start wurde das Paket in jedem Profil anhand der Prüfsummen kontrolliert.

| Artefakt | SHA-256 |
| --- | --- |
| `aqb-0.9.0alpha1-stage3-ffp-fix.lha` | `61d460514859017f9463cb5f4e023350f4685ca8d031a495bd582ebdf8ffd113` |
| `lib/_brt.a` | `0187c57f240ba193da2b2723fe08248ae661f0ef7d9769c7b5304ad546816ecb` |
| WinUAE 6.0.0 x64 | `d365aa5a45476a400a0d4ec85332efe500a5ad11c1b418af9f5877d3ee477c13` |
| Unveränderte P1.4-Sollwerte | `02a7bb60f430611b6c4518a5545f9f2edc1222cc19714e51f79fe2303e4934d9` |

Alle 44 abschließenden Kompilierungen und 44 Gastprogrammläufe endeten mit Rückgabecode 0. Die 244 bisherigen AQB-Rohwortprüfungen und alle 320 erweiterten AQB-Prüfungen bestanden.

| AmigaOS, CPU | FPU | AQB-Arithmetik | Literal und `VAL` | Exakter `STR$`-Rundlauf | Direkte OS-Aufrufe, erweitert |
| --- | --- | ---: | ---: | ---: | ---: |
| 3.1, 68020 | aus | 16/16 | 46/46 | 18/18 | 7/19 |
| 3.1, 68020 | 68882 | 16/16 | 46/46 | 18/18 | 7/19 |
| 3.2, 68020 | aus | 16/16 | 46/46 | 18/18 | 11/19 |
| 3.2, 68020 | 68882 | 16/16 | 46/46 | 18/18 | 11/19 |
| **Summe** | | **64/64** | **184/184** | **72/72** | **36/76** |

Der erweiterte Lauf stieg von 306 auf **356 von 396** bestandenen Prüfungen. Die Rohwörter waren je Betriebssystem mit und ohne emulierte 68882 identisch. Die direkten Bibliotheksproben reproduzierten ihre bisherigen Rohwörter einschließlich der 14 ursprünglichen und 40 erweiterten Abweichungen.

### Rohwortvergleich für gebrochene Exponenten

Alle vier Exponenten trafen in jedem Profil den exakten Referenzwert. Für die Basis 10 ergaben sich folgende Rohwörter.

| Exponent relativ zum Referenzwert | AQB-Rohwort in allen Profilen |
| --- | --- |
| unmittelbar unter 2 | `$C7FFFC47` |
| unmittelbar über 2 | `$C8000747` |
| unmittelbar unter −19 | `$EC1E0701` |
| unmittelbar über −19 | `$EC1E8E01` |

In zusätzlichen Gastproben bestanden je Profil fünf gebrochene Potenzen mit Kontrollwerten, Sättigung und Unterlauf. Je Profil bestanden außerdem 1.524 exakte `VAL(STR$(x))`-Rundläufe über alle 127 FFP-Exponenten, sechs Mantissen und beide Vorzeichen. Das sind 6.096 Rundläufe über die gesamte Matrix. Ein unabhängiger Ganzzahlvergleich bestätigte die Rückumwandlung der 72 aufgezeichneten P1.4-Ausgabetexte.

Die lokalen Nachweise enthalten Build- und Gastprotokolle, Eingaben, vorab festgelegte Solldaten sowie vollständige Vorher-Nachher-Tabellen. Die Prüfung auf echten Amiga-Rechnern bleibt bis zur Verfügbarkeit geeigneter Hardware offen.

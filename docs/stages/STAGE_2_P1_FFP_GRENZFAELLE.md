# AQB Stage 2 · P1 FFP-Grenzfälle unter WinUAE 6.0.0

**Stand 13. Dezember 2026. Prüfung durchgeführt, FFP-Abnahme offen.** Alle 24 Kompilierungen und 24 Programmläufe endeten mit Exitcode 0, einschließlich der vorhandenen FFP-Regression. Der getrennte Soll-Ist-Vergleich ergab **318 von 360 bestandenen Rohwortprüfungen**. Die Abweichungen liegen beim Einlesen von Dezimalliteralen, bei der Laufzeitkonvertierung mit `VAL` und in direkten Bibliothekskontrollen.

## Testbasis und Sollwerte

Getestet wurde der unveränderte AQB-Build aus dem Boolean-Retest. `master` stand nach dem Merge von PR #13 auf `fa5eead763de45a22033fd0901f3fd42bd0291f7`. Die SHA-256 des LHA lautet `33ab24b3834e9647b95d0cc5cf0d90fb79d86af3f68fcd23b327cdaf0fb360c2`. Compiler und Runtime-Archive wurden in allen vier Gästen überprüft. Die portable x64-Ausgabe von WinUAE 6.0.0 lief durchgehend mit einem 68020 und aktivem Instruktionscache. Pro Betriebssystem änderte sich nur das FPU-Modell. Der Gast bestätigte `ATTN $3` ohne FPU und `ATTN $8033` mit emulierter 68882. [Getesteter AQB-Build](https://github.com/Niederrheiner-KKB74/aqb/blob/fa5eead763de45a22033fd0901f3fd42bd0291f7/docs/stages/STAGE_2_P1_BOOLEAN_XOR.md)

Die Rohwort-Sollwerte und Toleranzen wurden vor der jeweiligen Messrunde in drei Dateien festgeschrieben. Für Literale galt die im AQB-Encoder vorgesehene Rundung zur nächsten Mantisse mit geradem niederwertigstem Bit bei Gleichstand. Für direkte MathFFP-Rundungsgleichstände waren beide benachbarten Ergebnisse zulässig. Die ausgewählten MathTrans-Näherungen hatten bis zu vier ULP Toleranz, die ausgewählten Dezimalumwandlungen je nach Fall ein oder zwei ULP. Eine ULP ist hier der Abstand zum nächsten darstellbaren FFP-Wert. Für Null und Unterlauf war das kanonische Rohwort `$00000000` vorgesehen, für Überlauf ein betragsmäßig gesättigter Wert mit dem jeweiligen Vorzeichen. [AQB-FFP-Encoder](https://github.com/Niederrheiner-KKB74/aqb/blob/fa5eead763de45a22033fd0901f3fd42bd0291f7/src/compiler/util.c#L434) · [AmigaOS-Dokumentation zu den Math Libraries](https://wiki.amigaos.net/wiki/Math_Libraries)

## Matrix

| Gastprofil | MathFFP / MathTrans | Literale | BASIC-Arithmetik | BASIC-MathTrans | STR$/VAL | Direkte Bibliotheksproben | Gesamt |
| --- | --- | ---: | ---: | ---: | ---: | ---: | ---: |
| AmigaOS 3.1 · ohne FPU | 40.1 / 37.1 | 18/20 | 18/18 | 8/8 | 10/15 | 25/29 | **79/90** |
| AmigaOS 3.1 · 68882 | 40.1 / 37.1 | 17/20 | 18/18 | 8/8 | 10/15 | 25/29 | **78/90** |
| AmigaOS 3.2 · ohne FPU | 46.1 / 47.1 | 20/20 | 18/18 | 8/8 | 10/15 | 26/29 | **82/90** |
| AmigaOS 3.2 · 68882 | 46.1 / 47.1 | 17/20 | 18/18 | 8/8 | 10/15 | 26/29 | **79/90** |

Die BASIC-Arithmetik mit vorgegebenen Rohwörtern bestand alle 72 Prüfungen. Dazu gehören die benachbarten Werte auf beiden Seiten von 1, Auslöschung und die beiden Vorzeichen, der kleinste positive FFP-Wert `$80000001` (`2^-64`) und der größte Betrag (`$FFFFFF7F` bzw. `$FFFFFFFF`). Überlauf bei Addition und Multiplikation sowie Unterlauf bei Multiplikation und Division lieferten die vorgesehenen Rohwörter. An den beiden getesteten Additions-Gleichständen lieferte MathFFP jeweils den unteren Kandidaten, bei den beiden `LONG → SINGLE`-Gleichständen jeweils den oberen. Alle direkten FFP/IEEE-Konvertierungsproben bestanden. BASIC-`EXP(1)` ergab auf 3.1 `$ADF85442` und auf 3.2 `$ADF85542`, eine Abweichung von einer ULP innerhalb der vorab festgelegten Toleranz.

## Dezimalliterale und FPU

Nur vier Rohwortfälle änderten sich innerhalb eines OS-Profils mit der FPU-Einstellung. Alle vier sind Dezimalliterale. Die Rohwörter stammen aus dem BASIC-Programm und erscheinen bereits in der vom Gastcompiler erzeugten Assemblerausgabe. Die gleichwertigen Hexadezimalliterale für die Rundungsgleichstände und das Minimum bestanden auf allen vier Profilen. Das grenzt die Abweichung auf das Einlesen bzw. Umrechnen von Dezimalliteralen vor der FFP-Ausgabe ein. [Zahlenparser in AQB](https://github.com/Niederrheiner-KKB74/aqb/blob/fa5eead763de45a22033fd0901f3fd42bd0291f7/src/compiler/scanner.c#L203)

| Dezimalliteral | Soll | 3.1 ohne FPU | 3.1 mit 68882 | 3.2 ohne FPU | 3.2 mit 68882 |
| --- | --- | --- | --- | --- | --- |
| Vorgänger von 1 | `$FFFFFF40` | `$FFFFFF40` | `$80000041` | `$FFFFFF40` | `$80000041` |
| Ungerader unterer Kandidat am Gleichstand | `$80000241` | `$80000141` | `$80000141` | `$80000241` | `$80000141` |
| Gleichstand mit Übertrag auf 2 | `$80000042` | `$FFFFFF41` | `$80000042` | `$80000042` | `$80000042` |
| Kleinster positiver Wert | `$80000001` | `$80000001` | `$00000000` | `$80000001` | `$00000000` |

In der Assemblerausgabe steht beim dezimalen Minimum in beiden 68882-Läufen der Kommentar `NaN`. Das geladene Maschinenwort und der Laufzeitwert sind jeweils `$00000000`.

## Laufzeitkonvertierung und Bibliothekskontrollen

- **Dezimalumwandlung mit `VAL`.** Am ungeraden Gleichstand lieferte `VAL` in allen Profilen `$80000041`, obwohl `$80000141` oder `$80000241` erforderlich war. `VAL` las den kleinsten positiven FFP-Wert sowohl aus dem vorbereiteten Dezimaltext als auch aus `STR$(Minimum)` als Null. `STR$` gab auf 3.1 `5.420983776e-20` und auf 3.2 `5.421010976e-20` aus. Die Unterschiede in der Ausgabe sind von der anschließenden Umwandlung zu unterscheiden.
- **Vorzeitige Skalierung in `VAL`.** `VAL("6.25e-20")` ergab Null, obwohl das Endergebnis als `$9392EF01` darstellbar ist. Der direkte Aufruf von MathTrans lieferte für den Faktor `10^-20` bereits Null. Bei der gleichwertigen Schreibweise `0.625e-19` wurde die Mantisse `0.625` korrekt gelesen. MathTrans 37.1 lieferte für `10^-19` `$EC1EBA01` und nach Multiplikation mit der Mantisse `$93933401` (69 ULP über dem Soll). MathTrans 47.1 lieferte schon für `10^-19` Null. Die getrennte Bibliotheksrechnung reproduziert in beiden OS-Versionen das jeweilige `VAL`-Ergebnis. [Skalierung in AQB](https://github.com/Niederrheiner-KKB74/aqb/blob/fa5eead763de45a22033fd0901f3fd42bd0291f7/src/lib/_brt/astr.c#L1018)
- **Direkte Bibliotheksproben.** Bei der Subtraktion von 1 minus seinem Vorgänger kam aus MathFFP 40.1 `$8000002A` und aus 46.1 Null. Die BASIC-Subtraktion lieferte in allen Profilen den erwarteten Wert `$80000029`. Für `10^2` gab MathTrans 37.1 `$C7FFFB47` zurück, fünf ULP unter dem Soll `$C8000047` und damit eine ULP außerhalb der Testtoleranz. MathTrans 47.1 lieferte das Sollwort. Die Bibliotheksproben nutzen die dokumentierten AmigaOS-Vektoren. [Amiga Developer CD · Funktionsvektoren](https://amigadev.elowar.com/read/ADCD_2.1/Includes_and_Autodocs_2._guide/node0550.html)

Das lokale Archiv `AQB-Stage-2-P1-FFP-Grenzfaelle-Nachweise.zip` enthält die vorab festgeschriebenen Sollwerte samt Prüfsummen, 360 Einzelvergleiche, Testquellen, Assemblerdateien, Bibliotheksversionen und Gastlogs. In der ersten Ausführung der direkten Bibliotheksprobe waren die Operandenregister von `SPSub` und `SPDiv` für die beabsichtigte Rechnung vertauscht. Die dokumentierten Zahlen stammen aus dem korrigierten Lauf in allen vier Profilen. Die ursprünglichen Sollwerte blieben dabei unverändert.

# AQB Stage 3 – P1.4 FFP-Grenzfälle und Nachbarwerte

**Stand 14. Dezember 2026.** P1.4 wurde unter WinUAE 6.0.0 auf AmigaOS 3.1 und 3.2 ausgeführt. Die bisherigen AQB-Sollwerte blieben bestätigt. Die Nachbarproben zeigen Abweichungen bei gebrochenen Exponenten und bei der Dezimalausgabe von `STR$`. [Stage-3-Prüfplan](STAGE_3.md)

## Aufbau und Sollwerte

[PR #30](https://github.com/Niederrheiner-KKB74/aqb/pull/30) wurde als `acb75add3108f2cf926a9c283c067b7667cda6eb` in `master` gemergt. Die vier Profile verwendeten das bereits geprüfte LHA aus `5bc0f80367376be736aa09ca335cc1352648f3c0`. `src` und `tests` sind zwischen diesem Build und dem Merge identisch. Vor jedem Gaststart wurden Compiler und Laufzeitbibliotheken geprüft. [Build-Nachweis](STAGE_3_WBSTARTUP_FALLBACK.md)

| Grundlage | SHA-256 |
| --- | --- |
| `aqb-0.9.0alpha1-stage3-wbstartup-fallback.lha` | `61ab94420e02392c4b1f72c9070c0686fe83f594b9519fcc2a2353f12d9a9f45` |
| `winuae64.exe` 6.0.0 | `d365aa5a45476a400a0d4ec85332efe500a5ad11c1b418af9f5877d3ee477c13` |
| Vor dem Start festgelegte Datei `expected-neighbors.tsv` | `02a7bb60f430611b6c4518a5545f9f2edc1222cc19714e51f79fe2303e4934d9` |

Jedes AmigaOS lief auf einem 68020 mit aktivem Instruktionscache, jeweils ohne FPU und mit emulierter 68882. Die Exec-`AttnFlags` bestätigten die FPU-Konfiguration. AmigaOS 3.1 meldete MathFFP 40.1 und MathTrans 37.1. AmigaOS 3.2 meldete MathFFP 46.1 und MathTrans 47.1.

Für die vier bekannten Fallgruppen wurden die direkten Operationen und die entsprechenden BASIC-Ausdrücke mit den ursprünglichen Operanden sowie mit unmittelbar benachbarten darstellbaren Werten geprüft. Bei den Potenzen wurden Basis und Exponent einzeln variiert. Beim skalierten Produkt wurde zusätzlich die Multiplikation mit dem korrekt gerundeten Potenz-Rohwort isoliert.

Die Host-Referenz nutzte rationale Arithmetik für die ganzzahligen Exponenten und die skalierte Multiplikation. Die Referenz für gebrochene Exponenten nutzte Binary64 und verwarf Eingaben nahe an einem FFP-Rundungsmittelpunkt. Subtraktion, isolierte Multiplikation, Literale, `VAL` und `VAL(STR$(x))` wurden auf exakte Rohwörter geprüft. Für direkte Potenzen galten wie in Stage 2 ±4 ULP, für das direkte skalierte Produkt ±2 ULP. Für die mehrstufige AQB-Berechnung mit ganzzahligem Exponenten −19 oder anschließendem Skalieren waren vorab ±32 ULP vorgesehen. Diese Toleranz deckt die Rundungen aus Kehrwertbildung und wiederholter FFP-Multiplikation ab. Für die übrigen AQB-Potenzen galten ±4 ULP.

## Ergebnisse

In der abschließenden Matrix waren alle **40 Kompilierungen und 40 Programmläufe** erfolgreich. Die Ergebnistabelle der 360 bestehenden Prüfungen war bytegleich mit P0. Alle 244 bestehenden AQB-Prüfungen bestanden. Die **14 bekannten direkten Bibliotheksabweichungen** wurden mit identischen Rohwörtern reproduziert. Das größte Rohwort auf AmigaOS 3.2 lag im älteren `STR$`-Rundlauftest innerhalb der damaligen Toleranz von ±2 ULP. [Ursprüngliche FFP-Sollwerte](STAGE_2_P1_FFP_DEZIMAL.md)

| AmigaOS | FPU | Direkte OS-Aufrufe | AQB-Arithmetik | Dezimalliteral und `VAL` | `VAL(STR$(x))` | Gesamt erweitert |
| --- | --- | ---: | ---: | ---: | ---: | ---: |
| 3.1 | aus | 7/19 | 12/16 | 46/46 | 4/18 | 69/99 |
| 3.1 | 68882 | 7/19 | 12/16 | 46/46 | 4/18 | 69/99 |
| 3.2 | aus | 11/19 | 15/16 | 46/46 | 12/18 | 84/99 |
| 3.2 | 68882 | 11/19 | 15/16 | 46/46 | 12/18 | 84/99 |
| **Summe** | | **36/76** | **54/64** | **184/184** | **32/72** | **306/396** |

Innerhalb jedes Betriebssystems waren die Rohwörter mit und ohne 68882 identisch. Die erneute Ausführung zur Textdiagnose reproduzierte alle 396 Rohwörter.

### Direkte Bibliotheksaufrufe und AQB-Arithmetik

- **Subtraktion.** Für `1 − Vorgänger(1)` war `$80000029` erwartet. MathFFP lieferte auf 3.1 `$8000002A` und auf 3.2 Null. AQB lieferte das erwartete Rohwort. Bei den beiden flankierenden Operanden `$FFFFFE40` und `$80000041` stimmten beide Pfade mit dem Soll überein.
- **Ganzzahlige Potenzen und Skalierung.** Alle AQB-Proben mit ganzzahligem Exponenten lagen innerhalb der vorab festgelegten Toleranz. Bei `10^-19` lieferte AQB auf beiden OS-Versionen `$EC1E5401` gegenüber dem Soll `$EC1E4A01` (+10 ULP). `0.625 × 10^-19` ergab im AQB-Arithmetikpfad +6 ULP auf 3.1 und +5 ULP auf 3.2. Die direkte Kette aus `SPPow` und `SPMul` verfehlte das Soll am Mittelpunkt und bei beiden benachbarten Skalenfaktoren. Die isolierte direkte Multiplikation mit dem korrekt gerundeten Potenzwert bestand alle zwölf Prüfungen.
- **Gebrochene Exponenten unmittelbar neben 2 und −19.** Alle 16 AQB-Ergebnisse waren rohwortgleich mit den direkten `SPPow`-Aufrufen. AQB verwendet dafür den MathTrans-Pfad. Auf 3.1 verfehlten alle vier gebrochenen Exponenten die ±4-ULP-Grenze. Auf 3.2 lieferte der Exponent unmittelbar unter −19 in beiden FPU-Konfigurationen Null, erwartet war `$EC1E0701`. Die anderen drei Fälle bestanden auf 3.2.

### Dezimalausgabe und Rückumwandlung

Alle Literale und `VAL`-Eingaben trafen ihre exakten Sollwörter. Ein unabhängiger Ganzzahlvergleich rundete jeden der **72 aufgezeichneten `STR$`-Texte** auf dasselbe Rohwort wie AQBs `VAL`. Die 40 Abweichungen zum ursprünglichen Rohwort entstehen damit bei der Ausgabe. Die folgende Auswahl zeigt positive Werte. Dieselben Effekte traten mit umgekehrtem Vorzeichen auf.

| Eingabe-Rohwort | AmigaOS 3.1, Text → Rohwort | AmigaOS 3.2, Text → Rohwort |
| --- | --- | --- |
| `$80000101`, erster Nachbar über dem Minimum | `5.420984256e-20` → `$00000000` | `5.421011456e-20` → `$80000101` |
| `$9392EE01`, Nachbar unter dem skalierten Wert | `6.249968528e-20` → `$9392BE01` | `6.25e-20` → `$9392EF01` |
| `$FFFFFE7F`, Nachbar unter dem Maximum | `9.223408704e+18` → `$FFFFFF7F` | `9.22337056e+18` → `$FFFFFD7F` |

Der kleinste Betrag selbst blieb auf beiden Betriebssystemen in beiden Vorzeichen rundlauffest. Auf 3.1 rundeten dagegen seine beiden getesteten Nachbarn auf Null. Der exakte Rundlauf des Maximalwerts auf 3.2 verfehlte das ursprüngliche Rohwort um zwei ULP, entsprechend dem früheren tolerierten Wert.

## Status

Die Messung und Zuordnung aus P1.4 sind abgeschlossen. Offen bleiben der `STR$`-Rundlauf für Nachbarwerte und die aus MathTrans übernommenen Abweichungen der AQB-Potenz bei gebrochenen Exponenten. Die Prüfung auf echten Amiga-Rechnern bleibt bis zur Verfügbarkeit geeigneter Hardware offen.

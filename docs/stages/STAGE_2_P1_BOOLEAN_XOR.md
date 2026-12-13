# AQB Stage 2 · Konstantes Boolean-XOR und P1-Retest

**Stand 13. Dezember 2026. Der P1-Prüfpunkt Speicher und Codeerzeugung ist bestanden.** Der ursprüngliche `opbool1`-Fehler und die erweiterte Regression laufen unter WinUAE 6.0.0 auf 68000 und 68060 mit Exitcode 0. Die Korrektur schließt den beim ersten P1-Lauf offenen Codeerzeugungsbefund. [Erster P1-Bericht](https://github.com/Niederrheiner-KKB74/aqb/blob/1e3b1214a751bda5c27a680c95f94a107205eb8a/docs/stages/STAGE_2_P1_SPEICHER_CODEERZEUGUNG.md)

## Ursache und Korrektur

Bei zwei konstanten Boolean-Operanden legte der XOR-Zweig das Ergebnis mit `CG_IntItem` in `Ty_const.u.i` ab. Beim Auslesen eines Boolean-Werts verwendet der Compiler `u.b`. Auf m68k lag bei der Ganzzahl `1` an dieser Stelle eine Null. Daher gab der Amiga-Compiler für `ASSERT ac XOR bc` mit `ac=TRUE` und `bc=FALSE` die Instruktion `move.w #0, d2` vor `__AQB_ASSERT` aus.

Die konstanten Boolean-Zweige für XOR, EQV, IMP, AND und OR verwenden jetzt `CG_BoolItem`. Die Darstellung entspricht damit der von Boolean-Literalen. Dieselbe Assertion erzeugt in beiden Gästen `move.w #-1, d2`. Der bestehende Test `opbool1.bas` enthält jetzt auch die drei weiteren XOR-Kombinationen, einen verschachtelten konstanten XOR/EQV-Ausdruck und ein konstantes AND mit wahrem Ergebnis. [Korrektur und Regression im getesteten Commit](https://github.com/Niederrheiner-KKB74/aqb/commit/c870106710cedfc705fe681b59cb454e193e78d7)

| Operanden | BASIC-Ergebnis | Als `INTEGER` |
| --- | --- | ---: |
| `FALSE XOR FALSE` | `FALSE` | 0 |
| `FALSE XOR TRUE` | `TRUE` | −1 |
| `TRUE XOR FALSE` | `TRUE` | −1 |
| `TRUE XOR TRUE` | `FALSE` | 0 |

## Testbasis und Ergebnisse

Der saubere Amiga-Build verwendete `master` nach Merge von PR #12 (`1e3b1214a751bda5c27a680c95f94a107205eb8a`) und den Fix `c870106710cedfc705fe681b59cb454e193e78d7`. CLI-Smoke-Tests sowie beide LHA-Archivprüfungen liefen erfolgreich. Die SHA-256 des LHA `aqb-0.9.0alpha1-stage2-bool.lha` lautet `33ab24b3834e9647b95d0cc5cf0d90fb79d86af3f68fcd23b327cdaf0fb360c2`, die des Amiga-Compilers `935fb0229f6765fba0dfa2d2bad3c4e69adf174d3958616d9589625c15412582`. Die beiden Runtime-Archive und `startup.o` sind bytegleich mit dem ersten P1-Lauf.

| Profil unter WinUAE 6.0.0 x64 | Kompiliert | Programmläufe | Ursprünglicher `opbool1` | Erweiterter `opbool1` |
| --- | ---: | ---: | --- | --- |
| AmigaOS 3.1 · 68000 · OCS | 15/15 | 13/13 | Exitcode 20 → 0 | bestanden |
| AmigaOS 3.2 · 68060 · I/D-Caches an · 32 MiB High Fast RAM | 16/16 | 14/14 | Exitcode 20 → 0 | bestanden |
| **Gesamt** | **31/31** | **27/27** | | |

- In beiden Gästen bestanden alle zehn ursprünglichen Integer-, Boolean- und Zeigertests mit den erweiterten Assertions in `opbool1`. Zusätzlich liefen die bytegleich aus dem ersten P1-Lauf übernommene `opbool1`-Eingabe sowie die separate XOR-Wertetabelle erfolgreich.
- Die Stack- und Speicher-Kontrollläufe bestanden. Die vier Unteraufrufe des Stacktreibers ergaben pro Gast `0, 0, 5, 0` und vier bestätigte Wiederherstellungen der Stackgrenzen. Der 68060 bestätigte die ausgerichteten und ungeraden Zugriffe im Fast-RAM-Block `0x404c3f38–0x404c4f37`.
- Der kalibrierte 68000-Decoder verarbeitete alle 31 Hunk-Objekte, darunter 13.645 Decoderzeilen aus dem 68000-Gast und 14.241 aus dem 68060-Gast. Es gab keine Rohworttreffer. Die 15 gemeinsamen Assemblerausgaben enthielten dieselben Instruktionen. In vier Integer-Tests unterschied sich lediglich der FFP-Dezimalkommentar zum identischen Rohwort `$A8000046` (`42.000000` auf 68000 und `41.999998` auf 68060).

Das lokale Archiv `AQB-Stage-2-P1-Boolean-XOR-Nachweise.zip` enthält Build- und Archivprüfungen, die Testquellen, Assemblervergleiche vor und nach der Korrektur, die WinUAE-Gastlogs und die Disassemblierungen.

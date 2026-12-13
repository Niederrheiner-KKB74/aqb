# AQB Stage 2 · P1 FFP-Dezimalkorrektur

**Stand 13. Dezember 2026.** PR #14 wurde in `master` gemergt (`d1a89a7d21687c30cb9f8cd314ddc85af81dc413`). Der Wiederholungslauf prüft die Korrekturen am AQB-Compiler und an der BASIC-Umwandlung `VAL` mit demselben Satz vorab festgelegter Rohwort-Sollwerte und Toleranzen wie im Erstlauf. [PR #14](https://github.com/Niederrheiner-KKB74/aqb/pull/14)

## Änderungen

- Der Compiler verarbeitet Dezimalziffern und Zehnerexponent mit Ganzzahlarithmetik. Die Zwischenrepräsentation für `SINGLE` erhält die Information darüber, auf welcher Seite eines FFP-Rundungsgleichstands das Literal liegt. Der vorhandene FFP-Encoder rundet auf die nächste darstellbare Mantisse und wählt bei Gleichstand die gerade Mantisse.
- `VAL` normalisiert Mantisse und Zehnerexponent gemeinsam und rundet direkt auf das FFP-Rohwort. Damit bleiben auch Ergebnisse wie `6.25e-20` darstellbar, deren isolierter Skalierungsfaktor `10^-20` bereits unterläuft. Echter Unterlauf liefert kanonische Null, Überlauf sättigt vorzeichenrichtig. `VAL("2.13E+2")` ergibt exakt 213. Die Regression `string3` prüft diesen Wert sowie die vorhandenen Schreibweisen für Hexadezimal-, Oktal- und Binärzahlen.
- `STR$` schreibt den kleinsten darstellbaren Betrag als `5.421010862e-20`. Die Ausgabe von MathFFP 40.1 lag bei diesem Fall unter der FFP-Unterlaufgrenze. Beide Vorzeichen wurden im Rundlauf `VAL(STR$(x))` geprüft.
- Der erste Kompilierversuch mit emulierter 68882 blieb nach Beginn der Registerallokation stehen. Die dabei verlangte Assemblerformatierung benutzte `%f` für den Dezimalwert im Kommentar. Die Ausgabe verwendet jetzt nur das kodierte FFP-Wort. Die sieben Testprogramme wurden danach in allen vier Profilen neu kompiliert und ausgeführt.

Eine unabhängige Linux-Referenz verglich 1.399 Eingaben mit exakter rationaler Rechnung und der Binary64-Konvertierung. Die Compiler- und Runtime-Rohwörter stimmten in allen Fällen überein. Darunter sind exakte Rundungsgleichstände und Dezimalwerte unmittelbar auf beiden Seiten dieser Grenzen. Der Prüfer lief mit aktiviertem UndefinedBehaviorSanitizer.

## Emulator und Sollwerte

Alle Gäste liefen unter WinUAE 6.0.0 x64 mit einem 68020 und aktivem Instruktionscache. Das FPU-Modell wechselte je Betriebssystem zwischen deaktiviert und 68882. Die Gastprobe prüfte die Einstellung über die Exec-`AttnFlags`. Compiler und Runtime wurden je Gast anhand der SHA-256 des neu gebauten Pakets geprüft. Alle 360 Einzelprüfungen verwenden die Sollwerte und Toleranzen aus dem Erstlauf. Die ergänzten BASIC-Assertions werden über ihre Programmrückgaben und das Regressionsprotokoll ausgewertet.

## Ergebnis

**244 von 244 AQB-Rohwortprüfungen bestanden.** Alle 28 Kompilierungen und 28 Gastprogrammläufe endeten mit Exitcode 0, darunter `ffp_regression` und `string3` je Profil. Alle 28 AQB-Abweichungen aus dem Erstlauf sind behoben. Einschließlich der direkten Bibliotheksproben stieg das Gesamtergebnis von 318 auf **346 von 360**.

| AmigaOS | FPU | MathFFP / MathTrans | Literale | BASIC-Arithmetik | BASIC-MathTrans | `STR$` / `VAL` | Direkte Proben | Gesamt, Erstlauf → Retest |
| --- | --- | --- | ---: | ---: | ---: | ---: | ---: | ---: |
| 3.1 | deaktiviert | 40.1 / 37.1 | 20/20 | 18/18 | 8/8 | 15/15 | 25/29 | 79 → 86/90 |
| 3.1 | 68882 | 40.1 / 37.1 | 20/20 | 18/18 | 8/8 | 15/15 | 25/29 | 78 → 86/90 |
| 3.2 | deaktiviert | 46.1 / 47.1 | 20/20 | 18/18 | 8/8 | 15/15 | 26/29 | 82 → 87/90 |
| 3.2 | 68882 | 46.1 / 47.1 | 20/20 | 18/18 | 8/8 | 15/15 | 26/29 | 79 → 87/90 |

In jedem Profil liefert das dezimale Literal für den Vorgänger von 1 `$FFFFFF40`, der Gleichstand mit ungeradem unteren Kandidaten `$80000241` und der Gleichstand mit Übertrag auf 2 `$80000042`. Das kleinste positive Literal, dessen Umwandlung mit `VAL` und der `STR$`-Rundlauf ergeben `$80000001`. `VAL("6.25e-20")` und `VAL("0.625e-19")` ergeben beide `$9392EF01`. Innerhalb desselben AmigaOS waren sämtliche gemessenen Rohwörter mit und ohne emulierte 68882 identisch.

### Abweichungen bei direkten OS-Bibliotheksaufrufen

Die folgenden Abweichungen gelten jeweils für beide FPU-Einstellungen. Sämtliche direkten Bibliotheksmessungen reproduzierten ihre Rohwörter aus dem Erstlauf.

| Direkte Probe | Soll | AmigaOS 3.1 | AmigaOS 3.2 |
| --- | --- | --- | --- |
| MathFFP · 1 minus Vorgänger von 1 | `$80000029` | `$8000002A` | `$00000000` |
| MathTrans · `10^2` | `$C8000047` ± 4 ULP | `$C7FFFB47` (−5 ULP) | `$C8000047` |
| MathTrans · `10^-19` | `$EC1E4A01` ± 4 ULP | `$EC1EBA01` | `$00000000` |
| MathTrans und MathFFP · `0.625 × 10^-19` | `$9392EF01` ± 2 ULP | `$93933401` | `$00000000` |

## Build und Nachweise

Der saubere Linux- und m68k-Build verwendete GCC 13.3.0 und m68k-amigaos-gcc 6.5.0b. Die CLI- und Compiler-Smoke-Tests sowie die Archivprüfung mit `lha` und `lhasa` waren erfolgreich. Teststand ist `8d93e957bdb53366be9712282ecce3cc5f184e59`. Das lokale Nachweisarchiv enthält die drei Sollwertdateien mit Prüfsummen, beide Ergebnistabellen, die Gastprotokolle, BASIC-Quellen, Assemblerausgaben und Build-Protokolle.

| Datei | SHA-256 |
| --- | --- |
| `aqb-0.9.0alpha1-stage2-ffp-decimal.lha` | `a085be35808a061db061423bcdda536246d5fe93e9d7a5b835a4979d3bd476c3` |
| AQB-Compiler | `f616485426aeddc2cfe52be16235b618a22352c2b08c02589c4fc1ebed37ce6e` |
| `_brt.a` | `6f59a63ddfc82dae181a1e8a6b9be6c725d059471d55d92cb46209d13a36767d` |
| `_aqb.a` | `8501a02d6beb9bd9aac242f6ac233dea4718bdda48d351b26d2a7ec1a47c5686` |
| WinUAE 6.0.0 x64 | `d365aa5a45476a400a0d4ec85332efe500a5ad11c1b418af9f5877d3ee477c13` |

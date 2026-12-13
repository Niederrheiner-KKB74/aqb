# AQB Stage 1b – FFP-Korrekturen und Wiederholungsprüfung

Am 13. Dezember 2026 bestanden die FFP-Wiederholungsprüfungen unter WinUAE mit AmigaOS 3.2 und 68060. AQB lieferte das richtige Vorzeichen bei Potenzen mit negativer Basis, gab Dezimalstellen wieder aus und erhielt die exakte Differenz benachbarter FFP-Werte.

Die Korrektur basiert auf dem Merge von PR #3 (`26bc7537cc419c7812cf79a4e60be705a9906abc`). Den Ausgangsbefund mit den vier fehlschlagenden Programmen hält das [erste Laufzeitprotokoll](https://github.com/Niederrheiner-KKB74/aqb/blob/26bc7537cc419c7812cf79a4e60be705a9906abc/docs/stages/STAGE_1B_RUNTIME.md) fest. [Merge von PR #3](https://github.com/Niederrheiner-KKB74/aqb/pull/3)

## Korrekturen

- **Negative Potenz.** Ein direkter `SPPow`-Aufruf lieferte auf dem Ziel für `(-2)^3` bereits `0x800000C4` (−8). AQB negierte das Ergebnis erneut. Der Laufzeithelfer ergänzt das negative Vorzeichen nur bei einer negativen Basis, einem ungeraden ganzzahligen Exponenten und einem positiven Bibliotheksergebnis. Die Prüfung umfasst auch negative Exponenten.
- **Dezimalausgabe und Exponenten.** Verschachtelte Aufrufe der NDK-Inlines für MathFFP und MathTrans beanspruchten beide `A6`. Im bisherigen Build sprang die Initialisierung der Zehnerpotenzen mit der Bibliotheksbasis von MathFFP zum Vektor von `SPPow`. Die Runtime führt die Aufrufe jetzt getrennt aus, erzeugt den Faktor für neun Nachkommastellen direkt mit `SPFlt(1000000000)` und formatiert Null ohne Exponenten. Auch beim Einlesen wissenschaftlicher Schreibweise sind `SPPow` und die anschließende Multiplikation getrennt. [AmigaOS Math Libraries](https://wiki.amigaos.net/wiki/Math_Libraries)
- **Subtraktion.** Der direkte `SPSub`-Aufruf auf `mathffp.library 46.1` lieferte für `0xFFFFFF3F − 0x80000040` das Wort `0x000000FF` und in Gegenrichtung Null. Bei nahen Operanden gleichen Vorzeichens richtet der AQB-Helfer die Mantissen auf dieselbe Skala aus und normalisiert die exakte Differenz. Für übrige Fälle bleibt `SPSub` der Rechenpfad. Der Compiler verwendet den korrigierten Helfer bei `SINGLE`-Subtraktionen mit mindestens einem Laufzeitoperanden. [MathFFP-Autodokumentation](https://bastya.net/AmigaDevDocs/mathffp.html#SPSub)

## Zielsystem und Build

- WinUAE `6.0.0`, AGA, 68060 Rev. 6 mit 68060-MMU, Kickstart `47.115`, Workbench `47.2`, `68060.library 46.4`, `mathffp.library 46.1` und `mathtrans.library 47.1`. Das Profil verwendete 32 MiB Zorro-III-Fast-RAM ab `0x40000000`. Die BASIC-Speicherprobe meldete `0x4005687E`. Die Cache-Flags `0x80001111` enthielten die I/D-Enable-Maske `0x0101`. `cpu_data_cache` war aktiv, JIT war aus. [Exec CacheControl](https://developer.amigaos3.net/autodocs/exec.library/CacheControl.html)
- Der Build erfolgte in einem frischen Checkout mit GCC `13.3.0` für Linux und bebbo `m68k-amigaos-gcc 6.5.0b 20260819091705`. Linux-CLI-Smoke-Tests, Hunk-Prüfung sowie die Archivtests mit LHa, Lhasa und 7-Zip bestanden.
- Der Amiga-Compiler und die Runtime im Gast stammten aus demselben geprüften LHA. Deren SHA-256 lauten `fb201fc4760f31a9642bec76acbc4021b16e4b5b4c29f7cd03909231259e776b` (Compiler) und `ce4f234eecb3ec1513302302721e8403d5cf93d998e99165c582b8fd2c73989e` (`_brt.a`). Das Archiv `aqb-0.9.0alpha1-stage1b-ffp.lha` hat SHA-256 `90d2e656622162ea270a6e9cc94bb2a069c642d8baff5ed27555996dcb16566b`.

## Ergebnisse

| Prüfung | Beobachtung |
| --- | --- |
| `opsingle2.bas` und `ffp_regression.bas` | `(-2)^3=-8` und `(-2)^4=16` zur Laufzeit. Negative Exponenten liefern `(-2)^(-3)=-0.125` und `(-2)^(-4)=0.0625`. Der bestehende Konstantenfall liefert ebenfalls `-8`. |
| `ffp.bas`, `ffp-isolation.bas` und `ffp_regression.bas` | Die Differenz zwischen `LOG(EXP(0.5))` und `0.5` ist `0x800000A8` (−2⁻²⁵), in Gegenrichtung `0x80000028` (+2⁻²⁵). Die Toleranzprüfung über `ABS` besteht. Der Regressionstest prüft zusätzlich beide Positionen eines Literals, gleiche Werte, negative Werte und unterschiedliche Vorzeichen. |
| `io5.bas`, `ffp_regression.bas` und Dezimalprobe | `STR$(1.5)` ergab `" 1.5"` und `STR$(-12.375)` ergab `"-12.375"`. Beide Werte überstanden `VAL` exakt. Null ergab `" 0"`. Kleine und große Werte bestanden die Rundreise in wissenschaftlicher Schreibweise. Der Dateitest schrieb `23.420000064` und las den FFP-Wert innerhalb der geprüften Toleranz sowie den Begleittext exakt zurück. |
| `opsingle1.bas` | Alle Operator- und Konvertierungsprüfungen bestanden. Das Produkt `3.14 * 314` und das Literal `985.96` liegen weiterhin einen darstellbaren Schritt auseinander (`0xF67D704A` bzw. `0xF67D714A`). Die drei Produktassertionen erlauben genau einen solchen Schritt, angegeben als exakt darstellbarer Bruch `1.0 / 16384.0`. |
| FFP- und Umgebungskontrollen | FFP-Wörter für ±1, trigonometrische Funktionen, Quadratwurzel, Exponentialfunktion, Logarithmus, Skalierung, `INT`, `FIX`, Cache- und High-Fast-RAM-Probe sowie der DOS-Kontrolltest bestanden. |

Die elf Gastprogramme kompilierten und liefen jeweils mit Exitcode `0`. Das Nachweisarchiv enthält die BASIC-Quellen, den Amiga-Shell-Aufruf, das Build-Protokoll sowie Vorher- und Nachher-Logs. Die Ergebnisse beziehen sich auf das getestete WinUAE-Profil und dessen Bibliotheksversionen.

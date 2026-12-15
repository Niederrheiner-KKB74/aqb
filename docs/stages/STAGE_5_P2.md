# AQB Stage 5 – Freigabeunterlagen für das geprüfte Amiga-LHA

**P2 abgeschlossen.** Für die Freigabeentscheidung liegt das unter WinUAE 6.0.0 geprüfte AQB-`0.9.0alpha1`-Paket vor. P2.8 bleibt offen, bis geeignete Amiga-Rechner verfügbar sind. Der Projektverantwortliche entscheidet über die Veröffentlichung. [Stage-5-Prüfplan](STAGE_5.md) · [Anleitung für Installation, Aktualisierung und Wiederherstellung](../INSTALL_AMIGA.md)

## Paket und Herkunft

| Angabe | Geprüfter Wert |
| --- | --- |
| Amiga-Paket | `aqb-0.9.0alpha1-stage4-p0.lha`, 1.318.542 Byte |
| Paket-SHA-256 | `d22fc1cc079640132aa75a787bd61ca7b05a98f56025ec42d3c6e1f3b76f53ba` |
| Build-Commit | [`79ff0d42454c9f6289d1835613ab89bdc2c02c7b`](https://github.com/Niederrheiner-KKB74/aqb/commit/79ff0d42454c9f6289d1835613ab89bdc2c02c7b) |
| Prüf- und Dokumentationsstand | `3c2aee7b99f900dea7bed174152eb2f3af565b69`, Merge von [PR #41](https://github.com/Niederrheiner-KKB74/aqb/pull/41) |
| Toolchain | GCC 13.3.0, m68k-amigaos-GCC 6.5.0b, `LC_ALL=C`, `TZ=UTC`, Build-Commit-Zeitstempel als `SOURCE_DATE_EPOCH` |
| Dateimanifest | `install-C.sha256`, 160 Dateien, SHA-256 `dbf4d54c567a8ea251f10f58c27b9a69f4f6cb07a267ff77e5f74cf4ecba9ebd` |
| Metadatenmanifest | `install-C.meta`, SHA-256 `4e486b84c5e2c2111957c4ec57b17627e1f089d960c68e1374824d418b0e8488` |
| Emulator | WinUAE 6.0.0 x64, SHA-256 `d365aa5a45476a400a0d4ec85332efe500a5ad11c1b418af9f5877d3ee477c13` |

Stage 4 erzeugte das Archiv zweimal bytegleich aus getrennten Checkouts. Der Vergleich vom Build-Commit zum Merge von PR #41 weist Änderungen an Dokumentation und Testskripten aus. Für P2 wurde die gesicherte LHA-Kopie mit 7-Zip 24.09 geprüft und frisch entpackt. Alle 160 Dateipfade und SHA-256-Werte entsprachen dem Manifest. Die Identität des LHA ordnet die Stage-4- und Stage-5-Gastnachweise dem Freigabepaket zu. [Reproduzierbarer Build](STAGE_4_P0.md#build-und-reproduzierbarkeit) · [Quellvergleich](https://github.com/Niederrheiner-KKB74/aqb/compare/79ff0d42454c9f6289d1835613ab89bdc2c02c7b...3c2aee7b99f900dea7bed174152eb2f3af565b69)

## Emulatorabnahme

| Nachweis für dieses LHA | Ergebnis |
| --- | --- |
| Stage 4 P0 | 81 Referenzläufe in acht Profilen mit AmigaOS 3.1 und 3.2, 68000 bis 68060 in den dokumentierten Profilen und OCS, ECS, AGA und Picasso96. Zwölf Workbench-Kaltstarts, Debugger-Folgeläufe und FFP-Retests bestanden. 83 von 107 normalisierten Ergebnisdateien waren bytegleich, die 24 Dateien mit geänderter Dezimalschreibweise ergaben die erwarteten FFP-Rohwörter. [Stage-4-Abschlussbericht](STAGE_4_ABSCHLUSS.md) |
| Stage 4 P1 | Vier Neuinstallationen und eine Aktualisierung bestanden. CLI, Workbench und Projektabläufe funktionierten in allen fünf Profilen. [Stage-4-Installationsnachweis](STAGE_4_P1.md) |
| Stage 5 P0 | Auf AmigaOS 3.1/68000 mit OCS und AmigaOS 3.2/68060 mit I/D-Caches und High Fast RAM bestanden je drei Kompilierungen und Gastläufe. In beiden Profilen verwarf die Hostprüfung alle drei Negativfälle. [Stage-5-P0-Bericht](STAGE_5_P0.md) |
| Stage 5 P1 | Vier Neuinstallationen mit je 160 geprüften Paketdateien. Das mitgelieferte Fibonacci-Beispiel lief auf beiden Kernprofilen per CLI und Workbench. Speichern und Wiederöffnen bestanden in allen vier Profilen. Auf Picasso96 bestanden die Pixelproben mit 8 und 16 Bit. Das Update und die Wiederherstellung auf 68060 bestanden mit dem vorhandenen Projekt. Alle 161 Dateien der vorherigen Installation wurden bytegleich wiederhergestellt. [Stage-5-P1-Bericht](STAGE_5_P1.md) |

## Änderungen für die Freigabe

- **IDE und Debugger.** F10 arbeitet am Editor-Breakpoint mit aktiven CPU-Caches. F9 entfernt den Breakpoint am aktiven Halt und stellt die Originalinstruktionen wieder her. Nach Abbruch, Neustart und `ERROR 5` greifen Breakpoints und Fortsetzen im Folgelauf. Der Workbench-Autostart wartet auf die konfigurierte Bildschirmwahl und verwendet bei ungültiger Präferenz oder Zeitüberschreitung einen eigenen Bildschirm. Die wiederholten Kaltstarts bestätigten, dass die Intuition-Dialoge verschwinden. [Debugger-Korrektur](STAGE_2_P0_2_F9.md) · [Workbench-Fallback und Debugger-Folgeläufe](STAGE_3_ABSCHLUSS.md#p1--randfälle-und-korrekturen)
- **Compiler und FFP.** Konstantes Boolean-XOR liefert einen Boolean-Wert. AQB korrigiert FFP-Subtraktion, Potenz und Dezimalausgabe sowie das Einlesen von Dezimalliteralen und `VAL`. `STR$` erhält den FFP-Wert beim Rundlauf, und die geprüften gebrochenen Potenzen liefern die erwarteten Rohwörter. [Stage-1b-Korrekturen](STAGE_1B_ABSCHLUSS.md) · [Stage-2-Korrekturen](STAGE_2_ABSCHLUSS.md#korrekturen-und-wiederholungsprüfungen) · [FFP-Retest](STAGE_3_P1_FFP_FIX.md)
- **RTG.** Die Registerübergabe für `SetRGB32`, die 16-Bit-`POINT`-Werte und die Kanalreihenfolge in ARGB32 und ABGR32 sind korrigiert. `PUT` mit XOR (`&H60`) verknüpft auf 24- und 32-Bit-Zielen die RGB-Kanäle. Ein zweiter identischer Blit stellt den ursprünglichen Wert wieder her. Bei 32 Bit bleibt das Ziel-Alpha erhalten. [Stage-1b-RTG-Korrektur](STAGE_1B_OS31_FIX.md) · [RTG-Retests und XOR-Semantik](STAGE_2_ABSCHLUSS.md#korrekturen-und-wiederholungsprüfungen)
- **Build und Installation.** Der Compiler serialisiert Modulimporte und exportierte Bezeichner in stabiler Reihenfolge. Die Gast-Kurzprüfung und die Anleitung für Installation, Aktualisierung und Wiederherstellung gehören zu den Freigabeunterlagen. [Build-Korrektur](STAGE_4_P0.md#build-und-reproduzierbarkeit) · [Anleitung](../INSTALL_AMIGA.md)

## Akzeptierte Befunde und P2.8

Die Abweichungen direkter OS-FFP-Aufrufe, der BOB-Fall mit zusätzlicher Ziel-Bitplane und der `INTERNAL_SERIAL`-Timeout zwischen zwei WinUAE-Instanzen bleiben akzeptierte Befunde. Die zusätzliche Picasso-IV-Matrix entfällt gemäß der dokumentierten Entscheidung. Die bereits geprüften Picasso-IV-Modi bleiben Teil der Nachweise. [Akzeptierte Befunde und Picasso IV](STAGE_3_ABSCHLUSS.md#akzeptierte-befunde-und-offener-hardwarepunkt)

**P2.8 bleibt offen.** Sobald geeignete Amiga-Rechner verfügbar sind, beginnt die Prüfung auf 68000/OCS und danach auf 68060 mit AmigaOS 3.2. Vorgesehen sind CLI- und Workbench-Start, FFP, Grafik sowie F9, F10 und Fortsetzen im Debugger. Auf 68060 werden Cache-Einstellung und Lage des Fast RAM erfasst. Bei verfügbarer RTG-Hardware kommen Treiber, Pixelformat und aktive Display-ID hinzu. [Hardwarelaufmatrix](STAGE_2_ABSCHLUSS.md#offene-prüfung-auf-echter-hardware)

## Freigabemappe

Die lokale Freigabemappe `aqb-0.9.0alpha1-stage5-freigabe.zip` unter `Documents/Codex/2026-12-15/aqb-stage5-p2` enthält das LHA, Datei- und Metadatenmanifest, den Prüfbericht, die Anwenderanleitung und die vier Nachweisarchive. `SHA256SUMS` in der Mappe erfasst die enthaltenen Dateien. Das LHA im Ordner `paket` ist das Amiga-Installationspaket.

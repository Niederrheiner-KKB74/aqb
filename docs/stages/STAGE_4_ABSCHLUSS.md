# AQB Stage 4 – P2-Abschlussbericht zum Emulatorstand

**Stand 15. Dezember 2026.** Der Emulator-Prüfumfang von Stage 4 ist abgeschlossen. P0 und P1 bestanden mit demselben reproduzierbaren AQB-Paket unter WinUAE 6.0.0. Die Hardwareprüfung P2.8 bleibt offen, bis geeignete Amiga-Rechner verfügbar sind. [Stage-4-Prüfplan](STAGE_4.md) · [P0-Ergebnisse](STAGE_4_P0.md) · [P1-Ergebnisse](STAGE_4_P1.md)

## Geprüfter Stand und Nachweise

Der Build stammt aus `79ff0d42454c9f6289d1835613ab89bdc2c02c7b`. Die erste Gegenprobe fand Unterschiede in 14 Symboltabellen. Nach der Korrektur ihrer Schreibreihenfolge lieferten zwei saubere Builds in getrennten Verzeichnissen identische Installationsdateien, Dateimetadaten und LHA-Archive. Der Compiler- und Laufzeitquellcode im Stand nach dem Merge von PR #37 (`fc9aae5d52598f941606bd44e60f7706bace0094`) entspricht dem geprüften Build. [Build und Reproduzierbarkeit](STAGE_4_P0.md#build-und-reproduzierbarkeit) · [PR #36](https://github.com/Niederrheiner-KKB74/aqb/pull/36) · [PR #37](https://github.com/Niederrheiner-KKB74/aqb/pull/37)

| Artefakt | SHA-256 |
| --- | --- |
| `aqb-0.9.0alpha1-stage4-p0.lha` | `d22fc1cc079640132aa75a787bd61ca7b05a98f56025ec42d3c6e1f3b76f53ba` |
| `winuae64.exe` 6.0.0 | `d365aa5a45476a400a0d4ec85332efe500a5ad11c1b418af9f5877d3ee477c13` |
| `AQB-Stage-4-P0-Nachweise.zip` | `5175eb687dbd0e37e52bc0810ed7698e82c421fc87b1f7cfa327dbc3359827d4` |
| `AQB-Stage-4-P1-Nachweise.zip` | `3725a08e667daeadfcdf2076be541653c634864042ef4360e2fa14b31cf54365c` |

## Abnahmeergebnisse

| Prüfpunkt | Ergebnis |
| --- | --- |
| P0, Referenzmatrix | Alle 81 Kompilierungen und Programmläufe in acht Profilen bestanden. Von 107 Ergebnisdateien waren 83 nach Normalisierung bytegleich. Die 24 Dateien mit geänderter Dezimalschreibweise lieferten die erwarteten FFP-Rohwörter. |
| P0, Workbench und Debugger | Alle zwölf Workbench-Kaltstarts bestanden. Die späten Picasso96-Wechsel erreichten den vorgesehenen 8- bzw. 16-Bit-Modus und beobachtete Intuition-Dialoge verschwanden selbständig. Die Debugger-Folgeläufe bestanden auf 68000 sowie auf 68060 mit I/D-Caches an und aus, einschließlich Breakpoint-Entfernen, Abbruch, Neustart und Fortsetzen nach `ERROR 5`. |
| P0, FFP | In den vier Profilen mit AmigaOS 3.1 und 3.2, jeweils mit und ohne emulierte 68882, bestanden alle 244 bisherigen und 320 erweiterten AQB-Prüfungen sowie 6.096 zusätzliche `STR$`/`VAL`-Rundläufe. |
| P1, Installation und Aktualisierung | Vier Neuinstallationen und eine Aktualisierung bestanden. Je Profil entsprachen alle 160 Paketdateien dem P0-Prüfsummenmanifest. Beim Update blieben bestehende Projektdatei, Projekt-Icon und lokale Installationsnotiz bytegleich. |
| P1, Alltag und Kurzlauf | CLI und Workbench, Bearbeiten, Speichern, Kompilieren, Ausführen und Wiederöffnen des BASIC-Projekts bestanden in allen fünf Profilen. Die Picasso96-Pixelprobe bestand bei 8 und 16 Bit. Der Kurzlauf für Bedingungen, FFP und Datei-I/O bestand auf 68000/OCS sowie auf 68060 mit aktiven I/D-Caches und High Fast RAM. |

Die vollständigen Profil- und Ergebnislisten stehen in den P0- und P1-Berichten. Der dokumentierte AmigaDOS-Kurzlauf ist im Repository enthalten. [P0-Matrix](STAGE_4_P0.md#acht-profil-referenzmatrix) · [P1-Matrix](STAGE_4_P1.md#gastmatrix-und-installation) · [Gast-Kurzlauf](../../tests/stage4-p1-smoke)

## Akzeptierte Befunde und P2.8

- Die direkten OS-FFP-Aufrufe reproduzierten ihre bisherigen Abweichungen. Die AQB-Prüfungen erfüllten ihre Sollwerte. Die akzeptierten Befunde zu BOBs mit zusätzlicher Ziel-Bitplane und zum Timeout von `INTERNAL_SERIAL` zwischen zwei WinUAE-Instanzen bleiben in Stage 3 dokumentiert. [Stage-3-Abschlussbericht](STAGE_3_ABSCHLUSS.md#akzeptierte-befunde-und-offener-hardwarepunkt)
- Die zusätzliche Picasso-IV-Testmatrix bleibt gestrichen. Die bereits ausgeführten Picasso-IV-Prüfungen bleiben als Nachweise erhalten. [Entscheidung zum Prüfumfang](https://github.com/Niederrheiner-KKB74/aqb/pull/33)
- **P2.8 bleibt offen.** Sobald geeignete Amiga-Rechner verfügbar sind, beginnt die Prüfung auf 68000/OCS und danach auf 68060 mit AmigaOS 3.2. Geprüft werden CLI- und Workbench-Start, FFP, Grafik und ein kurzer Debugger-Lauf. Auf 68060 werden Cache-Einstellung und Lage des Fast RAM und bei verfügbarer RTG-Hardware Treiber, Pixelformat und aktive Display-ID festgehalten. [Hardwarelaufmatrix](STAGE_2_ABSCHLUSS.md#offene-prüfung-auf-echter-hardware)

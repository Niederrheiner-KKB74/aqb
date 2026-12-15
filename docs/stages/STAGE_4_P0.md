# AQB Stage 4 – P0-Bericht

**Stand 15. Dezember 2026.** P0 ist bestanden. Der zusammengeführte AQB-Stand wurde mit einem einzigen reproduzierbaren Paket unter WinUAE 6.0.0 geprüft. Die Acht-Profil-Referenzmatrix und alle vorgesehenen Workbench-, Debugger- und FFP-Retests bestanden. [Stage-4-Prüfplan](STAGE_4.md) · [Planfreigabe](https://github.com/Niederrheiner-KKB74/aqb/pull/35)

## Build und Reproduzierbarkeit

PR #35 wurde als `39062210f829dc00562d715a5d732044db9c9f72` in `master` gemergt. Zwei saubere Builds dieses Stands lieferten identische Installationsmetadaten, aber unterschiedliche Inhalte in 14 `.sym`-Dateien und damit unterschiedliche LHA-Prüfsummen. Der Symbolschreiber verwendete die Iterationsreihenfolge von Tabellen, deren Schlüssel über Speicheradressen verteilt werden.

Seit `79ff0d42454c9f6289d1835613ab89bdc2c02c7b` serialisiert der Compiler Modulimporte und exportierte Bezeichner in Namensreihenfolge. Die Reihenfolge innerhalb einer Überladungsliste bleibt erhalten. Zwei frische Checkouts dieses Stands in unterschiedlichen Build-Verzeichnissen lieferten identische Dateiinhalte, Installationsmetadaten und LHA-Bytes. Beide Builds verwendeten GCC 13.3.0, m68k-amigaos-GCC 6.5.0b, `LC_ALL=C`, `TZ=UTC` und den Commit-Zeitstempel als `SOURCE_DATE_EPOCH`. CLI-Übersetzung, Assembler- und Hunk-Ausgabe und Fehlerdiagnostik sowie `lha t` und `lhasa t` bestanden in beiden Builds.

| Artefakt | SHA-256 |
| --- | --- |
| `aqb-0.9.0alpha1-stage4-p0.lha` | `d22fc1cc079640132aa75a787bd61ca7b05a98f56025ec42d3c6e1f3b76f53ba` |
| Manifest der Installationsdateien | `dbf4d54c567a8ea251f10f58c27b9a69f4f6cb07a267ff77e5f74cf4ecba9ebd` |
| Manifest der Installationsmetadaten | `4e486b84c5e2c2111957c4ec57b17627e1f089d960c68e1374824d418b0e8488` |
| Amiga-Compiler `aqb` | `a05d74b24e3de4947cccc73276d9b75c06c2249940b03fbc4bd7fab0811ab979` |
| BASIC-Laufzeit `lib/_brt.a` | `0187c57f240ba193da2b2723fe08248ae661f0ef7d9769c7b5304ad546816ecb` |
| WinUAE 6.0.0 x64 | `d365aa5a45476a400a0d4ec85332efe500a5ad11c1b418af9f5877d3ee477c13` |

Alle 27 Gastprofile erhielten Dateien aus demselben geprüften LHA. Der Start prüfte die SHA-256-Werte von Compiler, beiden Laufzeitbibliotheken und Workbench-Icon. In den Workbench-Profilen wurden auch die Kopien auf dem `WBStartup`-Systemvolume geprüft.

## Acht-Profil-Referenzmatrix

| AmigaOS | CPU und Grafik | Kompiliert und ausgeführt | Ergebnisdateien |
| --- | --- | ---: | ---: |
| 3.2 | 68060 mit I/D-Caches und High Fast RAM, AGA/Picasso96 | 11/11 | 16 |
| 3.1 | 68000/OCS, 68010/ECS, 68020/AGA, 68030/ECS, 68040/AGA, 68040/Picasso96 8 Bit und 16 Bit | 10/10 je Profil | 13 je Profil |
| **Summe** | **8 Profile** | **81/81** | **107** |

Zuerst liefen 68060 mit Caches und High Fast RAM, 68000/OCS und 68040/Picasso96 mit 16 Bit. Anschließend liefen die übrigen fünf Referenzprofile. Von 107 funktionalen Ergebnisdateien waren 83 nach der Stage-3-Normalisierung bytegleich. In den übrigen 24 änderte sich die Schreibweise von Dezimalzahlen in `ffp.run.log`, `ffp-probe.run.log` und der `PRINT #`-Ausgabe `hubba.txt`. Die vorab festgelegte Prüfung der Konsolenwerte wurde um die vom selben Formatierer erzeugte Dateiausgabe ergänzt. Ein unabhängiger Ganzzahlvergleich prüfte 168 Dezimalwerte, darunter 128 geänderte Schreibweisen, gegen die Soll-Rohwörter. So ergeben `23.420000064` und `23.4200001` beide `$BB5C2945`. Die Referenzrohwerte und die übrigen Inhalte der Dateien stimmten. [Stage-3-Referenzmatrix](STAGE_3_P0_REGRESSION.md#referenzmatrix)

## Retests der Stage-3-Korrekturen

- **Workbench.** Alle zwölf Kaltstarts unter AmigaOS 3.1 bestanden. Ohne Bildschirmpräferenz startete der Editor auf der OCS-Workbench. Mit ungültiger Display-ID oder nach Ablauf der Wartezeit blieb der Editor auf seinem eigenen Bildschirm geöffnet. Beim späten Wechsel erreichte die Workbench beide vorgesehenen Picasso96-Modi. Beobachtete Intuition-Dialoge verschwanden selbständig. Die Eingabeprobe öffnete das QA-Laufwerk auch bei laufendem AQB. [Workbench-Sollablauf](STAGE_3_WBSTARTUP_FALLBACK.md)
- **Debugger.** Auf 68060 mit I/D-Caches an und aus sowie auf 68000/OCS waren je 20 Kontrollpunkte erfolgreich. In jedem Profil bestanden drei Zyklen mit F9 am aktiven Halt, Abbruch und Neustart. Nach `ERROR 5` traf der Folgelauf den neu gesetzten Breakpoint. F10 und Fortsetzen führten zum erwarteten Kontrollhalt und zu `target=3` und `finish=3`. Die gemessenen Cache-Masken blieben `$101` und `$0`. [Debugger-Sollablauf](STAGE_3_P1_WORKBENCH_DEBUGGER.md#debugger-folgeläufe)
- **FFP.** Alle 44 Kompilierungen und 44 Gastläufe bestanden in den vier 68020-Profilen mit AmigaOS 3.1 und 3.2, jeweils mit und ohne emulierte 68882. Bestanden wurden alle 244 bisherigen und 320 erweiterten AQB-Prüfungen, darunter 72 exakte `STR$`-Rundläufe und 16 exakte gebrochene Potenzen. Hinzu kamen 6.096 Rundläufe über den gesamten FFP-Exponentenbereich. Die 14 ursprünglichen und 40 erweiterten Abweichungen der direkten OS-Bibliotheksproben wurden mit identischen Rohwörtern reproduziert. [FFP-Sollwerte](STAGE_3_P1_FFP_FIX.md)

## Status

Die Nachweise enthalten Build- und Gastprotokolle, Paket- und Dateiprüfsummen sowie die Soll-Ist-Tabellen. Als Nächstes folgt die Prüfung von Installation, Aktualisierung und Alltagsabläufen aus P1. Die zusätzliche Picasso-IV-Testmatrix bleibt gestrichen. P2.8 bleibt offen, bis geeignete Amiga-Rechner verfügbar sind. [Stage-4-Prüfplan](STAGE_4.md)

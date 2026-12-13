# AQB Stage 2 – Abschlussbericht

**Stand 13. Dezember 2026. Die Emulatorprüfung der Stage 2 ist abgeschlossen.** P0 ist bestanden. Die Korrekturen aus P1 sind im jeweiligen Wiederholungslauf bestätigt. Die P2-Emulatorprüfungen sind abgeschlossen, einschließlich der dokumentierten Entscheidung zu den seriellen und BOB-Befunden. Die Hardwareprüfung P2.8 bleibt offen, da derzeit keine realen Amiga-Rechner verfügbar sind. Der Stand in `master` für diesen Bericht ist `ca251e86af38b1287cb5ea15be95074424766b25`. [Stage-2-Prüfplan](STAGE_2.md) · [Merge von PR #25](https://github.com/Niederrheiner-KKB74/aqb/pull/25) · [Merge von PR #24](https://github.com/Niederrheiner-KKB74/aqb/pull/24)

## Emulator-Tests

P0.1 wiederholte mit dem archivierten Stage-1b-Build dieselben Quellen und Profile auf WinUAE 5.3.1 und 6.0.0. Beide Emulatorversionen lieferten in acht Profilen je **81 erfolgreiche Kompilierungen und 81 erfolgreiche Programmläufe** mit denselben funktionalen Referenzergebnissen. Die beobachteten Abweichungen betrafen Meldungen zu freien Speicherblöcken, freien Bytes und ganzzahliger Kompilierzeit. Die folgenden Prüfungen liefen mit WinUAE 6.0.0 x64. [P0.1-Referenzvergleich](STAGE_2_P0_WINUAE6.md)

| WinUAE-Referenzprofil | Weitere Prüfungen in Stage 2 |
| --- | --- |
| AmigaOS 3.2, 68060, AGA mit Picasso96 im Referenzlauf | Debugger mit I/D-Caches an und aus bei 32 MiB High Fast RAM ab `$40000000`. Stack und Zeigerzugriffe, Boolean-Code, Workbench und P2-Grafik in den jeweils protokollierten Profilen. |
| AmigaOS 3.1, 68000, OCS | Debugger, Stack und 68000-Opcode-Pfade, Workbench und P2-Grafik, Host-Audio, Tastatur, Maus und serielle Rückkanäle. |
| AmigaOS 3.1, 68010, ECS | Erweiterter Debugger-Retest. |
| AmigaOS 3.1, 68020, AGA | Erweiterter Debugger-Retest. Für FFP lief der 68020 zusätzlich mit AmigaOS 3.1 und 3.2, jeweils ohne FPU und mit emulierter 68882. |
| AmigaOS 3.1, 68030, ECS | Erweiterter Debugger-Retest. |
| AmigaOS 3.1, 68040, AGA | Erweiterter Debugger-Retest. |
| AmigaOS 3.1, 68040, Picasso96/`uaegfx`, 8 Bit | Workbench, `WBStartup` und CLUT8-Pixelkontrollen. |
| AmigaOS 3.1, 68040, Picasso96/`uaegfx`, 16 Bit | Workbench, `WBStartup` und HiColor-Pixeltests. Zusätzliche `uaegfx`-Profile prüften jeweils die verfügbaren 24- und 32-Bit-Modi. |

Die **sieben Debugger-Konfigurationen** umfassten zwei 68060-Läufe mit wechselndem Cache-Zustand und je einen Lauf auf 68000, 68010, 68020, 68030 und 68040. In allen sieben Profilen bestanden Breakpoint setzen und auslösen, zweimal F10, Fortsetzen, Entfernen mit F9 am aktiven Halt, Abbruch, Neustart und der getrennte Halt bei `ERROR 5`. Die Nachweise enthalten Programmzähler, Dateimarker und auf 68060 die Wiederherstellung des gepatchten Maschinenworts. [P0.2-Debugger-Retest](STAGE_2_P0_2_F9.md)

## Korrekturen und Wiederholungsprüfungen

| Gemergte Korrektur | Bestätigtes Ergebnis |
| --- | --- |
| F9 am aktiven Editor-Breakpoint | Die Debugger-Schleife stellt die Originalinstruktionen der betroffenen Quellzeile wieder her und aktualisiert die CPU-Caches. F10 und F5 funktionieren unmittelbar danach. Ergebnis 7/7 Konfigurationen. [PR #11](https://github.com/Niederrheiner-KKB74/aqb/pull/11) · [Retest](STAGE_2_P0_2_F9.md) |
| Konstantes Boolean-XOR | Die Konstantenauswertung speichert das Ergebnis als Boolean. Der ursprüngliche Fehler in `opbool1` ist auf 68000 und 68060 behoben. Mit Stack-, Speicher- und Kontrollfällen bestanden 31 Kompilierungen und 27 Programmläufe. Die Disassemblierung der geprüften Gastobjekte bestätigte die untersuchten 68000-Pfade. [PR #13](https://github.com/Niederrheiner-KKB74/aqb/pull/13) · [Speicher und Codeerzeugung](STAGE_2_P1_SPEICHER_CODEERZEUGUNG.md) · [Retest](STAGE_2_P1_BOOLEAN_XOR.md) |
| FFP-Dezimalliterale und `VAL` | Parser und Runtime runden über Ganzzahlarithmetik auf die FFP-Darstellung. `STR$` erhält den kleinsten Betrag im Rundlauf, und die Assemblerausgabe verwendet das kodierte FFP-Wort. Auf AmigaOS 3.1 und 3.2 mit und ohne emulierte 68882 bestanden alle 244 AQB-Rohwortprüfungen sowie 28 Kompilierungen und 28 Gastläufe. Von 116 direkten MathFFP-/MathTrans-Messungen lagen 14 außerhalb der Sollwerte. [PR #15](https://github.com/Niederrheiner-KKB74/aqb/pull/15) · [Retest](STAGE_2_P1_FFP_DEZIMAL.md) |
| `WBStartup` und Bildschirmwahl | AQB wartet beim unbeaufsichtigten Start auf den konfigurierten Workbench-Modus. Bei 8- und 16-Bit-Picasso96 liefen je zwei Kaltstarts ohne blockierenden Dialog. Die OCS-Kontrolle bestand. Die interaktiven Prüfungen umfassten Tool- und Projekt-Icon, Scrollen, Fenstergröße, Überdecken und Freilegen. [PR #17](https://github.com/Niederrheiner-KKB74/aqb/pull/17) · [Workbench-Erstlauf](STAGE_2_P1_WORKBENCH.md) · [Retest](STAGE_2_P1_WBSTARTUP.md) |
| Registerübergabe für `SetRGB32` | Bibliotheksaufrufe belegen die festen Argumentregister ohne gegenseitiges Überschreiben. Pro RGB555- und RGB565-Profil bestanden 48 Paletten- und 52 Pixelprüfwerte. Die OCS-Kontrolle bestand. [PR #19](https://github.com/Niederrheiner-KKB74/aqb/pull/19) · [Retest](STAGE_2_P1_SETRGB32.md) |
| Rot und Blau in ARGB32 und ABGR32 | `PSET` schreibt explizites RGB, `PUT` packt die Stiftfarben vor dem Blit. Alle 34 betroffenen Display-IDs und alle 108 verfügbaren TrueColor-Display-IDs auf `uaegfx` bestanden. Die Framebuffer-Bytes und die von `POINT` gelieferten Stifte entsprachen dem jeweiligen Soll. [PR #21](https://github.com/Niederrheiner-KKB74/aqb/pull/21) · [Retest](STAGE_2_P1_RTG_ARGB_ABGR.md) |
| RGB-XOR für `PUT` mit `&H60` | Auf 24- und 32-Bit-Picasso96-Zielen verknüpft `PUT` die RGB-Kanäle. Der zweite identische Blit stellt den ursprünglichen Wert wieder her. In 32 Bit bleibt das Ziel-Alpha erhalten. Alle 115 TrueColor-Modi auf `uaegfx` und Picasso IV bestanden mit 3.220/3.220 XOR-Prüfwerten, darunter 884 Rohwertprüfungen mit Alpha-Sollwert. OCS und CLUT8 bestanden die Kontrollen für Stiftindex-XOR. [PR #25](https://github.com/Niederrheiner-KKB74/aqb/pull/25) · [Retest](STAGE_2_P1_TRUECOLOR_XOR.md) |

Die emulierte **Picasso IV** ergänzte `uaegfx` als zweiter RTG-Treiber. Im separaten Treibervergleich bestanden zwölf ausgewählte Display-IDs mit 614/614 Pixelprüfwerten. Darunter waren alle sieben verfügbaren BGR24-Modi sowie je ein 800-×-600-Modus für CLUT8 und die vier RGB555-/RGB565-Formate. Die sieben BGR24-Modi wurden für den abschließenden XOR-Lauf erneut geprüft und sind in dessen 115 TrueColor-Modi enthalten. Die Picasso-IV-Inventur lieferte keinen 32-Bit-Modus. [Picasso-IV-Prüfung](STAGE_2_RTG_XOR_PICASSO_IV_P2.md#p1--zweiter-rtg-treiber)

## P2-Ergebnisse und akzeptierte Befunde

- **Grafik und Eingabe.** Auf 68000/OCS waren beide Sprite-Positionen sichtbar. Maus, Tastatur, `GADGETUP` und die Rückkehr zur Workbench waren im Gast nachvollziehbar. Unkomprimiertes und ByteRun1-kodiertes ILBM bestanden. Der zusätzliche ByteRun1-Zeilenrandfall in einer vorab angelegten Bitmap bestand auf 68000/OCS und 68060/AGA. [P2-Grafikauftakt](STAGE_2_RTG_XOR_PICASSO_IV_P2.md#p2--erster-grafiklauf-auf-ocs) · [Interaktive P2-Prüfung und ILBM-Retest](STAGE_2_P2_INTERACTIVE_DEVICES.md)
- **Audio.** Die Windows-Audioausgabe lieferte drei gemessene Töne bei 441, 662 und 883 Hz für die Sollwerte 440, 660 und 880 Hz. Der Gast bestätigte Beginn und Ende der Tonfolge. [Host-Audio-Nachweis](STAGE_2_P2_INTERACTIVE_DEVICES.md#audio-am-windows-host)
- **Seriell.** Loopback und separates Windows-Echo lieferten jeweils alle acht Testbytes unverändert zurück. Beim Versuch zwischen zwei WinUAE-Instanzen endete die Leseoperation im Timeout. Dieser Befund ist für den aktuellen Stand akzeptiert. [Serieller Nachweis](STAGE_2_P2_INTERACTIVE_DEVICES.md#serielle-übertragung) · [PR #24](https://github.com/Niederrheiner-KKB74/aqb/pull/24)
- **BOB.** Fünf von acht Varianten bestanden. Alle drei Abweichungen betrafen eine Quelle mit zwei Bitplanes auf einem Ziel mit drei Bitplanes. Die Abweichungen sind für den aktuellen Stand akzeptiert. [BOB-Prüfung](STAGE_2_P2_INTERACTIVE_DEVICES.md#zusätzliche-ilbm--und-bob-fälle) · [PR #24](https://github.com/Niederrheiner-KKB74/aqb/pull/24)

## Offene Prüfung auf echter Hardware

**P2.8 bleibt offen.** Sobald reale Rechner verfügbar sind, beginnt der Vergleich mit den beiden folgenden Konfigurationen. Weitere CPU-/Chipsatz-Kombinationen und RTG-Treiber werden nach Verfügbarkeit erfasst. [Hardware-Prüfpunkt im Plan](STAGE_2.md#p2--weitere-grafikfälle-geräte-und-echte-hardware)

| Priorität | Zielrechner | Ausstehender Kurzlauf |
| --- | --- | --- |
| 1 | 68000 mit OCS, nach Möglichkeit AmigaOS 3.1 | CLI- und Workbench-Start, FFP-Referenzlauf, Grafiktest und Debugger-Kurzlauf mit Editor-Breakpoint, F10, F9 und Fortsetzen. |
| 2 | 68060 mit AmigaOS 3.2 | Dieselben Fälle. Cache-Einstellung und Lage des Fast RAM dokumentieren. Bei verfügbarem RTG-Treiber Pixelformat und aktive Display-ID protokollieren. |

Pro Hardwarelauf werden Rechner, CPU, Kickstart, OS, Speicher, Cache-Zustand, Grafiktreiber, AQB-Build und die Soll-Ist-Ergebnisse festgehalten. Für die Hardwarefälle liegen derzeit keine Prüfergebnisse vor.

## Reproduzierbare Nachweise

Die Phasenprotokolle ordnen jedem Lauf den verwendeten AQB-Build und seine Sollwerte zu. Der letzte geprüfte Laufzeitstand ist `766ccf514ec4e2fea3d394e8139e2f8e00f4ae8a`. Die Verzeichnisse `src` und `tests` stimmen auf dem Abschlussstand in `master` mit diesem Laufzeitstand überein. Das letzte Paket ist der Build des TrueColor-XOR-Retests. Die früheren P0-, P1- und P2-Ergebnisse stammen aus den jeweiligen Phasenpaketen.

| Nachweis | SHA-256 |
| --- | --- |
| `aqb-0.9.0alpha1-stage2-rgb-xor.lha` | `2b9033fc1b32056b1b89ab76c21e53257a4f1b95591c65f5e28a48010638a73e` |
| `winuae64.exe` für 6.0.0 x64 | `d365aa5a45476a400a0d4ec85332efe500a5ad11c1b418af9f5877d3ee477c13` |
| `AQB-Stage-2-P0-WinUAE6-Nachweise.zip` | `adaa6aa74b13c47fdb3323815de4f23c9f1e30108ea43b96f87c5607c92b4551` |
| `AQB-Stage-2-P0-2-F9-Nachweise.zip` | `3615b648f0c6376b153929dd66fd374e3af979606a02583611201be28cf28baa` |
| `AQB-Stage-2-P1-TrueColor-XOR-Nachweise.zip` | `a6b14988834598f19fc7d6e9173df92eb6303082f69c6b56e85c8f2873a40e74` |
| `AQB-Stage-2-P2-Interaktiv-Geraete-Nachweise.zip` | `928deb5646e763e2c99f980f91fd5eb1b934849e2737d17fca6ed7eaf22b2884` |

Die Archive enthalten je nach Prüfung Testquellen, Profileinstellungen, Build- und Gastprotokolle, Soll-Ist-Tabellen, Bildschirmbilder oder Messwerte der Host-Audioausgabe.

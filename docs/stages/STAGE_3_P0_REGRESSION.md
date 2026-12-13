# AQB Stage 3 – P0-Regressionsbericht

**Stand 13. Dezember 2026.** PR #27 wurde in `master` gemergt. Der gemeinsame P0-Lauf unter WinUAE 6.0.0 bestätigt die Stage-2-Referenzwerte und Korrekturen. Die Prüfung auf echten Amiga-Rechnern bleibt bis zur Verfügbarkeit geeigneter Hardware offen. [Prüfplan](STAGE_3.md) · [PR #27](https://github.com/Niederrheiner-KKB74/aqb/pull/27)

## Build und Testaufbau

| Grundlage | Commit oder SHA-256 |
| --- | --- |
| `master` nach PR #27 | `c2b74b776bc345f7028d6c96792aaa0714977368` |
| Build-Commit gemäß Prüfplan | `db9456edba233db2df5b4fa5ecf877458a0e5b0d` |
| `aqb-0.9.0alpha1-stage3-p0.lha` | `907a3609c46969d774d6e5b4eb0b364455741bb52ba2c0cbe4aafbde2f2d25e3` |
| `winuae64.exe` 6.0.0 | `d365aa5a45476a400a0d4ec85332efe500a5ad11c1b418af9f5877d3ee477c13` |
| Compiler `aqb` | `dadf5b18bc749930d46355d8a9e76b32df155773ba3b18a9ba051b2b8acd7a06` |
| Laufzeit `lib/_aqb.a` | `529ccb210ae52afa7ab126b6f53010016773ef30cdc4c72665715d890f7a74d6` |
| Laufzeit `lib/_brt.a` | `6f59a63ddfc82dae181a1e8a6b9be6c725d059471d55d92cb46209d13a36767d` |
| Workbench-Icon `aqb.info` | `da8e812c37324bae0db3b208e61f31c0a444a0d5c6715e72d34d07faac762cc4` |

`src` und `tests` sind zwischen dem Build-Commit und dem Merge identisch. Der saubere Linux-Build mit GCC 13.3.0 und m68k-amigaos-GCC 6.5.0b erzeugte Compiler, Laufzeit und Distribution. CLI-Prüfungen deckten Programmübersetzung, Assembler- und Hunk-Ausgabe und Fehlerdiagnostik ab. `lha t` und `lhasa t` waren erfolgreich. Alle QA-Volumes erhielten Dateien aus der einmal entpackten Distribution. Vor jedem Start wurden die Prüfsummen von Compiler, Laufzeit und Icon kontrolliert, bei `WBStartup` zusätzlich die Kopien auf dem Systemvolume.

Die Referenzläufe begannen auf 68060 mit I/D-Caches und High Fast RAM, 68000/OCS und 68040/Picasso96 mit 16 Bit. Die Vergleichsproben und Sollwerte stammen aus Stage 2. Der lokale Nachweis enthält pro Testgruppe die Profilparameter, Gastprotokolle und Soll-Ist-Daten sowie das Build-Protokoll und die Prüfsummen.

## Referenzmatrix

| AmigaOS | CPU | Grafik | Kompiliert | Ausgeführt | Identische Ergebnisdateien |
| --- | --- | --- | ---: | ---: | ---: |
| 3.2 | 68060, I/D-Caches, High Fast RAM | AGA/Picasso96 | 11 | 11 | 16 |
| 3.1 | 68000 | OCS | 10 | 10 | 13 |
| 3.1 | 68010 | ECS | 10 | 10 | 13 |
| 3.1 | 68020 | AGA | 10 | 10 | 13 |
| 3.1 | 68030 | ECS | 10 | 10 | 13 |
| 3.1 | 68040 | AGA | 10 | 10 | 13 |
| 3.1 | 68040 | Picasso96, 8 Bit | 10 | 10 | 13 |
| 3.1 | 68040 | Picasso96, 16 Bit | 10 | 10 | 13 |
| **Summe** | | | **81** | **81** | **107** |

Alle funktionalen Vergleichsdateien stimmen nach derselben Ausgabe-Normalisierung wie in Stage 2 bytegenau überein. Für WinUAE 5.3.1 gilt der vorhandene Stage-2-Vergleich. [Referenzproben und Vergleichsstand](STAGE_2_P0_WINUAE6.md)

## Debugger, Speicher und FFP

- **Debugger.** Sieben Profile bestanden den erweiterten Ablauf. Darunter waren AmigaOS 3.2/68060 mit High Fast RAM und I/D-Caches an bzw. aus sowie AmigaOS 3.1 auf 68000, 68010, 68020, 68030 und 68040. F9 entfernte den aktiven Editor-Breakpoint. F10 und Fortsetzen führten zur erwarteten Anweisung bzw. zum erwarteten Programmmarker. Abbruch, Laufzeitfehler und sauberer Neustart wurden geprüft. Im zusätzlichen Ablauf mit zwei Breakpoints löste der zweite nach Entfernen des ersten weiterhin aus. Auf dem 68060 mit aktiven Caches zeigen die Aufnahmen an der Adresse `$404A2762` vor F9 `$4AFC` und danach die wiederhergestellte Instruktion `$243C`. [Stage-2-Debugger-Sollablauf](STAGE_2_P0_2_F9.md)
- **Speicher und Codeerzeugung.** Auf 68000 und 68060 waren insgesamt 31 Kompilierungen und 27 Ausführungen erfolgreich. Der Stackwechsel stellte den ursprünglichen Stack auch im Fehlerfall wieder her. Auf 68060 bestanden die Zeigerzugriffe im High Fast RAM. Der Opcode-Satz lief auf 68000 und 68060. Beide Profile meldeten für konstantes Boolean-XOR die Wahrheitstabelle `0, -1, -1, 0` und erzeugten an der zuvor fehlerhaften Stelle `move.w #-1, d2`. [Stage-2-Sollwerte](STAGE_2_P1_BOOLEAN_XOR.md)
- **FFP.** AmigaOS 3.1 und 3.2 auf 68020, jeweils mit und ohne 68882, ergaben 28 erfolgreiche Kompilierungen und 28 Ausführungen. Alle **244 AQB-Rohwortprüfungen** bestanden. Insgesamt erfüllten 346 von 360 Messungen das Soll. Die 14 Abweichungen entfallen wie in Stage 2 auf direkte MathFFP-/MathTrans-Aufrufe. Die vollständige Ergebnistabelle mit Profil, Sollwort und Istwort ist bytegleich zur Stage-2-Tabelle. [FFP-Sollwerte und bekannte Abweichungen](STAGE_2_P1_FFP_DEZIMAL.md)

## Workbench und Grafik

| Prüfung | Ergebnis |
| --- | --- |
| `WBStartup`, Picasso96 mit 8 und 16 Bit | Zwei Kaltstarts je Profil. Die Bildschirmprobe bestätigte 640 × 480 mit Display-ID `$50031000` bzw. 800 × 600 mit `$50041100`. Der AQB-Editor öffnete in allen Läufen ohne blockierenden Bildschirmdialog, die Workbench blieb bedienbar und der Editor ließ sich schließen. |
| `WBStartup`, OCS-Kontrolle | Ein Kaltstart mit 640 × 256 und Display-ID `$8000`. Editor und Workbench waren bedienbar. |
| `SetRGB32`, `PSET`, `PUT`, `POINT` | Die ABI-Probe und je 48 Palettenprüfungen sowie 52 Pixelprüfungen in RGB555 und RGB565 bestanden. Die OCS-Kontrolle bestätigte 30 Pixelprüfungen. Die Ergebnistabellen stimmen bytegenau mit Stage 2 überein. |
| TrueColor-Pixelmatrix | 115 aktive 24-/32-Bit-Modi bestanden, davon 108 uaegfx und sieben Picasso-IV-BGR24-Modi. Bestanden wurden 3.220 XOR-Prüfungen und 884 Alpha-Prüfungen. Die Auswertung bestätigte 6.052 Referenzwerte einschließlich 460 gepackter Pixelwerte in der gesamten Matrix. |
| OCS und CLUT8 | Die beiden indizierten Kontrollmodi bestätigten zusammen zehn XOR-Prüfungen. |

Beim zweiten 8-Bit-Kaltstart war die Workbench im Fensterprotokoll vor dem AQB-Editor. Die automatisierte Geste öffnete das QA-Laufwerk erst nach dem Schließen des Editors. Der erste 8-Bit-Lauf belegte das Öffnen des QA-Laufwerks bei laufendem AQB. Beide Durchläufe und die abweichende Fensterreihenfolge sind im Nachweis enthalten.

[Workbench-Sollablauf](STAGE_2_P1_WBSTARTUP.md) · [TrueColor-Sollwerte](STAGE_2_P1_TRUECOLOR_XOR.md) · [Picasso-IV-Matrix](STAGE_2_RTG_XOR_PICASSO_IV_P2.md)

## P2-Kurzfälle und offene Punkte

- **Sprite und Eingabe.** Die Sprite-Steuerwörter stimmten. Die interaktive OCS-Probe erfasste Mausdruck und -freigabe, das GadTools-Ereignis für Schaltfläche 117 sowie die Taste `k`. Die Taste bewegte das Sprite sichtbar auf die zweite Position. `q` beendete das Programm mit Rückgabecode 0.
- **ILBM und BOB.** Unkomprimiertes ILBM und ByteRun1 bestanden auf 68000/OCS. Auf AmigaOS 3.1/68000 und 3.2/68060 bestanden die BOB-Vergleichsfälle mit gleicher Bitplane-Zahl sowie das 19 × 2 Pixel große ByteRun1-Bild mit zugeschnittenem `PUT`.
- **Audio und serieller Loopback.** Die Windows-Aufnahme ergab 440,75, 661,75 und 883,25 Hz für die drei Testtöne. Auf volle Hertz gerundet entspricht das den Stage-2-Messwerten 441, 662 und 883 Hz. `serial.device` übertrug im Loopback alle acht Bytes `00 11 13 0A 41 55 80 FF` unverändert.
- **Bekannte Befunde.** Die zusätzliche Ziel-Bitplane für BOBs und der Timeout von `INTERNAL_SERIAL` zwischen zwei WinUAE-Instanzen bleiben wie freigegeben dokumentiert. Die jeweiligen bestandenen Vergleichsfälle waren Teil von P0. [P2-Nachweise und akzeptierte Befunde](STAGE_2_P2_INTERACTIVE_DEVICES.md)
- **Folgeprüfungen.** Stage 3 P1 umfasst die Fallbacks von `WBStartup`, Debugger-Folgeläufe und benachbarte FFP-Werte. P2 ergänzt Picasso-IV-Auflösungen. P2.8 bleibt offen, bis geeignete Amiga-Rechner verfügbar sind. [Stage-3-Prüfplan](STAGE_3.md)

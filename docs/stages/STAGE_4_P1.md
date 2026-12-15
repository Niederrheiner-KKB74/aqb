# AQB Stage 4 – P1 Installation und Alltagsabläufe

**Stand 15. Dezember 2026.** [PR #36](https://github.com/Niederrheiner-KKB74/aqb/pull/36) wurde als `ba6ed88d42230e67ffb4fda07029278194814e15` in `master` gemergt. Vier Neuinstallationen und eine Aktualisierung bestanden unter WinUAE 6.0.0. Alle fünf Profile verwendeten das P0-Paket aus `79ff0d42454c9f6289d1835613ab89bdc2c02c7b` mit SHA-256 `d22fc1cc079640132aa75a787bd61ca7b05a98f56025ec42d3c6e1f3b76f53ba`. WinUAE 6.0.0 hatte SHA-256 `d365aa5a45476a400a0d4ec85332efe500a5ad11c1b418af9f5877d3ee477c13`. [Prüfplan](STAGE_4.md) · [P0-Buildnachweis](STAGE_4_P0.md)

## Gastmatrix und Installation

Jeder Test startete mit eigenem System- und QA-Volume. AQB war in den Installationszielen vor dem Entpacken abwesend. LhA 2.15 entpackte das verifizierte Archiv im jeweiligen Gast. Das Prüfskript verglich danach **alle 160 Paketdateien je Profil** mit dem P0-SHA-256-Manifest.

| Profil | Installation | Bildschirm | Ergebnis |
| --- | --- | --- | --- |
| AmigaOS 3.1, 68000 | frisch | OCS `$8000` | CLI, Workbench und Projektablauf bestanden |
| AmigaOS 3.2, 68060 mit I/D-Caches und High Fast RAM | frisch | Picasso96 32 Bit `$50051303` | CLI, Workbench und Projektablauf bestanden |
| AmigaOS 3.1, 68040 | frisch | Picasso96 8 Bit `$50031000` | CLI, Workbench, Projektablauf und Pixelprobe bestanden |
| AmigaOS 3.1, 68040 | frisch | Picasso96 16 Bit `$50041100` | CLI, Workbench, Projektablauf und Pixelprobe bestanden |
| AmigaOS 3.2, 68060 mit I/D-Caches und High Fast RAM | Aktualisierung | Picasso96 32 Bit `$50051303` | Paketaktualisierung und bestehendes Projekt bestanden |

Für die Aktualisierung wurde in einer isolierten Gastkopie zuerst das zuvor geprüfte Stage-3-FFP-Paket installiert. Es kompilierte und startete das bestehende Projekt erfolgreich. Der Gast entpackte das P0-Paket in einen Zwischenspeicher und kopierte dessen Dateien über die vorhandene Installation. Obwohl beide Pakete dieselbe AQB-Versionsnummer melden, belegen die Prüfsummen den Austausch des Compilers (`7b204368…` → `a05d74b2…`) und der neuen Symboltabellen. Projektdatei, Projekt-Icon und eine lokale Notiz im Installationsverzeichnis waren unmittelbar nach dem Update bytegleich mit ihrem Zustand davor.

## Alltagsabläufe

- **CLI und Workbench.** Das Beispielprojekt wurde je Profil zuerst per CLI kompiliert und ausgeführt. Danach öffnete Workbench das BASIC-Projekt über sein Projekt-Icon im installierten AQB. Im Editor wurde ein Kommentar geändert und mit dem normalen Speichern-Befehl geschrieben. F7 erzeugte das Programm und F5 startete es. Nach Schließen und Wiederöffnen des gespeicherten Icons lief das Programm erneut. Der Host verglich den gespeicherten Quelltext in allen fünf Profilen. Die Nachweise enthalten Bildschirmaufnahmen der wieder geladenen Änderung auf 68000 und den beiden 68060-Profilen.
- **Sollwert.** Je Profil gab es drei erfolgreiche Läufe des Projekts, einmal per CLI und zweimal aus dem Workbench-Editor. Jeder Lauf schrieb `DAILY PASS` und das FFP-Rohwort `$BB5C2945` für `VAL("23.42")`. Beim Speichern erzeugt AQB ein Projekt-Icon mit `AQB:aqb` als Default Tool. Der dokumentierte `AQB:`-Assign ermöglichte das Wiederöffnen über dieses Icon. [Installation im AQB-README](../../README.md)
- **Picasso96.** In beiden Farbtiefen bestätigte die vorhandene `point_rtg.bas`-Probe die Stiftwerte `2 3` im Offscreen-Bitmap, `2 3 1 2 3` für Fensterpixel und Blit sowie `-1` außerhalb des Fensters. Beide Proben wurden mit `-d _aqb` kompiliert und liefen mit Rückgabecode 0. Der erste Probenaufruf mit `-d _brt` hatte die Grafikbibliothek ausgelassen. Die endgültigen Neuinstallationen und Läufe verwendeten den korrigierten Testaufruf.

## Kurzer Prüflauf aus einem frischen Checkout

1. Im AmigaOS-3.1/68000-OCS-Gast und im AmigaOS-3.2/68060-Gast mit aktiven I/D-Caches und High Fast RAM jeweils ein frisches beschreibbares QA-Volume einbinden. Das anhand der obigen Prüfsumme verifizierte P0-Archiv dort als `package.lha` ablegen.
2. Aus dem Checkout `tests/cond1.bas`, `tests/ffp_regression.bas`, `tests/io5.bas` sowie das [AmigaDOS-Prüfskript](../../tests/stage4-p1-smoke) an die Wurzel von `QA:` kopieren. Für BASIC- und Skriptdateien LF-Zeilenenden verwenden.
3. Im Gast ausführen.

```text
MakeDir QA:install
C:LhA x QA:package.lha QA:install/
Execute QA:stage4-p1-smoke
```

Der Kurzlauf prüft in jedem Kernprofil drei Kompilierungen und drei Gastläufe. In `QA:smoke-status.log` stehen die sechs Rückgabecodes und der Abschlussmarker `AQB CORE SMOKE COMPLETE`. Alle Codes müssen 0 sein. `cond1` prüft seine Bedingungen per Assertion. `smoke-ffp.run.log` muss `FFP REGRESSION PASS` enthalten. `io5` prüft Dateiausgabe und Rücklesen. `QA:hubba.txt` enthielt in beiden Profilen dieselben zwei Zeilen, einschließlich `23.4200001` gefolgt von einem Tabulator und `hubba`. Bei der Wiederholung zusätzlich `Version FULL`, `CPU` und die Paketprüfsumme festhalten. Die P1-Nachweise enthalten diese Angaben und die einzelnen Kompilier- und Laufprotokolle.

## Status

P1 ist mit dem P0-Paket bestanden. P2 kann den Emulatorstand anhand der P0- und P1-Nachweise abnehmen. P2.8 bleibt offen, bis geeignete Amiga-Rechner verfügbar sind.

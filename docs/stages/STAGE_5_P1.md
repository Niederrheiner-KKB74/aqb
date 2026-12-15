# AQB Stage 5 – P1-Bericht

**Ergebnis.** P1 ist bestanden. Unter WinUAE 6.0.0 gelangen vier Neuinstallationen sowie die Aktualisierung und Wiederherstellung in einer 68060-Gastkopie. Verwendet wurde das Stage-4-Referenzpaket `aqb-0.9.0alpha1-stage4-p0.lha` mit SHA-256 `d22fc1cc079640132aa75a787bd61ca7b05a98f56025ec42d3c6e1f3b76f53ba`. Der P0-Stand wurde mit PR #40 in `e89a50900e6514d4f12cbe2e05e0640174fe0944` gemergt. [Prüfplan](STAGE_5.md) · [P0-Referenz](STAGE_5_P0.md) · [Installationsanleitung](../INSTALL_AMIGA.md)

## Neuinstallation und Workbench

Die vier Gastkopien hatten vor dem Entpacken einen leeren Installationsordner. In jedem Gast entpackte LhA 2.15 das verifizierte Archiv. Die 160 installierten Paketdateien stimmten pro Profil mit dem P0-Manifest überein. WinUAE 6.0.0 hatte SHA-256 `d365aa5a45476a400a0d4ec85332efe500a5ad11c1b418af9f5877d3ee477c13`.

| Profil | Aktiver Workbench-Modus | Installation und Arbeitskopie | Pixelprobe |
| --- | --- | --- | --- |
| AmigaOS 3.1, 68000 | OCS `$8000` | 160/160 Dateien. CLI, Workbench, Speichern und Wiederöffnen bestanden. | |
| AmigaOS 3.2, 68060, I/D-Caches und 32 MiB High Fast RAM | Picasso96 32 Bit `$50051303` | 160/160 Dateien. CLI, Workbench, Speichern und Wiederöffnen bestanden. | |
| AmigaOS 3.1, 68040 | Picasso96 8 Bit `$50031000` | 160/160 Dateien. CLI, Workbench, Speichern und Wiederöffnen bestanden. | Bestanden |
| AmigaOS 3.1, 68040 | Picasso96 16 Bit `$50041100` | 160/160 Dateien. CLI, Workbench, Speichern und Wiederöffnen bestanden. | Bestanden |

- **Unverändertes Archivbeispiel.** In den beiden Kernprofilen wurde `examples/bench/fib.bas` aus dem Paket kopiert und mit `-d _aqb` per CLI kompiliert. Kompilierung und Ausführung lieferten RC 0, das Ausgabeprotokoll enthielt `28657` und `PRESS ENTER TO QUIT`. Das mitgelieferte Icon öffnete die Kopie in Workbench. F7 erzeugte das Programm, F5 öffnete `AQB Output` und Enter führte zurück zum Editor. Der Quelltext blieb bytegleich. Bei F7 schrieb AQB das Icon der Arbeitskopie neu. Das Default Tool blieb `AQB:aqb`, das Paket-Icon blieb bytegleich.
- **Bearbeiten und Wiederöffnen.** Für den Soll-Ist-Vergleich in allen vier Profilen verwendete der Test eine Kopie des Fibonacci-Beispiels mit Assert und Ergebnisdatei anstelle der abschließenden Eingabewartezeit. Die Kopie lief per CLI und aus dem Workbench-Editor. Nach der Änderung eines Kommentars wurden der gespeicherte Quelltext und die Ausgabe nach dem Wiederöffnen geprüft. Jeder der drei Läufe je Profil lieferte `FIB PASS` und `28657`.
- **Picasso96.** Die beiden Grafikprofile bestätigten die aktive Farbtiefe, im Offscreen-Bitmap die Stiftwerte `2 3`, für Fensterpixel und Blit `2 3 1 2 3` und außerhalb des Fensters `-1`. Kompilierung und Ausführung mit `-d _aqb` lieferten RC 0. [Pixelprobe](../../tests/point_rtg.bas)

## Aktualisierung und Wiederherstellung auf 68060

Die Gastkopie verwendete AmigaOS 3.2 mit Kickstart 47.115, Workbench 47.2 und aktiven Instruktions- und Daten-Caches. WinUAE war mit 32 MiB Zorro-III-Fast-RAM ab `$40000000` konfiguriert. Als vorherige Installation diente das Stage-3-FFP-Paket mit SHA-256 `61d460514859017f9463cb5f4e023350f4685ca8d031a495bd582ebdf8ffd113`.

| Zustand | Bestand und Gastlauf |
| --- | --- |
| Vorher | AQB-Schublade samt Icon und lokaler Notiz erfasst. Der Compiler hatte SHA-256 `7b204368872c94c5a4a8ab5bfdd8fbcbd76e2701262de79e6e98dd1517c9bbd2`. Das vorhandene BASIC-Projekt ließ sich kompilieren und ausführen. |
| Sicherung und Update | Die Sicherung enthielt 161 bytegleiche Dateien. Nach dem Entpacken in einen separaten Zwischenspeicher und Kopieren nach AQB entsprachen alle 160 Paketdateien dem Referenzmanifest. Der installierte Compiler hatte SHA-256 `a05d74b24e3de4947cccc73276d9b75c06c2249940b03fbc4bd7fab0811ab979`. Das Projekt lief mit dem aktualisierten Compiler. |
| Wiederherstellung | Die aktualisierte Schublade und ihr Icon wurden in eine separate Ablage verschoben. Danach wurden Schublade und Icon aus der Sicherung auf den vorherigen Pfad zurückgesetzt. Alle 161 Dateien der wiederhergestellten Installation waren bytegleich mit dem Ausgangszustand. Der Compiler hatte wieder die Ausgangsprüfsumme. Kompilierung und Programmlauf bestanden erneut. |

Projektdatei, Projekt-Icon und lokale Installationsnotiz waren vor Update, nach Update und nach Wiederherstellung jeweils bytegleich. Der Projektlauf wurde je Zustand mit der aktiven Installation neu per CLI kompiliert und ausgeführt. Alle Kompilierungen und Läufe lieferten RC 0 sowie `DAILY PASS` und das FFP-Rohwort `$BB5C2945`. Der abgelegte aktualisierte Stand entsprach weiterhin dem beim Update erfassten Dateibestand.

## Nachweise und Status

Das lokale Archiv `2026-12-15/aqb-stage5-p1/AQB-Stage-5-P1-Nachweise.zip` unter `Documents/Codex` enthält Gastprotokolle, Workbench-Beobachtungen, Profilparameter und die SHA-256-Listen vor und nach den Installationsschritten. Archiv-SHA-256 `c2d816ac99de6ee3374beec74768b5f709b01e6404779d68114f5a3246cc2e62`.

P2 kann die Freigabeunterlagen auf Basis desselben LHA zusammenführen. P2.8 bleibt offen, bis geeignete Amiga-Rechner verfügbar sind.

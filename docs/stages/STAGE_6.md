# AQB Stage 6 – Weiterentwicklung aus der Upstream-To-do-Liste

**Ausgangsstand.** Das veröffentlichte Pre-Release `v0.9.0alpha1` ist die Referenz für Regressionstests. Der Stage-5-Abschlussbericht beschreibt den geprüften Build und die Emulatorprofile. Stage 6 liefert Änderungen am Compiler, an der Runtime oder an der IDE mit einem prüfbaren Anwendernutzen. [Upstream-To-do-Liste](https://github.com/gooofy/aqb/blob/master/TODO.md) · [Stage-5-Abschlussbericht](STAGE_5_P2.md) · [Pre-Release](https://github.com/Niederrheiner-KKB74/aqb/releases/tag/v0.9.0alpha1)

## P0 – CHDIR für BASIC-Programme

Den Upstream-Punkt `CHDIR` umsetzen. Programme sollen ihr Arbeitsverzeichnis über einen relativen oder absoluten AmigaDOS-Pfad wechseln und danach relative Dateinamen verwenden können. Bei einem fehlgeschlagenen Wechsel soll die Runtime einen BASIC-Fehler melden und das bisherige Verzeichnis behalten. AmigaOS 3.1/68000 auf OCS und AmigaOS 3.2/68060 mit I/D-Caches und High Fast RAM unter WinUAE 6.0.0 prüfen. **Abnahme.** Die Sprachreferenz beschreibt Syntax und Fehlerverhalten. Die Gastläufe belegen Verzeichniswechsel, relative Datei-I/O und den Fehlerpfad. [Upstream-Punkt](https://github.com/gooofy/aqb/blob/master/TODO.md#core-commands)

**P0 bestanden.** Die CHDIR-Gastprobe und die Kontrollläufe bestanden in beiden Kernprofilen. [CHDIR-Ergebnisbericht](STAGE_6_CHDIR.md)

## P1 – Suchen und Ersetzen in der Amiga-IDE

Die vorhandene Suche als Ausgangspunkt nehmen. Vor der Umsetzung festlegen, wie ein Treffer bestätigt, übersprungen oder ersetzt wird. Die Änderungen an einem bestehenden BASIC-Programm unter WinUAE prüfen. **Abnahme.** Die IDE kann einen Treffer ersetzen. Ein übersprungener Treffer bleibt erhalten. Der gespeicherte Quelltext enthält die erwarteten Änderungen. [Upstream-Punkt](https://github.com/gooofy/aqb/blob/master/TODO.md#ide)

**P1 bestanden.** Ersetzen, Überspringen, Abbruch, Speichern und Wiederöffnen wurden auf 68000/OCS und 68060 unter WinUAE 6.0.0 geprüft. [Ergebnisbericht](STAGE_6_P1.md)

## P2 – Weitere Upstream-Punkte priorisieren

Die offenen Einträge im abgegrenzten Bereich BASIC-Kernbefehle und IDE mit Implementierung, Sprachreferenz und vorhandenen Tests abgleichen. `ASC()`, horizontaler Bildlauf und Debugger-Schrittsteuerung sind Beispiele für Einträge mit bestehendem Code, bei denen der verbleibende Umfang zu klären ist. Aus tatsächlich fehlenden Funktionen den nächsten überschaubaren Entwicklungsschritt bestimmen. Für jede Umsetzung die betroffenen Gastproben und mindestens ein Kontrollprofil wählen. [Sprachreferenz](../../help/RefCore.md) · [IDE](../../src/compiler/ide.c) · [Debugger](../../src/compiler/debug.c)

## P2.8 – Echte Hardware, offen bis zur Verfügbarkeit

P2.8 bleibt offen, bis geeignete Amiga-Rechner verfügbar sind. Der dokumentierte Ablauf beginnt auf 68000/OCS und danach auf 68060 mit AmigaOS 3.2. [Hardwarelaufmatrix](STAGE_2_ABSCHLUSS.md#offene-prüfung-auf-echter-hardware)

# AQB Stage 1b – Erstprüfung unter WinUAE

Die geprüfte Matrix, die Korrekturen und die offenen Prüfungen stehen im [Stage-1b-Abschlussbericht](STAGE_1B_ABSCHLUSS.md).

Am 13. Dezember 2026 bestanden CLI-Start, Workbench-Start, BASIC-Lauf und der Debugger-Smoke-Test unter AmigaOS 3.2 auf einem emulierten 68060. Getestet wurde AQB `0.9.0alpha1` aus dem freigegebenen Stage-1a-Archiv. [Merge von PR #1 in master](https://github.com/Niederrheiner-KKB74/aqb/pull/1)

## Testumgebung

- WinUAE `6.0.0`, A4000-Profil mit AGA, emuliertem 68060 und 68060-MMU. Der Gast meldete `68060 : Rev6`. Die Konfiguration hatte 2 MiB Chip RAM und 32 MiB Zorro-III-Fast-RAM ab `0x40000000`. JIT und die WinUAE-Option `cpu_data_cache` waren deaktiviert. Der Test bestätigt damit keine allgemeine Cache-Kohärenz.
- Kickstart `47.115`, Workbench `47.2`, `workbench.library 47.33` und `68060.library 46.4`. Die Kombination verwendet den vorhandenen AmigaOS-3.2-Installationsstand mit dem neueren Kickstart-ROM.
- Die Prüfungen liefen mit beschreibbaren Kopien des Amiga-Systemlaufwerks und einer lokalen QA-Freigabe. Für den separaten Workbench-Test wurden Drittanbieter-Startobjekte und das Hintergrundbild ausschließlich in der Testkopie aus der Startkonfiguration genommen, da sie dort den Workbench-Start blockierten.

## Ergebnisse

| Prüfung | Beobachtung |
| --- | --- |
| **CLI-Start** | Die Amiga-Shell verwendete `Stack 65536`. `QA:aqb/aqb -V` zeigte `AQB 0.9.0alpha1` und meldete Exitcode `0`. `Run >NIL: QA:aqb/aqb QA:cli.bas` öffnete sichtbar die IDE mit `QA:cli.bas` im Editor. |
| **Workbench-Start** | Ein kleiner Amiga-seitiger Helfer öffnete das ausgelieferte Tool `QA:aqb/aqb` über `workbench.library/OpenWorkbenchObjectA`. Der Aufruf lieferte `1`, der Helfer Exitcode `0`. Die AQB-IDE erschien sichtbar auf dem Workbench-Screen. Der Test verwendet den Workbench-Startpfad per API. Ein manueller Icon-Doppelklick wurde nicht geprüft. |
| **BASIC-Lauf** | Der Amiga-AQB übersetzte `smoke.bas` im Gast mit `-a` und `-o` zu Assemblertext und einem Amiga-Loadfile. Der Start des Loadfiles in der Amiga-Shell schrieb `AQB Stage 1b BASIC OK` in `run.log`. Kompilieren und Ausführen meldeten jeweils Exitcode `0`. |
| **Debugger** | Der Gast löste F5 über `input.device` aus. Die IDE meldete `BREAKPOINT HIT`, markierte Zeile 7 in `QA:cli.bas` und zeigte `__aqb_main` im Stacktrace. `before.log` enthielt `STARTED`, während `after.log` am Halt fehlte. Ein zweites F5 setzte den Lauf fort. Danach enthielt `after.log` `RESUMED` und die Debugger-Konsole zeigte `*** PROGRAM EXITED ***`. Der gezeigte Programmzähler `0x40590766` lag oberhalb von 16 MiB. |

## Prüfgrenze

Der Debugger-Smoke-Test deckt `BREAK`, Quellzeile, Stacktrace und Fortsetzen ab. Editor-Breakpoints, deren Entfernen, Single-Step, die Cache-Konfigurationsmatrix und weitere AmigaOS-/CPU-Kombinationen wurden in dieser Erstprüfung nicht ausgeführt. Die direkte Windows-Eingabe war in WinUAE unzuverlässig. Die beiden F5-Ereignisse wurden deshalb gezielt im isolierten Amiga-Gast erzeugt.

## Git-Stand

PR #1 wurde mit Merge-Commit `52a291310b570009b2febea869150ddb724de7b0` in `master` aufgenommen. `stage/1b-winuae-validation` zweigt von diesem Merge-Commit ab. Für diese Prüfung waren keine Änderungen am AQB-Quellcode nötig.

## Folgeprüfung mit aktiven Caches

Die Folgeprüfung deckt Editor-Breakpoints und Fortsetzen im High Fast RAM ab. Single-Step am Editor-Breakpoint meldete einen erneuten Halt an derselben Adresse. [Debugger-Testprotokoll](STAGE_1B_DEBUGGER.md)

## FFP, Grafik und Geräte nach PR #2

Die AGA-, Timer-, Audio- und DOS-Tests bestanden. Die FFP-Prüfung reproduzierte Fehler bei der negativen Potenz, der Dezimalausgabe und bei der Subtraktion zweier benachbarter Werte. [Laufzeitprotokoll](STAGE_1B_RUNTIME.md)

## Sekundäre Plattformmatrix nach PR #4

AmigaOS 3.1 startete mit 68000 bis 68040. OCS, ECS, AGA und 8-Bit-RTG bestanden die Grafikprüfungen. Die FFP-Suite und die 16-Bit-RTG-Pixelrückgabe zeigten Abweichungen. [Matrix und Laufzeitprotokoll](STAGE_1B_MATRIX.md)

# AQB Stage 2 · P0.2 Debugger unter WinUAE 6.0.0

Der beim Erstlauf offene Abnahmepunkt wurde im [F9-Retest](STAGE_2_P0_2_F9.md) in allen sieben Profilen erfüllt.

**Stand 13. Dezember 2026. Prüfungen durchgeführt, P0.2-Abnahme offen.** In allen sieben Konfigurationen funktionierten F10 am Editor-Breakpoint, F5 zum Fortsetzen, Programmabbruch und Neustart. Das Entfernen des Editor-Breakpoints **während des aktiven Halts** scheiterte in allen sieben Konfigurationen. F9 am Debugger-Prompt lässt den Breakpoint gesetzt. Nach dem Abbruch ließ er sich im Editor entfernen.

## Testbasis

Getestet wurde der unveränderte AQB-0.9.0alpha1-Build aus dem P0.1-Vergleich. Ausgangspunkt war `master` nach dem Merge von PR #9 bei `aad1c2a38aa017fec17cf403e2dd9d906b36e669`. Das LHA hatte die SHA-256 `500636d6df8e34594e15bb5ccb3b5cf11a49e8219ebb641e2e97ef43882a99a`. Die Prüfsummen von Compiler, `_brt.a` und `_aqb.a` stimmten in allen Gastprofilen mit dem Referenzbuild überein. Verwendet wurde das portable WinUAE 6.0.0 x64 mit der in P0.1 dokumentierten Prüfsumme. [P0.1-Referenzbericht](https://github.com/Niederrheiner-KKB74/aqb/blob/aad1c2a38aa017fec17cf403e2dd9d906b36e669/docs/stages/STAGE_2_P0_WINUAE6.md)

Die beiden 68060-Läufe verwendeten dieselben Emulatorparameter sowie 32 MiB Zorro-III-Fast-RAM ab `0x40000000`. Im Gast stellte `CPU CACHE` bzw. `CPU NOCACHE` die Caches ein. Der Exec-Cache-Test ergab vor und nach den Debugger-Läufen für I/D zusammen `$101` bzw. `$0`. AmigaOS 3.2 meldete Kickstart 47.115 und Workbench 47.2. AmigaOS 3.1 meldete Kickstart 40.63 bzw. 40.68 und Workbench 40.42. Die fünf 3.1-Profile decken die CPU-Pfade von 68000 bis 68040 ab. Der Quellstand wählt für 68000 und ab 68010 unterschiedliche Trap- und Rückkehrpfade. [Trap-Pfadauswahl in AQB](https://github.com/Niederrheiner-KKB74/aqb/blob/aad1c2a38aa017fec17cf403e2dd9d906b36e669/src/compiler/debug.c#L692)

## Single-Step und Fortsetzen

Die Werte stammen aus dem Stack-Trace der IDE am Breakpoint in `editor.bas:3` und nach zwei F10-Einzelschritten. In allen Fällen lief der PC zuerst sechs, dann zwei Bytes weiter. Vor F5 fehlte `target.log`. Nach F5 enthielt es `1`, und das Programm hielt erneut am Editor-Breakpoint der zweiten Schleifeniteration.

| Konfiguration | PC am Editor-Breakpoint | PC nach erstem F10 | PC nach zweitem F10 |
| --- | --- | --- | --- |
| 3.2 · 68060 · I/D-Caches an | `0x404a114a` | `0x404a1150` | `0x404a1152` |
| 3.2 · 68060 · I/D-Caches aus | `0x40588a3a` | `0x40588a40` | `0x40588a42` |
| 3.1 · 68000 · OCS | `0x002b4072` | `0x002b4078` | `0x002b407a` |
| 3.1 · 68010 · ECS | `0x0022c022` | `0x0022c028` | `0x0022c02a` |
| 3.1 · 68020 · AGA | `0x002e91f2` | `0x002e91f8` | `0x002e91fa` |
| 3.1 · 68030 · ECS | `0x0022c842` | `0x0022c848` | `0x0022c84a` |
| 3.1 · 68040 · AGA | `0x4004322a` | `0x40043230` | `0x40043232` |

Die absoluten Adressen hängen vom geladenen Segment ab. Der gemessene Fortschritt gilt für diese Testquelle. `TRACE SINGLE STEP` war in beiden 68060-Profilen im Konsolenfenster sichtbar. Bei den kleineren 3.1-Workbench-Fenstern wurden die PCs am Debugger-Prompt abgelesen.

## Abbruch, Neustart und Laufzeitfehler

| Prüfpunkt | Ergebnis in sieben Konfigurationen |
| --- | --- |
| F9 am aktiven Editor-Breakpoint | **0/7 bestanden.** F9 ließ den Marker gesetzt. Auf 68060 zeigte die Debugger-Konsole die Befehlsübersicht. Weiterlaufen mit F5 traf denselben Editor-Breakpoint bei der zweiten Iteration. |
| Abbruch am zweiten Editor-Halt mit `e` und Enter | **7/7 bestanden.** `target.log` blieb bei `1`, `finish.log` fehlte. Danach nahm der Editor Navigation, F9 und F5 an. |
| F9 im Editor nach Abbruch, dann Neustart | **7/7 bestanden.** Beide Schleifeniterationen liefen durch. `target.log` enthielt `2`, und der erste beobachtete Halt war das eingebaute `BREAK` in Zeile 10. |
| `ERROR 5` nach Weiterlaufen vom eingebauten `BREAK` | **7/7 bestanden.** Der Debugger hielt in Zeile 19 mit gesetztem `before-error.log` und ohne `after-error.log` oder `finish.log`. Auf 68060 zeigte die Konsole `RUNTIME ERROR 5 (ILLEGAL FUNCTION CALL)` zusätzlich zum getrennten `BREAKPOINT HIT` für Zeile 10. |
| Abbruch am Fehlerhalt und weiterer Debugger-Lauf | **7/7 bestanden.** Mit `mode.txt=0` hielt der Gast wieder am eingebauten `BREAK`. Weiterlaufen mit `c` und Enter erzeugte `finish.log=2` und `PROGRAM EXITED`. Auf 68060 mit I/D-Caches an wurde ein weiterer Start und das Fortsetzen am eingebauten `BREAK` mit F5 direkt im WinUAE-Fenster bestätigt. |

Der Neustart nach Entfernen des Markers zeigt, dass am geprüften Ort kein alter Breakpoint erneut auslöste. Der Abnahmepunkt für das Fortsetzen **nach Entfernen im aktiven Halt** bleibt offen. Der Quellstand verarbeitet F9 im Editor, während die Debugger-Schleife für F9 keinen eigenen Handler hat. [IDE-Tastenbehandlung](https://github.com/Niederrheiner-KKB74/aqb/blob/aad1c2a38aa017fec17cf403e2dd9d906b36e669/src/compiler/ide.c#L2305) · [Debugger-Befehlsschleife](https://github.com/Niederrheiner-KKB74/aqb/blob/aad1c2a38aa017fec17cf403e2dd9d906b36e669/src/compiler/debug.c#L1330)

## Reproduktion und Nachweise

1. `editor.bas` aus dem Nachweisarchiv in einem frischen `QA:`-Volume im AQB-Editor öffnen. In Zeile 3 mit F9 einen Breakpoint setzen und mit F5 starten. Am Halt F9 drücken, zweimal F10 ausführen, dann mit F5 fortsetzen. Der zweite Halt an Zeile 3 und `target.log=1` belegen den weiterhin gesetzten Breakpoint.
2. Am Halt `e` und Enter eingeben. Im Editor den Breakpoint in Zeile 3 mit F9 entfernen und `QA:mode.txt` auf `1` setzen. F5 starten und am eingebauten `BREAK` in Zeile 10 erneut F5 drücken. In Zeile 19 hält `ERROR 5`. Der Dateimarker vor dem Fehler wurde geschrieben.
3. Mit `e` und Enter abbrechen. Die Marker des Fehlerlaufs sichern und `QA:mode.txt` auf `0` setzen. Mit F5 neu starten und am Kontroll-BREAK mit `c` und Enter fortsetzen. `finish.log` muss `2` enthalten, die IDE `PROGRAM EXITED` anzeigen.

Das lokale Archiv `AQB-Stage-2-P0-2-Debugger-Nachweise.zip` enthält Testquelle, Profilparameter, Start- und Cache-Logs, Eingabequittungen und Dateimarker. Die Stack-PCs und die Meldungen stammen aus der sichtbaren IDE. Ein zusätzlicher BASIC-Helfer zur Bilderfassung brach beim Kompilieren im Registerallocator ab (`linscan.c:428`). Die Debugger-Ergebnisse wurden daraufhin direkt am WinUAE-Fenster abgelesen. Bei zwei Eingabeschritten in beiden 68060-Profilen überschrieb die Cache-Probe die Ausgabe der Tastenhilfe. Der Prompt und der neu erzeugte Abschlussmarker bestätigten diese Eingaben.

# AQB Stage 2 · F9-Korrektur und P0.2-Retest

**Stand 13. Dezember 2026. P0.2 bestanden.** F9 entfernt den Editor-Breakpoint am aktiven Debugger-Halt in allen sieben Konfigurationen unter WinUAE 6.0.0. Der folgende Einzelschritt und das direkte Fortsetzen funktionieren. Der Abnahmepunkt aus dem ersten P0.2-Lauf ist erfüllt. [Erster P0.2-Bericht](https://github.com/Niederrheiner-KKB74/aqb/blob/4eb4f6c5b0da74a2757d03ac82164a9b5aa61b0e/docs/stages/STAGE_2_P0_2_DEBUGGER.md)

## Korrektur

Die Debugger-Schleife verarbeitet F9 am aktiven Editor-Breakpoint. Sie ermittelt die betroffene Quellzeile über den PC des Traps und stellt die Originalinstruktionen an ihren gepatchten Adressen wieder her. Anschließend leert `CacheClearU()` die CPU-Caches, der Editor-Marker verschwindet und die Debugger-Sitzung bleibt am Prompt. Der entfernte Eintrag steht dem Wiederaktivieren durch F5 oder F10 nicht mehr zur Verfügung. Beim eingebauten `BREAK` meldet F9, dass kein aktiver Editor-Breakpoint zum Entfernen vorliegt.

Der m68k-Speicherdump vor und nach F9 zeigte in beiden 68060-Profilen dieselbe Korrektur am jeweiligen Halt-PC. Das Maschinenwort wechselte von `$4AFC` (`ILLEGAL`) zum ursprünglichen `$243C`. In einem zusätzlichen 68060-Lauf mit aktiven Caches blieb nach Entfernen des Breakpoints in Zeile 3 der gleichzeitig gesetzte Breakpoint in Zeile 4 wirksam. Erst das zweite F9 entfernte ihn. Der Lauf erreichte danach den Kontroll-BREAK und endete regulär.

## Testbasis

- Basis war `master` nach Merge von PR #10 bei `4eb4f6c5b0da74a2757d03ac82164a9b5aa61b0e`. Der getestete Fix ist Commit `6b80e0565d952c03a432b18ab360d557c1fa0e9c`. Der saubere Cross-Build mit GCC 13.3.0 und m68k-amigaos-gcc 6.5.0b, die CLI-Smoke-Tests und die Archivprüfungen mit `lha` und `lhasa` liefen erfolgreich.
- Das LHA `aqb-0.9.0alpha1-stage2-f9.lha` hat die SHA-256 `be3137ed4fe994a6911cf237e70154a1ce1c494ecbac9b08b39b96d2f6c2af60`, der Compiler `2242691b9561bcd3c885b6351b2ff4ab93ce3d72bc954620dceb266561deff07`. Compiler, `_brt.a` und `_aqb.a` wurden nach dem Entpacken in jedem Gastvolume geprüft. Die beiden Runtime-Archive sind bytegleich mit P0.1.
- Getestet wurde mit der geprüften portablen x64-Ausgabe von WinUAE 6.0.0. Beide 68060-Profile liefen mit AmigaOS 3.2, 32 MiB Zorro-III-Fast-RAM ab `0x40000000` und identischen Emulatorparametern für CPU, Speicher und Grafik. `CPU CACHE` und `CPU NOCACHE` im Gast lieferten vor und nach dem Test die I/D-Masken `$101` und `$0`. Die übrigen fünf Profile verwendeten AmigaOS 3.1 und dieselben CPU-/Chipsatz-Kombinationen wie im ersten P0.2-Lauf.

## Ergebnisse pro Profil

Die PCs stammen aus dem IDE-Stack-Trace an `editor.bas:3`. Der PC beim zweiten Treffer war wieder der Halt-PC. Solange der Breakpoint gesetzt war, rückte F10 um sechs und dann zwei Bytes vor. Nach F9 rückte der erste F10-Schritt erneut um sechs Bytes vor.

| Profil | Erster Halt | F10 1 / F10 2 mit gesetztem Breakpoint | F10 nach F9 am zweiten Halt | P0.2 |
| --- | --- | --- | --- | --- |
| 3.2 · 68060 · I/D-Caches an | `0x4052e9f2` | `0x4052e9f8` / `0x4052e9fa` | `0x4052e9f8` | bestanden |
| 3.2 · 68060 · I/D-Caches aus | `0x404a399a` | `0x404a39a0` / `0x404a39a2` | `0x404a39a0` | bestanden |
| 3.1 · 68000 · OCS | `0x00218d12` | `0x00218d18` / `0x00218d1a` | `0x00218d18` | bestanden |
| 3.1 · 68010 · ECS | `0x00218d22` | `0x00218d28` / `0x00218d2a` | `0x00218d28` | bestanden |
| 3.1 · 68020 · AGA | `0x002e9a1a` | `0x002e9a20` / `0x002e9a22` | `0x002e9a20` | bestanden |
| 3.1 · 68030 · ECS | `0x0022c672` | `0x0022c678` / `0x0022c67a` | `0x0022c678` | bestanden |
| 3.1 · 68040 · AGA | `0x4004322a` | `0x40043230` / `0x40043232` | `0x40043230` | bestanden |

| Prüfpunkt | Ergebnis |
| --- | --- |
| Gesetzten Breakpoint auslösen, zweimal F10, mit F5 fortsetzen | **7/7.** Vor dem Fortsetzen fehlte `target.log`. Am zweiten Treffer enthielt es `1`. |
| F9 am zweiten Halt, F10, dann F5 | **7/7.** F9 und F10 ließen `target.log=1`. F5 lief im selben Programmstart bis zum eingebauten `BREAK` in Zeile 10 und schrieb `target.log=3`. Der dritte Schleifendurchlauf löste den entfernten Breakpoint nicht mehr aus. |
| F9 am ersten Halt und direkt F5 | **7/7.** Der Kontroll-BREAK wurde mit `target.log=3` erreicht. F9 am eingebauten `BREAK` ließ das Programm angehalten. `c` und Enter führten zu `finish.log=3`. |
| Abbruch und Neustart | **7/7.** Abbruch am zweiten Editor-Halt mit `e` und Enter ließ `target.log=1` und keinen Abschlussmarker zurück. Nach F9 im wieder bedienbaren Editor erreichte der Neustart den Kontroll-BREAK mit `target.log=3`. |
| Separater Laufzeitfehler und erfolgreicher Folgelauf | **7/7.** Nach dem Kontroll-BREAK hielt `ERROR 5` in Zeile 19. `before-error.log` enthielt `ERROR 5 NEXT`. `after-error.log` und `finish.log` fehlten. Nach Abbruch erreichte der Folgelauf erneut den Kontroll-BREAK und erzeugte mit `c` und Enter `finish.log=3`. Auf beiden 68060-Profilen war die Diagnose `RUNTIME ERROR 5 (ILLEGAL FUNCTION CALL)` im Konsolenfenster sichtbar. |

## Reproduktion

1. `editor.bas` aus dem Nachweisarchiv in einem frischen `QA:`-Volume öffnen und `QA:mode.txt` auf `0` setzen. In Zeile 3 F9 drücken, mit F5 starten und am ersten Halt zweimal F10 drücken. F5 läuft zur zweiten Iteration, erkennbar an `target.log=1`.
2. Dort F9 drücken. Die IDE meldet `Editor breakpoint removed.` und bleibt am Debugger-Prompt. F10 prüfen und mit F5 bis zum eingebauten `BREAK` laufen. `target.log` muss jetzt `3` enthalten. Mit `c` und Enter bis zum Abschluss fortsetzen. In einem weiteren Lauf den Marker neu setzen und am ersten Halt direkt F9 gefolgt von F5 prüfen.
3. Für den Abbruchpfad einen gesetzten Editor-Breakpoint mit `e` und Enter verlassen. Den Marker im Editor entfernen und mit `mode.txt=1` neu starten. Nach dem eingebauten `BREAK` mit F5 den Laufzeitfehler auslösen. Mit `e` und Enter abbrechen. Für den abschließenden Kontrolllauf die Dateimarker sichern und `mode.txt` wieder auf `0` setzen.

Das lokale Archiv `AQB-Stage-2-P0-2-F9-Nachweise.zip` enthält Build- und Archivprüfungen, die BASIC-Testquelle, Profilparameter, Eingabequittungen, Cache-Messungen und Dateimarker. Die PC-Sequenzen und Konsolenmeldungen wurden direkt in WinUAE abgelesen.

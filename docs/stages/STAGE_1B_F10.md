# AQB Stage 1b – F10 am Editor-Breakpoint

**F10 funktioniert am Editor-Breakpoint.** Zwei aufeinanderfolgende F10-Schritte führten im High Fast RAM jeweils eine 68k-Instruktion aus. Die Wiederholungsprüfungen für F9, F5 und den eingebauten Kontrollhalt waren ebenfalls erfolgreich.

## Korrektur

Am Editor-Halt war das erste Instruktionswort durch `ILLEGAL` ersetzt. Der bisherige F10-Pfad setzte das Trace-Bit und ließ dieses Wort stehen. Das führte zu einem erneuten Breakpoint-Halt am selben PC.

`src/compiler/debug.c` verwendet jetzt denselben Wiederaufnahmepfad für F5 und F10. Er stellt das Originalwort am aktuellen Breakpoint wieder her und leert die Caches per `CacheClearU()`. Nach Ausführung der Instruktion setzt der Debugger den betroffenen Breakpoint wieder ein und leert die Caches erneut. F10 zeigt den Trace-Halt mit der tatsächlichen nächsten Instruktionsadresse. Bei F5 läuft das Programm nach dem internen Trace weiter. Die gespeicherten Instruktionswörter werden bei jedem neuen Debugger-Kind zurückgesetzt.

## Build und Testumgebung

- Ein frischer Checkout auf Basis von `9714cf256b2c100d9cc0fc593d5645cac148396c` wurde mit dem F10-Diff gebaut. GCC für Linux und bebbo `m68k-amigaos-gcc 6.5.0b 20260819091705` erzeugten beide AQB-Compiler. Vollständiger Build, Linux-CLI-Smoke-Tests, Hunk-Prüfung sowie die Archivtests mit LHa, Lhasa und 7-Zip waren erfolgreich.
- WinUAE `6.0.0`, AmigaOS 3.2 mit Kickstart `47.115` und Workbench `47.2`, 68060 Rev. 6 mit 68060-MMU. Das Profil verwendete 32 MiB Zorro-III-Fast-RAM ab `0x40000000`, `cpu_compatible=true`, `cpu_data_cache=true` und `cachesize=0`. Der Gast meldete Cache-Flags `0x80001111` mit beiden Enable-Bits (`0x0101`). [CacheControl-Autodoc](https://developer.amigaos3.net/autodocs/exec.library/CacheControl.html)
- Die Amiga-Datei im Testlauf hatte SHA-256 `8160613a0a28e7ad403e3f76f7c8fe5fbc56e01360f9590a7104e94a1129638c`. Die 16 Tastendrücke und ihre Freigaben wurden im isolierten Gast über `input.device` gesendet. Editor und Debugger-Konsole wurden in WinUAE beobachtet.

## Wiederholungsprüfung

| Prüfung | Beobachtung |
| --- | --- |
| F9 setzt den Editor-Breakpoint | Die `*`-Markierung erschien in Zeile 3 von `QA:editor.bas`. |
| F5 löst den Editor-Breakpoint aus | `EDITOR BREAKPOINT HIT (ILGL INSTR)` bei `0x404A51F2`, in Zeile 3 und im High Fast RAM. `target.log` fehlte vor Ausführung der Zeile. |
| F10 am Editor-Breakpoint | `TRACE SINGLE STEP` bei `0x404A51F8`. Ein zweites F10 meldete `TRACE SINGLE STEP` bei `0x404A51FA`. Beide Schritte blieben erwartungsgemäß in derselben BASIC-Zeile. Vor dem Fortsetzen fehlte `target.log` weiterhin. |
| F5 setzt fort und schärft den Breakpoint erneut | Nach F5 schrieb der erste Schleifendurchlauf `1` in `target.log`. Der nächste Durchlauf hielt erneut bei `0x404A51F2`. F5 direkt von diesem Editor-Halt erreichte den eingebauten `BREAK` in Zeile 10 und ließ `target.log` mit Wert `2` zurück. |
| Single-Step am eingebauten `BREAK` | F10 meldete `TRACE SINGLE STEP` im Runtime-/OS-Code bei `0x40595522`. Nach F5 meldete die Konsole `*** PROGRAM EXITED ***`. |
| Entfernen und erneut starten | F9 entfernte die Markierung in Zeile 3. Der Neustart durchlief die beiden Schleifeniterationen und hielt erstmals beim eingebauten `BREAK` in Zeile 10. Das abschließende F5 beendete auch diesen Lauf regulär. Beide Läufe hinterließen `finish.log` mit dem Wert `2`. |

Die Prüfung bestätigt Maschineninstruktionsschritte in dieser WinUAE-Konfiguration. Andere Cache-Konfigurationen und echte 68060-Hardware wurden für diese Korrektur nicht geprüft.

## Nachweise

Der Build- und Gasttestnachweis liegt im separaten Stage-1b-Archiv. Das geprüfte LHA hat SHA-256 `fd22f641bf8294027703e3366a3c965427d6ffdd7c28c755b051e5a97833de2a`.

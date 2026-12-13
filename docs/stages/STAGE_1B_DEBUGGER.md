# AQB Stage 1b – Editor-Breakpoints auf dem 68060

Dieser Bericht dokumentiert die Reproduktion vor der Korrektur. [F10-Korrektur und Wiederholungsprüfung](STAGE_1B_F10.md)

**Setzen, Auslösen, Fortsetzen und Entfernen bestanden. Single-Step direkt am Editor-Breakpoint schlug fehl.** Am fest eingebauten `BREAK` funktionierte der Maschineninstruktionsschritt als Kontrolltest.

## Testumgebung

- 13. Dezember 2026. AQB `0.9.0alpha1` aus dem freigegebenen Stage-1a-Archiv, WinUAE `6.0.0`, AmigaOS 3.2 mit Kickstart `47.115` und Workbench `47.2`. Der Gast meldete 68060 Rev. 6 mit 68060-MMU.
- 32 MiB Zorro-III-Fast-RAM ab `0x40000000`. Der Editor-Halt lag bei `0x404A2E02`, also im High Fast RAM. Das getrennte WinUAE-Profil verwendete `cpu_compatible=true`, `cpu_data_cache=true` und `cachesize=0`. Die WinUAE-Optionen für kompatible CPU- und Datencache-Emulation sind separat. [WinUAE-CPU-Einstellungen](https://github.com/tonioni/WinUAE/blob/master/od-win32/resources/winuae.rc)
- Die Gastprobe las mit `CacheControl(0, 0)` die Flags `0x80001111`. Die Enable-Maske für Instruktions- und Datencache war `0x0101`; beide Bits waren bereits gesetzt. Die Probe änderte die Cache-Einstellungen in diesem Lauf nicht. [AmigaOS-Autodoc zu CacheControl](https://developer.amigaos3.net/autodocs/exec.library/CacheControl.html)
- Die Tasten wurden über `input.device` im isolierten Amiga-Gast gesendet. Der Treiber meldete für alle 15 Tastendrücke und ihre Freigaben den I/O-Rückgabewert `0`. Editor, Quellzeile und Debugger-Konsole wurden in WinUAE kontrolliert.

## Ergebnisse

| Prüfung | Ergebnis | Nachweis |
| --- | --- | --- |
| Editor-Breakpoint setzen | Bestanden | F9 setzte die `*`-Markierung in Zeile 3 von `QA:editor.bas`. |
| Editor-Breakpoint auslösen | Bestanden | F5 startete das Programm. Die Konsole meldete `EDITOR BREAKPOINT HIT (ILGL INSTR)` in Zeile 3 bei PC `0x404A2E02`. Der erste Schleifendurchlauf hatte seine Ausgabedatei noch nicht geschrieben. |
| Single-Step am Editor-Breakpoint | **Fehlgeschlagen** | F10 löste erneut `EDITOR BREAKPOINT HIT (ILGL INSTR)` an derselben Zeile und Adresse aus. Der Programmzähler rückte nicht weiter, und `target.log` fehlte weiterhin. |
| Fortsetzen und erneutes Auslösen | Bestanden | F5 führte den ersten Durchlauf aus. `target.log` enthielt `1`, danach hielt AQB am selben Editor-Breakpoint im zweiten Durchlauf. Ein weiteres F5 führte zum eingebauten Kontrollhalt in Zeile 10. `target.log` enthielt `2`. |
| Single-Step am eingebauten `BREAK` | Bestanden | F10 erzeugte `TRACE SINGLE STEP`. Der Stacktrace zeigte den Maschineninstruktionsschritt im Runtime-/OS-Code von `0x40573056` auf `0x40573058`. F5 beendete anschließend das Programm regulär. |
| Editor-Breakpoint entfernen und erneut starten | Bestanden | Nach Programmende entfernte F9 die `*`-Markierung in Zeile 3. Im zweiten Lauf führte AQB beide Durchläufe ohne Editor-Halt aus und stoppte erst am eingebauten `BREAK` in Zeile 10. F5 führte zu `*** PROGRAM EXITED ***`. In beiden Läufen schrieb das Programm `2` in `finish.log`. |

## Einordnung des Fehlers

AQB setzt einen Editor-Breakpoint, indem es das ursprüngliche Instruktionswort durch `ILLEGAL` ersetzt. Beim Fortsetzen stellt der F5-Pfad das Originalwort wieder her, setzt das Trace-Bit für einen internen Schritt und setzt den Breakpoint danach erneut. Der F10-Pfad setzt am Editor-Halt das Trace-Bit und lässt das `ILLEGAL`-Wort stehen. Das erklärt den erneuten Halt an derselben Adresse im getesteten Binärstand. [AQB-Debugger, Befehlsbehandlung](https://github.com/Niederrheiner-KKB74/aqb/blob/3d5669257a5f77ce50aa42f8e25edf3d0727652d/src/compiler/debug.c#L1359)

Die Prüfung erfasste das Entfernen im Editor nach Programmende und den anschließenden Neustart. Das Entfernen während eines Debugger-Halts, weitere Cache-Kombinationen und echte 68060-Hardware wurden in diesem Lauf nicht geprüft. Für die Validierung wurde kein AQB-Quellcode geändert.

# AQB Stage 3 – P1.3: WBStartup-Fallbacks und Debugger-Folgeläufe

**Stand 13. Dezember 2026.** Die Debugger-Folgeläufe bestanden in allen drei Profilen. AQB öffnete bei fehlender oder ungültiger Bildschirmpräferenz auf dem OCS-Ersatzbildschirm und folgte einem rechtzeitig angewendeten RTG-Modus. Bei ungültiger Präferenz mit regulärem `IPrefs`-Start und bei einem Moduswechsel nach Ablauf der Wartezeit blieb ein Intuition-Dialog stehen. Diese beiden Fälle bleiben für einen vollständig unbeaufsichtigten Start offen. [Stage-3-Prüfplan](STAGE_3.md)

## Ausgangsstand und Testaufbau

[PR #28](https://github.com/Niederrheiner-KKB74/aqb/pull/28) wurde als `3cd6dfa72673dd2f59becd84fdd7c26b5989d91d` in `master` gemergt. Quellcode und Tests entsprechen dem P0-Build aus `db9456edba233db2df5b4fa5ecf877458a0e5b0d`.

| Eingesetztes Artefakt | SHA-256 |
| --- | --- |
| `aqb-0.9.0alpha1-stage3-p0.lha` | `907a3609c46969d774d6e5b4eb0b364455741bb52ba2c0cbe4aafbde2f2d25e3` |
| `winuae64.exe` 6.0.0 | `d365aa5a45476a400a0d4ec85332efe500a5ad11c1b418af9f5877d3ee477c13` |

Jede Instanz erhielt ein eigenes System- und QA-Volume. Vor dem Start wurden Compiler, Laufzeitbibliotheken und Icon per Prüfsumme geprüft. Bei den Workbench-Läufen wurde das AQB-Icon aus `SYS:WBStartup` gestartet. Änderungen an Bildschirmpräferenzen und Startreihenfolge erfolgten in den Gastkopien. Die zwei Kontrollstarts ohne AQB-Icon führten dieselben Messproben aus. [P0-Build und Referenzergebnisse](STAGE_3_P0_REGRESSION.md)

## Workbench-Fallbacks

Alle Workbench-Fälle liefen unter AmigaOS 3.1 mit 68040 und Picasso96/uaegfx. Die regulären Modi waren 640 × 480 mit 8 Bit (`$50031000`) und 800 × 600 mit 16 Bit (`$50041100`). Die Gastprobe protokollierte die aktive Display-ID und die AQB-Fenstergeometrie in Abständen von fünf Gastticks. Sie gab den Public-Screen-Lock zwischen den Messungen frei. Eine separate Eingabeprobe öffnete das QA-Laufwerk und schloss den Editor.

| Auslöser | Gemessenes Verhalten |
| --- | --- |
| `ScreenMode.prefs` fehlt, je ein Lauf aus dem 8- und 16-Bit-Profil | In beiden Profilen öffnete AQB auf OCS `$8000` mit einem Editorfenster von 640 × 245 auf dem 640 × 256 großen Bildschirm. Kein Bildschirmdialog wurde beobachtet. Das QA-Laufwerk ließ sich bei geöffnetem Editor öffnen, danach ließ sich AQB schließen. |
| Ungültige Display-ID `$12345678`, `IPrefs` startet regulär, je ein Lauf aus dem 8- und 16-Bit-Profil | Die ID war in beiden Profilen unbekannt. AQB öffnete auf OCS `$8000`. Der Intuition-Dialog war schon in der ersten Messung vorhanden, bevor ein AQB-Fenster sichtbar war. Er blieb während der Messung stehen und verschwand nach dem Schließen des Editors. Danach ließ sich das QA-Laufwerk öffnen. |
| Ungültige Display-ID, Zusatzlauf ohne `IPrefs` | Die Kopie aus dem Gast-`ENV:` bestätigte `$12345678`. AQB öffnete auf OCS `$8000`. Kein Dialog wurde beobachtet. Das QA-Laufwerk ließ sich bei geöffnetem Editor öffnen und AQB anschließend schließen. |
| Moduswechsel nach zwei Sekunden, je ein Lauf mit 8 und 16 Bit | Beide Profile begannen auf OCS. Ein Intuition-Dialog wurde kurz erfasst und verschwand selbständig. Nach dem Wechsel in den gewünschten RTG-Modus öffnete AQB mit 640 × 469 bzw. 800 × 589. Das QA-Laufwerk ließ sich bei geöffnetem Editor öffnen und AQB anschließend schließen. |
| Moduswechsel nach neun Sekunden, 16 Bit | AQB öffnete nach rund fünf Sekunden auf OCS `$8000`. Beim anschließenden Wechselversuch blieb der Intuition-Dialog zum Zurücksetzen des Workbench-Bildschirms stehen. `Cancel` ließ den Ersatzbildschirm aktiv. Danach ließ sich das QA-Laufwerk bei geöffnetem Editor öffnen und AQB anschließend schließen. |
| Kontrollen ohne AQB in `WBStartup`, 16 Bit | Mit ungültiger ID verschwand der kurz erfasste Dialog und OCS blieb aktiv. Nach neun Sekunden Verzögerung verschwand der Dialog ebenfalls selbständig und der Wechsel auf `$50041100` gelang. |

Der Dialog zum Zurücksetzen des Workbench-Bildschirms stammt von Intuition. Im Kontrollstart ohne AQB endete der Dialog bei ungültiger ID selbständig auf OCS. Beim gültigen, späten Wechsel erreichte der Kontrollstart den gewünschten RTG-Modus. Bei aktivem AQB-Fenster waren Schließen beziehungsweise Abbrechen erforderlich. [Stage-2-WBStartup-Korrektur](STAGE_2_P1_WBSTARTUP.md)

## Debugger-Folgeläufe

| Profil | Wiederholtes Entfernen, Abbrechen und Neustarten | Separater Laufzeitfehler und Folgelauf |
| --- | --- | --- |
| AmigaOS 3.2, 68060, High Fast RAM, I/D-Caches an | Drei Zyklen bestanden | Bestanden |
| AmigaOS 3.2, 68060, High Fast RAM, I/D-Caches aus | Drei Zyklen bestanden | Bestanden |
| AmigaOS 3.1, 68000, OCS | Drei Zyklen bestanden | Bestanden |

Jeder Zyklus setzte mit F9 einen Breakpoint in Zeile 3 von `editor.bas`, erreichte nach F5 den ersten Halt vor dem Zielmarker und nach erneutem F5 den zweiten Halt mit `target=1`. F9 entfernte den aktiven Breakpoint, während der Lauf angehalten blieb. Der anschließende Abbruch schrieb keinen Abschlussmarker. Dasselbe BASIC-Programm startete im selben Editor erneut.

Der getrennte Fehlerlauf erreichte den Kontrollhalt mit `target=3`, schrieb `ERROR 5 NEXT` und stoppte am Laufzeitfehler. Der Marker hinter `ERROR 5` fehlte. Ein erneuter Start traf den neu gesetzten Breakpoint wieder in Zeile 3. Die Bildschirmaufnahmen belegen die zur jeweiligen geladenen Programmkopie gehörenden Adressen. An der Halteadresse stand vor F9 `$4AFC` und danach `$243C`. Anschließendes F10 und Fortsetzen führten zum Kontrollhalt und schließlich zu `target=3` und `finish=3`. Die Cache-Masken der beiden 68060-Profile waren vor und nach diesen Läufen `$101` beziehungsweise `$0`. [Stage-2-Debugger-Sollablauf](STAGE_2_P0_2_F9.md)

## Status

Die Debugger-Abnahme ist erfüllt. Die beiden Fälle mit stehenbleibendem Intuition-Dialog sind mit Zeitverlauf, Kontrollstarts und Interaktion belegt. Die benachbarten FFP-Werte aus P1.4 bleiben offen. Die Prüfung auf echten Amiga-Rechnern bleibt bis zur Verfügbarkeit geeigneter Hardware offen.

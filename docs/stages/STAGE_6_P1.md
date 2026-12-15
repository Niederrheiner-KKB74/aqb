# AQB Stage 6 – Suchen und Ersetzen in der Amiga-IDE

**P1 bestanden.** Die Amiga-IDE hat im Menü **Find** den Eintrag **Find and Replace…**, erreichbar auch mit **rechter Amiga-Taste + R**. Der Dialog verwendet dieselben Suchoptionen wie **Find**. Er beginnt an der Cursorposition und endet am Dateirand. [Stage-6-Plan](STAGE_6.md) · [Tastenkürzel](../../README.md#keyboard-shortcuts)

## Bedienung

Suchtext und Ersatz eingeben und **Find Next** wählen. Die IDE hebt den aktuellen Treffer hervor und zeigt Zeile und Spalte an. **Replace** ersetzt den Treffer, **Skip** geht zum nächsten und **Stop** beendet die Suche. Ein leerer Ersatz löscht den Treffer. Beim Vorwärtssuchen geht die Suche hinter dem eingefügten Text weiter. Speichern erfolgt mit **Amiga + S**. **Cancel** im Eingabedialog schließt ihn, bevor ein Treffer bearbeitet wird.

Die Implementierung nutzt den gemeinsamen Suchlauf. Er begrenzt Treffer auf vollständige Vergleichsbereiche innerhalb der Zeile und rechnet zwischen Textposition und sichtbarer Einrückung um. Ein Ersatz, der die maximale Zeilenlänge überschreiten würde, führt zu einer Meldung.

## Build und WinUAE-Nachweis

Build-Commit `561d5fda8bd29b1b1a1a767743c1dd6b1dba0061`. Der vollständige Linux- und Amiga-Build verwendete GCC 13.3.0 und m68k-amigaos-GCC 6.5.0b. `lha t` und `lhasa t` bestanden. Für beide WinUAE-6.0.0-Profile wurde dasselbe LHA mit SHA-256 `414a0491adae4aa1942b0689f55e0ad9fb936f1d8fc10b94f391b8cc61ce4549` eingesetzt.

| Gastprofil | Paketdateien | Workbench-Ergebnis |
| --- | ---: | --- |
| AmigaOS 3.1, 68000, OCS, Kickstart 40.63 | 160/160 | Bestanden |
| AmigaOS 3.2, 68060, Kickstart 47.115, aktive I/D-Caches und 32 MiB Zorro-III-Fast-RAM ab `$40000000` | 160/160 | Bestanden |

- **Ersetzen, überspringen, stoppen.** In beiden Gästen ersetzte die IDE den ersten Treffer in `REM old old` durch `oldnew`, übersprang den zweiten Treffer in derselben Zeile und ersetzte den eingerückten Treffer im Unterprogramm. Nach **Stop** blieben die folgenden Treffer erhalten. Die Probe belegt auch den Fortgang hinter einem eingefügten String, der den Suchtext selbst enthält.
- **Rückwärtssuche und Löschen.** Mit **Whole Word** und **Backwards** wurde der Treffer am Zeilenende von `REM spare drop` zuerst angeboten und übersprungen. Der nächste Treffer in `REM left drop right` wurde durch einen leeren Ersatz gelöscht. `REM dropper` blieb erhalten.
- **Speichern und Projektlauf.** Nach **Cancel** im Eingabedialog stimmte der gespeicherte Text vollständig mit der Erwartung überein. Das Projekt wurde über sein Workbench-Icon wieder geöffnet. F7 erzeugte eine Amiga-Hunk-Datei und F5 startete das BASIC-Programm. Die Ausgabedatei enthielt `FIND REPLACE RUN PASS`.
- **Vorhandene Suche.** **Find** und **Find next** wurden getrennt bedient. Eine temporäre Änderung an der von **Find next** erreichten Cursorposition bestätigte den erwarteten Treffer. Danach wurde die Änderung entfernt und der endgültige gespeicherte Inhalt erneut vollständig verglichen.

Die [BASIC-Probe](../../tests/stage6/find-replace.bas) benötigt ein beschreibbares Volume `QA:` für die Ausgabedatei. Die Workbench-Ereignisse, die gesicherten Quelltexte, die Gastprotokolle und der Buildnachweis liegen lokal in `AQB-Stage-6-P1-Suchen-Ersetzen-Nachweise.zip`, SHA-256 `84a945e8c362badf0bfc868a57550592d70d7cba6b206d134d5758f3c5e2ef91`.

**P2.8 bleibt offen**, bis geeignete Amiga-Rechner verfügbar sind.

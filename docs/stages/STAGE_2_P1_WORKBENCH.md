# AQB Stage 2 · P1 Workbench unter WinUAE 6.0.0

**Stand 13. Dezember 2026.** Der interaktive Workbench-Test ist in allen vier Profilen bestanden. Der unbeaufsichtigte `WBStartup`-Start ist mit `DONOTWAIT` auf den beiden klassischen Workbench-Profilen bestanden. In den beiden Picasso96-Profilen bleibt beim automatischen Start ein Bildschirmdialog offen.

## Testbasis

PR #15 wurde in `master` gemergt (`072ebc82bb71dcfc339fb6048a12b92c58c4aed0`). Der Merge ergänzt gegenüber dem getesteten Build `8d93e957bdb53366be9712282ecce3cc5f184e59` nur Dokumentation. Verwendet wurden das bereits geprüfte LHA aus dem FFP-Retest und die portable x64-Ausgabe von WinUAE 6.0.0. Alle Starts liefen auf getrennten Kopien der Testgäste. Für die klassische AmigaOS-3.2-Kontrolle wurde die RTG-Karte in der Gastkopie deaktiviert und die RTG-Bildschirmvorgabe entfernt. [Merge von PR #15](https://github.com/Niederrheiner-KKB74/aqb/pull/15)

| Prüfobjekt | SHA-256 |
| --- | --- |
| `aqb-0.9.0alpha1-stage2-ffp-decimal.lha` | `a085be35808a061db061423bcdda536246d5fe93e9d7a5b835a4979d3bd476c3` |
| AQB-Programmdatei | `f616485426aeddc2cfe52be16235b618a22352c2b08c02589c4fc1ebed37ce6e` |
| WinUAE 6.0.0 x64 | `d365aa5a45476a400a0d4ec85332efe500a5ad11c1b418af9f5877d3ee477c13` |

## Interaktiver Icon-Start und Editor

In jedem Profil öffnete ein Doppelklick auf das AQB-Tool-Icon einen leeren Editor. Nach dem Schließen öffnete ein Doppelklick auf das vorbereitete Projekt-Icon die 128-zeilige Datei `P1-Scroll.bas`. Die Maus- und Tastaturaktionen gingen als reguläre Gast-Eingabeereignisse über `input.device` in Workbench beziehungsweise Intuition ein. Die Bildschirmprobe und die Eingabehilfe wurden in jedem Gast mit Exitcode 0 kompiliert. Gastprotokolle belegen die Fensterzustände und Bilder den sichtbaren Quelltext.

| Gastprofil | Gemessene Workbench | AQB-Fenster, groß → klein → groß | Ergebnis |
| --- | --- | --- | --- |
| AmigaOS 3.1 · 68000 · OCS | 640 × 256, 2 Bit (`$8000`) | 640 × 245 → 418 × 170 → 640 × 245 | Bestanden |
| AmigaOS 3.1 · 68040 · Picasso96/uaegfx | 640 × 480, 8 Bit (`$50031000`) | 640 × 469 → 418 × 314 → 640 × 469 | Bestanden |
| AmigaOS 3.1 · 68040 · Picasso96/uaegfx | 800 × 600, 16 Bit (`$50041100`) | 800 × 589 → 498 × 392 → 800 × 589 | Bestanden |
| AmigaOS 3.2 · 68060 · AGA | 640 × 256, 2 Bit (`$8000`) | 640 × 245 → 418 × 170 → 640 × 245 | Bestanden |

In allen Profilen sprang der Editor bis zur sichtbaren Zeile 128 und nach dem Größenwechsel zurück zu Zeile 1. Der Tiefenwechsel verdeckte den Editor unter 3.1 vollständig und unter 3.2 durch zwei Schubladen teilweise. Nach dem Freilegen waren die sichtbaren Zeilen mit ihren Endmarken und die Statuszeile wieder vollständig. Die anschließende Pfeiltaste bewegte den Cursor von Zeile 1 auf Zeile 2. Die Schließschaltfläche entfernte das Editorfenster regulär.

## Unbeaufsichtigter `WBStartup`-Start

Für die Bootversuche lag die geprüfte AQB-Programmdatei als Tool in `SYS:WBStartup`. Der erste Versuch verwendete die unveränderte, mitgelieferte `aqb.info` mit leeren Tooltypes. Im Gegenversuch erhielt ausschließlich die Kopie der Ikone in `WBStartup` den Tooltype `DONOTWAIT`. AQB öffnete in beiden Runden in allen vier Profilen selbstständig. Die Belegbilder wurden 40–60 Sekunden nach Start der ersten Runde und 50–69 Sekunden nach Start des Gegenversuchs aufgenommen.

| Gastprofil | Mitgelieferte Tool-Ikone | Tool-Ikone mit `DONOTWAIT` |
| --- | --- | --- |
| AmigaOS 3.1 · 68000 · OCS | Workbench-Wartedialog | Bestanden. QA-Schublade bei laufendem AQB geöffnet, Editor regulär geschlossen |
| AmigaOS 3.1 · 68040 · Picasso96 8 Bit | Workbench-Wartedialog und Intuition-Bildschirmdialog | Workbench-Wartedialog entfällt. Unbeaufsichtigter Picasso96-Start fehlgeschlagen |
| AmigaOS 3.1 · 68040 · Picasso96 16 Bit | Workbench-Wartedialog und Intuition-Bildschirmdialog | Workbench-Wartedialog entfällt. Unbeaufsichtigter Picasso96-Start fehlgeschlagen |
| AmigaOS 3.2 · 68060 · AGA | Workbench-Wartedialog | Bestanden. QA-Schublade bei laufendem AQB geöffnet, Editor regulär geschlossen |

Der frühere Workbench-Dialog meldet unter 3.1, dass `aqb` noch nicht zurückgekehrt sei, und fragt, ob weiter gewartet werden soll. Unter 3.2 erscheint dieselbe Frage auf Deutsch. `DONOTWAIT` beseitigt diesen Dialog in allen vier Profilen.

In den Picasso96-Gästen öffnete AQB beim Booten noch auf dem klassischen 640 × 256-Bildschirm (`$8000`, Picasso96 meldete 0). Intuition forderte beim Umschalten des Workbench-Bildschirms dazu auf, alle Fenster außer Schubladen zu schließen. Eine zusätzliche Wartezeit von fünf Sekunden unmittelbar vor `LoadWB` reproduzierte den Bildschirmdialog in beiden RTG-Profilen. Nach dem Schließen von AQB wechselte der 8-Bit-Gast im Gegenversuch auf 640 × 480. Beim 16-Bit-Gast stellte `Retry` nach dem Schließen 800 × 600 wieder her. Sobald die Workbench im vorgesehenen Picasso96-Modus geladen war, bestand der interaktive Icon-Start samt Editorprüfung in beiden Modi.

Das lokale Archiv `AQB-Stage-2-P1-Workbench-Nachweise.zip` enthält Gastprotokolle, Belegbilder, Testquellen, die auf die Prüfparameter gekürzten Profile und die Prüfsummen der beiden Ikonen. Die klassische 3.1-Kontrolle meldete Kickstart 40.63, die beiden Picasso96-Gäste 40.68, jeweils mit Workbench 40.42 und `workbench.library` 40.5. Die 3.2-Kontrolle meldete Kickstart 47.115, Workbench 47.2 und `workbench.library` 47.33. Die 68040- und 68060-Gäste meldeten aktive Instruktions- und Datencaches.

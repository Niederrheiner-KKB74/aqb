# Kompatibilität der Stage-1a-Basis

## Zielplattformen und bisherige Nachweise

Primäres Ziel der Validierung ist AmigaOS 3.2 auf einem 68060 unter WinUAE. Die sekundäre Matrix umfasst AmigaOS 3.1, 68000, 68010, 68020, 68030, 68040 sowie OCS, ECS, AGA und RTG, soweit die jeweilige Rechnerkonfiguration sie anbietet. Der Ausgangsstand nennt im `CHANGELOG.md` AmigaOS 3.1 (V39). Die Cross-Toolchain-Konfiguration zielt auf 68000. Eine Compiler-Option und ein Dateiformat bestätigen für sich allein keine erfolgreiche Ausführung auf einer CPU oder einem Betriebssystem.

Die Build-Prüfung steht im [Protokoll von Stage 1a](stages/STAGE_1A.md). Für AmigaOS 3.2 und 68060 unter WinUAE liegen Nachweise für [Starts und BASIC-Lauf](stages/STAGE_1B.md), [Debugger mit aktiven Caches](stages/STAGE_1B_F10.md) sowie [FFP, AGA und Geräte](stages/STAGE_1B_RUNTIME.md) vor. Die [sekundäre WinUAE-Matrix](stages/STAGE_1B_MATRIX.md) umfasst AmigaOS 3.1 mit 68000, 68010, 68020, 68030 und 68040 sowie OCS, ECS, AGA und Picasso96 mit acht und 16 Bit.

Stage 1b ist für die dokumentierte WinUAE-Matrix abgeschlossen. Der Abschlussbericht enthält die geprüften Konfigurationen, die Korrekturen und die ausstehenden Prüfungen. [Stage-1b-Abschlussbericht](stages/STAGE_1B_ABSCHLUSS.md)

## Nachgewiesene Fehler

Für AmigaOS 3.2 und 68060 wurde in Stage 1a kein Ausführungsfehler reproduziert. Das Versionsfeld des ursprünglichen Distributionsskripts weicht nachweislich von der Compilerversion ab. Build- und CLI-Befunde stehen im [Stage-Protokoll](stages/STAGE_1A.md). Die FFP-Laufzeitprüfung in Stage 1b reproduzierte Fehler bei der negativen Potenz, der Dezimalausgabe und der Subtraktion benachbarter Werte. Die drei Fälle wurden in AQB korrigiert und auf demselben 68060-Profil erfolgreich erneut geprüft. [FFP-Korrektur und Wiederholungsprüfung](stages/STAGE_1B_FFP.md)

Die sekundäre Matrix reproduzierte drei FFP-Assertionsfehler unter AmigaOS 3.1 und eine abweichende Pixelrückgabe bei 16-Bit-Picasso96. Die Korrekturen bestanden die Wiederholungsprüfung auf allen fünf CPU-Stufen, im 16-Bit-RTG-Modus und im 8-Bit-Kontrollmodus. [Korrekturen und Wiederholungsprüfung](stages/STAGE_1B_OS31_FIX.md)

## Potenzielle Risiken aus der statischen Prüfung

| Bereich | Beobachtung und Auswirkung für die Validierung |
| --- | --- |
| CPU-spezifische Instruktionen | `config.mk.tmpl` setzt `-march=68000 -mcpu=68000`. Der integrierte AQB-Assembler kodiert den BASIC-Code selbst. Die endgültigen Cross-Binaries und generierter Code sind für aktive Pfade disassemblierbar zu prüfen, einschließlich der 68k-Assemblerdateien und eingebetteter Trap-Handler. |
| 32-Bit-Adressen und Speicher oberhalb 16 MiB | Der Linker schreibt 32-Bit-Relokationen. `debug.c` bildet Segmentadressen aus Amiga-BPTRs, und die Runtime verwendet 32-Bit-`ULONG` und AmigaOS-Zeiger. Diese Stellen sowie BASIC-Zeigeroperationen sind mit tatsächlich oberhalb der 16-MiB-Grenze zugewiesenem Fast RAM zu testen. Grafik- und Audio-DMA-Puffer bleiben an Chip RAM gebunden. |
| Alignment | Generierte Zugriffe, Record-Layouts, Stackrahmen, Debugger-Lesezugriffe und Amiga-ABI müssen zusammenpassen. Hunk-Segmente sind in Langwörtern beschrieben. Das garantiert noch keine Ausrichtung jedes Feldzugriffs. |
| Cache und Code-Patches | `debug.c` ersetzt bzw. restauriert Instruktionswörter in geladenem Code und ruft dabei `CacheClearU()` auf. Breakpoint setzen, auslösen, fortsetzen und entfernen mit eingeschalteten Caches im Zielsystem prüfen. Die Flush-Semantik beschreibt die [Exec-Autodokumentation](https://developer.amigaos3.net/autodocs/exec.library/). |
| Trap- und Exception-Frames | `debug.c` wählt zwischen einem 68000-Pfad und einem Pfad für 68010 oder neuer. Der zweite Pfad speichert Frame-Daten, erzeugt einen Format-0-Frame und kehrt per `RTE` zurück. Die CPU-Weiche allein belegt kein korrektes Verhalten bei allen 68060-Exceptions. Normale Breakpoints und nicht durch Breakpoints ausgelöste Fehlerfälle brauchen separate Prüfung. |
| Stack | `_brt/startup.S` kann mit Exec `StackSwap` einen per `AllocVec` reservierten Stack nutzen und beim Ende den ursprünglichen Stack wiederherstellen. Der Amiga-Compiler verlangt beim Start 64 KiB. Der Debugger startet BASIC-Kinder mit 32 KiB. CLI-, Workbench- und Debug-Start, tiefe Aufrufketten sowie Fehler während eines Stackwechsels prüfen. |
| Hardware und DMA | `_aqb` nutzt `MEMF_CHIP` unter anderem für Sound-, Bitmap- und Maskendaten. `OSHardware` beschreibt klassische Custom-Chip-Strukturen. Der Amiga-UI-Pfad für klassische Bitplanes ist von der Darstellung auf RTG zu unterscheiden. Beispiele mit Blitter, Sprites, Sound und Gerätezugriff separat prüfen. |
| Betriebssystembibliotheken | `_brt` öffnet `dos.library`, `utility.library`, `mathffp.library` und `mathtrans.library` ab V37. `_aqb` öffnet Intuition, Graphics und Diskfont, `OSGadTools` öffnet GadTools. Verfügbarkeit und ABI sind auf der jeweiligen 3.1-/3.2-Installation zu prüfen. |
| FFP und FPU | `SINGLE` verwendet im Amiga-Runtime-Pfad FFP. `amath.c` und `astr.c` nutzen MathFFP/MathTrans für Rechenoperationen und Konvertierungen. Ob sämtliche ausgeführten Kombinationen ohne FPU funktionieren, ist mit der tatsächlich verwendeten Bibliotheks- und CPU-Konfiguration zu prüfen. |
| RTG | `ui_amiga.c` entscheidet anhand von Schrift, Bitmap-Tiefe und Chip-RAM-Merkmalen zwischen Darstellungswegen. Die Heuristik sowie Refresh, Scrollen und Fenstergrößenwechsel auf klassischen und RTG-Screens prüfen. Eine funktionierende IDE auf einem RTG-Screen bestätigt die DMA- und Bitmap-Routinen anderer Module noch nicht. |

## Offene Prüfungen nach Stage 1b

Ausstehend sind erweiterte Debugger-, Cache- und Exception-Tests, weitere Workbench-, Grafik-, Geräte- und FFP-Fälle sowie die Überprüfung auf echter Hardware. Die Einzelprüfungen und Grenzen der bisherigen Nachweise stehen im [Stage-1b-Abschlussbericht](stages/STAGE_1B_ABSCHLUSS.md#offene-prüfungen). Die Reihenfolge und Abnahmekriterien für die Folgeprüfungen stehen im [Stage-2-Prüfplan](stages/STAGE_2.md).

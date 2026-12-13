# AQB-Architektur

AQB übersetzt BASIC auf Linux und AmigaOS in Motorola-68k-Code. Die beiden Hosts teilen Compiler und Editorkern. Linux produziert Amiga-Programme über den eingebauten Assembler und Linker. Die Amiga-Version kann diese Programme zusätzlich aus der IDE starten und debuggen.

## Compiler

| Bereich | Implementierung und Aufgabe |
| --- | --- |
| Einstieg und Phasen | `src/compiler/aqb.c` liest CLI-Optionen oder Workbench-Argumente. `compiler.c` koordiniert Initialisierung, Frontend, Registerallokation, Ausgabe und die Aufräumroutine nach einem Compilerfehler. |
| Scanner und Parser | `scanner.c` liefert Tokens mit Quellpositionen. Der Parser sitzt in `frontend.c`, das BASIC-Syntax, Deklarationen, Ausdrücke und Anweisungen verarbeitet und dabei Semantik prüft. `errormsg.c` meldet Fehler. |
| Typen und Symbole | `types.c` modelliert primitive Typen, Zeiger, Arrays, Records, Klassen, Interfaces und Prozedurtypen. `symbol.c` verwaltet internierte Namen, `table.c` und `hashmap.c` liefern Tabellen. `env.c` verwaltet Sichtbarkeiten, öffentliche Deklarationen und Module. |
| Codegenerator | `codegen.c` senkt die vom Frontend erzeugten Operationen auf 68k-Instruktionslisten und Daten- und Prozedurfragmente ab. Es legt Aufrufkonvention, Stackrahmen, Argumente sowie Prolog und Epilog fest. |
| Registerallokation | `linscan.c` arbeitet mit den in `temp.c` repräsentierten temporären Registern. `LS_regalloc` belegt Register anhand von Lebensintervallen und lagert Werte bei Bedarf auf den Stack aus. |
| Assembler | `assem.c` trennt Instruktionsrepräsentation und Kodierung in 68k-Bytes und Relokationen. `-a` erzeugt GNU-Assemblertext. `-A` und `-B` sind als Ausgaben für AsmPro und VASM angelegt. Der frühe Abbruch in `compiler.c` prüft weder `-B` noch `-p` als alleinige Ausgabeanforderung. |
| Linker und Dateiformate | `link.c` liest Hunk-Objekte, löst Symbole und 32-Bit-Relokationen auf und schreibt AmigaDOS-Loadfiles. Ein Hunk-Objekt beginnt mit `HUNK_UNIT` (`0x000003e7`), ein Loadfile mit `HUNK_HEADER` (`0x000003f3`). Für `-o` liest AQB `startup.o`, die eigenen Code- und Datensegmente und die eingebundenen Modulobjekte. Das Dateiformat speichert Wörter in Big Endian. |
| Module | `IMPORT` lädt `.sym` über die Suchpfade des Compilers. `-L` ergänzt Suchpfade, `-d` wählt das Standardmodul, `-I` kennzeichnet ein Deklarationsmodul und `-s` schreibt Symbole. Das Symbolformat von `env.c` hat derzeit Version 71. `cstub.c` erzeugt C-Stubs über `-S`. |
| Debugdaten | `assem.h` legt Debugformatversion 3 fest. `link.c` schreibt `HUNK_DEBUG` mit Daten zu Quelle, Prozeduren und Variablen. `debug.c` liest sie ein. `dis68k.c` unterstützt die Disassembly für den Debugger. |

## Runtime

| Bestandteil | Rolle und Abhängigkeiten |
| --- | --- |
| `_brt` | Basis für Startup, Strings (`astr.c`), Arrays, Datenanweisungen, Ein-/Ausgabe, OOP-Helfer, Speicher und Mathematik. `startup.S` stellt den 68k-Einstieg und das Umschalten des Stacks bereit. `cstartup.c` öffnet DOS, Utility, MathFFP und MathTrans ab V37 und räumt Runtime-Ressourcen auf. AmigaOS-Speicherfunktionen verwalten Blöcke und optionalen Stack. `gc.c` enthält derzeit einen Platzhalter für `GC_RUN`. |
| Fehler und FFP | Die Runtime verarbeitet BASIC-Fehler, Assertions und Ctrl-C im Zusammenspiel mit den Trap-Pfaden des Debuggers. `amath.c` und `astr.c` verwenden die Amiga-FFP-Bibliotheken für Mathematik und Konvertierungen. |
| `_aqb` | Standardmodul für Amiga-Funktionen. Importiert `OSExec` und `OSUtility`. C-Seite kapselt Fenster, Grafik, Fontzugriff, Timer, Ton und Tags. Öffnet Intuition, Graphics und Diskfont. |
| `minbrt` | Separater kompakter Runtime-Pfad mit `prolog.o`, `minbrt.o` und einer konvertierten Motorola-Assemblerfassung. Der Standard-Linkpfad von AQB verwendet den Startup-Code aus `_brt`. |

### Erweiterungen und BASIC-Bindings

Die meisten `OS*`-Module liefern Deklarationen und Typen als `.sym`. `OSGadTools` besitzt zusätzlich C-Code zur Verwaltung der Library-Basis. Die folgenden Kanten sind direkte BASIC-Imports. Je nach Makefile kommt `_brt` oder `_aqb` als Standardmodul hinzu.

| Modul | Aufgabe | Direkte Imports |
| --- | --- | --- |
| `AnimSupport` | Sprites und Blitter-Objekte | `IFFSupport` |
| `IFFSupport` | IFF-Daten, unter anderem ILBM und 8SVX | |
| `GadToolsSupport` | Objektorientierte Gadgets und GadTools-Anbindung | `OSGadTools`, `Collections` |
| `IntuiSupport` | Helfer für Intuition, unter anderem Menüs | `OSIntuition` |
| `Collections` | Objektorientierte Container und Exec-Listen | `OSExec` |
| `OSExec` | Exec-Datentypen und Bibliotheksvektoren | |
| `OSHardware` | Strukturen und Konstanten für die klassische Chipset-Hardware | |
| `OSUtility` | Utility-Datentypen und Tag-Strukturen | |
| `OSGraphics` | Grafikstrukturen und Graphics-Bindings | `OSHardware`, `OSExec`, `OSUtility` |
| `OSDevices` | Datentypen für Amiga-Geräte und deren Ein-/Ausgabe | `OSExec`, `OSUtility` |
| `OSIntuition` | Fenster-, Screen-, Menü- und Intuition-Bindings | `OSExec`, `OSUtility`, `OSGraphics`, `OSDevices` |
| `OSGadTools` | GadTools-Deklarationen und Öffnen/Schließen der Bibliothek | `OSIntuition`, `OSUtility` |

## IDE und Plattformanbindung

- `ide.c` verwaltet BASIC-Editor, Dateivorgänge, Navigation, Compileraufruf und Fehlerpositionen. `ide_con.c` bindet die IDE-Konsole an. `ui.h` ist die gemeinsame Oberfläche für Eingabe, Anzeige und Ereignisse.
- `ui_amiga.c` verwendet Intuition-Fenster, GadTools, Graphics, Dateiauswahl und Amiga-Ereignisse. Darstellungswege für klassischen Chip-RAM und einen als RTG erkannten Bildschirm unterscheiden sich. `src/amigasupport` stellt Hilfsfunktionen für das Amiga-Frontend bereit.
- Unter Linux verbindet `ui_linux.c` die IDE mit der Terminaloberfläche aus `tui.c`. Das Build-Ziel benötigt dafür libc/POSIX und `libm`. Der Amiga-Debugger ist durch `__amigaos__` bedingt.
- Die Amiga-Ausgabe bezieht ihr Installationsverzeichnis aus dem Prozess und sucht darunter `lib` und `help`. `aqb.c` verarbeitet `WBStartup` und Workbench-Dateiargumente. Der Distributionsbaum bringt `.info`-Dateien für diese Integration mit.
- `debug.c` startet mit `LoadSeg` und `CreateNewProcTags` einen Amiga-Prozess, koordiniert ihn über Message Ports und einen Task-Trap-Handler, liest Debugdaten und setzt Breakpoints. Prozessstart, Fehlerfallen, Cache-Flush und Registerwiederherstellung sind die wichtigsten Plattformgrenzen für Stage 1b.

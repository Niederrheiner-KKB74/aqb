# AQB Stage 2 · P1 Speicher und Codeerzeugung

Der beim Erstlauf offene Boolean-XOR-Befund wurde korrigiert und im [Retest auf 68000 und 68060](STAGE_2_P1_BOOLEAN_XOR.md) erfolgreich geprüft.

**Stand 13. Dezember 2026. Speicher- und Stacktests bestanden.** Die geprüften 68000-Instruktionspfade waren im Disassembler und im Gast nachvollziehbar. Der P1-Prüfpunkt bleibt wegen eines reproduzierbaren Codeerzeugungsfehlers offen. AQB übersetzt `TRUE XOR FALSE` in `opbool1.bas:38` zu `0`. Der Test scheitert unter AmigaOS 3.1/68000 und 3.2/68060 mit Exitcode 20.

## Testbasis

Ausgangspunkt war der Merge von PR #11 in `master` bei `c6fdc22ec6e6c3d24dd34cb828ea533f64b058b5`. Der getestete AQB-Build aus dem P0.2-Retest enthält denselben Stand von `src` und `tests`. Das LHA hat die SHA-256 `be3137ed4fe994a6911cf237e70154a1ce1c494ecbac9b08b39b96d2f6c2af60`, der Compiler `2242691b9561bcd3c885b6351b2ff4ab93ce3d72bc954620dceb266561deff07`. Compiler, `startup.o`, `_brt.a` und `_aqb.a` wurden in den Batch-Profilen anhand ihrer Hashes abgeglichen. Der für die Trap-Symbole aus demselben Quellstand neu gebaute Amiga-Compiler ist bytegleich mit dem Gast-Compiler. [P0.2-Retest und Build](https://github.com/Niederrheiner-KKB74/aqb/blob/c6fdc22ec6e6c3d24dd34cb828ea533f64b058b5/docs/stages/STAGE_2_P0_2_F9.md)

WinUAE 6.0.0 x64 lief mit den Profilen AmigaOS 3.2/68060 mit aktiven I/D-Caches und 32 MiB Zorro-III-Fast-RAM ab `0x40000000` sowie AmigaOS 3.1/68000 mit OCS und 8 MiB Fast RAM. Der Adressfehler wurde in einem eigenen Gastvolume mit demselben 68000-Profil ausgeführt. Die BASIC-Tests wurden in den jeweiligen Gästen kompiliert.

## Stackwechsel und Rückkehr

Der Testtreiber rief die BASIC-Programme per AmigaDOS `RunCommand` mit einem 32-KiB-Stack auf. Der Kontrollfall behielt diese 32 KiB. Mit `CLEAR ,,65536` meldete das BASIC-Programm neue Stackgrenzen mit 64 KiB. Die 193 rekursiven Aufrufe von `descend` (192 bis 0) prüften die Adresse und den Wert einer lokalen Prüfvariable pro Frame. In beiden Profilen betrug die gemessene Differenz zwischen äußerer lokaler Variable und tiefstem Frame 8.488 Byte. Die Summe beim Rücklauf betrug `18528`.

| Profil | Kind ohne AQB-Stackwechsel | Kind mit AQB-Stackwechsel | Ursprüngliche Grenzen des Aufrufers nach Rückkehr |
| --- | --- | --- | --- |
| AmigaOS 3.2 · 68060 | `0x404ca760–0x404d2760` | `0x404d2764–0x404e2764` | `0x404a9bb8–0x404b9bb8` |
| AmigaOS 3.1 · 68000 · OCS | `0x00253088–0x0025b088` | `0x0025b08c–0x0026b08c` | `0x00232e88–0x00242e88` |

Die Exitcodes der vier Aufrufe waren pro Profil `0, 0, 5, 0` (Kontrolle, Stackwechsel, `ERROR 5`, erneuter Stackwechsel). Nach jedem Aufruf waren Task-Adresse, Stackgrenzen und die beiden lokalen Prüfwerte des Aufrufers unverändert. Damit sind reguläres Ende, Rückkehr mit Laufzeitfehler und der nächste Start in derselben Shell-Ausführung belegt.

## High Fast RAM und Alignment

- **68060.** Exec reservierte und kennzeichnete den 4.096-Byte-Testblock als Fast RAM. Der gemessene Adressbereich war `0x404c46f8–0x404c56f7` mit Attributmaske `$405`. Typisierte DWORD-Zeiger auf Anfang und Ende des Blocks lieferten nach Lesen und Schreiben `$11223344` und `$AABBCCDD`. Ein gezielter Byte-Schreibzugriff änderte das erste Langwort zu `$11FE3344`. Der ausgerichtete Wortwert war `$ABCD`. An ungeraden Adressen wurden `$BEEF` und `$89ABCDEF` geschrieben und unverändert gelesen. Bytefolge und benachbarte Schutzbytes entsprachen dem Soll. Der Test gab den Block frei und endete mit Exitcode 0.
- **68000.** `PEEKW` an gerader Adresse und `PEEK` an ungerader Adresse lieferten die erwarteten Werte. Der absichtlich ungerade Wortlesezugriff auf `0x002c7f8b` löste im Debugger `ADDRESS ERROR` aus. Der BASIC-Frame zeigte `trap-probe.bas:19`, der Marker hinter dem Zugriff fehlte. `e` und Enter beendeten das Programm. Ein neuer Start erreichte nach Entfernen des Editor-Breakpoints wieder den eingebauten Kontroll-BREAK.

## 68000-Instruktionspfade

Der GNU-Decoder 2.46 wurde mit getrennten Binärproben kalibriert. Im Modus `m68k:68000` erkannte er `NOP` und `ILLEGAL`. `RTD` und `EXTB.L` blieben Rohwörter und wurden erst im Kontrollmodus `m68k:68020` dekodiert. Die Prüfung umfasst die 15 aus dem 68000-Gast gesicherten Hunk-Objekte, `startup.o`, die 68000-Trap-Eintritts- und Rückkehrblöcke aus `debug.o` sowie die relevanten Routinen aus `cstartup.o`, `autil.o` und `amath.o` im ausgelieferten `_brt.a`.

| Pfad | Disassemblierung und Ausführung |
| --- | --- |
| BASIC-Assembler und Integer-Runtime | 13.352 dekodierte Zeilen in den 15 Gastobjekten ohne Rohworttreffer. `MULU.W`/`DIVU.W` sowie Aufrufe der Long-Hilfsroutinen wie `___mulsi4` und `___udivsi3` sind belegt. Neun von zehn Integer-, Boolean- und Zeigertests liefen vollständig mit Exitcode 0. `opbool1` erreichte die fehlerhafte Assertion. |
| Start, Stackwechsel und Laufzeitende | `startup.o` zeigt `MOVEM.L`, die Exec-Aufrufe `JSR -732(A6)` für den Wechsel und die Wiederherstellung sowie `RTS`. Die Gastlogs belegen beide Pfade und die Fortsetzung nach einem Runtime-Exit. In den Runtime-Objekten ließen sich alle 26 Rohworttreffer durch Zeichenketten oder die Sprungtabelle von `FRE` erklären. |
| Editor-Breakpoint, Trace und Runtime-Trap | Der 68000-Trap-Eintritt `__trap_handler_00` und die Rückkehr `__unfreeze_00` dekodierten einschließlich `RTE` (`$4E73`) ohne Rohworttreffer. Im Gast hielt der Editor-Breakpoint (`ILLEGAL`, `$4AFC`) bei PC `0x0022c156`, F10 führte zu `0x0022c15c`. F5 erreichte den eingebauten `BREAK` aus `TRAP #1` (`$4E41`) und danach den Marker vor dem getrennten Adressfehler. |

Die Disassemblierung belegt die aufgeführten Objektbereiche und die ausgeführten Fälle. Adressen in den Tabellen stammen aus diesen Läufen.

## Offener Befund und Nachweise

`opbool1.bas:38` verknüpft zwei benannte Boolean-Konstanten, `ac=TRUE` und `bc=FALSE`. Beide Gäste erzeugten dieselbe Assemblerausgabe mit `move.w #0,d2` vor dem Aufruf von `__AQB_ASSERT`. Die vorhergehenden XOR-Assertions mit mindestens einem Variablenoperanden liefen durch. Im konstanten Boolean-Zweig schreibt `CG_IntItem` das Ergebnis in `Ty_const.u.i`, während Boolean-Konstanten sonst über `u.b` geschrieben und gelesen werden. Der Befund betrifft damit die konstante Auswertung im 68k-Compiler. [XOR-Zweig in AQB](https://github.com/Niederrheiner-KKB74/aqb/blob/c6fdc22ec6e6c3d24dd34cb828ea533f64b058b5/src/compiler/codegen.c#L1913)

Das lokale Archiv `AQB-Stage-2-P1-Speicher-Codeerzeugung-Nachweise.zip` enthält die Testquellen, Profilparameter, Build- und Laufzeitprotokolle, Objektprüfsummen, Decoderproben, Disassemblierungen und die Dateimarker des Debugger-Laufs. Die erste Version des Stack-Testprogramms maß versehentlich eine Variable im statischen Bereich von `__aqb_main`. Die dokumentierten Messwerte stammen aus dem korrigierten Lauf mit einer lokalen Funktionsvariable.

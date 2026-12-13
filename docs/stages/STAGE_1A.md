# Stage 1a – technischer Audit und Build-Basis

## Ausgangsstand

| Feld | Befund |
| --- | --- |
| Datum | 13. Dezember 2026 |
| Basis | `c60916f0c60a9efee6c9d6993cc2b04eb339c06f` auf `master`, „Merge pull request #63 from rollefko/master“ |
| Arbeitsbaum | Der lokale Ausgangscheckout war sauber. Lokal war `master` ausgecheckt. `origin/HEAD` zeigte auf `origin/master`. |
| Remote und Fork | Der konfigurierte Remote war `origin` mit `Niederrheiner-KKB74/aqb`. GitHub führt `gooofy/aqb` als Parent des Forks. Beide entfernten `master`-Refs zeigten bei der Prüfung exakt auf den Basiscommit. Ein separater `upstream`-Remote war lokal nicht konfiguriert. |
| Entwicklungsbranch | `stage/1a-build-baseline`, vom Basiscommit abgezweigt |
| AQB-Version | `0.9.0alpha1` aus `src/compiler/util.h`, `CHANGELOG.md` und der CLI. `dist.sh` enthielt ursprünglich `0.8.3preview1`. |
| Lizenz und bisherige Projektunterlagen | MIT. `README.md`, `CHANGELOG.md`, `TODO.md`, `help/*.md`, Beispiele und Tutorials. Am Ausgangscommit fehlte eine `AGENTS.md`. |

Für Build und Audit wurde ein separater Checkout verwendet. Das [Architekturdokument](../ARCHITECTURE.md) beschreibt Compiler, Runtime, IDE und Modulabhängigkeiten. [BUILD.md](../BUILD.md) hält Voraussetzungen, Konfiguration und Prüfkommandos fest. [COMPATIBILITY.md](../COMPATIBILITY.md) enthält die statische Vorprüfung für AmigaOS 3.2 und den 68060.

## Werkzeugbestand

| Umgebung | Befund |
| --- | --- |
| Windows | Git `2.56.1.windows.1` und Git Bash `5.3.15(2)` vorhanden. GNU Make `3.81` aus WinAVR und GNU libiconv `1.9` aus GTK ließen sich außerhalb der eingeschränkten Shell starten. Der gefundene `python.exe`-Apps-Alias war nicht ausführbar. 7-Zip `24.09` vorhanden. |
| Windows-Zielwerkzeuge | `wsl.exe` meldete WSL als nicht installiert. Linux-GCC, die sechs `m68k-amigaos-*`-Kommandos, ein LHA-Schreiber und LXA waren im Windows-`PATH` nicht verfügbar. WinUAE `6.0.0.0` wurde unter `Program Files` gefunden. Der Build griff auf SDK und libnix im Toolchain-Image zu. |
| Build-VM | QEMU `11.1.93`, Debian 12 x86-64, Kernel `6.1.0-58-cloud-amd64`. Portabel im Arbeitsverzeichnis. |
| Linux-Build-Userland | Ubuntu 24.04.4 LTS x86-64 aus dem nach SHA-256 fixierten `liv2/amiga-gcc`-Image. GCC `13.3.0`, GNU Make `4.3`, Git `2.43.0`, Python `3.12.3`, glibc/iconv `2.39`. |
| Amiga-Cross-Tools | bebbo GCC `6.5.0b 20260819091705`, Cross-Binutils `2.46.0.20260504` für `as`, `ld`, `ar`, `strip` und `objdump`. Der Toolchain-Layer enthält generierte NDK-Header, AmigaOS NDK 3.2 Release 4 und libnix mit `nix20`. |
| Archivierung | LHa für UNIX `1.14i-ac20260723` aus dem Toolchain-Image. |

WSL2 war bevorzugt. Für die Verifikation wurde die portable Linux-VM gewählt, um ohne Windows-Systeminstallation arbeiten zu können. Der erste Versuch, die Cross-Binaries direkt mit Debian 12 zu starten, belegte eine fehlende `GLIBC_2.38`-Symbolversion. Das gepinnte Ubuntu-Userland brachte glibc 2.39 mit.

## Änderungen und Original-Build

Der unveränderte native Linux-Compiler wurde aus dem Basiscommit gebaut. Der erste unveränderte Cross-Build brach in `src/amigasupport/amigasupport.c` wegen kollidierender `DOSBase`-Deklarationen ab. Die Standard-Konfiguration verwendet deshalb `-D__NOLIBBASE__`. Das SDK lässt damit die Deklaration der Library Bases durch seine Proto-Header aus, während AQB seine eigenen Typen und Definitionen nutzt. Das separate `minbrt`-Rezept erhält denselben Präprozessor-Schalter.

Die portable Standardkonfiguration verwendet `target/staging`, übernimmt Cross-Werkzeuge aus dem `PATH` oder einem lokalen Präfix und übergibt dem Compiler den korrekten `AQB`-Wurzelpfad. Die Clean-Rezepte für GadToolsSupport und IntuiSupport entfernen ihre generierten C-Stubs. `dist.sh` baut einen eigenständigen Installationsbaum, bezieht den Versionsnamen aus dem Quellcode, berücksichtigt die Runtime-Module Collections und IntuiSupport und verwendet die zentralen Demo- und Tutorial-Medien. `XAMIGA`-Kopien und automatische Emulatorinstallation entfallen aus dem Paket-Rezept.

**Zwingender Quellcode-Fix für den Cross-Build.** Beim nächsten Build fehlte `_sfdc_vararg` aus den aktuellen öffentlichen Inline-Headern. `src/compiler/ui_amiga.c` verwendet `ULONG` für die Tag-Wörter des bestehenden GadTools-Helfers, entsprechend der 32-Bit-Repräsentation der Amiga-Tag-Liste. Die übergebenen Werte und die aufgerufene TagList-Funktion bleiben gleich. Die Korrektur ist von den Änderungen an Build und Dokumentation getrennt im Git-Verlauf nachvollziehbar.

**Zwingender Fix am Assemblerkonverter.** In `minbrt.s` erzeugen die neuen Inline-Header Aufrufe wie `jsr %a6@(-30:W)`, gefolgt von Leerzeilen. `as2mot.py` akzeptiert an der bestehenden Konvertierungsregel das optionale `%` und überspringt Leerzeilen. Das `minbrt`-Makefile entfernt unvollständige Ausgaben nach einem Rezeptfehler.

## Build- und Testnachweise

| Prüfbereich | Ergebnis und Pfad |
| --- | --- |
| Linux-AQB | x86-64-ELF unter `target/x86_64-linux/bin/aqb`, CLI ausgeführt. |
| Amiga-AQB mit IDE | `target/m68k-amigaos/bin/aqb`, Amiga-Loadfile mit `HUNK_HEADER 000003f3`. Cross-`objdump` meldet `amiga` mit Code-, Daten- und BSS-Hunks. |
| Runtime | `_brt`, `_aqb` und alle zwölf Erweiterungsmodule im Standard-Build. Symbole, Runtime-Objekte und Archive in `target/staging/Apps/aqb/lib`. `minbrt.asm`, `minbrt.o` und `prolog.o` in `src/lib/minbrt/`. |
| Bestehende BASIC-Tests | 140 Standardprogramme in `target/staging/x/aqb_tests/bin`, dazu `mod1` und zwei Ausgaben von `subtest11`. Die zweite `subtest11`-Ausgabe verwendet dieselben Compiler-Flags. |
| Beispiele | 14 Demos, Benchmarks und Entwicklerbeispiele in `target/staging/x/aqb_demo` und 23 Tutorials in `target/staging/x/aqb_tutorial`. |
| Hilfe und Distribution | `README.guide` und fünf AmigaGuides. Installationsbaum `target/m68k-amigaos/dist/aqb/` mit `aqb.info` daneben. Das ausgelieferte `aqb-0.9.0alpha1.lha` besteht die Integritätstests von LHa, Lhasa und 7-Zip. |
| Linux-CLI-Smoke | `-V`, unbekannte Option, fehlender Optionswert und absichtlicher Syntaxfehler geprüft. `hello.bas` erzeugt GNU-Assembler, ein Hunk-Objekt (`000003e7`) und ein Amiga-Loadfile (`000003f3`). `cond1`, `loop1`, `string1`, `coll1` und `oop1` mit dem Linux-Compiler separat zu Loadfiles kompiliert. |
| Laufzeittests | LXA und `lxa.rom` standen in der Build-Umgebung nicht zur Verfügung. Amiga-Binaries, Workbench und IDE wurden weder mit LXA noch mit WinUAE ausgeführt. Die BASIC-Tests belegen erfolgreiche Kompilierung. Die Linux-Terminal-IDE wurde nicht interaktiv geprüft. |

## Wiederholbarkeit und Abnahme

Zwei vollständige Läufe mit `make -j1 clean`, `make -j1 all`, Paketbau und Smoke-Tests waren im selben Linux-Checkout erfolgreich. Die Bereinigung entfernte zwischen den Läufen den Zielbaum und die generierten C-Stubs. Von 605 manifestierten Pfaden hatten 419 identische SHA-256-Prüfsummen, darunter beide Compiler und die Runtime-Archive. An 186 Pfaden unterschieden sich die Dateiinhalte, darunter 13 `.sym`-Dateien in je zwei Ausgabeverzeichnissen, 140 Programme der BASIC-Suite, zwei Symbolausgaben des Mehrmodultests und je sechs Tutorial-Assemblerdateien, -Objekte und -Programme. Alle 180 Test-, Beispiel- und Tutorial-Loadfiles des zweiten Laufs hatten den erwarteten Hunk-Header. Auch die zunächst komprimiert erzeugten LHA-Archive der beiden Läufe hatten unterschiedliche SHA-256-Prüfsummen. Der LHa-Integritätstest bestand in beiden Läufen.

Eine isolierte Kontrollprobe zeigte die Ursache für zwei repräsentative Dateien. `_brt.sym` und das Hunk-Programm `cond1` unterschieden sich bei zwei identischen CLI-Aufrufen mit normaler Linux-Adressrandomisierung. Beide Dateien waren bei zwei Aufrufen mit ausschließlich für diese Prozesse abgeschalteter Randomisierung bytegleich. `table.c` verwendet Zeigerwerte als Hash-Schlüssel und iteriert nach Hash-Buckets. `env.c` und `link.c` verwenden diese Iterationsreihenfolge beim Schreiben von Symbolen und Relokationen. Erneutes Packen desselben zweiten Builds mit normalisierten Zeitstempeln lieferte das bytegleiche LHA-Archiv. Ein vollständiger Build mit deaktivierter Adressrandomisierung wurde nicht geprüft.

7-Zip 24.09 meldete beim komprimierten Archiv einen Datenfehler für `_brt.a`, während LHa und Lhasa die Datei lesen konnten. `dist.sh` speichert LHA-Einträge deshalb unkomprimiert. Das Auslieferungsarchiv wurde aus dem zweiten Build neu erzeugt. Die beiden Wiederholungen der Paketierung waren bytegleich, alle drei Prüfer akzeptierten das Archiv und der extrahierte Inhalt entsprach dem Installationsbaum einschließlich `aqb.info`.

Die technischen Abnahmekriterien für Stage 1a sind erfüllt. Ausgangsstand und Architektur sind dokumentiert, beide Compiler und alle Runtime-Ziele wurden gebaut, ein BASIC-Programm wurde zu einem Hunk-Loadfile übersetzt, der vollständige Clean Build wurde wiederholt und offene Plattformrisiken sind erfasst. Eine bytegenaue Reproduktion sämtlicher Artefakte bleibt offen. Der Build und die Werkzeuge für die Wiederholung sind in [BUILD.md](../BUILD.md) festgehalten. Der Quellcode-Diff beschränkt sich auf die dokumentierten Build-Kompatibilitätskorrekturen.

## Offene Befunde

- Der unveränderte Linux-Compiler akzeptiert `-B` und `-p` jeweils als alleinige Ausgabeoption mit Exitstatus `0`, legt dabei aber die angeforderte Datei nicht an. Der Smoke-Test für `-p` verwendet deshalb zusätzlich `-a` und `-o`. Der Befund betrifft die bestehende CLI, die Stage lässt sie unverändert.
- Python 3.12 meldet im vorhandenen `as2mot.py` Warnungen zu älteren Escape-Sequenzen. Die geprüfte Konvertierung erzeugt ihre Ausgabe trotzdem.
- Optionale Entwicklerziele mit individuellen Emulatorpfaden wurden nicht ausgeführt. Die AmigaOS-/CPU-Matrix und die interaktiven IDE- und Debugger-Fälle gehören zu Stage 1b.

## Stage 1b

Den Installationsbaum unter AmigaOS 3.2/68060 mit WinUAE 6.0 installieren und einen BASIC-Lauf von CLI und Workbench protokollieren. Danach Breakpoint, Fortsetzen und Entfernen mit aktivierten Caches und High Fast RAM abdecken. Für die Sekundärmatrix mindestens eine klassische Chipsatzkonfiguration und einen RTG-Screen prüfen. Die FFP-Suite, Stackwechsel und Fehlerfallen in separaten Laufzeitfällen erfassen.

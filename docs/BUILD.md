# AQB bauen

## Voraussetzungen

Der Build läuft unter x86-64-Linux mit Bash, GNU Make und den üblichen POSIX-Werkzeugen. Unter Windows ist WSL2 mit einem Checkout im Linux-Dateisystem der vorgesehene lokale Weg. Ein Linux-Checkout erhält die ausführbaren Skripte und ermöglicht `ln -s` für Runtime-Module. Einen Repository-Pfad ohne Leerzeichen wählen, da die überlieferten Make-Rezepte Pfade stellenweise unquotiert expandieren.

| Werkzeug | Verwendung |
| --- | --- |
| Git | Checkout und Kontrolle des Ausgangsstands |
| GNU Make, Bash, GCC und libc-Entwicklungsdateien mit `libm` | Nativer Linux-Compiler und Orchestrierung |
| `m68k-amigaos-gcc`, `as`, `ld`, `ar`, `strip` mit gleichem `m68k-amigaos-`-Präfix | Amiga-AQB, Runtime, externe Assemblierung und Linken der Beispiele und Teile der Tests |
| AmigaOS-SDK und libnix | Amiga-Header wie `clib`, `inline`, `exec`, `dos` und `intuition`, passende Startup-/Bibliotheksobjekte, `-mcrt=nix20` und `-lm` |
| Python 3 und `iconv` | `minbrt`-Assemblerkonvertierung, AmigaGuide und Latin-1-Konvertierung des README. Der Markdown-Parser Marko liegt im Repository. |
| `m68k-amigaos-objdump`, `file`, `od` | Optionale Inspektion der Artefakte. `objdump` wird außerdem für Diagnoseziele verwendet. |
| LHA-Schreiber | Nur für `.lha`. Der Verzeichnisbaum wird auch ohne Archivwerkzeug gebaut. Ein reines LHA-Leseprogramm reicht für das Packen nicht aus. |
| LXA mit eigenem `lxa.rom` oder WinUAE | Optionale Ausführungstests. Kompilierung und Paketbau benötigen keinen Amiga-Emulator. |

## Fixierte Linux-Umgebung

Das benutzte bebbo-Toolchain-Image [`liv2/amiga-gcc`](https://hub.docker.com/r/liv2/amiga-gcc/) basiert auf Ubuntu 24.04 und steht für x86-64 über diesen Manifest-Digest bereit:

```bash
image=liv2/amiga-gcc@sha256:1cb832678f49c3d075ff08acc28b8dcf0cf916feec3131519b38e7890f704625
docker run --rm -it --platform linux/amd64 --user "$(id -u):$(id -g)" \
  -e HOME=/tmp -e LC_ALL=C -v "$PWD:/work/aqb-stage" -w /work/aqb-stage "$image" bash
```

Dieser Befehl setzt einen verfügbaren Docker-Client mit Linux-Runtime voraus. In Stage 1a wurde dasselbe Image über seine verifizierten Layer in einer isolierten Linux-VM ausgeführt. Das Image liefert Ubuntu GCC 13.3.0, GNU Make 4.3, Python 3.12.3, bebbo GCC 6.5.0b `20260819091705`, AmigaOS NDK 3.2 Release 4, libnix und den LHA-Schreiber in `/opt/amiga/bin`. Die exakten Diagnosewerte und der Windows-Inventarstand stehen im [Stage-Protokoll](stages/STAGE_1A.md).

Bei einer lokalen Installation müssen die Cross-Werkzeuge mit den passenden Linux-Hostbibliotheken laufen. Das Ubuntu-Binary benötigt eine glibc mit `GLIBC_2.38`. Ein Direktstart unter Debian 12 mit glibc 2.36 scheitert. Im Ubuntu-Image laufen die Werkzeuge mit den mitgelieferten Linux-Bibliotheken. Eine andere Linux- oder SDK-Version muss in einem eigenen Buildlauf qualifiziert werden.

## Lokale Konfiguration

```bash
cp config.mk.tmpl config.mk
export PATH="/opt/amiga/bin:$PATH"  # für das oben genannte Image
```

Der letzte Befehl entfällt, wenn die Cross-Werkzeuge bereits im `PATH` sind. Alternativ `TOOLCHAIN_AMIGAOS_PREFIX = /pfad/zur/toolchain` in der ignorierten `config.mk` setzen. Die ausführbaren Cross-Werkzeuge werden dann unter `bin/` im gewählten Präfix gesucht. `CC_LINUX` erlaubt die Wahl des Linux-GCC.

Die Voreinstellung schreibt in `target/staging`. `DISTDIR` enthält die Zwischenausgabe zum Installieren, `EMUDIR` die Test-, Beispiel- und Tutorial-Ausgaben. `EMUDIR` wird aus `EMUHDD` und `WORKDIR` gebildet. Für LXA können `LXA_HOME`, `LXA` und `LXA_ROM` lokal gesetzt werden. Die VM in Stage 1a verwendete weder ein vorhandenes Amiga-Festplattenimage noch einen WinUAE-Dateipfad.

Die Build-Rezepte starten den Linux-Compiler mit `AQB` auf dem absoluten Repository-Wurzelpfad. Bei manuellen CLI-Aufrufen dieses Environment ebenfalls setzen. `CPPFLAGS_AMIGAOS` enthält für den geprüften SDK-Stand `-D__NOLIBBASE__`, damit die SDK-Header AQBs eigene Library-Base-Deklarationen wie `DOSBase` nicht doppelt deklarieren. Der GadTools-Helfer in `ui_amiga.c` nutzt `ULONG`-Tag-Wörter, da der gepinnte SDK-Stand `_sfdc_vararg` nicht über die verwendeten Inline-Header exportiert.

## Vollständiger Build und Wiederholung

```bash
export LC_ALL=C TZ=UTC
export SOURCE_DATE_EPOCH=$(git show -s --format=%ct c60916f0c60a9efee6c9d6993cc2b04eb339c06f)
make -j1 clean
make -j1 all
./dist.sh --directory-only
./dist.sh              # mit LHA-Schreiber, optional LHA=/usr/local/bin/lha
```

`make all` erstellt zuerst die Zielverzeichnisse, dann `src/amigasupport`, beide Compiler und die Runtime in Abhängigkeitsreihenfolge. `tests` nutzt den Linux-AQB und die zuvor gebauten Module, `help` erzeugt die Guides. `examples` und `tutorial` setzen zusätzlich den Cross-Assembler, -Linker und -Stripper ein. Die vorhandenen rekursiven Makefiles bilden mehrere Kanten nur über die Reihenfolge der Ziele ab. Daher für den Gesamtbuild seriell bauen. `make all` erstellt auch das Amiga-Skript `runtests`, führt aber keine Amiga-Programme aus.

Die Makefiles für `tests/mod1` und `tests/subtest11` sind in `make all` enthalten. `tests/subtest11` schreibt auch nach `aqb_tests_opt`, verwendet dafür jedoch dieselben Flags wie für die erste Ausgabe. Der Pfadname belegt keine Optimierungsvariante. Weitere Einzelprojekte wie `tests/mod2` und `tests/insights` sind separate Entwicklerziele. `tests/mod2` verwendet den lokalen Zielpfad `AMIGA_X` und gehört nicht zur Standard-Build-Basis.

In `tests/insights/` und in den separaten Shellskripten von `examples/dev/` finden sich noch autorenspezifische Pfade zu FS-UAE, IRA, VASM und Amiga-GCC. Diese Skripte werden beim Standard-Build nicht aufgerufen. `examples/dev/Makefile` gehört zum Standard-Build und verwendet die normale lokale Konfiguration.

Für einen erneuten vollständigen Build dieselben Befehle im selben Checkout und mit denselben Toolversionen verwenden. `make clean` löscht in der Standardkonfiguration `target/` sowie generierte Runtime-Dateien einschließlich C-Stubs. Bei einem abweichenden `EMUHDD`, `EMUDIR` oder `DISTDIR` vor `clean` prüfen, welche Verzeichnisse und Bibliotheksdateien die Upstream-Rezepte dort löschen. Eine alternative Ausgabewurzel für jeden Testlauf verhindert Konflikte mit vorhandenen Emulator-Dateien.

Zwei vollständige Läufe waren erfolgreich. Beide Compiler und die Runtime-Archive waren bytegleich. Einige Symbol- und BASIC-Ausgaben variierten mit der Linux-Adressrandomisierung, wodurch sich auch der Paket-Hash änderte. Den Prüfumfang und die Kontrollprobe dokumentiert das [Stage-Protokoll](stages/STAGE_1A.md).

Nur den nativen Compiler bauen:

```bash
make -j1 directories
make -j1 -C src/compiler "$PWD/target/x86_64-linux/bin/aqb"
AQB="$PWD" target/x86_64-linux/bin/aqb -V
```

## Artefakte und Installation

| Pfad | Inhalt |
| --- | --- |
| `target/x86_64-linux/bin/aqb` | Linux-Compiler mit Terminal-IDE |
| `target/m68k-amigaos/bin/aqb` | Amiga-Hunk-Compiler mit IDE und Debugger |
| `target/staging/Apps/aqb/lib` und `libsrc` | Runtime-Symbole, Bibliotheken, Startup und BASIC-Deklarationen |
| `src/lib/minbrt/` | `minbrt.asm`, `minbrt.o` und `prolog.o` |
| `target/staging/x/aqb_tests/` | Kompilierte Tests und Assemblerquellen |
| `target/staging/x/aqb_demo/`, `target/staging/x/aqb_tutorial/` | Kompilierte Beispiele und Tutorials |
| `target/staging/Apps/aqb/README.guide` und `help/` darunter | AmigaGuide-Dateien |
| `target/m68k-amigaos/dist/aqb/` und daneben `aqb.info` | Installationsbaum mit Amiga-Compiler, Runtime, Guides, Beispielquellen, Assets und Workbench-Icons |
| `target/m68k-amigaos/dist/aqb-0.9.0alpha1.lha` | Optionales Archiv des Installationsbaums |

`dist.sh` verwendet die Version aus dem Compiler-Header. Der Build endet im Repository-Staging. Für die spätere Workbench-Prüfung `aqb/` und `aqb.info` gemeinsam in einen frei gewählten Ordner des Amiga-Dateisystems kopieren oder das Archiv dort auspacken. Das Skript führt die frühere automatische Emulatorinstallation über `XAMIGA` nicht aus. Es verwendet die vorhandenen zentralen Assets unter `dist/amiga/` und packt optionale Beispiel-Icons, sofern sie vorhanden sind. Der LHA-Schreiber muss `az` unterstützen. Das speichert Dateien ohne Kompression und vermeidet den in Stage 1a beobachteten 7-Zip-Lesefehler mit der komprimierten `_brt.a`.

Mit dem optionalen `SOURCE_DATE_EPOCH` setzt das Skript die Änderungszeiten des Installationsbaums und des äußeren Workbench-Icons auf einen gemeinsamen Unix-Zeitstempel. Die Stage-Prüfung verwendet dafür den Zeitstempel des Ausgangscommits.

## Smoke-Tests

```bash
export AQB="$PWD"
aqb=target/x86_64-linux/bin/aqb
mkdir -p target/smoke
printf '%s\n' 'PRINT "AQB Stage 1a"' > target/smoke/hello.bas
printf '%s\n' 'DIM broken AS' > target/smoke/invalid.bas

"$aqb" -V
"$aqb" -?       # Usage und Exitstatus ungleich null erwartet
"$aqb" -a       # fehlendes Optionsargument, Exitstatus ungleich null erwartet
"$aqb" -L src/lib -d _brt -a target/smoke/hello.s -o target/smoke/hello target/smoke/hello.bas
"$aqb" -L src/lib -d _brt -o target/smoke/cond1 tests/cond1.bas
"$aqb" -L src/lib -d _brt -o target/smoke/invalid target/smoke/invalid.bas
# Syntaxdiagnose und Exitstatus ungleich null erwartet
for binary in target/m68k-amigaos/bin/aqb target/smoke/hello; do
    od -An -tx1 -N4 "$binary"
done
m68k-amigaos-objdump -h target/m68k-amigaos/bin/aqb
```

Die ersten vier Bytes der Amiga-Loadfiles werden als `00 00 03 f3` erwartet. Für eine Hunk-Objektdatei gilt `00 00 03 e7`. Bei verfügbaren LXA-Artefakten kann `make -C tests test` die konfigurierten Testprogramme ausführen. Dabei den LXA-Laufwerksbaum und die einzelnen Ergebnisse zusätzlich kontrollieren. Die überlieferte Schleife beendet bei einem Fehler die Iteration per `break` und gibt den Fehlercode des Emulators nicht zuverlässig als Make-Fehler weiter.

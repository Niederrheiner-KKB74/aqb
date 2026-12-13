# AQB-Entwicklung

AQB ist ein BASIC-Compiler mit IDE für klassische Amiga-Systeme. Das primäre Validierungsziel ist AmigaOS 3.2 auf dem 68060 unter WinUAE. Die sekundäre Matrix umfasst AmigaOS 3.1, 68000, 68020, 68030, 68040 sowie OCS, ECS, AGA und RTG, soweit die jeweilige Konfiguration verfügbar ist. Den Nachweisstand führt [COMPATIBILITY.md](docs/COMPATIBILITY.md).

## Entwicklung und Git

- Vom freigegebenen `master`-Stand einen Stage-Branch abzweigen. Vor Änderungen den Ausgangscommit, Remotes und Arbeitsbaum prüfen. Vorhandene lokale Änderungen erhalten und fremde Änderungen aus den Stage-Commits heraushalten.
- Stage 1a (`stage/1a-build-baseline`) umfasst Audit, Build und Dokumentation. BASIC-Semantik, APIs, Codegenerierung, CPU-Ziel, FFP und IDE-Verhalten bleiben auf dem Ausgangsstand. Zwingende Build-Fixes einzeln begründen und mit dem ursprünglichen Fehler belegen.
- Vor einem Commit Diff und Arbeitsbaum prüfen. Lokale Konfiguration, Build-Ausgaben, Emulator-Dateisysteme, Kickstart-ROMs und AmigaOS-Installationsmedien gehören außerhalb der Git-Historie.
- Geprüfte Arbeit auf den Stage-Branch pushen und einen Pull Request gegen `master` eröffnen. Upstream-Merges, die Freigabe und Stable-Tags liegen beim Projektverantwortlichen.

## Bauen und prüfen

- [BUILD.md](docs/BUILD.md) beschreibt Linux, Toolchain, lokale Konfiguration, serielle Buildreihenfolge, Clean Build und Distribution.
- Mit `AQB` auf dem Repository-Wurzelpfad die CLI, Assemblerausgabe, Hunk-Ausgabe und Fehlerdiagnostik prüfen. Kompilierte BASIC-Tests und tatsächlich auf dem Ziel ausgeführte Tests getrennt protokollieren.
- Das Build-Protokoll enthält Toolversionen, Befehle, Exitcodes, Artefaktpfade und offene Tests. Architekturgrundlagen stehen in [ARCHITECTURE.md](docs/ARCHITECTURE.md). Der Stage-Status und die offenen Arbeiten stehen in [STAGE_1A.md](docs/stages/STAGE_1A.md).

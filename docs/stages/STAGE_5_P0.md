# AQB Stage 5 – P0-Bericht

**Ergebnis.** P0 ist bestanden. Das Stage-4-Referenzpaket wurde mit unverändertem SHA-256 gesichert. Unter WinUAE 6.0.0 bestanden die regulären Kurzläufe in beiden Kernprofilen. Die Hostprüfung wies in beiden Profilen alle drei Negativfälle zurück. Der Stage-5-Prüfplan wurde mit PR #39 in `5c19708b3404d3cdb252ea31dda31ac800dd79fc` gemergt. [Stage-5-Prüfplan](STAGE_5.md) · [Stage-4-Abschlussbericht](STAGE_4_ABSCHLUSS.md)

## Gesicherte Stage-4-Referenz

Die Originale wurden in die lokale Referenzablage `2026-12-15/aqb-stage5-p0/reference` unter `Documents/Codex` kopiert und anhand von `SHA256SUMS` geprüft. Der geprüfte AQB-Build stammt aus `79ff0d42454c9f6289d1835613ab89bdc2c02c7b`. Stage 4 verwendete GCC 13.3.0, m68k-amigaos-GCC 6.5.0b, `LC_ALL=C`, `TZ=UTC` und den Commit-Zeitstempel als `SOURCE_DATE_EPOCH`. Das P0-ZIP enthält die Profilparameter, Sollwerte und Ergebnisse der Acht-Profil-Matrix. [Stage-4-Buildnachweis](STAGE_4_P0.md#build-und-reproduzierbarkeit)

| Artefakt | SHA-256 |
| --- | --- |
| `aqb-0.9.0alpha1-stage4-p0.lha` | `d22fc1cc079640132aa75a787bd61ca7b05a98f56025ec42d3c6e1f3b76f53ba` |
| `install-C.sha256` | `dbf4d54c567a8ea251f10f58c27b9a69f4f6cb07a267ff77e5f74cf4ecba9ebd` |
| `install-C.meta` | `4e486b84c5e2c2111957c4ec57b17627e1f089d960c68e1374824d418b0e8488` |
| `AQB-Stage-4-P0-Nachweise.zip` | `5175eb687dbd0e37e52bc0810ed7698e82c421fc87b1f7cfa327dbc3359827d4` |
| `AQB-Stage-4-P1-Nachweise.zip` | `3725a08e667daadfcdf2076be541653c634864042ef4360e2fa14b31cf54365c` |
| `winuae64.exe` 6.0.0 | `d365aa5a45476a400a0d4ec85332efe500a5ad11c1b418af9f5877d3ee477c13` |

Der Stage-4-Abschlussbericht enthielt für das P1-ZIP einen 65-stelligen Eintrag. Der gemessene Wert wurde aus dem vorhandenen Original-ZIP und seiner Sicherung ermittelt. Alle 262 Dateien im ZIP wurden per SHA-256 gegen den ursprünglichen P1-Nachweisordner geprüft. Der Eintrag im Abschlussbericht ist korrigiert.

## Gastläufe und Negativproben

- **AmigaOS 3.1, 68000/OCS.** Kickstart 40.63, Workbench 40.42 und 8 MiB Fast RAM laut Gastprotokoll.
- **AmigaOS 3.2, 68060/AGA.** Kickstart 47.115 und Workbench 47.2. Die CPU-Ausgabe meldete aktiven I-Cache und D-Cache mit CopyBack. WinUAE war mit 32 MiB Zorro-III-Fast-RAM ab `$40000000` konfiguriert. Der Gast meldete 32 MiB Fast RAM.

WinUAE verwendete getrennte Kopien der Stage-4-Gastprofile. In allen sechs regulären und gezielt veränderten Läufen entpackte LhA 2.15 das Referenzpaket mit Rückgabecode 0. Die 160 installierten Paketdateien je Lauf stimmten mit dem Stage-4-Manifest überein.

| Fall | 68000/OCS | 68060 mit I/D-Caches und High Fast RAM |
| --- | --- | --- |
| Regulär | 3 Kompilierungen und 3 Gastläufe mit RC 0. Hostprüfung RC 0. | 3 Kompilierungen und 3 Gastläufe mit RC 0. Hostprüfung RC 0. |
| Syntaxfehler bei vorhandenem Stage-4-Altprogramm | `cond1`-Kompilierung RC 1. Kein Programmlauf, Altprogramm bytegleich. Hostprüfung RC 1. | `cond1`-Kompilierung RC 1. Kein Programmlauf, Altprogramm bytegleich. Hostprüfung RC 1. |
| Falscher Datei-Sollwert | Alle 6 Gast-RCs 0. `io5` schrieb `wrong` statt `hubba`. Hostprüfung RC 1. | Alle 6 Gast-RCs 0. `io5` schrieb `wrong` statt `hubba`. Hostprüfung RC 1. |
| Wiederholung mit vorhandenem Ergebnisverzeichnis | Gastskript verweigerte den Lauf. Alte Programme und Ausgabedatei bytegleich. Hostprüfung RC 1. | Gastskript verweigerte den Lauf. Alte Programme und Ausgabedatei bytegleich. Hostprüfung RC 1. |

Das Gastskript schreibt sein Statusprotokoll vor der Prüfung des Ergebnisverzeichnisses neu. Dadurch kann die Hostprüfung nach einem verweigerten Neustart den alten Abschlussmarker nicht übernehmen. Der Rückgabecode des umgebenden AmigaDOS-`Execute` dient als Aufrufnachweis. Das Endergebnis kommt aus der Hostprüfung der sechs Gast-Rückgabecodes, der Protokolle und der Sollwerte. Beim regulären Lauf bestanden die `cond1`-Assertions, der FFP-Marker `FFP REGRESSION PASS` lag vor und beide Zeilen aus `io5` stimmten vollständig.

## Kurzlauf wiederholen

1. In einem der beiden Kernprofile ein frisches beschreibbares Volume als `QA:` einbinden. Das Referenzarchiv dort als `package.lha` ablegen. Aus dem Checkout `tests/cond1.bas`, `tests/ffp_regression.bas`, `tests/io5.bas` und das [Gastskript](../../tests/stage5-p0-smoke) mit LF-Zeilenenden an die Wurzel von `QA:` kopieren. Für das Gastprotokoll `Version FULL`, `CPU` und `Avail` erfassen.
2. Im Gast ausführen.

```text
MakeDir QA:install
C:LhA x QA:package.lha QA:install/
Execute QA:stage5-p0-smoke
```

3. Auf dem Host den eingebundenen Verzeichnisbaum mit PowerShell 7 prüfen. Ein erfolgreicher Soll-Ist-Vergleich liefert Rückgabecode 0. [Hostprüfung](../../tests/check-stage5-p0-smoke.ps1)

```powershell
pwsh -NoProfile -File tests/check-stage5-p0-smoke.ps1 -QaVolume '<Pfad zum QA-Verzeichnis>'
```

Das lokale Archiv `AQB-Stage-5-P0-Nachweise.zip` enthält die Profilparameter, Gast- und Hostprotokolle, Prüfsummen und Eingabedateien. SHA-256 `d56eb537374bea6e34f492ed1a4a2c0012445a2d29a3d4d74e17c14bba876e4a`. Die P0-Abnahme gilt für die beiden Emulatorprofile. P2.8 bleibt offen, bis geeignete Amiga-Rechner verfügbar sind.

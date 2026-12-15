# AQB Stage 6 – CHDIR

**P0 bestanden.** `CHDIR path` ist als BASIC-Anweisung in `_brt` verfügbar. Der Test-Build wurde auf AmigaOS 3.1/68000 mit OCS und auf AmigaOS 3.2/68060 mit I/D-Caches und High Fast RAM unter WinUAE 6.0.0 geprüft. [Stage-6-Plan](STAGE_6.md) · [Sprachreferenz](../../help/RefCore.md#chdir)

## Verhalten

- `path` ist ein String-Ausdruck. Absolute AmigaDOS-Pfade und relative Verzeichnispfade werden unterstützt. Nach dem Wechsel verwenden relative Dateioperationen das neue Arbeitsverzeichnis.
- Ein leerer Pfad, ein fehlendes Verzeichnis oder ein Pfad zu einer regulären Datei ergibt `ERR_BAD_FILE_NAME` (64). Der Wechsel erfolgt erst nach erfolgreicher Verzeichnisprüfung. `ON ERROR CALL` mit `RESUME NEXT` kann anschließend im bisherigen Verzeichnis weiterarbeiten.
- Die Runtime gibt die von ihr erworbenen Verzeichnissperren bei einem weiteren Wechsel frei und stellt beim Programmende das Startverzeichnis wieder her. [AmigaDOS-Autodokumentation](https://developer.amigaos3.net/autodocs/dos.library/)

## Build und Gastnachweis

Build-Commit `4648934fbb1b74e999ef45b2871c42613000523d`. Der vollständige Build verwendete GCC 13.3.0 und m68k-amigaos-GCC 6.5.0b (`20260819091705`). Die Linux-CLI kompilierte die Gastprobe und wies `CHDIR 17` mit einer Typdiagnose zurück. Beide Archivprüfungen, `lha t` und `lhasa t`, bestanden. Das Test-LHA `aqb-0.9.0alpha1-stage6-chdir.lha` hat SHA-256 `d0aefb7fbaba73d166e0f429cc9bc25c7aa912161248e945529bf08b13f57dc2`. [Build-Anleitung](../BUILD.md)

| Gastprofil | Paketdateien | Kompilierungen und Läufe | CHDIR |
| --- | ---: | --- | --- |
| AmigaOS 3.1, 68000, OCS, Kickstart 40.63 | 160/160 | Je 4 mit RC 0 | Bestanden |
| AmigaOS 3.2, 68060, Kickstart 47.115, I/D-Caches und 32 MiB Zorro-III-Fast-RAM ab `$40000000` | 160/160 | Je 4 mit RC 0 | Bestanden |

- Die Gastprobe wechselte zu einem absoluten Pfad, in ein relatives Unterverzeichnis mit Leerzeichen und mit `/` zurück zum Elternverzeichnis. Relative Schreib- und Lesevorgänge landeten bei den erwarteten Dateien. Alle drei ungültigen Pfade ergaben Fehler 64. Nach dem Fehler ließ sich die Datei im bisherigen Verzeichnis lesen.
- Die 32 Wechselzyklen bestanden. Nach Programmende fand die aufrufende Shell ihre relative Testdatei. Das zuletzt verwendete leere Verzeichnis ließ sich anschließend löschen.
- In beiden Profilen bestanden außerdem die Kontrollen `cond1`, `ffp_regression` und `io5`. Der Host verglich den FFP-Abschlussmarker und beide Zeilen der Datei-I/O-Ausgabe mit den Sollwerten.

## Gastprobe wiederholen

Eine beschreibbare QA-Kopie als `QA:` einbinden, das geprüfte Test-LHA nach `QA:install/` entpacken und [`tests/stage6/chdir.bas`](../../tests/stage6/chdir.bas) als `QA:chdir.bas` ablegen. Die Verzeichnisse im Beispiel sind neu. Im Gast ausführen.

```text
Stack 65536
Assign AQB: QA:install/aqb
SetEnv AQB AQB:
MakeDir QA:chdir-fixture
MakeDir "QA:chdir-fixture/child space" QA:chdir-fixture/empty
AQB:aqb -d _brt -o QA:chdir-probe QA:chdir.bas
QA:chdir-probe
```

Der Sollwert ist `CHDIR PASS` mit Rückgabecode 0. Die gesammelten Gast-, Build- und Prüflogs liegen lokal in `AQB-Stage-6-CHDIR-Nachweise.zip`, SHA-256 `b932e52f4a75935b58932efa22527d61295a65b3af0e8a585b32ca8842787e43`.

**P2.8 bleibt offen**, bis geeignete Amiga-Rechner verfügbar sind.

# AQB Stage 1b – FFP, Grafik und Geräte unter WinUAE

Am 13. Dezember 2026 bestanden die ausgewählten AGA-, Timer-, Audio- und DOS-Tests unter WinUAE. Die FFP-Prüfung bestätigte das Speicherformat und einen Teil der Rechenfälle. Sie reproduzierte Fehler bei der negativen Potenz, der Dezimalausgabe und der Subtraktion zweier benachbarter FFP-Werte.

Die FFP-Befunde unten beschreiben den Ausgangsstand. Die Korrekturen und der erfolgreiche Gastlauf stehen im [FFP-Korrekturprotokoll](STAGE_1B_FFP.md).

## Testumgebung

- WinUAE `6.0.0`, A4000-Profil mit AGA, 68060 Rev. 6, 68060-MMU, 2 MiB Chip RAM und 32 MiB Zorro-III-Fast-RAM ab `0x40000000`. Eine BASIC-Variable lag bei `0x40469B06`.
- AmigaOS 3.2 mit Kickstart `47.115`, Workbench `47.2`, `workbench.library 47.33`, `68060.library 46.4`, `mathffp.library 46.1` und `mathtrans.library 47.1`. Das Profil verwendete `cpu_compatible=true`, `cpu_data_cache=true` und `cachesize=0` (JIT aus). Der Gast meldete Instruktionscache mit Burst und Datencache im Copyback-Modus. `CacheControl(0, 0)` lieferte `0x80001111`. Die I/D-Enable-Maske `0x0101` war beim Start gesetzt. [Exec CacheControl](https://developer.amigaos3.net/autodocs/exec.library/CacheControl.html)
- Getestet wurde der freigegebene AQB-Build `0.9.0alpha1` aus `aqb-0.9.0alpha1-stage1b-f10.lha`. Die SHA-256 des Amiga-Compilers lautet `8160613a0a28e7ad403e3f76f7c8fe5fbc56e01360f9590a7104e94a1129638c`. Der Merge-Commit `56abb3cc794df69f5b8c9378b47c3f18ee03f3fc` hat denselben Quellbaum unter `src/` wie der freigegebene PR-Kopf `7151c84b7d19b494aab4236bb05ee5142f42e8bb`. [Merge von PR #2](https://github.com/Niederrheiner-KKB74/aqb/pull/2)
- AQB übersetzte die Programme im Amiga-Gast. Die Shell protokollierte die Exitcodes der Kompilierung und des anschließenden Loadfile-Starts getrennt. Der Lauf verwendete eine isolierte Kopie des Systemlaufwerks und das eigene Testvolume `QA:`.

## FFP

| Prüfung | Ergebnis | Nachweis |
| --- | --- | --- |
| Speicherformat | Bestanden | `1.0` und `-1.0` lagen als `0x80000041` bzw. `0x800000C1` im Speicher. |
| Ausgewählte Rechenfälle | Bestanden | `SQR(9)=3`. `SIN(0.5)`, `COS(0.5)`, `EXP(0.5)`, `TAN(0.5)` und `ATN(TAN(0.5))` lagen innerhalb von `0.0001`. `0.000125 * 100000000` lag innerhalb von `0.1` des Sollwerts. `INT(-12.375)=-13`, `FIX(-12.375)=-12`. `VAL("23.42")` lag innerhalb der Toleranz. |
| `opsingle1.bas:19`, exakter Produktvergleich | Assertion fehlgeschlagen | `3.14 * 314` ergab `0xF67D704A` (985,9599609375). Das Literal `985.96` ergab `0xF67D714A` (985,96002197265625). Die Ergebnisse unterscheiden sich um einen darstellbaren Schritt (1 ULP). Der Vergleich mit Toleranz `0.001` bestand. |
| `opsingle2.bas:19`, Potenz mit negativer Basis | Fehler reproduziert | Die Laufzeit lieferte für `(-2)^3` mit Variablen `+8`. Der konstante Ausdruck `(-2.0)^3.0` lieferte `-8`. Der Laufzeitfall mit geradem Exponenten lieferte korrekt `+16`. |
| `ffp.bas:15`, Subtraktion nahe beieinanderliegender Werte | Fehler reproduziert | `LOG(EXP(0.5))` lieferte `0xFFFFFF3F` (ca. 0,4999999702) und lag beim direkten Vergleich im Intervall `[0.4999,0.5001]`. Die Differenz zum Sollwert `0x80000040` ergab `0x000000FF`, in Gegenrichtung `0x00000000`. Der erwartete Betrag der Differenz liegt bei rund `2.98e-8`. Die Toleranzprüfung über `ABS` schlug fehl. |
| `io5.bas:35`, Dezimaltext und Dateirücklesen | Fehler reproduziert | Die Datei enthielt für `23.42` den Text `23.000000004`. Der separate Test ergab `STR$(1.5) = " 1.000000005"`, das Rücklesen lieferte `1.0`. Bei `-12.375` lieferte die Textrunde `-12.0`. |

Alle vier Programme mit fehlschlagenden Assertions kompilierten mit Exitcode `0` und endeten in beiden Gastläufen mit Exitcode `20`. Die Diagnoseprogramme protokollierten Rohwörter und Einzelvergleiche und endeten mit Exitcode `0`. Die Zuordnung der Fehler zu Compiler, Runtime oder Math-Bibliotheken bleibt offen.

## Grafik und Geräte

| Prüfung | Ergebnis | Nachweis |
| --- | --- | --- |
| AGA-Screen und Zeichenprimitive | Bestanden | Ein rahmenloses Fenster auf einem 320 × 200 großen Screen mit drei Bitplanes zeigte Text, gefüllte Rechtecke, eine Linie und einen Einzelpixel. `POINT` las an den Prüfkoordinaten die Farbnummern `4 1 3 5 0` für Pixel, äußere und innere Fläche, Linie und Hintergrund. Das Bild wurde in WinUAE visuell kontrolliert. |
| Offscreen-Bitmap und `PUT` | Bestanden | `POINT` las in der Bitmap `4 2` und nach dem Kopieren auf dem AGA-Screen dieselben Werte. |
| IFF ILBM mit ByteRun1 | Bestanden | Das Testbild mit 64 × 32 Pixeln und zwei Bitplanes wurde geladen und kopiert. Die vier Quadranten lieferten oben links, oben rechts, unten links und unten rechts die erwarteten Farbnummern `1 2 3 0`. Danach schlossen Fenster und Screen regulär. Der Grafiklauf endete mit Exitcode `0`. |
| `timer.device` | Bestanden | `UNIT_MICROHZ`, `TR_GETSYSTIME` vor und nach `TR_ADDREQUEST`. Alle I/O- und Gerätefehlercodes waren `0`. Für angeforderte 150.000 µs meldete der Gast in den zwei Läufen 150.040 und 150.058 µs. |
| `audio.device` | Bestanden | Kanalmaske `1` wurde zugeteilt. `CMD_WRITE` mit Samples aus Chip RAM lieferte über `BeginIO`, `WaitPort` und `GetMsg` die erwartete Nachricht zurück. `io_Error=0`. Der unabhängige AQB-Test `SOUND` und `SOUND WAIT` für zwei Kanäle endete mit Exitcode `0`. |
| DOS-Dateizugriff | Bestanden | `OPEN`, `PRINT #`, `INPUT #` und `CLOSE` schrieben und lasen `-1000000`, `65000` und `stage1b` auf dem Testvolume. Der separate FFP-Dateifehler steht oben. |

Die Grafikprüfung verifizierte die zurückgelesenen Farbnummern und die Anzeige mit gesetzter AQB-Screenpalette. Der Audiotest prüfte den Abschluss der Geräteanforderung. Die Audioausgabe am Host, RTG, weitere Chipsets, Eingabe- und serielle Geräte sowie echte Hardware waren außerhalb des Prüfumfangs. [Grafikprimitive](https://wiki.amigaos.net/wiki/Graphics_Primitives), [Timer Device](https://developer.amigaos3.net/autodocs/timer.device/), [Audio Device](https://wiki.amigaos.net/wiki/Audio_Device)

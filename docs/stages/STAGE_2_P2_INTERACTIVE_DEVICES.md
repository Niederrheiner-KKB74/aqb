# Stage 2 P2 – Interaktive Grafik, Audio und serieller Rückkanal

[PR #22](https://github.com/Niederrheiner-KKB74/aqb/pull/22) wurde am 13. Dezember 2026 in `master` gemergt (`4075ad0fff010f3aac2deeaf838140e8a62e8838`). Die P2-Läufe verwendeten WinUAE 6.0.0 und dasselbe AQB-Paket wie der [P2-Grafikauftakt](STAGE_2_RTG_XOR_PICASSO_IV_P2.md). Das LHA hat die SHA-256 `4bd003cf3f5e0c4543819d9997f343cced69e787fda019c34234c17587c479cf`. Die Tests ändern keine AQB-Laufzeitlogik.

## Sprite, GadTools, Maus und Tastatur

Das interaktive Programm lief unter AmigaOS 3.1 mit Kickstart 40.63, Workbench 40.42 und 68000/OCS. Der gelb-rote Hardware-Sprite war zunächst im linken Rahmen sichtbar. Nach `K` stand er im rechten Rahmen, der linke Rahmen war leer. Das Gastprotokoll bestätigte den `INKEY$`-Wert 107 und die neue Position `(188,36)`.

Ein Klick auf die freie Testfläche lieferte Druck und Loslassen an den AQB-Maus-Callback, jeweils bei Gastkoordinate `(229,80)`. Der Button mit Gadget-ID 117 löste `GADGETUP` aus und schrieb die Bestätigung in das Fenster. `Q` lieferte den Wert 113, gab das Sprite frei und führte zur sichtbaren Rückkehr auf die Workbench. Sowohl der Lauf mit Audio als auch der Wiederholungslauf für die Bildschirmnachweise endeten mit Exitcode 0.

## Audio am Windows-Host

`SOUND` und `SOUND WAIT` spielten auf Paula-Kanal 0 drei Töne mit je 0,65 s Soll-Dauer. Die synchronisierte WASAPI-Loopback-Aufnahme der Windows-Ausgabe enthält alle drei Tonabschnitte. Sie wurde mit 48 kHz und zwei Kanälen aufgenommen. Die Frequenzmessung verwendet jeweils einen 0,40 s langen Abschnitt ohne Tonwechsel.

| Soll | Gemessen | Pegel links, AC-RMS von 32.767 |
| ---: | ---: | ---: |
| 440 Hz | 441 Hz | 4.903,8 |
| 660 Hz | 662 Hz | 4.816,4 |
| 880 Hz | 883 Hz | 4.694,7 |

Der Gast protokollierte Beginn und Ende der Tonfolge. Die erste Host-Aufnahme war zeitlich versetzt und enthielt kein Signal. Im verifizierten Lauf startete die Aufnahme vor der Tasteneingabe. `AQB-P2-WinUAE-Testtoene.wav` enthält den geschnittenen Stereo-Ausschnitt der tatsächlichen Windows-Ausgabe.

## Serielle Übertragung

Der BASIC-Test verwendete `serial.device` 37.4 mit 9.600 Baud, acht Datenbits, einem Stoppbit, ohne Parität und ohne XON/XOFF. Das Testmuster `00 11 13 0A 41 55 80 FF` enthält Null, Steuerzeichen und Bytes mit gesetztem oberem Bit. Der Gast prüfte Exitcode, I/O-Status, Byteanzahl und alle empfangenen Werte. [AmigaOS Serial Device](https://wiki.amigaos.net/wiki/Serial_Device)

| Rückkanal | Ergebnis |
| --- | --- |
| WinUAE-Loopback (`LOOPBACK_SERIAL`) | 8 Bytes geschrieben, 8 unverändert empfangen. Gast-Exitcode 0. |
| Separates Windows-Echo auf `127.0.0.1` | Der Host empfing alle 8 Bytes und sandte sie unverändert zurück. Der Gast empfing alle 8 Bytes. Gast-Exitcode 0. |
| Zwei WinUAE-Instanzen über `INTERNAL_SERIAL` | Der Sender meldete 8 geschriebene Bytes. Beide Leseoperationen liefen ohne Empfang in den Test-Timeout. Auch mit getrenntem Start und zyklusgenauem Profil trat die Abweichung auf. |

Der serielle Rückkanal ist im Loopback und mit einem separaten Windows-Gegenprogramm bestätigt. Im Test zwischen zwei Emulatorinstanzen blieb der Empfang aus.

## Zusätzliche ILBM- und BOB-Fälle

Die Proben liefen auf 68000/OCS mit AmigaOS 3.1 und auf 68060/AGA mit AmigaOS 3.2, Kickstart 47.115, Workbench 47.2 und aktiven Caches. `ILBM READ BITMAP` dekodierte in beiden Profilen ein 19 × 2 großes ByteRun1-Bild mit zwei Bitplanes in eine vorher angelegte, größere Bitmap. Randpixel beider Bildzeilen, ein Pixel außerhalb der Bildhöhe und der Ausschnitt beim `PUT` entsprachen dem Soll. Beide Läufe endeten mit Exitcode 0.

Die BOB-Probe verwendete in allen Fällen dieselbe 2-Bitplanes-Quelle. Erwartet waren die Stiftwerte `3/1/3/1` für erste Darstellung, Hintergrund am alten Ort nach dem Verschieben, neue Position und Hintergrund nach dem Ausblenden.

| Profil | Ziel-Bitplanes | Erste Aufrufe | Messwerte | Ergebnis |
| --- | ---: | --- | --- | --- |
| 3.1 / 68000 | 2 | `MOVE`, `SHOW` oder `SHOW`, `MOVE` | `3/1/3/1` | 2/2 bestanden |
| 3.1 / 68000 | 3 | `MOVE`, `SHOW` | `1/1/1/1` | Abweichung |
| 3.1 / 68000 | 3 | `SHOW`, `MOVE` | `3/1/3/1` | Bestanden |
| 3.2 / 68060 | 2 | `MOVE`, `SHOW` oder `SHOW`, `MOVE` | `3/1/3/1` | 2/2 bestanden |
| 3.2 / 68060 | 3 | `MOVE`, `SHOW` oder `SHOW`, `MOVE` | `7/1/7/1` | 2/2 abgewichen |

Damit bestanden fünf von acht Varianten. Die drei Abweichungen sind auf das 3-Bitplanes-Ziel begrenzt. Der Lauf bestätigt die Abhängigkeit von Ziel-Ebenenzahl, Profil und auf AmigaOS 3.1 auch Aufrufreihenfolge. Die Ursache wurde noch nicht im Grafikpfad isoliert.

Am 13. Dezember 2026 wurden der serielle Befund zwischen zwei WinUAE-Instanzen und die BOB-Abweichungen für den aktuellen Stand akzeptiert. Beide Befunde sind damit dokumentiert und aus der weiteren P2-Bearbeitung genommen. Reale Amiga-Hardware ist derzeit nicht verfügbar. Die Stage-2-Tests finden daher ausschließlich im Emulator statt. Der [Hardware-Prüfpunkt P2.8](STAGE_2.md#p2--weitere-grafikfälle-geräte-und-echte-hardware) bleibt bis zur Verfügbarkeit offen. Die Nachweise enthalten Bildschirmbilder, Gastprotokolle, BASIC-Proben, die synthetische ILBM-Datei und die Messwerte der Host-Aufnahme.

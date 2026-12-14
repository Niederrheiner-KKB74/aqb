# AQB Stage 3 – Korrektur der WBStartup-Fallbacks

**Stand 14. Dezember 2026.** Der Intuition-Dialog zum Zurücksetzen des Workbench-Bildschirms verschwand in den betroffenen WinUAE-Retests selbständig. Beim verspäteten Wechsel erreichte die Workbench den gewählten RTG-Modus, während der AQB-Editor geöffnet blieb. [Befund aus P1.3](STAGE_3_P1_WORKBENCH_DEBUGGER.md)

## Korrektur und Build

[PR #29](https://github.com/Niederrheiner-KKB74/aqb/pull/29) wurde als `6e37589317d4463c25fc90689f305ea518a9f750` in `master` gemergt. Der geprüfte AQB-Build enthält die Korrektur aus `5bc0f80367376be736aa09ca335cc1352648f3c0`.

Beim Autostart wartete AQB bereits bis zu fünf Sekunden auf den gespeicherten Modus. Bei ungültiger Display-ID oder nach Ablauf der Wartezeit öffnete der Editor jedoch auf dem Workbench-Ersatzbildschirm. Das Fenster verhinderte, dass Intuition diesen Bildschirm für den Reset schließen konnte.

AQB öffnet den Editor in diesen beiden Fällen auf einem eigenen Hi-Res-Bildschirm mit zwei Bitplanes. Die Workbench kann dabei unabhängig neu geöffnet werden. Der Editor bringt seinen Bildschirm bei Bedarf nach vorne, öffnet dort auch die Suchmaske und gibt ihn beim Beenden frei. Falls Intuition nach dem Reset die Workbench nach vorne bringt, ist der weiterhin offene AQB-Editor über das Bildschirm-Tiefengadget erreichbar. Bei fehlender Präferenz und bei rechtzeitig erreichtem Zielmodus öffnet AQB wie bisher auf dem öffentlichen Bildschirm.

| Artefakt | SHA-256 |
| --- | --- |
| `aqb-0.9.0alpha1-stage3-wbstartup-fallback.lha` | `61ab94420e02392c4b1f72c9070c0686fe83f594b9519fcc2a2353f12d9a9f45` |
| Amiga-Compiler `aqb` | `7b204368872c94c5a4a8ab5bfdd8fbcbd76e2701262de79e6e98dd1517c9bbd2` |
| `winuae64.exe` 6.0.0 | `d365aa5a45476a400a0d4ec85332efe500a5ad11c1b418af9f5877d3ee477c13` |

Der saubere Linux- und m68k-Cross-Build war erfolgreich. CLI-Smoke-Tests prüften Übersetzung, Assembler- und Hunk-Ausgabe sowie Fehlerdiagnostik. `lha t` und `lhasa t` bestätigten das Distributionsarchiv. Compiler, Laufzeitbibliotheken und Workbench-Icon wurden vor jedem Gaststart per Prüfsumme geprüft.

## Retest unter WinUAE 6.0.0

Zwölf Kaltstarts prüften den Autostart unter AmigaOS 3.1. Die Picasso96/uaegfx-Profile liefen auf 68040. Die native OCS-Kontrolle lief auf 68000. Das Messprogramm erfasste Workbench-Display-ID, Editor-Bildschirm, Fenstergeometrie und den Intuition-Dialog alle fünf Gastticks. Die aus `ENV:` kopierten Präferenzen bestätigten die eingespeisten Display-IDs.

| Auslöser | Profile | Ergebnis |
| --- | ---: | --- |
| `ScreenMode.prefs` fehlt | 2 | Der Editor öffnete auf der OCS-Workbench `$00008000` bei 640 × 256. Kein Dialog wurde beobachtet. |
| Ungültige Display-ID `$12345678`, reguläres `IPrefs` | 2 | Die Workbench blieb auf OCS. Der kurz sichtbare Intuition-Dialog verschwand ohne Eingabe, während AQB auf seinem eigenen Bildschirm geöffnet blieb. |
| Ungültige Display-ID, Zusatzlauf ohne `IPrefs` | 1 | Workbench und AQB liefen auf getrennten Bildschirmen. Kein Dialog wurde beobachtet. |
| Gültiger Modus, `IPrefs` um zwei Sekunden verzögert | 2 | Der Editor öffnete auf der Workbench in 640 × 480 mit 8 Bit (`$50031000`) bzw. 800 × 600 mit 16 Bit (`$50041100`). |
| Gültiger Modus, `IPrefs` um neun Sekunden verzögert | 2 | AQB öffnete nach Ablauf der Wartezeit einen eigenen OCS-Bildschirm. Beide Workbench-Profile wechselten anschließend selbständig auf die gewünschte RTG-Display-ID. Der kurz sichtbare Dialog verschwand, während der AQB-Editor geöffnet blieb. |
| Regulärer Start mit Picasso96 8/16 Bit oder OCS | 3 | Der Editor öffnete jeweils auf der Workbench im vorgesehenen Modus. |

Bei allen zwölf Starts blieb am Ende der Startmessung kein Dialog stehen. Die vier Läufe mit regulärem `IPrefs` und ungültiger ID oder langer Verzögerung öffneten das QA-Laufwerk auf der Workbench, während AQB weiterlief. Über das Bildschirm-Tiefengadget ließ sich der Editor wieder aufrufen. In beiden 16-Bit-Fehlerszenarien wurden Tastatureingabe und Suchmaske auf dem eigenen AQB-Bildschirm geprüft. Alle fünf privaten Editor-Bildschirme ließen sich schließen und gaben die Workbench wieder frei. Die lokalen Nachweise enthalten individuelle Zeitreihen, Gastprotokolle, Eingabeschritte und Bildschirmaufnahmen.

Die P1.4-FFP-Prüfung steht noch aus. Die Prüfung auf echten Amiga-Rechnern bleibt bis zur Verfügbarkeit geeigneter Hardware offen.

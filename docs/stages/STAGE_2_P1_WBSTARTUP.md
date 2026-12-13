# AQB Stage 2 · P1 WBStartup-Korrektur

**Stand 13. Dezember 2026.** PR #16 wurde in `master` gemergt (`43983bb7f64cdd3192d858e8eacc1455afac6608`). Der Retest unter WinUAE 6.0.0 prüfte den automatischen Start auf AmigaOS 3.1 mit 8- und 16-Bit-Picasso96 und einer klassischen OCS-Kontrolle. [PR #16](https://github.com/Niederrheiner-KKB74/aqb/pull/16)

## Fehler und Korrektur

Im Kontrolllauf mit dem bisherigen AQB-Build blieb die Workbench beider RTG-Gäste im klassischen Modus `$8000` bei 640 × 256. AQB belegte den Bildschirm bereits mit einem Editorfenster. Intuition zeigte den Dialog zum Schließen der Fenster, bevor IPrefs den vorgesehenen Workbench-Modus übernehmen konnte. Die Tool-Ikone enthielt in diesem Kontrolllauf bereits `DONOTWAIT`. Dieser Tooltype steuert den separaten Workbench-Wartedialog. [AmigaOS-Dokumentation zu IPrefs und den Bildschirmvoreinstellungen](https://wiki.amigaos.net/wiki/Preferences) · [Workbench-Dokumentation zu `DONOTWAIT`](https://wiki.amigaos.net/wiki/AmigaOS_Manual%3A_Workbench_Troubleshooting)

Beim Start aus `SYS:WBStartup` liest AQB jetzt die gespeicherte Display-ID aus `ENV:Sys/ScreenMode.prefs`. Bei einer verfügbaren Modusvorgabe wartet es bis zu 250 DOS-Ticks auf den passenden Workbench-Bildschirm. AQB gibt den Bildschirm zwischen den Abfragen frei, damit Intuition ihn umschalten kann. Es öffnet das Fenster anschließend auf dem geprüften Bildschirm. Bei fehlender oder nicht verfügbarer Vorgabe sowie nach Ablauf der Wartezeit verwendet AQB den Standard-Public-Screen. Die mitgelieferte Tool-Ikone enthält `DONOTWAIT`.

## Wiederholungslauf

Beide Picasso96-Gäste liefen mit AmigaOS 3.1, Kickstart 40.68, Workbench 40.42 und `workbench.library` 40.5 auf dem 68040 mit aktiven Instruktions- und Datencaches. Die OCS-Kontrolle nutzte Kickstart 40.63 und einen 68000. Für den Vergleich blieben die Bildschirmvoreinstellungen in den RTG-Gästen bytegleich. Die `WBStartup`-Tool-Ikone hatte in beiden Builds dieselbe SHA-256. Der Bootablauf enthielt keine zusätzliche Wartezeit vor `LoadWB`.

| Gastprofil | Vorheriger Build mit `DONOTWAIT` | Korrigierter Build · gemessener Modus | Interaktiver Retest |
| --- | --- | --- | --- |
| Picasso96/uaegfx · 8 Bit | Klassischer Bildschirm `$8000`, Intuition-Dialog | 640 × 480 × 8 Bit (`$50031000`), 2 von 2 Kaltstarts ohne Dialog | Bestanden |
| Picasso96/uaegfx · 16 Bit | Klassischer Bildschirm `$8000`, Intuition-Dialog | 800 × 600 × 16 Bit (`$50041100`), 2 von 2 Kaltstarts ohne Dialog | Bestanden |
| OCS · klassische Workbench | Referenz im vorherigen Prüfbericht | 640 × 256 × 2 Bit (`$8000`), 1 von 1 Kaltstarts ohne Dialog | Workbench bedienbar, AQB geschlossen |

In jedem korrigierten Bootlauf blieb der automatisch gestartete Editor über den Beobachtungszeitpunkt von mindestens 30 Sekunden geöffnet. Die QA-Schublade ließ sich öffnen, während AQB weiterlief. AQB ließ sich danach regulär schließen. Die Farbtiefen stammen aus der Picasso96-Modusabfrage des Gasts. Die Bildschirm- und Eingabeproben kompilierten und liefen mit Exitcode 0.

In beiden Picasso96-Modi starteten anschließend das Tool-Icon und das Projekt-Icon. Der Editor zeigte die 128-zeilige Testdatei, scrollte zu Zeile 128 und zurück zu Zeile 1. Das 8-Bit-Editorfenster wechselte von 640 × 469 auf 418 × 314 und zurück. Bei 16 Bit wechselte es von 800 × 589 auf 498 × 392 und zurück. Nach vollständigem Überdecken und Freilegen waren Quelltext und Statuszeile wieder vollständig. Die Pfeiltaste bewegte den Cursor von Zeile 1 auf Zeile 2. Die Schließschaltfläche entfernte das Fenster in beiden Modi.

## Build und Nachweise

Getesteter Quellstand `69a55f3833760b7fefe9b738d3deb028671795e7`. Der saubere Linux- und m68k-Build mit GCC 13.3.0 und m68k-amigaos-gcc 6.5.0b bestand die CLI- und Compiler-Smoke-Tests. `lha`, `lhasa` und die anschließende Extraktion mit 7-Zip prüften das Archiv erfolgreich. Das lokale Nachweisarchiv enthält Gastprotokolle, Belegbilder, Testquellen, ausgewählte WinUAE-Parameter, Prüfsummen und den Build-Log.

| Prüfobjekt | SHA-256 |
| --- | --- |
| `aqb-0.9.0alpha1-stage2-wbstartup.lha` | `efe6e0a9d72d0b1b08cbca5719b548181b16c9e86653e371dad160f69c759a1e` |
| AQB-Programmdatei | `6894e6d5e630daa780d3f98322fb2c932a0e158d9d355f815e13e776a7f693dd` |
| Mitgelieferte `aqb.info` | `da8e812c37324bae0db3b208e61f31c0a444a0d5c6715e72d34d07faac762cc4` |
| WinUAE 6.0.0 x64 | `d365aa5a45476a400a0d4ec85332efe500a5ad11c1b418af9f5877d3ee477c13` |

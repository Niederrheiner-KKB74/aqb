# AQB unter AmigaOS installieren, aktualisieren und wiederherstellen

Für den in Stage 5 geprüften Stand wird das Amiga-LHA mit der Prüfsumme aus dem P0-Bericht verwendet. Auf dem Host vor dem Entpacken den SHA-256-Wert des Archivs vergleichen. Paketname und die Ausgabe von `aqb -V` können bei zwei unterschiedlichen Builds gleich sein. [Geprüftes Paket und SHA-256](stages/STAGE_5_P0.md#gesicherte-stage-4-referenz)

Die Befehle setzen ein beschreibbares Volume `Work:` und LhA in `C:` voraus. Im Beispiel liegt das geprüfte Archiv als `Work:package.lha` vor. Die Pfade bei Bedarf an den eigenen Datenträger anpassen.

## Neuinstallation und erster Programmlauf

Im AmigaDOS-Shellfenster das Archiv prüfen, in ein neues Verzeichnis entpacken und den Assign setzen.

```text
C:LhA t Work:package.lha
MakeDir Work:AQB-install
C:LhA x Work:package.lha Work:AQB-install/
Assign AQB: Work:AQB-install/aqb
SetEnv AQB AQB:
Stack 65536
AQB:aqb -V
```

Der Installationsordner enthält den Programmordner `aqb` und sein Schubladen-Icon `aqb.info`. Für den nächsten Neustart in `S:User-Startup` den `AQB:`-Assign auf den tatsächlichen Programmordner setzen.

Die mitgelieferte Fibonacci-Probe und ihr Projekt-Icon in einen eigenen Arbeitsordner kopieren. So bleibt das Paket beim Bearbeiten des Beispiels unverändert.

```text
MakeDir Work:AQB-projects
C:Copy AQB:examples/bench/fib.bas TO Work:AQB-projects/fib.bas CLONE
C:Copy AQB:examples/bench/fib.bas.info TO Work:AQB-projects/fib.bas.info CLONE
AQB:aqb -d _aqb -o Work:AQB-projects/fib-cli Work:AQB-projects/fib.bas
Work:AQB-projects/fib-cli
```

Das Programm gibt für `fibonacci%(23)` den Wert `28657` aus. Bei `PRESS ENTER TO QUIT` die Eingabetaste drücken. In Workbench das Projekt-Icon im Arbeitsordner doppelklicken. Es verwendet `AQB:aqb` als Default Tool. Mit F7 kompilieren und mit F5 starten. Einen Kommentar am Anfang des Programms ergänzen und mit rechter Amiga-Taste und S speichern. Das Editorfenster schließen, das Projekt vom Icon erneut öffnen und es nochmals kompilieren und ausführen. AQB schreibt beim Speichern und Kompilieren das Icon der Arbeitskopie neu. Das mitgelieferte Icon im Installationsordner bleibt dabei erhalten.

## Vorhandene Installation aktualisieren

AQB und laufende BASIC-Programme vor dem Update schließen. Die folgenden Verzeichnisse für Sicherung und Zwischenspeicher müssen neu sein. Bei einer bestehenden Installation `Work:AQB-install` durch ihren tatsächlichen übergeordneten Ordner ersetzen. Eigene Projekte separat sichern. Der Kopiervorgang ersetzt Dateien, die denselben Pfad wie Dateien im neuen Paket haben.

```text
MakeDir Work:AQB-backup Work:AQB-incoming
MakeDir Work:AQB-backup/aqb
C:Copy Work:AQB-install/aqb/#? TO Work:AQB-backup/aqb ALL CLONE
C:Copy Work:AQB-install/aqb.info TO Work:AQB-backup/aqb.info CLONE
C:LhA x Work:package.lha Work:AQB-incoming/
C:Copy Work:AQB-incoming/aqb/#? TO Work:AQB-install/aqb ALL CLONE
C:Copy Work:AQB-incoming/aqb.info TO Work:AQB-install/aqb.info CLONE
Assign AQB: Work:AQB-install/aqb
SetEnv AQB AQB:
```

Bei einer Fehlermeldung im Kopier- oder Entpackschritt anhalten und den betroffenen Pfad prüfen. Nach dem Update ein bereits vorhandenes BASIC-Projekt öffnen, kompilieren und ausführen. Sicherung und Paketmanifest aufbewahren. Anhand der Prüfsummen lässt sich der installierte Build auch bei gleicher Versionsausgabe identifizieren.

## Vorherige Installation wiederherstellen

AQB und BASIC-Programme schließen. In der Shell zu einem Verzeichnis außerhalb des AQB-Programmordners wechseln. Sicherung, Installation und Ablage für den aktualisierten Stand liegen für die folgenden `Rename`-Befehle auf demselben Volume. `Work:AQB-retired` muss neu sein.

```text
CD Work:
MakeDir Work:AQB-retired
Assign AQB:
C:Rename Work:AQB-install/aqb Work:AQB-retired/aqb
C:Rename Work:AQB-install/aqb.info Work:AQB-retired/aqb.info
C:Rename Work:AQB-backup/aqb Work:AQB-install/aqb
C:Rename Work:AQB-backup/aqb.info Work:AQB-install/aqb.info
Assign AQB: Work:AQB-install/aqb
SetEnv AQB AQB:
```

Den Programmlauf mit dem vorhandenen Projekt wiederholen. Der aktualisierte Stand bleibt in `Work:AQB-retired` erhalten. [Prüfprotokoll für Neuinstallation, Update und Wiederherstellung](stages/STAGE_5_P1.md)

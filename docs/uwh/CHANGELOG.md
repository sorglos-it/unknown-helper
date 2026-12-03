# Changelog

## Unveröffentlicht

- Vollständige Dokumentation in fünf Sprachen (`docs/uwh/<sprache>/`):
  Einrichtung, Bedienung, alle Einstellungen, Funktionsweise, jede Meldung mit
  Ursache und Abhilfe, Entwicklung. Die READMEs verweisen darauf.

## 0.3.0.0 – 2026-12-02

- Katalog: 42 neue Programme und sechs neue Kategorien (Büro,
  Laufzeitumgebungen, ArtCraft, Spiele, Geräte, Virtualisierung). Darunter
  LibreOffice, Acrobat Reader, DeepL, PhraseExpress, AusweisApp, Java JDK 25,
  .NET- und C++-Laufzeiten, IrfanView mit Plugins, Lightshot, WinRAR,
  WindowGrid, Autodesk Fusion, EasyEDA Pro, alle 16 ArtCraft-Programme
  (GridCraft, WordCraft, PdfCraft …), Steam, Epic Games, GOG Galaxy, EA app,
  Ubisoft Connect, Battle.net, Stream Deck, Razer Synapse 4, Logitech G HUB,
  VMware Workstation Pro, Gpg4win und Bitdefender.
- Neues Katalogfeld `with`: Weitere winget-Pakete kommen und gehen mit dem
  Hauptpaket (IrfanView-Plugins, ältere .NET- und C++-Laufzeiten). Beim
  Aktualisieren werden sie neu installiert, weil `winget upgrade` die
  IrfanView-Plugins nicht sieht.
- VMware Workstation Pro gibt es nicht mehr über winget. uwh installiert den
  Installer, den man selbst bei Broadcom nach „Downloads“ geladen hat, und nur
  mit gültiger Signatur.
- .NET- und C++-Laufzeiten lassen sich über uwh nicht entfernen, weil andere
  Programme sie brauchen.
- Versionsnummer mit vier Stellen: auf 0.2.1 folgt 0.3.0.0.
- README auch auf Deutsch, Französisch, Italienisch und Spanisch
  (`docs/uwh/<sprache>/README.md`).

## 0.2.1 – 2026-09-22

- Behoben: Was im Menü angehakt wurde, ging verloren – installiert wurde nur die
  Vorauswahl.
- Behoben: Mit Leerzeichen im Pfad („C:\Users\Max Mustermann“) oder von einem
  Netzlaufwerk fand der Lauf mit Administratorrechten seinen Zwischenstand nicht.
- Fehlermeldungen bleiben stehen, bis eine Taste gedrückt wird – auch beim Start
  über die Verknüpfung.
- „Später neu starten“: uwh macht nach dem nächsten Neustart von allein weiter.
- Sicherheit: Profile setzen nur noch Antworten, nach denen der Katalog fragt;
  Direkt-Downloads nur mit Prüfsumme (`sha256`).
- Profile: Umlaute und Akzente im Namen; `reboot: nein` und `unattended: "false"`
  werden richtig verstanden; Pfade wie `\\nas\…` und Werte wie `007` bleiben beim
  Speichern heil.
- Entfernen fragt mit Vorgabe „Nein“; Aktualisieren von nicht Installiertem ist
  kein Fehler mehr.
- PowerShell-Module lassen sich mit dem PowerShellGet von Windows installieren.
- Schneller: Downloads ohne Fortschrittsbalken (bis zu hundertmal), Katalog und
  Menü; kein Warten auf unerreichbare eigene Repos. Alte Protokolle werden
  aufgeräumt.
- Eine git-Arbeitskopie aktualisiert sich nicht mehr selbst.
- Einzeiler `irm … | iex`: Ein Fehler schließt das Fenster nicht mehr und
  verändert die Sitzung nicht.
- Neu: `tools/build.ps1` – alle Prüfungen und das Release-Archiv
  `dist/uwh-<version>.zip`.

## 0.2.0 – 2026-09-22

- Fünf Sprachen: Deutsch, Englisch, Französisch, Italienisch, Spanisch. uwh
  spricht wie Windows, `L` im Menü wechselt, die Wahl steht in
  `apps/cli/config/settings.yaml`. Fester Wert beim Aufruf: `-Language fr`.
- Katalog mehrsprachig: Grundtext Englisch, Übersetzung mit Kürzel
  (`descriptionDE`, `categoryFR` …). Firefox und Thunderbird kommen in der
  eingestellten Sprache, Aktualisieren und Entfernen treffen die installierte.
- Eigene Einträge mit den deutschen Kategorienamen von bisher landen weiter in
  der richtigen Kategorie.
- Einrichtung (`tools/install.ps1`) ebenfalls in fünf Sprachen. Der Einzeiler
  `irm … | iex` scheiterte am BOM der Datei – behoben.
- Energieplan wird mit 1, 2 oder 3 gewählt; alte Antworten in Profilen gelten weiter.

## 0.1.0 – 2026-09-22

- Software auswählen und in einem Rutsch installieren: winget, Windows-Funktionen,
  optionale Komponenten, PowerShell-Module, Direkt-Download, eigene Skripte.
- Alle Fragen vorab, danach läuft alles allein durch – auch über einen Neustart.
- Profile zum Wiederholen auf dem nächsten Rechner, Kennwörter werden nie gespeichert.
- Eigene Programme und eigene Repos wie bei ulh.
- Aufbau nach dem Projektstandard: Programm unter `apps/cli/`, Eigenes in
  `apps/cli/config/` und `apps/cli/data/`, Einrichtung unter `tools/`.

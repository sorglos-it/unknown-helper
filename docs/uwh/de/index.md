# uwh – Dokumentation

uwh (unknown windows helper) ist ein Menü für Windows. Die gewünschten Programme ankreuzen, am Anfang ein paar
Fragen beantworten – uwh installiert dann alles in einem Durchgang, auch über einen Neustart von Windows hinweg. Die
Auswahl lässt sich als Profil speichern und am nächsten PC wiederholen.

Diese Dokumentation beschreibt Version **0.3.0.0**.

## Inhalt

| Datei | Was drinsteht |
|---|---|
| [installation.md](installation.md) | Voraussetzungen, Einrichten, erster Start, Aktualisierungen, Entfernen |
| [usage.md](usage.md) | Das Menü und jede Taste, Fragen, der Lauf, Neustarts, Profile, Schalter beim Aufruf, die eingebauten Skripte |
| [settings.md](settings.md) | Jede Einstellung: Sprache, Profile, eigene Programme, eigene Repos, Skripte schreiben |
| [how-it-works.md](how-it-works.md) | Was innen passiert: Start, Plan, Administratorrechte, Installationswege, Neustart, Protokolle, Sicherheit |
| [troubleshooting.md](troubleshooting.md) | Häufige Probleme, jede Meldung mit Ursache und Abhilfe, Exit-Codes |
| [development.md](development.md) | Ordner, Tests, Bauen, Versionsnummern, Release, Entscheidungen und ihre Gründe |

## Auf einen Blick

| | |
|---|---|
| Läuft auf | Windows 10 und Windows 11, in Windows PowerShell 5.1 (Teil von Windows) |
| Braucht | winget, den Windows-Paket-Manager (App „App Installer“). git nur für eigene Repos von einem Server. |
| Katalog | 94 Einträge in 16 Kategorien (Version 0.3.0.0) |
| Installationswege | winget, Microsoft Store, Windows-Funktionen, optionale Windows-Komponenten, direkter Download, PowerShell-Module, Skripte |
| Sprachen der Oberfläche | Deutsch, Englisch, Französisch, Italienisch, Spanisch |
| Installiert nach | `%LOCALAPPDATA%\Programs\uwh` (mit dem Einzeiler) |
| Lizenz | MIT, siehe [LICENSE](../../../LICENSE) |
| Autor | Sorglos Thomas Weirich |

## Teststand

- **Automatische Prüfungen:** 201 Prüfungen in 7 Testdateien bestehen in Windows PowerShell 5.1 (Version 0.3.0.0).
  Sie ersetzen winget, Windows-Funktionen, Neustarts und die Frage nach Administratorrechten durch Platzhalter. Sie
  prüfen also, was uwh entscheidet – nicht, was Windows tut. Einzelheiten: [development.md](development.md#tests).
- **Online-Prüfung:** Jede Paket-ID des Katalogs wurde in winget und im Microsoft Store gefunden (Version 0.3.0.0).
- **Einrichtung:** Das Installieren aus dem Release-ZIP in einen leeren Ordner wurde ausprobiert (Version 0.3.0.0).
- **Nicht von den automatischen Prüfungen abgedeckt:** echte Installationen mit winget, die echte Frage nach
  Administratorrechten, ein echter Neustart mit automatischer Fortsetzung, eigene Repos übers Netz mit SSH oder Token.
- **Noch nicht ausprobiert:** Die 42 Programme, die in 0.3.0.0 dazukamen, wurden mit uwh noch nicht installiert oder
  entfernt.

## Begriffe in dieser Dokumentation

| Begriff | Bedeutung |
|---|---|
| Katalog | Die Liste von allem, was uwh installieren kann: die Liste von uwh plus die eigenen Einträge. |
| Eintrag | Ein Programm oder eine Einstellung im Katalog. Jeder Eintrag hat eine kurze **Kennung**, zum Beispiel `7zip`. |
| Profil | Eine gespeicherte Auswahl mit Antworten. Eine Datei in `apps\cli-uwh\data\profiles\`. |
| Lauf | Ein Durchgang durch alles, was ausgewählt wurde. |
| Administratorrechte | Rechte, Windows für alle Benutzer zu ändern. Windows fragt „Möchten Sie zulassen, dass durch diese App Änderungen an Ihrem Gerät vorgenommen werden?“. |
| winget | Der Windows-Paket-Manager. uwh installiert damit die meisten Programme. |
| Repo | Kurz für Repository: ein Ordner mit eigenen Einträgen, oft mit git geholt. |

## Siehe auch

- [README](README.md) – kurze Einstiegsseite
- [CHANGELOG](../CHANGELOG.md) – was sich in welcher Version geändert hat
- [ulh](../../ulh/README.md) – das Gegenstück für Linux

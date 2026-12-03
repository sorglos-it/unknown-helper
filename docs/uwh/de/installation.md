# Installation

## Voraussetzungen

- **Windows 10 oder Windows 11.**
- **Windows PowerShell 5.1.** Sie gehört zu Windows 10 und 11. PowerShell 7 wird nicht gebraucht: uwh startet immer
  die Windows PowerShell, die mit Windows kommt.
- **winget**, der Windows-Paket-Manager. Er kommt mit der App „App Installer“. Windows 11 hat ihn. Unter Windows 10
  „App Installer“ aus dem Microsoft Store installieren, falls er fehlt.
  Zum Prüfen in PowerShell `winget --version` eingeben – oder uwh mit `-Doctor` starten (siehe [usage.md](usage.md#systemprüfung--doctor)).
- **Internet** zum Einrichten, für Aktualisierungen und für die meisten Installationen.
- **Administratorrechte** für die meisten Programme. Windows fragt einmal pro Lauf danach.
- **git** nur, wenn eigene Repos von einem Server geholt werden sollen (siehe [settings.md](settings.md#eigene-repos)).
  Ohne git geht alles andere.

## Einrichten mit einer Zeile (empfohlen)

1. **PowerShell** öffnen: Startmenü, `PowerShell` tippen, Enter drücken. Administratorrechte sind nicht nötig.
2. Diese Zeile einfügen und Enter drücken:
   ```powershell
   irm https://raw.githubusercontent.com/sorglos-it/unknown-helper/main/tools/uwh/install.ps1 | iex
   ```
3. Der Installer
   - lädt den aktuellen Stand des Projekts als ZIP-Datei von GitHub (git ist nicht nötig),
   - entpackt ihn nach `%LOCALAPPDATA%\Programs\uwh` – zum Beispiel `C:\Users\Anna\AppData\Local\Programs\uwh`,
   - legt die Verknüpfung **uwh** auf dem Desktop an,
   - startet uwh.

Danach genügt ein Doppelklick auf **uwh** auf dem Desktop.

Der Installer spricht die Sprache von Windows, wenn sie Deutsch, Englisch, Französisch, Italienisch oder Spanisch
ist, sonst Englisch.

Gut zu wissen: Die ZIP-Datei von GitHub enthält das ganze Projekt, auch ulh, das Gegenstück für Linux (zusammen etwa
20 MB). uwh benutzt nur den Ordner `apps\cli-uwh`.

## Einrichten aus dem Release-ZIP

Für eine feste Version oder für einen PC, der beim Einrichten kein Internet hat:

1. `uwh-<version>.zip` von den [Releases](https://github.com/sorglos-it/unknown-helper/releases) herunterladen.
2. Entpacken, zum Beispiel nach `C:\Tools`.
3. Im entpackten Ordner doppelt auf `apps\cli-uwh\uwh.cmd` klicken.

So wird keine Verknüpfung angelegt. uwh läuft aus diesem Ordner und aktualisiert sich später wie jede andere
Installation selbst von GitHub, sobald es Internet hat (siehe [Aktualisierungen](#aktualisierungen)).

Mit Verknüpfung und im üblichen Ordner: den Installer aus dem entpackten ZIP starten und ihm das ZIP als Quelle geben.
In PowerShell, im entpackten Ordner:

```powershell
powershell -ExecutionPolicy Bypass -File tools\uwh\install.ps1 -Quelle C:\Downloads\uwh-0.3.0.0.zip
```

## Optionen des Installers

Diese Optionen gehen nur, wenn der Installer als Datei läuft, wie im Beispiel oben – nicht mit `irm … | iex`.

| Option | Was sie tut | Ohne Angabe |
|---|---|---|
| `-Ziel <Ordner>` | In diesen Ordner installieren. | `%LOCALAPPDATA%\Programs\uwh` |
| `-Quelle <ZIP oder Adresse>` | uwh aus dieser ZIP-Datei nehmen statt von GitHub: eine lokale Datei, ein Netzwerkpfad wie `\\server\freigabe\uwh.zip` oder eine https-Adresse. | der Zweig `main` auf GitHub |
| `-KeineVerknuepfung` | Keine Verknüpfung auf dem Desktop anlegen. | Verknüpfung wird angelegt |
| `-KeinStart` | uwh am Ende nicht starten, sondern den Startbefehl anzeigen. | uwh startet |

Beispiel für das Einrichten mehrerer PCs von einer Netzwerkfreigabe, ohne Verknüpfung und ohne Start:

```powershell
powershell -ExecutionPolicy Bypass -File \\server\freigabe\uwh-0.3.0.0\tools\uwh\install.ps1 -Quelle \\server\freigabe\uwh-0.3.0.0.zip -KeineVerknuepfung -KeinStart
```

Die Verknüpfung startet `powershell.exe -NoProfile -ExecutionPolicy Bypass -File "<Ordner>\apps\cli-uwh\uwh.ps1"` im
Ordner `apps\cli-uwh`.

### Erneut einrichten

Läuft der Installer erneut über eine vorhandene Installation (zum Beispiel zum Reparieren), ersetzt er die
Programmdateien, rührt aber nie an, was dem Benutzer gehört:

- `apps\cli-uwh\data\` – Profile, eigene Programme, Schlüssel, Protokolle
- `apps\cli-uwh\config\repo.yaml` – eigene Repos
- `apps\cli-uwh\config\settings.yaml` – die gewählte Sprache

Geht etwas schief, zeigt der Installer eine Meldung in einfachen Worten und darunter die technischen Einzelheiten. Die
Meldungen stehen in [troubleshooting.md](troubleshooting.md#meldungen-des-installers).

## Erster Start

Beim allerersten Start legt uwh die eigenen Dateien aus Vorlagen an. Vorhandene Dateien werden nie überschrieben.
Alle Pfade liegen in `apps\cli-uwh`:

| Datei | Entsteht aus | Wofür |
|---|---|---|
| `config\repo.yaml` | `config\repo.yaml.example` | eigene Repos ([settings.md](settings.md#eigene-repos)) |
| `config\settings.yaml` | `config\settings.yaml.example` | die Sprache ([settings.md](settings.md#sprache)) |
| `data\eigene\config.yaml` | `templates\eigene.yaml` | eigene Programme ([settings.md](settings.md#eigene-programme)) |
| `data\profiles\beispiel.yaml` | `templates\beispiel-profil.yaml` | ein Beispielprofil – nur, wenn der Ordner `data\profiles\` noch nicht existiert. Wird es gelöscht, kommt es nicht wieder. |

Dann sucht uwh nach Programmen, die schon installiert sind, und öffnet das Menü: [usage.md](usage.md).

## Aktualisierungen

uwh hält sich selbst aktuell. Bei jedem Start

1. liest es die Versionsnummer auf GitHub (Datei `apps/cli-uwh/VERSION` im Zweig `main`, höchstens 8 Sekunden Warten),
2. vergleicht sie mit der eigenen. Nur wenn die auf GitHub höher ist, zeigt es „Neue Version … wird geladen“, lädt das
   Projekt als ZIP-Datei und kopiert es über die Installation – wieder ohne `data\`, `config\repo.yaml` und
   `config\settings.yaml` anzurühren,
3. zeigt „Auf Version … aktualisiert.“ und startet sich mit denselben Schaltern neu.

Ohne Internet, oder wenn GitHub nicht erreichbar ist, startet uwh einfach mit der vorhandenen Version. Scheitert die
Aktualisierung unterwegs, sagt uwh das und macht mit der vorhandenen Version weiter.

Keine Prüfung auf Aktualisierungen gibt es

- mit dem Schalter `-NoUpdate`,
- wenn ein Lauf weitergeht (`-Resume`, zum Beispiel nach einem Neustart),
- mit `-Version`, `-Doctor` und `-List` – sie antworten vor der Prüfung,
- in einer git-Arbeitskopie (der Projektordner enthält `.git`) – dort aktualisiert git,
- wenn nur der Ordner `apps\cli-uwh` woandershin kopiert wurde, ohne den Projektordner drumherum – uwh wüsste dann
  nicht, wohin mit den neuen Dateien.

Dateien, die eine neue Version nicht mehr enthält, löscht die Aktualisierung nicht.

Welche Version ist installiert? Oben rechts im Kopf des Menüs, oder:

```powershell
.\uwh.cmd -Version
```

## uwh entfernen

Ein Deinstallationsprogramm gibt es nicht. So wird uwh entfernt:

1. uwh schließen.
2. Profile behalten? Vorher `apps\cli-uwh\data\profiles\` woandershin kopieren.
3. Den Ordner `%LOCALAPPDATA%\Programs\uwh` löschen – oder den Ordner, in den uwh entpackt wurde.
4. Die Verknüpfung **uwh** auf dem Desktop löschen.
5. Nur wenn ein Lauf durch einen Neustart unterbrochen wurde und nie fertig wurde: die Aufgabenplanung öffnen und die
   Aufgaben löschen, deren Name mit `uwh-weiter-` beginnt.

Programme, die uwh installiert hat, bleiben installiert. Zum Entfernen vor dem Löschen von uwh dessen Modus
**Entfernen** benutzen, oder Windows-Einstellungen → Apps.

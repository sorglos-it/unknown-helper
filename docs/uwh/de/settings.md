# Einstellungen

Alle Pfade in dieser Datei liegen in `apps\cli-uwh`. Die eigenen Einstellungen stehen in `config\` und `data\`. Eine
Aktualisierung von uwh rührt sie nie an.

| Datei | Was drinsteht |
|---|---|
| `config\settings.yaml` | die [Sprache](#sprache) |
| `data\profiles\<Name>.yaml` | [Profile](#profile) |
| `data\eigene\config.yaml` | [eigene Programme](#eigene-programme) |
| `config\repo.yaml` | [eigene Repos](#eigene-repos) |
| `data\keys\` | SSH-Schlüssel für eigene Repos |

Die ersten drei Dateien legt uwh beim ersten Start aus Vorlagen an ([installation.md](installation.md#erster-start)).

## Die Dateien bearbeiten

Die Dateien sind einfacher Text in einer einfachen Form von YAML. Der Editor (Notepad) genügt. Als UTF-8 speichern.
Die Regeln:

- Eine Einstellung pro Zeile: `name: wert` – mit einem Leerzeichen nach dem Doppelpunkt.
- Mit **Leerzeichen** einrücken, nie mit der Tabulatortaste. Ein Tabulator ergibt „Zeile … enthält einen Tabulator.
  YAML erlaubt nur Leerzeichen.“
- Zeilen, die zu einer Einstellung gehören, sind weiter eingerückt als die Einstellung.
- Listen: jedes Element in einer eigenen Zeile, beginnend mit `- `. Kurze Listen passen auch in eine Zeile:
  `[install, update]`.
- `#` beginnt einen Kommentar – am Zeilenanfang oder nach einem Leerzeichen.
- Einen Text in Anführungszeichen setzen, wenn er `: ` oder ` #` enthält oder mit `[`, `"` oder `'` beginnt:
  `question: "Plan: 1 = Ausbalanciert"`. In doppelten Anführungszeichen ist `\"` ein Anführungszeichen und `\\` ein
  Backslash; in einfachen Anführungszeichen ist `''` ein einfaches Anführungszeichen.
- `true` und `false` sind ja und nein. Zahlen sind Zahlen. Nichts, `~` oder `null` heißt „leer“.
- Nicht verstanden werden: Text über mehrere Zeilen (`|`, `>`), `{key: value}` in einer Zeile, Anker (`&`, `*`).

Nach einer Änderung die Dateien prüfen mit:

```powershell
.\uwh.cmd -Doctor
```

Fehler stehen unter „Fehlerhafte Einträge“ (siehe [troubleshooting.md](troubleshooting.md#meldungen-zu-katalogdateien)).

## Sprache

Datei `config\settings.yaml`:

```yaml
language: fr
```

| Einstellung | Bedeutung | Ohne Angabe | Erlaubte Werte |
|---|---|---|---|
| `language` | Sprache von uwh | leer = wie Windows | `de`, `en`, `fr`, `it`, `es` |

So wählt uwh die Sprache, der erste Treffer gilt:

1. `-Language` beim Aufruf (nur für diesen Start),
2. `language` in `config\settings.yaml`,
3. die Anzeigesprache von Windows,
4. Englisch, wenn die Sprache von Windows keine der fünf ist.

Die Taste `L` im Menü schreibt die neue Sprache in diese Datei. Nur die Zeile `language:` ändert sich; Kommentare und
andere Zeilen bleiben, wie sie sind. Ein falscher Wert in der Datei zählt wie ein leerer.

Die Sprache entscheidet außerdem,

- in welcher Sprache Programme installiert werden, die es in mehreren Sprachen gibt (zum Beispiel Firefox und
  Thunderbird),
- welche Sprache die Skripte von uwh sprechen (sie bekommen sie als `UWH_LANG`),
- die Kommentare oben in einem gespeicherten Profil.

Ein Lauf, der nach einem Neustart weitergeht, behält die Sprache, mit der er begann.

Fehlt ein Text in einer Sprache, nimmt uwh den englischen.

## Profile

Ein Profil ist eine Datei `data\profiles\<Name>.yaml`. Der Dateiname ist der Profilname: `Office.yaml` wird mit
`-Profile Office` gestartet. Profilnamen: Buchstaben (auch mit Akzenten), Ziffern, Leerzeichen, `-` und `_`, höchstens
64 Zeichen, am Anfang ein Buchstabe oder eine Ziffer; nicht CON, PRN, AUX, NUL, COM0–COM9, LPT0–LPT9.

Beispiel – das Profil `beispiel`, das uwh beim ersten Start anlegt:

```yaml
name: beispiel
description: Kleine Grundausstattung

select:
  - 7zip
  - firefox
  - notepadpp
  - vlc
  - key: explorer
    action: install
    answers:
      ENDUNGEN: ja
      VERSTECKT: nein

options:
  unattended: false
  continue_on_error: true
  reboot: ask
```

| Einstellung | Bedeutung | Ohne Angabe | Erlaubte Werte |
|---|---|---|---|
| `name` | Name des Profils | – | Text. Nur für den Leser: uwh richtet sich nach dem Dateinamen. |
| `description` | wofür das Profil ist | – | Text. Nur für den Leser: uwh zeigt ihn nicht an. |
| `extends` | erst alles aus diesem anderen Profil nehmen, dann dieses dazu | – | der Name eines anderen Profils |
| `select` | die Einträge, in der Reihenfolge, in der sie laufen sollen | – | Liste, siehe unten |
| `options` → `unattended` | ohne jede Frage laufen | `false` | ja oder nein |
| `options` → `continue_on_error` | nach einem fehlgeschlagenen Schritt weitermachen | `true` | ja oder nein. `false` hält den Lauf beim ersten Fehler an. |
| `options` → `reboot` | was passiert, wenn Windows neu starten muss | `ask` | `never`, `ask`, `auto` |

### select

Jedes Element von `select` ist entweder nur eine Kennung oder ein Block mit mehr:

```yaml
select:
  - vlc
  - key: explorer
    action: install
    answers:
      ENDUNGEN: ja
```

| Einstellung | Bedeutung | Ohne Angabe | Erlaubte Werte |
|---|---|---|---|
| `key` | welcher Eintrag | – (Pflicht) | eine Kennung aus `.\uwh.cmd -List` |
| `action` | was zu tun ist | `install` | `install`, `update`, `uninstall` |
| `answers` | Antworten auf die Fragen dieses Eintrags | – | `VARIABLE: Antwort`, eine pro Zeile |

- Die Namen der Variablen stehen im Katalog (`variable:`, siehe [Abfragen](#abfragen)). Für die eingebauten Skripte
  stehen sie unten.
- Antworten auf Fragen, die der Eintrag nicht stellt, werden nicht beachtet.
- Kommt dieselbe Kennung zweimal vor (auch über `extends`), zählt die spätere `action`, und die Antworten werden
  zusammengeführt.
- Unbekannte Kennungen werden mit einer Warnung übersprungen („Unbekannter Eintrag '…' wird übersprungen.“), ebenso
  Aktionen, die der Eintrag nicht hat („'…' kennt die Aktion '…' nicht.“).

Variablen der eingebauten Skripte:

| Eintrag | Variable | Frage | Antwort |
|---|---|---|---|
| `explorer` | `ENDUNGEN` | Dateiendungen immer anzeigen? | ja oder nein |
| `explorer` | `VERSTECKT` | Versteckte Dateien anzeigen? | ja oder nein |
| `energie` | `PLAN` | Plan: 1 = Ausbalanciert, 2 = Höchstleistung, 3 = Energiesparmodus | `1`, `2` oder `3` |
| `energie` | `BILDSCHIRM` | Bildschirm aus nach wie vielen Minuten? (0 = nie) | eine Zahl |
| `windowgrid` | `AUTOSTART` | WindowGrid mit Windows starten? | ja oder nein |

### Ja und Nein

Überall, wo ja oder nein gemeint ist (`unattended`, `continue_on_error`, Antworten auf Ja/Nein-Fragen), versteht uwh:

- ja: `true`, `1`, `y`, `yes`, `j`, `ja`, `o`, `oui`, `s`, `si`, `sí`, `sì`
- nein: `false`, `0`, `n`, `no`, `nein`, `non`

Gespeicherte Profile nehmen für Antworten immer `ja` und `nein` – so bekommen Skripte sie, egal in welcher Sprache.
Etwas anderes zählt in `unattended` als nein, in `continue_on_error` als ja.

### reboot

| Wert | Was passiert, wenn ein Schritt einen Neustart braucht |
|---|---|
| `never` (auch `0` und jedes „nein“) | uwh warnt „Neustart nötig - wird übersprungen. Bitte später selbst neu starten.“ und macht weiter. |
| `ask` (auch jeder andere Wert) | uwh fragt. In einem unbeaufsichtigten Lauf kann niemand antworten, deshalb startet uwh ohne Rückfrage neu. |
| `auto` (auch `1` und jedes „ja“) | uwh startet ohne Rückfrage neu. |

Ein Tippfehler führt nie zu `auto`.

### extends

```yaml
name: Office-Buchhaltung
extends: Office
select:
  - key: firefox
    action: uninstall
```

uwh lädt zuerst `Office` und nimmt dann dieses Profil dazu: Seine Einträge kommen nach denen von `Office`; bei
derselben Kennung gewinnt dieses Profil. Auch die Optionen kommen zuerst aus `Office` und lassen sich hier
überschreiben. Ein Profil darf eines erweitern, das wieder ein anderes erweitert, bis zu fünf Ebenen tief. Ein Profil
darf nicht auf sich selbst zurückführen („Profil '…' verweist im Kreis auf sich selbst.“).

### Was uwh beim Speichern eines Profils schreibt

Wird ein Profil im Menü gespeichert, schreibt uwh

- Kommentare oben, in der Sprache von uwh:
  ```yaml
  # uwh-Profil 'Office'
  # Erstellt am 2026-12-02 14:03
  #
  # Abspielen:  uwh.cmd -Profile Office
  # Kennwörter werden bewusst nicht gespeichert.
  ```
- `name`, `select` und `options` mit `unattended: false`, `continue_on_error: true`, `reboot: ask`,
- jeden Eintrag als einfache Kennung, oder als Block mit `key`, `action` und `answers`, wenn er Antworten oder eine
  andere Aktion hat.

Nie gespeichert werden:

- Antworten auf Fragen der Art `secret`,
- Antworten, deren Variablenname `pass`, `pwd`, `kennwort`, `secret`, `token`, `credential`, `geheim` oder
  `schluessel` enthält oder auf `key` oder `pin` endet – falls ein Katalogeintrag `type: secret` vergessen hat.

## Eigene Programme

Datei `data\eigene\config.yaml`. Sie hat dieselbe Form wie der Katalog von uwh (`assets\catalog.yaml`). Beispiel:

```yaml
scripts:
  treesize:
    name: TreeSize Free
    description: Shows what fills the disk
    descriptionDE: Zeigt, was den Speicher belegt
    category: Essentials
    provider: winget
    id: JAMSoftware.TreeSize.Free
```

- Alles unter `scripts:` ist ein Eintrag pro Kennung. Hier ist die Kennung `treesize`: Buchstaben, Ziffern,
  Leerzeichen, `-` und `_`, höchstens 64 Zeichen, am Anfang ein Buchstabe oder eine Ziffer. Profile benutzen die
  Kennung.
- **Dieselbe Kennung wie ein Eintrag von uwh:** Der eigene Eintrag ersetzt den von uwh.
- `category` ist hier freiwillig. Ohne landet der Eintrag in einer Kategorie mit dem Namen des Repos – für diese Datei
  „Eigene Programme“ (auf Englisch „My programs“, siehe `config\repo.yaml`). Die Kategorienamen von uwh gehen in jeder
  Sprache: `Essentials` ist dasselbe wie `Grundausstattung`. Ein neuer Name ergibt eine neue Kategorie am Ende der
  Liste.
- Eigene Skripte kommen nach `data\eigene\scripts\` (siehe [Ein Skript schreiben](#ein-skript-schreiben)).
- Prüfen mit `.\uwh.cmd -Doctor`. Ein fehlerhafter Eintrag fehlt dann; alle anderen gehen weiterhin.

Eine winget-Paket-ID finden: in PowerShell `winget search treesize` eingeben und den Wert in der Spalte „ID“ nehmen.

Technisch ist `data\eigene\` ein eigenes Repo ohne Adresse (siehe [Eigene Repos](#eigene-repos)). Wird es aus
`config\repo.yaml` entfernt, wird die Datei nicht mehr gelesen.

### Felder eines Eintrags

| Feld | Bedeutung | Ohne Angabe | Erlaubte Werte |
|---|---|---|---|
| `provider` | wie installiert wird ([Einzelheiten](how-it-works.md#installationswege)) | – (Pflicht) | `winget`, `msstore`, `feature`, `capability`, `url`, `psmodule`, `script` |
| `id` | Paket-ID (winget, msstore), Name der Windows-Funktion (feature), der Komponente (capability) oder des Moduls (psmodule) | – (Pflicht bei diesen fünf) | Buchstaben, Ziffern und `.` `_` `~` `+` `-`, am Anfang ein Buchstabe oder eine Ziffer |
| `name` | Name im Menü | die Kennung | Text. 24 Zeichen passen in ein volles Fenster. |
| `description` | kurze Beschreibung im Menü | leer | Text. 31 Zeichen passen in ein volles Fenster. |
| `category` | Kategorie | im Katalog von uwh: Pflicht; in eigenen Dateien: der Name des Repos | Text |
| `scope` | für alle Benutzer oder nur für den angemeldeten Benutzer | `machine` | `machine`, `user` |
| `admin` | braucht Administratorrechte | `feature`, `capability`, `url`: ja; `winget`, `msstore`, `psmodule`: ja mit `scope: machine`, nein mit `scope: user`; `script`: nein | `true`, `false` |
| `reboot` | in der Zusammenfassung ankündigen, dass ein Neustart nötig sein kann | – | `required` |
| `recommended` | im Menü ankreuzen, wenn nicht installiert | `false` | `true`, `false` |
| `note` | Hinweis, der vor dem Schritt in Grau erscheint | – | Text |
| `with` | weitere Pakete, die zusammen mit `id` installiert, aktualisiert und entfernt werden | – | Liste von Paket-IDs; nur mit `winget` und `msstore` |
| `url` | Download-Adresse | – (Pflicht bei `url`) | eine `https://`-Adresse |
| `sha256` | Prüfsumme des Downloads | – (Pflicht bei `url`) | 64 Zeichen 0–9 und A–F |
| `args` | Schalter, mit denen das heruntergeladene Setup ohne Fenster läuft | `/S` bei einer .exe, `/qn /norestart` bei einer .msi | Text |
| `file` | Dateiname des Skripts | – (Pflicht bei `script`) | `name.ps1`, ohne Ordner |
| `actions` | welche Aktionen der Eintrag anbietet, bei Bedarf mit Fragen | alle Aktionen des Providers | siehe [Aktionen](#aktionen) |

`reboot: required` ändert nur die Zusammenfassung. Ob Windows wirklich neu startet, hängt davon ab, was der Schritt
meldet ([usage.md](usage.md#neustart)).

### Übersetzungen

Texte ohne Sprachkennzeichen gelten für jede Sprache, die keinen eigenen Text hat. Eine Übersetzung bekommt den
Sprachcode in Großbuchstaben am Ende des Feldnamens:

```yaml
    description: Text editor
    descriptionDE: Texteditor
    descriptionFR: Éditeur de texte
```

Das geht bei `name`, `description`, `category`, `note`, `id` sowie bei `description` und `question` in Aktionen.
Codes: `DE`, `EN`, `FR`, `IT`, `ES`.

Eine eigene `id` pro Sprache braucht es nur, wo der Hersteller ein Paket pro Sprache anbietet, wie Mozilla:
`id: Mozilla.Firefox`, `idDE: Mozilla.Firefox.de`. Installieren nimmt das Paket der aktuellen Sprache; Aktualisieren
und Entfernen finden das installierte, egal in welcher Sprache.

### Aktionen

Welche Aktionen ein Provider von sich aus anbietet:

| Provider | Installieren | Aktualisieren | Entfernen |
|---|---|---|---|
| `winget`, `msstore`, `psmodule` | ja | ja | ja |
| `feature`, `capability` | ja | – | ja |
| `url` | ja | – | – |
| `script` | ja | – | – |

Die internen Namen sind `install`, `update` und `uninstall`. Mit `actions` bietet ein Eintrag nur die aufgeführten
Aktionen an:

```yaml
    actions: [install, update]
```

Ein Skript kann alle drei anbieten; uwh gibt den Namen der Aktion an das Skript weiter. Die `description` einer Aktion
wird gelesen, aber derzeit nirgends angezeigt.

### Abfragen

Fragen gehören zu einer Aktion:

```yaml
    actions:
      - name: install
        prompts:
          - question: What should the folder be called?
            variable: ORDNER
            type: text
            default: C:\Daten
      - name: uninstall
```

| Feld | Bedeutung | Ohne Angabe | Erlaubte Werte |
|---|---|---|---|
| `question` | die Frage; übersetzbar (`questionDE` …) | – | Text |
| `variable` | Name, unter dem das Skript die Antwort bekommt | – (Pflicht) | Buchstaben, Ziffern und `_`, nicht mit einer Ziffer am Anfang |
| `type` | Art der Frage ([usage.md](usage.md#fragen)) | `text` | `text`, `yesno`, `secret` |
| `default` | Vorschlag | – | Text; bei `yesno` ja oder nein |

Nur Skripte bekommen die Antworten. Fragen in Einträgen anderer Provider werden gestellt, wirken aber nicht.

### Ein Skript schreiben

Die Vorlage ist `templates\script-template.ps1`. Das eigene Skript nach `data\eigene\scripts\` legen (oder neben die
`config.yaml` des eigenen Repos) und einen Eintrag mit `provider: script` und `file: name.ps1` anlegen.

So ruft uwh es auf:

```text
powershell.exe -NoProfile -ExecutionPolicy Bypass -File <Skript> -Action install
```

- `-Action` ist `install`, `update` oder `uninstall`.
- Es läuft in einem eigenen Prozess – mit Administratorrechten, wenn der Lauf sie hat.
- Antworten kommen als Umgebungsvariablen an: `$env:ORDNER`. Antworten auf Ja/Nein-Fragen sind immer `ja` oder
  `nein`.
- `$env:UWH_LANG` enthält die Sprache von uwh: `de`, `en`, `fr`, `it` oder `es`.
- Das Skript bekommt nur die Variablen, nach denen sein Eintrag in dieser Aktion fragt – nichts, was ein Profil
  zusätzlich mitbringt.
- Exit-Code `0`: erledigt. `3010`: erledigt, Windows muss neu starten – uwh startet neu und macht weiter. Alles andere:
  fehlgeschlagen.
- Alles, was das Skript ausgibt, erscheint nach seinem Ende in Grau.
- Bei einem Fehler zeigt uwh die erste aussagekräftige Zeile der Fehlerausgabe (höchstens 90 Zeichen) und den Code.
  Eine Meldung, die mit `throw` geschrieben wurde, erscheint ohne Funktionsnamen davor; mit `Write-Error` in einer
  Funktion steht der Funktionsname vorn („Invoke-Install : …“).
- Im Skript nichts fragen: Seine Ausgabe erscheint erst am Ende, niemand würde die Frage sehen. Fragen gehören in den
  Katalog – dann stellt uwh sie vorab und kann sie in Profilen speichern.

## Eigene Repos

Für mehrere PCs oder ein Team: ein Ordner mit einer eigenen `config.yaml` (dieselbe Form wie der Katalog) und einem
Ordner `scripts\`, mit git geholt oder von Hand gefüllt. Jedes Repo ist ein Ordner unter `data\`. Seine Einträge
erscheinen im Menü wie die von uwh.

Datei `config\repo.yaml`:

```yaml
repositories:

  eigene:
    name: My programs
    nameDE: Eigene Programme
    url: ""
    path: eigene
    enabled:

  firma:
    name: Firma
    url: git@github.com:meine-firma/uwh-firma.git
    path: firma
    auth_method: ssh
    ssh_key: id_ed25519
    enabled:
    auto_update:

update_settings:
  auto_update_on_start:
  retry_on_failure: 3
  retry_delay_seconds: 5
```

### Einstellungen eines Repos

| Einstellung | Bedeutung | Ohne Angabe | Erlaubte Werte |
|---|---|---|---|
| Kennung (hier `firma`) | Kennung des Repos | – | Buchstaben, Ziffern, Leerzeichen, `-`, `_`, höchstens 64 Zeichen |
| `name` | Name; zugleich die Kategorie für seine Einträge ohne eigene. Übersetzbar (`nameDE` …). | die Kennung | Text |
| `url` | wo git das Repo holt | leer: ein lokaler Ordner, selbst gefüllt | `https://…`, `ssh://…`, `git@host:…`, `file:///…` – nie `http://` |
| `path` | Ordnername unter `data\` | die Kennung | ein einfacher Ordnername, nicht `profiles`, `keys`, `state` oder `logs` |
| `enabled` | seine Einträge zeigen; fehlt der Ordner und ist `url` gesetzt, ihn holen | aus | Schalter |
| `auto_update` | bei jedem Start mit git aktualisieren | aus | Schalter |
| `auth_method` | wie angemeldet wird | `none` | `none`, `ssh`, `https_token`, `https_basic` |
| `ssh_key` | Schlüsseldatei für `ssh` | die üblichen SSH-Schlüssel | ein Dateiname, gesucht in `data\keys\` und dann in `%USERPROFILE%\.ssh\`; oder ein voller Pfad |
| `token` | Zugangstoken für `https_token` | – | `${NAME}` schreiben, siehe unten |
| `username`, `password` | für `https_basic` | – | `${NAME}` schreiben, siehe unten |

**Schalter** wirken, indem sie dastehen: `enabled:` ohne Wert ist an. `false`, `no`, `nein`, `0`, `off` oder `aus`
schalten ihn aus. Fehlt er, ist er aus.

### update_settings

| Einstellung | Bedeutung | Ohne Angabe | Erlaubte Werte |
|---|---|---|---|
| `auto_update_on_start` | Repos bei jedem Start holen und aktualisieren | an (auch wenn sie fehlt) | Schalter |
| `retry_on_failure` | Versuche beim ersten Holen | `3` | `1` bis `10` |
| `retry_delay_seconds` | Pause zwischen den Versuchen | `5` | `0` bis `60` |

Werte außerhalb des Bereichs zählen wie die Vorgabe. Das Aktualisieren eines Repos, das schon da ist, wird einmal
versucht; scheitert es, macht uwh mit der vorhandenen Kopie weiter.

### Wann Repos geholt werden

Bei jedem normalen Start – nicht mit `-NoUpdate`, `-Resume`, `-Doctor`, `-List` oder `-Version`:

| Lage | Was uwh tut |
|---|---|
| Ordner da, er ist eine git-Kopie, `auto_update` an, `url` gesetzt | `git pull` (nur Vorspulen) |
| Ordner da, sonst | nichts |
| Ordner fehlt, `enabled` an, `url` gesetzt | `git clone` |
| Ordner fehlt, sonst | nichts |

Ohne git gehen lokale Repos weiterhin. Repos mit Adresse werden dann nicht geholt, und uwh warnt einmal.

### Kennwörter und Tokens

Nie ein Token oder ein Kennwort in `repo.yaml` schreiben. Stattdessen `${NAME}` schreiben und eine Umgebungsvariable
`NAME` setzen:

```yaml
    auth_method: https_token
    token: ${UWH_TOKEN}
```

uwh ersetzt `${NAME}` durch den Wert der Umgebungsvariablen, wenn es git aufruft. Das geht bei `token`, `username`,
`password` und `ssh_key`.

- `https_token`: Das Token geht als Benutzername an den Server, mit leerem Kennwort (so nimmt GitHub Tokens an).
- `https_basic`: Benutzername und Kennwort.
- uwh gibt sie über die Umgebung an git, nicht in der Adresse. So landen sie weder in `.git\config` des geholten Repos
  noch in der Liste der laufenden Prozesse. Dafür braucht es git 2.31 oder neuer.
- `ssh`: git wartet nie auf eine Eingabe. Der Schlüssel eines Servers, der noch nie angesprochen wurde, wird beim
  ersten Kontakt automatisch angenommen.

SSH-Schlüssel gehören nach `data\keys\`.

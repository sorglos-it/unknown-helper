# Entwicklung

## Ordner

uwh teilt das Repository `unknown-helper` mit ulh, seinem Gegenstück für Linux. Die Teile von uwh:

```text
unknown-helper\
├── apps\cli-uwh\        das Programm (Aufbau: how-it-works.md)
│   └── tests\           automatische Prüfungen
├── tools\uwh\
│   ├── install.ps1      der Installer (auch der Einzeiler irm … | iex)
│   └── build.ps1        Prüfungen und Release-Archiv
├── docs\uwh\            README in fünf Sprachen, CHANGELOG, diese Dokumentation
└── dist\                gebaute Archive – nicht in git
```

Nicht in git (siehe `.gitignore`): `apps\cli-uwh\data\` und alles in `apps\cli-uwh\config\` außer den
`*.example`-Dateien. Sie gehören dem Benutzer.

## Voraussetzungen

- Windows mit Windows PowerShell 5.1. uwh muss in 5.1 laufen – die Prüfungen laufen auch dort.
- git.
- 7-Zip in `C:\Program Files\7-Zip` für das kleinste Archiv. Ohne 7-Zip nimmt `build.ps1` `Compress-Archive`.
- Internet nur für die Online-Prüfung.

## Tests

Jede Testdatei läuft für sich, aus dem Ordner `apps\cli-uwh`:

```powershell
powershell -ExecutionPolicy Bypass -File tests\ablauf.tests.ps1
```

Jede Datei endet mit „… bestanden, … fehlgeschlagen“ und dem Exit-Code 0 oder 1.

| Datei | Was sie prüft | Prüfungen in 0.3.0.0 |
|---|---|---|
| `ablauf.tests.ps1` | den ganzen Ablauf: Katalog, Plan, Fragen, Lauf, Abschlussbericht, Profile, Menütasten, Versionsvergleich, die Regeln für Katalogtexte. Der Installationsweg ist durch einen Platzhalter ersetzt. | 71 |
| `eigene.tests.ps1` | eigene Programme und eigene Repos: `repo.yaml`, Schalter, Holen und Aktualisieren mit echtem git gegen ein lokales Repo (`file:///`), Schutz der Zugangsdaten. Ohne git werden die git-Teile übersprungen. | 26 |
| `einrichtung.tests.ps1` | Installer und Selbstaktualisierung: Ein Archiv, das wie das von GitHub aussieht, wird gebaut und lokal bereitgestellt. Nichts wird heruntergeladen, installiert oder verknüpft. | 20 |
| `fortsetzen.tests.ps1` | Zwischenstand, Verschlüsselung, Administratorfenster und Fortsetzung nach einem Neustart. Der Neustart ist durch einen Platzhalter ersetzt. | 22 |
| `provider.tests.ps1` | Windows-Funktionen, Windows-Komponenten und PowerShell-Module, mit Platzhaltern statt der Windows-Befehle. | 27 |
| `sprache.tests.ps1` | die fünf Sprachen: überall dieselben Schlüssel und Platzhalter, Texte passen in den Rahmen, Katalog übersetzt, Spracherkennung, Speichern und Weitergeben. | 20 |
| `yaml.tests.ps1` | Lesen und Schreiben der YAML-Teilmenge. | 15 |
| `online.tests.ps1` | braucht Internet, dauert ein bis zwei Minuten: Gibt es jede Paket-ID des Katalogs, und hat jeder direkte Download noch seine Prüfsumme? | – |

`online.tests.ps1` jedes Mal ausführen, wenn etwas zum Katalog dazukommt. Paket-IDs ändern sich; beim ersten Aufbau
des Katalogs waren 5 von 46 falsch.

**git-Hooks:** Legt das eigene git Hooks in neue Repositories an (ein Vorlagenordner, `init.templateDir`), kann
`eigene.tests.ps1` scheitern, weil seine Test-Repos diese Hooks auch bekommen. Dann mit einem leeren Vorlagenordner
ausführen:

```powershell
$env:GIT_TEMPLATE_DIR = 'C:\Temp\empty-git-template'
```

(der Ordner muss existieren und leer sein).

## Bauen

```powershell
powershell -ExecutionPolicy Bypass -File tools\uwh\build.ps1
```

1. Führt jede Testdatei außer der Online-Prüfung in Windows PowerShell 5.1 aus und zeigt eine Zeile pro Datei.
   Scheitert eine, zeigt es die gescheiterten Prüfungen und hört auf: kein Archiv.
2. Warnt, wenn es Änderungen gibt, die nicht committet sind – das Archiv enthält nur den letzten Commit.
3. Nimmt den letzten Commit mit `git archive`, aber nur die Teile von uwh: `apps/cli-uwh`, `tools/uwh`, `docs/uwh`,
   `README.md`, `CHANGELOG.md`, `LICENSE`. (Mit ulh und seinen yq-Programmen wäre das Archiv 20,7 MB statt etwa
   160 KB groß.)
4. Prüft, dass `VERSION` im Commit die Version ist, die gebaut wird.
5. Packt `dist\uwh-<version>.zip` mit einem Ordner `uwh-<version>\` ganz oben, wie die Archive von GitHub – mit 7-Zip
   in der höchsten Stufe, als normales ZIP, das jedes Windows öffnen kann.

Das Archiv taugt auch als Quelle für den Installer: `.\tools\uwh\install.ps1 -Quelle dist\uwh-<version>.zip`.

## Versionsnummern

- Vier Zahlen: `0.3.0.0`. Die Datei `apps\cli-uwh\VERSION` enthält sie, ohne Zeilenumbruch am Ende (LF).
- Der Kopf des Menüs und `-Version` zeigen sie.
- Die Selbstaktualisierung vergleicht sie als Versionsnummer: Jedes installierte uwh aktualisiert sich, sobald
  `VERSION` im Zweig `main` höher ist. **`VERSION` auf `main` zu erhöhen ist das Release für alle.**
- Zurück: Ein Downgrade gibt es nicht. Die Änderung rückgängig machen und eine höhere Nummer veröffentlichen (zum
  Beispiel `0.3.0.1`).
- Tags: `uwh-v<version>`, zum Beispiel `uwh-v0.3.0.0` – das Repository enthält mehr als ein Programm.

## Release

1. `apps\cli-uwh\VERSION` erhöhen.
2. Die Änderungen in `docs\uwh\CHANGELOG.md` eintragen (auf Deutsch).
3. Die englische Dokumentation gegen den Code prüfen, dann die deutsche, französische, italienische und spanische
   Fassung vollständig neu aus der englischen erzeugen – nicht stückweise von Hand. Dasselbe gilt für die README
   (`docs\uwh\README.md` und `docs\uwh\<Sprache>\README.md`).
4. `tools\uwh\build.ps1` und `tests\online.tests.ps1` ausführen.
5. Nach `main` mergen.
6. `uwh-v<version>` taggen und ein GitHub-Release mit `dist\uwh-<version>.zip` als Anhang anlegen.

## Texte und Übersetzungen

- Alle Texte von uwh stehen in `apps\cli-uwh\lang\<Code>.yaml`, eine Datei pro Sprache, mit denselben Schlüsseln.
  Englisch ist der Ersatz für fehlende Texte.
- Platzhalter `{0}`, `{1}` … müssen in jeder Übersetzung vorkommen. Werte immer in doppelten Anführungszeichen.
- Plaketten (OK, INFO …) haben höchstens 6 Zeichen, Bezeichnungen der Systemprüfung höchstens 17.
- Texte des Katalogs stehen in den Einträgen selbst (`descriptionDE` …, siehe
  [settings.md](settings.md#übersetzungen)). `sprache.tests.ps1` prüft, dass jeder Eintrag übersetzt ist und passt.
- Der Installer hat seine Texte in `install.ps1`. Er muss reines ASCII ohne BOM bleiben, weil `irm … | iex` an einem
  BOM scheitert und Windows PowerShell 5.1 eine Datei ohne BOM als ANSI lesen würde. Deshalb stehen Buchstaben wie ü
  als `\u00fc` darin.
- Die eingebauten Skripte tragen ihre Texte für alle fünf Sprachen selbst und wählen sie über `UWH_LANG`.

## Katalogregeln

- `name` höchstens 24 Zeichen, `description` höchstens 31 – in jeder Sprache (prüft `ablauf.tests.ps1`).
- Kategorienamen höchstens 40 Zeichen (prüft `sprache.tests.ps1`).
- Jede `category` muss in der Liste `categories:` oben stehen.
- Kein direkter Download ohne `sha256`.
- Nach Änderungen: `.\uwh.cmd -Doctor`, `tests\sprache.tests.ps1`, `tests\online.tests.ps1`.

## Code-Konventionen

- Windows PowerShell 5.1, `Set-StrictMode -Version 2.0`, `$ErrorActionPreference = 'Stop'`.
- Funktionsnamen `Verb-Uwh…`; innerhalb der Funktionen sind Namen und Kommentare deutsch.
- Kommentare erklären das Warum, nicht das Was.
- Zeilenenden: CRLF für `.ps1`, `.cmd` sowie die YAML- und Markdown-Dateien von uwh; LF für `VERSION` (siehe
  `.gitattributes`).

## Entscheidungen und ihre Gründe

| Entscheidung | Grund |
|---|---|
| Eigene Dateien in `config\` und `data\` neben dem Programm, nicht in AppData | uwh bleibt tragbar: Ordner kopieren, und alles geht mit. Die Aktualisierung lässt beide in Ruhe. |
| Selbstaktualisierung mit einem ZIP, ohne git | git fehlt unter Windows oft. |
| Keine Selbstaktualisierung in einer git-Arbeitskopie | Das Überkopieren würde nicht committete Änderungen überschreiben. |
| Keine Selbstaktualisierung, wenn `apps\cli-uwh` nicht in seinem Projektordner liegt | Sonst würde das ganze Projekt in einen fremden Ordner kopiert. |
| Eigener YAML-Leser für eine kleine Teilmenge | Kein zusätzliches Modul, nichts herunterzuladen. |
| Alle Fragen vor dem ersten Schritt | Danach braucht der Lauf niemanden – auch über einen Neustart hinweg. |
| Antworten im Zwischenstand mit DPAPI verschlüsselt | Ein unterbrochener Lauf hinterlässt kein lesbares Kennwort auf der Platte. |
| Skripte in einem eigenen Prozess, nur mit den abgefragten Variablen | Ein Skript kann uwh nicht kaputtmachen, und ein Profil von anderswo kann für ein Skript mit Administratorrechten nicht `PATH` oder Ähnliches setzen. |
| Direkte Downloads nur mit Prüfsumme | Sonst liefe, was immer der Server liefert, mit Administratorrechten. |
| winget-Codes: nur 0, 3010 und 1641 werden ausgewertet; sonst fragt uwh, was installiert ist | winget-Codes ändern sich zwischen Versionen und bedeuten je Befehl etwas anderes. |
| Zweiter Versuch ohne `--scope machine` | Manche Pakete gibt es nur für den angemeldeten Benutzer. |
| `with`-Pakete werden beim Aktualisieren erneut installiert | `winget upgrade` sieht die Plugins von IrfanView nicht, weil sie nicht unter „Installierte Apps“ stehen. |
| Kein Entfernen für .NET- und C++-Laufzeiten | Das Entfernen würde Programme kaputtmachen, die sie brauchen. |
| Entfernen fragt mit „Nein“ als Vorgabe | Ein versehentliches Enter darf nichts deinstallieren. |
| Neustart nur bei einem klaren „ja“ oder `auto` | Ein Tippfehler in einem Profil darf nie einen PC ohne Rückfrage neu starten. |
| Eigene Repos nur unter `data\` (ulh erlaubt jeden Pfad) | So liegen sie genau dort, wo die Aktualisierung nie schreibt. |
| Schalter durch Dastehen (`enabled:`), wie bei ulh – aber `false` schaltet aus | Vertraut für ulh-Benutzer, keine Falle für alle anderen. |
| Zugangsdaten über die Umgebung an git (ulh schreibt sie in die Adresse) | In der Adresse landeten sie lesbar in `.git\config`. |
| Aktualisieren eigener Repos wird einmal versucht, Holen dreimal | Ohne Netz würde sonst jeder Start 10 Sekunden pro Repo warten. |
| Fortschrittsbalken bei Downloads aus | In Windows PowerShell 5.1 macht er Downloads bis zu hundertmal langsamer. |
| Paketliste einmal pro Start (`winget export`) | `winget list` pro Paket kostet jeweils etwa eine Sekunde. |
| Release-Archiv nur mit den Teilen von uwh | 159 KB statt 20,7 MB. |
| Fusion ohne `--globalinstall` | So installiert hat Fusion keinen Eintrag unter „Installierte Apps“ und ließe sich nicht wieder entfernen. |
| WindowGrid ohne seinen eigenen Installer | Sein Installer gibt allen Benutzern Schreibrechte auf den Programmordner; dann könnte jeder das Programm austauschen, das Administratoren mit vollen Rechten starten. |

## Offene Punkte

- `install.ps1` und die Selbstaktualisierung laden das ganze Projekt (etwa 20 MB mit ulh) und kopieren die Dateien
  von ulh in eine Windows-Installation.
- Die Kommentare oben in `install.ps1` nennen noch den alten Pfad `tools\install.ps1`.
- Der GitHub-Workflow (`.github/workflows/linux.yml`) prüft nur ulh. Die Prüfungen von uwh laufen lokal mit
  `build.ps1`.
- Die 42 Programme, die in 0.3.0.0 dazukamen, wurden mit uwh noch nicht installiert oder entfernt.

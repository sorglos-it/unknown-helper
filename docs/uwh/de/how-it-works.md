# So funktioniert es

## Bausteine

uwh ist eine Sammlung von PowerShell-Skripten für Windows PowerShell 5.1. Es braucht keine zusätzlichen Module und
keine anderen Programme – außer winget zum Installieren und git für eigene Repos von einem Server.

```text
apps\cli-uwh\
├── uwh.cmd           Startdatei: ruft uwh.ps1 mit „ExecutionPolicy Bypass“ auf
├── uwh.ps1           Hauptprogramm: Schalter, Startreihenfolge, Menü, Profil, Lauf
├── VERSION           Versionsnummer
├── classes\
│   ├── core.ps1      Ausgabe, Protokolle, Administratorrechte, Pfade, Eingabeprüfungen, Verschlüsselung
│   ├── yaml.ps1      Lesen und Schreiben der YAML-Dateien
│   ├── lang.ps1      Sprachen und Texte
│   ├── repos.ps1     eigene Repos: repo.yaml, git
│   ├── catalog.ps1   Kataloge lesen, prüfen und zusammenführen
│   ├── providers.ps1 die Installationswege: winget, Funktionen, Downloads …
│   ├── menu.ps1      Menü, Fragen, Zusammenfassung
│   ├── execute.ps1   Plan, Lauf, Neustart, Abschlussbericht
│   ├── profiles.ps1  Profile lesen und speichern
│   └── update.ps1    Selbstaktualisierung
├── lang\             die Texte: de.yaml, en.yaml, fr.yaml, it.yaml, es.yaml
├── assets\           catalog.yaml und die eingebauten Skripte
├── templates\        Vorlagen für die eigenen Dateien
├── config\           *.example von uwh; die eigene repo.yaml und settings.yaml
├── data\             Eigenes: Profile, eigene Programme, Schlüssel, Protokolle, Zwischenstände
└── tests\            automatische Prüfungen
```

## Startreihenfolge

1. `uwh.cmd` startet `powershell.exe -NoProfile -ExecutionPolicy Bypass -File uwh.ps1` mit den angegebenen Schaltern.
   Die Ausführungsrichtlinie wird nur für diesen einen Prozess umgangen; in Windows ändert sich nichts.
2. Die Konsole wird auf UTF-8 umgestellt, der Fenstertitel wird „uwh - unknown windows helper“, und TLS 1.2 wird für
   Downloads eingeschaltet.
3. Beim ersten Start entstehen die eigenen Dateien aus den Vorlagen ([installation.md](installation.md#erster-start)).
4. Die Sprache wird gewählt ([settings.md](settings.md#sprache)).
5. `-Version`, `-Doctor` und `-List` antworten und enden hier.
6. Ohne `-NoUpdate` oder `-Resume`: Eigene Repos werden geholt oder aktualisiert, dann prüft uwh, ob es eine neue
   Version von sich gibt. Nach einer Aktualisierung startet uwh neu, mit denselben Schaltern plus `-NoUpdate`, und der
   alte Prozess endet mit dem Exit-Code des neuen.
7. Mit `-Resume`: Der gespeicherte Lauf geht weiter ([Neustart und Fortsetzung](#neustart-und-fortsetzung)).
8. Aufräumen: Von den Protokollen bleiben nur die neuesten 20; Zwischenstände, die älter als 30 Tage sind, werden
   gelöscht.
9. Der Katalog wird geladen. Fehlerhafte Einträge werden gemeldet („Katalog: …“) und weggelassen.
10. Mit `-Profile`: Das Profil läuft. Sonst fragt uwh winget einmal, was installiert ist (`winget export`), und öffnet
    das Menü.

## Der Katalog

uwh liest `assets\catalog.yaml` und dann die `config.yaml` jedes eingeschalteten eigenen Repos, in der Reihenfolge von
`config\repo.yaml`.

- Ein Eintrag mit derselben Kennung wie ein früherer ersetzt ihn. So gewinnen eigene Einträge gegen die von uwh.
- Jeder Eintrag wird geprüft: erlaubte Zeichen in Kennungen und IDs, ein bekannter Provider, die Felder, die der
  Provider braucht, eine https-Adresse mit Prüfsumme für Downloads, ein einfacher `.ps1`-Dateiname für Skripte,
  gültige Fragen. Ein fehlerhafter Eintrag wird mit einer Meldung weggelassen; die anderen gehen weiterhin.
- Kategorien: zuerst die Liste von uwh in ihrer Reihenfolge, dann neue Kategorien eigener Repos, dann Kategorien, die
  nur in Einträgen vorkommen. Ein Kategoriename in irgendeiner Sprache meint dieselbe Kategorie.
- Im Menü sind die Einträge innerhalb ihrer Kategorie nach Namen sortiert, in der angezeigten Sprache.

## Der Plan

Nach Enter im Menü, oder mit `-Profile`, macht uwh einen Plan:

- die Schritte der Reihe nach – Eintrag, Aktion und Antworten,
- eine Kennung aus 12 Zeichen,
- die Sprache,
- ob Administratorrechte nötig sind – wenn irgendein Eintrag sie braucht,
- ob ein Neustart kommen kann – wenn ein Eintrag `reboot: required` sagt oder eine Windows-Funktion oder -Komponente
  ist,
- die Protokolldatei.

Dann werden die Fragen gesammelt ([usage.md](usage.md#fragen)). In einem unbeaufsichtigten Lauf nimmt uwh die
Antworten aus dem Profil, dann die Vorschläge aus dem Katalog. Ein Schritt, dessen Text- oder Geheim-Frage dann noch
keine Antwort hat, wird sofort als fehlgeschlagen markiert („Keine Angabe für: …“) und läuft nicht. Ja/Nein-Antworten
werden immer zu `ja` oder `nein`.

## Administratorrechte

uwh startet ohne Administratorrechte. Braucht der Plan sie, dann

1. speichert uwh den Plan als Zwischenstand,
2. startet ein zweites uwh mit „Als Administrator ausführen“, und Windows fragt um Erlaubnis,
3. gibt `-Resume <Kennung> -StateDir <Ordner> -NoUpdate -Language <Code>` mit,
4. wartet und endet mit dem Exit-Code des zweiten Fensters.

Wird die Erlaubnis verweigert, wird der Zwischenstand wieder gelöscht.

Ein Prozess mit Administratorrechten sieht die Netzlaufwerke (wie `Z:`) des angemeldeten Benutzers nicht. Deshalb
benutzt uwh für sich und seine Daten den Netzwerkpfad (`\\server\freigabe\…`), wenn es auf einem Netzlaufwerk liegt.
`-Doctor` zeigt ihn.

## Der Lauf

Für jeden Schritt

1. zeigt uwh den Schritt und den Hinweis des Eintrags,
2. führt es den Installationsweg des Eintrags aus (siehe unten),
3. zeigt es das Ergebnis: OK (erledigt), INFO (nichts zu tun) oder FEHL (hat nicht geklappt),
4. speichert es den Zwischenstand,
5. kümmert es sich um einen Neustart, wenn der Schritt einen gemeldet hat.

Ein unerwarteter Fehler in einem Schritt zählt als FEHL für diesen Schritt; der Lauf geht weiter. Mit
`continue_on_error: false` hält der Lauf nach dem ersten Fehler an; die Schritte danach bleiben offen.

Steht der Eintrag eines Schritts nicht mehr im Katalog, wenn der Lauf weitergeht (zum Beispiel nach einem Neustart),
schlägt der Schritt mit „Nicht mehr im Katalog“ fehl.

## Installationswege

Das Feld `provider` eines Eintrags bestimmt den Weg.

### winget und Microsoft Store (`winget`, `msstore`)

Installieren:

```text
winget install --id <id> --exact --source winget --accept-source-agreements --disable-interactivity --silent --accept-package-agreements --scope machine
```

`msstore` benutzt `--source msstore`. Mit `scope: user` gibt es kein `--scope`. Scheitert das Installieren mit
`--scope machine`, versucht uwh es einmal ohne, weil es manche Pakete nur für den angemeldeten Benutzer gibt.

| winget endet mit | Ergebnis |
|---|---|
| Code 0 | OK |
| Code 3010 oder 1641 | OK, „Neustart nötig“ – der Neustart folgt |
| einem anderen Code, aber das Paket ist installiert | INFO „Bereits installiert“ |
| einem anderen Code | FEHL mit der letzten Zeile, die winget schrieb, und dem Code, zum Beispiel „… (Code -1978335212)“ |

Aktualisieren benutzt `winget upgrade` mit denselben Optionen. Endet es nicht mit 0 oder einem Neustart-Code, ist das
Ergebnis INFO: „Bereits aktuell“, wenn das Paket beim Start von uwh installiert war, sonst „Nicht installiert“.
Entfernen benutzt `winget uninstall`; scheitert es und das Paket ist nicht da, ist das Ergebnis INFO „Nicht
installiert“, sonst FEHL.

uwh akzeptiert für den Benutzer die Vereinbarungen der Paketquellen und die Lizenzen der Pakete
(`--accept-source-agreements`, `--accept-package-agreements`).

**Sprachversionen:** Hat ein Eintrag eine `id` pro Sprache, nimmt Installieren die der aktuellen Sprache.
Aktualisieren und Entfernen suchen die, die installiert ist.

**Was installiert ist**, wird einmal pro Start mit `winget export` in eine temporäre Datei abgefragt. Das dient der
Spalte „installiert“, der Vorauswahl und den Sprachversionen.

**`with`:** Die weiteren Pakete kommen nach dem Hauptpaket und gehen vor ihm:

| Aktion | Reihenfolge | Hinweis |
|---|---|---|
| Installieren | Hauptpaket, dann die anderen | scheitert das Hauptpaket, werden die anderen nicht versucht |
| Aktualisieren | Hauptpaket, dann die anderen | die anderen werden erneut *installiert*, weil `winget upgrade` nicht alle sieht (zum Beispiel die Plugins von IrfanView) |
| Entfernen | die anderen, dann das Hauptpaket | jedes Paket wird versucht |

Scheitert eines der weiteren Pakete, schlägt der Schritt mit einer Meldung fehl, die mit dessen Paket-ID beginnt.

### Windows-Funktionen (`feature`)

Installieren: Ist die Funktion schon an, INFO „Bereits aktiv“. Sonst `Enable-WindowsOptionalFeature -Online -All
-NoRestart` (mit allem, wovon sie abhängt). Entfernen: Ist sie aus, INFO „Nicht aktiv“; sonst
`Disable-WindowsOptionalFeature -Online -NoRestart`. Meldet Windows, dass ein Neustart nötig ist, folgt der Neustart.

### Optionale Windows-Komponenten (`capability`)

Installieren: Ist sie vorhanden, INFO „Bereits vorhanden“; sonst `Add-WindowsCapability -Online`. Entfernen: Fehlt
sie, INFO „Nicht vorhanden“; sonst `Remove-WindowsCapability -Online`. Ein Neustart folgt, wenn Windows einen
verlangt.

### Direkter Download (`url`)

Nur Installieren. uwh lädt die Datei von der https-Adresse in den temporären Ordner und vergleicht ihre
SHA-256-Prüfsumme mit `sha256`. Weichen sie ab: FEHL „Prüfsumme stimmt nicht. Download verworfen.“ – nichts wird
gestartet.

- Eine Adresse, die auf `.msi` endet, wird mit `msiexec.exe /i <Datei>` und `args` gestartet (ohne Angabe
  `/qn /norestart`).
- Alles andere gilt als `.exe` und wird mit `args` gestartet (ohne Angabe `/S`).
- Code 0: OK. Code 3010 oder 1641: OK, Neustart folgt. Andere Codes: FEHL „Installationsprogramm meldet Code …“.
- Die heruntergeladene Datei wird danach gelöscht.

Kein Eintrag im Katalog von uwh benutzt diesen Weg (Version 0.3.0.0).

### PowerShell-Module (`psmodule`)

Zuerst sorgt uwh dafür, dass der NuGet-Paketanbieter da ist (mit `scope: user` für den angemeldeten Benutzer, sonst
für alle Benutzer).

- Installieren: Ist das Modul da, INFO „Bereits vorhanden“. Sonst `Install-Module -Force -AllowClobber`, plus
  `-AcceptLicense`, wenn das installierte PowerShellGet es kennt – damit wird die Lizenz des Moduls für den Benutzer
  akzeptiert.
- Aktualisieren: `Update-Module -Force`.
- Entfernen: `Uninstall-Module -AllVersions -Force`.

Kein Eintrag im Katalog von uwh benutzt diesen Weg (Version 0.3.0.0).

### Skripte (`script`)

uwh sucht die Datei neben der Katalogdatei, dann in deren Ordner `scripts\`. Es führt sie in einem eigenen Prozess
aus: `powershell.exe -NoProfile -ExecutionPolicy Bypass -File <Skript> -Action <Aktion>`. Die Antworten kommen als
Umgebungsvariablen an – nur die, nach denen der Eintrag in dieser Aktion fragt – plus `UWH_LANG`. Code 0 ist OK, 3010
ist OK mit Neustart, alles andere ist FEHL. Regeln zum Schreiben von Skripten:
[settings.md](settings.md#ein-skript-schreiben).

## Neustart und Fortsetzung

1. Nach jedem Schritt wird der Plan als Zwischenstand gespeichert.
2. Ein Schritt meldet, dass Windows neu starten muss. Dann kommt es auf `reboot` an ([settings.md](settings.md#reboot)):
   - `never`: eine Warnung, und der Lauf geht weiter.
   - `ask`, und jemand sitzt am PC: uwh fragt. Bei „Nein“ richtet es die Fortsetzung ein (unten) und hält den Lauf an.
   - `auto`, oder `ask` in einem unbeaufsichtigten Lauf: keine Frage.
3. uwh legt eine geplante Aufgabe `uwh-weiter-<Kennung>` an: Wenn sich derselbe Benutzer anmeldet, mit höchsten
   Rechten
   `powershell.exe -NoProfile -ExecutionPolicy Bypass -File "<uwh.ps1>" -Resume <Kennung> -StateDir "<Ordner>" -Language <Code>`
   ausführen. Sie läuft auch im Akkubetrieb und wird spätestens nach 4 Stunden beendet.
4. „Windows startet in 10 Sekunden neu...“ – dann startet Windows erzwungen neu: Offene Programme werden ohne
   Rückfrage geschlossen.
5. Nach der Anmeldung startet die Aufgabe uwh. uwh löscht die Aufgabe, lädt den Zwischenstand und macht mit dem
   nächsten Schritt weiter, in der Sprache des Laufs.
6. Ist kein Schritt mehr offen, wird der Zwischenstand gelöscht.

## Zwischenstand

`data\state\<Kennung>.json` enthält den Plan: die Schritte mit ihrem Zustand (`offen`, `ok`, `nichts` = nichts zu tun,
`fehler` = fehlgeschlagen) und ihrer Meldung, die Optionen, die Sprache, die Protokolldatei – und die Antworten.

Die Antworten sind mit dem Datenschutz von Windows (DPAPI) **verschlüsselt**. Nur derselbe Benutzer am selben PC kann
sie lesen. Scheitert das Verschlüsseln, wird die Antwort gar nicht gespeichert statt lesbar. Hat ein anderes Konto die
Administratorrechte gegeben, kann dieses Konto sie nicht lesen (siehe
[troubleshooting.md](troubleshooting.md#administratorrechte-von-einem-anderen-konto)).

Zwischenstände fertiger Läufe werden gelöscht. Die von Läufen, die nie fertig wurden, nach 30 Tagen.

## Protokolle

Jeder Lauf schreibt ein Protokoll: `data\logs\uwh-<Datum>-<Uhrzeit>.log`, zum Beispiel `uwh-20261202-140311.log`. Der
Lauf mit Administratorrechten und die Fortsetzung nach einem Neustart schreiben in dieselbe Datei. Das Protokoll
beginnt, wenn der Plan steht; was davor passiert (Aktualisierung, eigene Repos, Warnungen zum Katalog), steht nicht
darin.

Jede Zeile hat die Uhrzeit, eine Art und den Text:

```text
2026-12-02 14:03:15 [STEP] [2/5] Mozilla Firefox
2026-12-02 14:03:15 [CMD] C:\…\winget.exe install --id Mozilla.Firefox --exact …
```

| Art | Was |
|---|---|
| `RUN` | Beginn des Laufs: Kennung, Zahl der Schritte, wo er beginnt |
| `STEP` | ein Schritt beginnt |
| `CMD` | ein Befehl, den uwh ausführt. Benutzername und Kennwort in Adressen sind durch `***` ersetzt. |
| `OUT` | was dieser Befehl ausgegeben hat |
| `OK`, `INFO`, `WARN`, `ERROR` | die Meldungen, die auch auf dem Bildschirm standen |
| `TRAP` | ein unerwarteter Fehler, mit technischen Einzelheiten |

uwh behält die neuesten 20 Protokolle und löscht ältere beim Start.

## Selbstaktualisierung

1. `https://raw.githubusercontent.com/sorglos-it/unknown-helper/main/apps/cli-uwh/VERSION` lesen (höchstens 8
   Sekunden).
2. Als Versionsnummer mit der lokalen `VERSION` vergleichen. Nur eine höhere Nummer zählt.
3. `https://codeload.github.com/sorglos-it/unknown-helper/zip/refs/heads/main` herunterladen und im temporären Ordner
   entpacken.
4. Datei für Datei über den Projektordner kopieren, ohne `apps\cli-uwh\data`, `apps\cli-uwh\config\repo.yaml` und
   `apps\cli-uwh\config\settings.yaml`. Nichts wird gelöscht.
5. Neu starten.

Wann sie ausbleibt: [installation.md](installation.md#aktualisierungen).

## Sicherheit

- Kennungen, Paket-IDs, Dateinamen und Variablennamen werden auf erlaubte Zeichen geprüft. So können Daten aus einem
  Katalog oder Profil keine zusätzlichen Optionen in eine Befehlszeile schmuggeln.
- Direkte Downloads nur über https und nur mit Prüfsumme. Ein Download mit falscher Prüfsumme wird nie gestartet.
- Skripte laufen in einem eigenen Prozess und bekommen nur die Variablen, nach denen ihr Eintrag fragt. Ein Profil von
  anderswo kann zum Beispiel `PATH` für ein Skript mit Administratorrechten nicht setzen.
- Geheime Antworten kommen nie in Profile. Antworten in Zwischenständen sind verschlüsselt.
- Zugangsdaten für eigene Repos kommen nur aus Umgebungsvariablen und gehen über die Umgebung an git – nicht in der
  Adresse, nicht in der Befehlszeile. In Protokollen sind Zugangsdaten in Adressen verborgen.
- Eigene Repos können nur in Ordnern unter `data\` liegen.
- Die Aktualisierung rührt `data\` und die beiden eigenen Einstellungsdateien nie an.
- Eingebaute Skripte: Der Fusion-Downloader und der VMware-Installer laufen nur mit gültiger Signatur von Autodesk
  bzw. VMware/Broadcom; WindowGrid nur mit den erwarteten Prüfsummen.
- **uwh akzeptiert Lizenzen für den Benutzer:** die Vereinbarungen von winget-Paketen und -Quellen, die Lizenzen von
  PowerShell-Modulen und die Lizenzbedingungen von VMware. Nur auswählen, was installiert werden darf.
- SSH für eigene Repos nimmt den Schlüssel eines neuen Servers beim ersten Kontakt automatisch an.
- Für `git pull` in eigenen Repos erlaubt uwh Ordner, die einem anderen Konto gehören (`safe.directory`), nur für
  diesen einen Befehl – für Repos auf einem NAS.

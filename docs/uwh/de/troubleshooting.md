# Fehlerbehebung

## Erste Schritte

1. Die Systemprüfung im Ordner `apps\cli-uwh` ausführen:
   ```powershell
   .\uwh.cmd -Doctor
   ```
   Sie zeigt, ob winget da ist, welche Sprache eingestellt ist, und jeden fehlerhaften Eintrag ([usage.md](usage.md#systemprüfung--doctor)).
2. Das Protokoll des Laufs lesen. Sein Pfad steht am Ende des Laufs („Protokoll: …“); alle Protokolle liegen in
   `apps\cli-uwh\data\logs\`. Die Zeilen mit `[CMD]` und `[OUT]` zeigen, was winget oder ein Skript wirklich getan hat
   ([how-it-works.md](how-it-works.md#protokolle)).
3. Den Lauf noch einmal starten. Erledigte Schritte zeigen INFO („Bereits installiert“) und kosten keine Zeit.

In den Tabellen unten stehen `{0}`, `{1}` und `{2}` für Namen, Zahlen oder Texte, die uwh einsetzt.

## Häufige Probleme

### „winget fehlt“

winget kommt mit der App „App Installer“. Den Microsoft Store öffnen, nach „App Installer“ suchen, installieren oder
aktualisieren. Dann mit `winget --version` prüfen. Unter Windows 10 ohne Microsoft Store (manche Firmen- oder
LTSC-Ausgaben) muss winget auf anderem Weg installiert werden – das kann uwh nicht.

### Das Fenster schließt sich sofort, oder Windows verweigert das Skript

uwh mit `uwh.cmd` oder der Verknüpfung auf dem Desktop starten, nicht mit einem Doppelklick auf `uwh.ps1`. Beide
starten PowerShell mit „ExecutionPolicy Bypass“. Nach einem Fehler wartet uwh auf eine Taste, damit die Meldung lesbar
bleibt.

### Enter tut nichts

Es ist nichts angekreuzt. Mindestens einen Eintrag mit der Leertaste ankreuzen.

### Ein Eintrag fehlt im Menü

- Der Modus: In Aktualisieren und Entfernen erscheinen nur Einträge, die das können ([usage.md](usage.md#modi)).
  `M` drücken.
- Eine Suche ist aktiv: Die zweite Zeile zeigt „Suche: …“. Esc drücken.
- Der Eintrag hat einen Fehler: `-Doctor` führt ihn unter „Fehlerhafte Einträge“ auf.
- Ein eigener Eintrag: Ist sein Repo in `config\repo.yaml` eingeschaltet (`enabled:`), und liegt eine `config.yaml` in
  seinem Ordner? `-Doctor` zeigt den Zustand jedes Repos.

### „installiert“ wird nicht angezeigt

- Das Fenster ist zu schmal: mindestens etwa 73 Zeichen breit ziehen.
- uwh wurde mit `-NoScan` gestartet.
- Der Eintrag ist kein Programm aus winget oder dem Microsoft Store. Bei Windows-Funktionen, Komponenten, Skripten und
  Ähnlichem prüft uwh erst während des Laufs.

### uwh aktualisiert sich nicht

Siehe [installation.md](installation.md#aktualisierungen): kein Internet, `-NoUpdate`, eine git-Arbeitskopie, oder
`apps\cli-uwh` wurde aus seinem Projektordner herauskopiert. Die Version steht im Kopf des Menüs und kommt mit
`-Version`.

### Ein Programm lässt sich nicht installieren

- Den Grund nach FEHL und die `[OUT]`-Zeilen im Protokoll lesen.
- Dasselbe von Hand mit winget versuchen, in PowerShell als Administrator, zum Beispiel:
  `winget install --id Mozilla.Firefox --exact --source winget`
- Manche Installer wollen Klicks, auch wenn sie still laufen sollen (Razer Synapse, Bitdefender). Der Hinweis des
  Eintrags sagt das. Auf Fenster hinter dem uwh-Fenster achten.
- Paket-IDs ändern sich: Hersteller benennen Pakete um oder ziehen sie zurück. Dann muss der Eintrag im Katalog
  angepasst werden.

### Aktualisieren meldet „Bereits aktuell“, obwohl es eine neuere Version gibt

uwh kann „nichts zu aktualisieren“ nicht von „die Aktualisierung ist gescheitert“ unterscheiden: Endet
`winget upgrade` nicht erfolgreich, zeigt uwh bei einem installierten Programm „Bereits aktuell“. Das Protokoll zeigt,
was winget wirklich gesagt hat.

### Der PC hat ohne Rückfrage neu gestartet

Der Lauf war unbeaufsichtigt (`-Unattended` oder `unattended: true`), und das Profil hatte `reboot: ask` oder
`reboot: auto`. In einem unbeaufsichtigten Lauf kann `ask` nicht fragen und startet neu. `reboot: never` nehmen, wenn
der PC nicht neu starten darf ([settings.md](settings.md#reboot)).

### Nach dem Neustart hat uwh nicht weitergemacht

- Mit **demselben** Konto anmelden, das den Lauf gestartet hat. Die Fortsetzung startet nur bei der Anmeldung dieses
  Kontos.
- In der Aufgabenplanung nach einer Aufgabe `uwh-weiter-<Kennung>` suchen. Der Teil nach `uwh-weiter-` ist die
  Lauf-Kennung.
- Die Fortsetzung von Hand im Ordner `apps\cli-uwh` starten:
  ```powershell
  .\uwh.cmd -Resume <Kennung>
  ```
- Zwischenstände bleiben 30 Tage erhalten. Danach lässt sich der Lauf nicht mehr fortsetzen – dann neu starten.

### Administratorrechte von einem anderen Konto

Fragt Windows nach **Name und Kennwort** eines Administrators und wird ein anderes Konto eingegeben, läuft der Lauf
unter diesem anderen Konto. Dann:

- Antworten sind nicht lesbar: Schritte mit Antworten scheitern mit „Angaben nicht lesbar - die Administratorrechte
  kamen von einem anderen Konto.“ Die Antworten sind für das Konto verschlüsselt, das uwh gestartet hat.
- Einstellungen für „den angemeldeten Benutzer“ (Explorer aufräumen, Autodesk Fusion, Programme mit `scope: user`)
  landen beim anderen Konto. Das folgt aus der Arbeitsweise von Windows und ist mit uwh **nicht getestet**.
- Nach einem Neustart wartet die Fortsetzung auf die Anmeldung des anderen Kontos (ebenfalls **nicht getestet**).

Besser: in einem Konto arbeiten, das selbst Administrator ist, und die Frage von Windows mit „Ja“ beantworten.

### uwh liegt auf einem Netzlaufwerk

Das geht. Windows gibt Administratorfenstern die Netzlaufwerke des Benutzers nicht mit, deshalb benutzt uwh dort den
Netzwerkpfad (`\\server\freigabe\…`). `-Doctor` zeigt ihn unter „Netzlaufwerk“. Das Konto mit Administratorrechten
muss auf diese Freigabe lesen und schreiben dürfen.

### Fragen und Profile

- Ein unbeaufsichtigter Lauf überspringt einen Schritt, dessen Frage weder Antwort noch Vorschlag hat: „{0} wird
  übersprungen - Keine Angabe für: {1}“ in der Warnung, und der Schritt zählt als fehlgeschlagen. Die Antwort ins
  Profil schreiben (`answers`) oder ohne `-Unattended` laufen lassen.
- Geheime Antworten stehen nie in Profilen. In einem unbeaufsichtigten Lauf wird so ein Schritt immer übersprungen –
  außer der Katalog hat einen Vorschlag dafür.

## Meldungen

### Beim Start

| Meldung | Ursache | Was tun |
|---|---|---|
| „Unbekannte Sprache '{0}'. Möglich: {1}“ | `-Language` mit einem anderen Wert als de, en, fr, it, es. | Einen der fünf Codes nehmen. |
| „Ungültige Lauf-Kennung.“ | `-Resume` mit Zeichen, die eine Lauf-Kennung nie hat. | Die Kennung genau aus der Meldung oder dem Aufgabennamen übernehmen. |
| „Kein Lauf mit der Kennung '{0}' gefunden.“ | Den Zwischenstand dieses Laufs gibt es nicht (mehr): fertig, älter als 30 Tage oder ein anderer Datenordner. | Den Lauf neu starten. |
| „Katalog: {0}“ | Ein Eintrag oder eine Datei eines Katalogs hat einen Fehler; {0} nennt ihn. Der Eintrag wird weggelassen. | Siehe [Meldungen zu Katalogdateien](#meldungen-zu-katalogdateien). |
| „Nichts ausgewählt.“ | Keiner der ausgewählten Einträge lässt sich ausführen (zum Beispiel alle unbekannt). | Einträge ankreuzen, die es gibt. |
| „Das Profil enthält nichts Ausführbares.“ | Alle Einträge des Profils sind unbekannt oder können die Aktion nicht. | Die Kennungen mit `-List` prüfen. |
| „Abgebrochen.“ | „Jetzt starten?“ wurde mit „Nein“ beantwortet. Es wurde nichts verändert. | – |

### Menü und Eingabe

| Meldung | Ursache | Was tun |
|---|---|---|
| „Nichts gefunden. ESC löscht die Suche.“ | Kein Eintrag passt in diesem Modus zum Suchwort. | Esc, dann neu suchen, oder den Modus wechseln. |
| „Bitte j oder n eingeben.“ | Eine Ja/Nein-Frage bekam eine andere Antwort. | j oder n eingeben (oder das Wort der eigenen Sprache). |
| „Ohne Angabe geht es hier nicht weiter.“ / „Abbrechen mit Strg+C.“ | Eine Textfrage ohne Vorschlag bekam eine leere Antwort. | Eine Antwort eingeben. Strg+C beendet uwh; installiert wurde noch nichts. |

### Profile

| Meldung | Ursache | Was tun |
|---|---|---|
| „Profil '{0}' gibt es nicht.“ | Es gibt keine Datei `data\profiles\{0}.yaml`. Darunter führt uwh die „Vorhandene Profile:“ auf oder sagt „Noch keine Profile vorhanden.“ | Den Namen prüfen. Groß- und Kleinschreibung spielt keine Rolle. |
| „Profil '{0}' ist leer.“ | Die Datei ist leer oder enthält nur Kommentare. | `select:` mit Einträgen ergänzen. |
| „Profilname '{0}' ist nicht erlaubt.“ | Der Name enthält unerlaubte Zeichen oder ist ein reservierter Name wie CON. | „Erlaubt: Buchstaben, Ziffern, Leerzeichen, - und _ (höchstens 64 Zeichen).“ |
| „Profil '{0}' verweist im Kreis auf sich selbst.“ | `extends` führt im Kreis. | Ein `extends` entfernen. |
| „Zu viele verschachtelte Profile.“ | Mehr als fünf Profile erweitern einander. | Die Kette kürzen. |
| „Eintrag in 'select' ohne 'key'.“ | Ein Block in `select` hat keine Zeile `key:`. | `key:` ergänzen oder die Kennung allein schreiben. |
| „Unbekannter Eintrag '{0}' wird übersprungen.“ | Eine Kennung im Profil steht nicht im Katalog. | Mit `-List` prüfen. Ist das eigene Repo mit diesem Eintrag eingeschaltet? |
| „'{0}' kennt die Aktion '{1}' nicht.“ | Der Eintrag {0} kann {1} nicht (zum Beispiel `uninstall` bei „.NET Frameworks“). | `action` ändern. |

### Fragen

| Meldung | Ursache | Was tun |
|---|---|---|
| „{0} wird übersprungen - {1}“ mit {1} = „Keine Angabe für: {0}“ | Unbeaufsichtigter Lauf, eine Frage ohne Antwort und ohne Vorschlag. Der Schritt zählt als fehlgeschlagen. | Siehe [Fragen und Profile](#fragen-und-profile). |

### Der Lauf

| Meldung | Ursache | Was tun |
|---|---|---|
| „Für die Installation werden Administratorrechte gebraucht.“ | Hinweis, bevor Windows fragt. | Im Fenster von Windows „Ja“ antworten. |
| „Ohne Administratorrechte geht es nicht weiter.“ | Die Frage von Windows wurde mit „Nein“ beantwortet oder geschlossen. Es wurde nichts verändert. Exit-Code 2. | Neu starten und „Ja“ antworten. Oder nur Einträge auswählen, die keine Rechte brauchen. |
| „Angaben nicht lesbar - die Administratorrechte kamen von einem anderen Konto.“ | Siehe [Administratorrechte von einem anderen Konto](#administratorrechte-von-einem-anderen-konto). | In einem Administratorkonto neu starten. |
| „Nicht mehr im Katalog“ | Ein unterbrochener Lauf geht weiter, aber der Eintrag ist nicht mehr im Katalog (eine Aktualisierung hat ihn entfernt, oder sein Repo ist ausgeschaltet). | Steht im Abschlussbericht. Auf anderem Weg installieren oder das Repo wieder einschalten. |

### Neustart

| Meldung | Ursache | Was tun |
|---|---|---|
| „Für den nächsten Schritt muss Windows neu starten.“ / „Jetzt neu starten und danach automatisch weitermachen?“ | Ein Schritt braucht einen Neustart. | Die Arbeit speichern, dann Enter. Oder „n“, um später selbst neu zu starten. |
| „Windows startet in 10 Sekunden neu...“ | Der Neustart folgt. | Jetzt die Arbeit speichern. |
| „Gut - nach dem nächsten Neustart macht uwh von allein weiter.“ | Es wurde gewählt, später neu zu starten. | Neu starten, wenn es passt, und mit demselben Konto anmelden. |
| „Neustart nötig - wird übersprungen. Bitte später selbst neu starten.“ | Das Profil sagt `reboot: never`. Der Lauf geht weiter. | Windows neu starten, wenn der Lauf fertig ist. |
| „Automatische Fortsetzung nicht möglich. Nach dem Neustart:  uwh.cmd -Resume {0}“ | Die geplante Aufgabe ließ sich nicht anlegen. | Nach dem Neustart den angezeigten Befehl in `apps\cli-uwh` ausführen. |

### Ergebnisse eines Schritts

| Meldung | Plakette | Bedeutung |
|---|---|---|
| „Neustart nötig“ | OK | Erledigt; Windows muss neu starten. |
| „Bereits installiert“ | INFO | winget hat ein Problem gemeldet, aber das Paket ist installiert. |
| „Bereits aktuell“ | INFO | Nichts zu aktualisieren – oder die Aktualisierung ist gescheitert, siehe [oben](#aktualisieren-meldet-bereits-aktuell-obwohl-es-eine-neuere-version-gibt). |
| „Nicht installiert“ | INFO | Aktualisieren oder Entfernen von etwas, das nicht installiert ist. |
| „Bereits aktiv“ / „Nicht aktiv“ | INFO | Die Windows-Funktion ist schon an / schon aus. |
| „Bereits vorhanden“ / „Nicht vorhanden“ | INFO | Die Windows-Komponente oder das PowerShell-Modul ist schon da / nicht da. |

| Meldung | Ursache | Was tun |
|---|---|---|
| „winget fehlt. Bitte "App Installer" aus dem Microsoft Store installieren.“ | winget wurde nicht gefunden, weder im Suchpfad noch im Ordner der Windows-Apps. | Siehe [„winget fehlt“](#winget-fehlt). |
| „Aktion '{0}' gibt es hier nicht.“ | Der Installationsweg kann diese Aktion nicht (zum Beispiel Aktualisieren bei einer Windows-Funktion). | Eine andere Aktion nehmen. |
| „{Text} (Code {0})“ oder „winget meldet Code {0}“ | winget ist gescheitert. Der Text ist die letzte Zeile, die winget schrieb; ohne sie nur der Code. | Siehe [Ein Programm lässt sich nicht installieren](#ein-programm-lässt-sich-nicht-installieren). |
| „Kein gültiger https-Link.“ | Direkter Download mit einer Adresse, die nicht https ist. | `url` im Eintrag korrigieren. |
| „Prüfsumme stimmt nicht. Download verworfen.“ | Die heruntergeladene Datei ist nicht die, die der Eintrag beschreibt. Es wurde nichts gestartet. | Geänderter Download beim Hersteller: Der Eintrag braucht eine neue `sha256`. Wurde keine Änderung erwartet, der Datei nicht trauen. |
| „Installationsprogramm meldet Code {0}“ | Das heruntergeladene Setup endete mit diesem Code. | Den Code bei diesem Setup nachschlagen; `args` prüfen. |
| „NuGet-Anbieter fehlt: {0}“ | PowerShell-Module brauchen den NuGet-Anbieter, und er ließ sich nicht installieren. | Die Internetverbindung prüfen; `Install-PackageProvider -Name NuGet` von Hand versuchen. |
| „Skript nicht gefunden: {0}“ | Die Skriptdatei liegt weder neben dem Katalog noch in dessen Ordner `scripts\`. | Die Datei dorthin legen oder `file` korrigieren. |
| „Skript meldet Code {0}“ | Das Skript ist ohne Fehlertext gescheitert. | Die `[OUT]`-Zeilen im Protokoll ansehen. |
| „{Text} (Code {0})“ | Ein Skript ist gescheitert; der Text ist die erste aussagekräftige Zeile seiner Fehlerausgabe. | Den Text lesen; die ganze Ausgabe steht im Protokoll. |

### Meldungen zu Katalogdateien

Sie erscheinen beim Start als „Katalog: …“ und in `-Doctor` unter „Fehlerhafte Einträge“. Die meisten beginnen mit
der Kennung des Eintrags, bei eigenen Repos mit dem Namen des Repos.

| Meldung | Ursache | Was tun |
|---|---|---|
| „Katalog nicht gefunden: {0}“ | `assets\catalog.yaml` fehlt – die Installation ist beschädigt. | uwh neu einrichten ([installation.md](installation.md#erneut-einrichten)). |
| „Katalog enthält keinen Abschnitt 'scripts'.“ | Der Katalog von uwh hat kein `scripts:`. | uwh neu einrichten. |
| „Eintrag ist leer.“ | Ein Eintrag hat keine Felder. | Die Felder ergänzen oder die Kennung entfernen. |
| „Kennung '{0}' enthält unerlaubte Zeichen.“ | Eine Kennung, `id` oder ein Paket in `with` enthält Zeichen außer Buchstaben, Ziffern und `. _ ~ + -` (Kennungen: Buchstaben, Ziffern, Leerzeichen, `-`, `_`). | Den Namen korrigieren. |
| „Feld 'provider' fehlt.“ | Der Eintrag hat keinen `provider`. | Einen ergänzen ([settings.md](settings.md#felder-eines-eintrags)). |
| „Unbekannter provider '{0}'.“ | `provider` hat einen Wert, den uwh nicht kennt. | winget, msstore, feature, capability, url, psmodule oder script. |
| „Feld 'id' fehlt für provider '{0}'.“ | winget, msstore, feature, capability und psmodule brauchen eine `id`. | `id` ergänzen. |
| „Feld 'url' fehlt oder ist kein https-Link.“ | Provider url ohne gültige https-Adresse. | `url` korrigieren. |
| „Feld 'sha256' fehlt oder ist ungültig - ohne Prüfsumme wird nichts heruntergeladen.“ | Provider url ohne gültige Prüfsumme (64 Zeichen 0–9, A–F). | Die Prüfsumme ergänzen: `Get-FileHash <Datei>` in PowerShell. |
| „Feld 'file' fehlt für provider 'script'.“ | Provider script ohne `file`. | `file: name.ps1` ergänzen. |
| „Dateiname '{0}' darf keinen Pfad enthalten.“ | `file` enthält `\`, `/` oder `..`. | Nur den Dateinamen. |
| „Dateiname '{0}' muss auf .ps1 enden.“ | `file` ist kein PowerShell-Skript. | Umbenennen. |
| „Feld 'scope' muss 'machine' oder 'user' sein.“ | Ein anderer Wert in `scope`. | Korrigieren. |
| „Aktion ohne 'name'.“ | Ein Block in `actions` hat kein `name:`. | `name: install` (oder update, uninstall) ergänzen. |
| „Abfrage ohne 'variable'.“ | Eine Frage in `prompts` hat kein `variable:`. | Ergänzen. |
| „Variablenname '{0}' ist unzulässig.“ | Der Variablenname enthält andere Zeichen als Buchstaben, Ziffern und `_` oder beginnt mit einer Ziffer. | Umbenennen. |
| „Unbekannter Abfragetyp '{0}'.“ | `type` ist nicht text, yesno oder secret. | Korrigieren. |
| „Feld 'with' geht nur mit provider winget oder msstore.“ | `with` in einem Eintrag eines anderen Providers. | `with` entfernen oder getrennte Einträge anlegen. |
| „Datei '{0}' ist fehlerhaft: {1}“ | Eine YAML-Datei lässt sich nicht lesen; {1} sagt warum. Ein eigener Katalog oder `repo.yaml` wird dann weggelassen; ein Profil läuft nicht; ist es der Katalog von uwh selbst, hält uwh an (Exit-Code 1). | Die in {1} genannte Zeile korrigieren. |
| „Zeile {0} enthält einen Tabulator. YAML erlaubt nur Leerzeichen.“ | Ein Tabulatorzeichen in der Datei. | Tabulatoren durch Leerzeichen ersetzen. |
| „Zeile {0}: '{1}' ist kein gültiger Eintrag.“ | Eine Zeile ohne `name: wert`, wo eine erwartet wird. | Doppelpunkt und Einrückung prüfen ([settings.md](settings.md#die-dateien-bearbeiten)). |

### Eigene Repos

| Meldung | Ursache | Was tun |
|---|---|---|
| „Kennung enthält unerlaubte Zeichen.“ | Die Kennung eines Repos in `repo.yaml` enthält andere Zeichen als Buchstaben, Ziffern, Leerzeichen, `-`, `_`. | Umbenennen. |
| „path '{0}' muss ein einfacher Ordnername sein.“ | `path` enthält ein Ordnertrennzeichen oder andere Zeichen. | Nur einen Ordnernamen: Das Repo liegt immer in `data\`. |
| „path '{0}' ist für uwh selbst reserviert.“ | `path` ist `profiles`, `keys`, `state` oder `logs`. | Einen anderen Namen wählen. |
| „url '{0}' ist keine erlaubte Adresse (https, ssh, git@... oder file:///).“ | Zum Beispiel `http://`. | https oder ssh nehmen. |
| „auth_method '{0}' gibt es nicht.“ | Ein anderer Wert als none, ssh, https_token, https_basic. | Korrigieren. |
| „git fehlt - eigene Repos aus dem Netz werden nicht geholt. Lokale Repos gehen weiterhin.“ | Ein Repo hat eine `url`, aber git ist nicht installiert. | git installieren (zum Beispiel mit uwh: Kategorie Entwicklung) oder den Ordner von Hand füllen. |
| „Hole eigenes Repo '{0}'...“ / „Aktualisiere eigenes Repo '{0}'...“ | Hinweis beim Start. | – |
| „Eigenes Repo '{0}' konnte nicht geholt werden. Adresse und Zugang in config\repo.yaml prüfen.“ | `git clone` ist nach allen Versuchen gescheitert. | `url`, die Zugriffsrechte, den Schlüssel oder das Token prüfen. `git clone <url>` von Hand versuchen. |
| „Eigenes Repo '{0}' konnte nicht aktualisiert werden - es geht mit dem vorhandenen Stand weiter.“ | `git pull` ist gescheitert – kein Netz, oder lokale Änderungen im Repo-Ordner. | Nichts Dringendes. Zum Aufräumen den Ordner löschen; er wird beim nächsten Start neu geholt. |

In `-Doctor` kann ein Repo zeigen: „aus“ (nicht eingeschaltet), „Ordner fehlt“ (noch nicht geholt, oder ein lokales
Repo ohne seinen Ordner), „keine config.yaml“ (der Ordner hat keine Katalogdatei), „{0} Einträge“, „, {0} ersetzen
uwh-Einträge“.

### Selbstaktualisierung

| Meldung | Ursache | Was tun |
|---|---|---|
| „Neue Version {0} wird geladen (aktuell {1})...“ | Auf GitHub liegt eine neuere Version. | Warten. |
| „Auf Version {0} aktualisiert.“ | Erledigt; uwh startet neu. | – |
| „Aktualisierung fehlgeschlagen - es geht mit der vorhandenen Version weiter.“ | Download oder Kopieren ist gescheitert (kein Netz, der Ordner ist gesperrt, kein Speicherplatz). | Nichts Dringendes – uwh versucht es beim nächsten Start wieder. Scheitert es immer wieder: neu einrichten. |

### Systemprüfung

| Meldung | Ursache | Was tun |
|---|---|---|
| „FEHLT“ neben winget, und „winget fehlt. Im Microsoft Store "App Installer" installieren.“ | Kein winget. Exit-Code 1. | Siehe [„winget fehlt“](#winget-fehlt). |
| „fehlt - eigene Repos nur als lokaler Ordner“ neben git | git ist nicht installiert. | Nur für eigene Repos von einem Server nötig. |
| „FEHLER: {0}“ neben Katalog | Der Katalog lässt sich gar nicht lesen. | {0} lesen; ist es der Katalog von uwh, uwh neu einrichten. |

### Meldungen des Installers

Der Installer (`tools\uwh\install.ps1`) zeigt „Einrichtung fehlgeschlagen.“ und dann eine dieser Meldungen, dazu
„Technische Meldung: …“:

| Meldung | Ursache | Was tun |
|---|---|---|
| „Es wird mindestens Windows PowerShell 5.1 gebraucht.“ | Eine sehr alte Windows PowerShell. | Windows aktualisieren. |
| „uwh wurde unter der angegebenen Adresse nicht gefunden.“ – „Mögliche Ursachen:“ – „das Repository ist (noch) nicht öffentlich“ – „die Adresse im Skript stimmt nicht mehr“ | Die Download-Adresse ergibt „nicht gefunden“ (404). | Die Adresse prüfen oder das Release-ZIP nehmen. |
| „Der Zugriff wurde verweigert. Das Repository ist vermutlich nicht öffentlich.“ | Der Server lehnt ab (401/403). | Das Release-ZIP nehmen. |
| „Keine Verbindung zum Internet, oder der Server ist nicht erreichbar.“ | Keine Namensauflösung – kein Netz. | Die Verbindung prüfen; oder `-Quelle` mit einem ZIP nehmen. |
| „Die gesicherte Verbindung kam nicht zustande.“ – „Meist liegt das an einer Firewall oder an einem Virenscanner, der mitliest.“ | TLS ist gescheitert. | Wer die Firewall oder den Virenscanner betreut, fragen. |
| „Es durfte nicht in den Zielordner geschrieben werden.“ – „Läuft uwh gerade? Dann bitte erst schließen.“ | Dateien im Zielordner sind gesperrt oder geschützt. | uwh schließen, noch einmal versuchen. |
| „Das Archiv enthielt keinen Ordner.“ | Die ZIP-Datei ist kein uwh-Archiv. | Ein ZIP von GitHub oder von den Releases nehmen. |
| „Bitte Internetverbindung prüfen und es noch einmal versuchen.“ | Ein anderes Problem. | Die technischen Einzelheiten lesen. |

Weitere Zeilen des Installers: „Lade uwh herunter...“, „Hole uwh aus {0} ...“, „Eingerichtet unter: {0}“,
„Verknüpfung auf dem Desktop angelegt.“, „Verknüpfung konnte nicht angelegt werden.“ (uwh geht trotzdem; mit
`uwh.cmd` starten), „uwh startet...“, „Starten mit:  {0}“ (mit `-KeinStart`). Die Beschreibung der Verknüpfung lautet
„uwh - Software auswählen und installieren“.

### Meldungen der eingebauten Skripte

Sie erscheinen nach FEHL, oder in Grau nach OK.

**Explorer aufräumen**

| Meldung | Bedeutung |
|---|---|
| „Dateiendungen: sichtbar“ / „Dateiendungen: ausgeblendet“ | was gesetzt wurde |
| „Versteckte Dateien: sichtbar“ / „Versteckte Dateien: ausgeblendet“ | was gesetzt wurde |
| „Wirksam nach dem nächsten Anmelden oder Neustart des Explorers.“ | ab- und wieder anmelden |
| „Unbekannte Aktion '{0}'.“ | das Skript wurde mit einer anderen Aktion als install aufgerufen – nur von Hand möglich |

**Energieplan**

| Meldung | Bedeutung / was tun |
|---|---|
| „Energieplan: {0}“ | der Plan, der jetzt aktiv ist: Ausbalanciert, Höchstleistung oder Energiesparmodus |
| „Bildschirm: bleibt an“ / „Bildschirm aus nach: {0} Minuten“ | die Bildschirmzeit, die gesetzt wurde |
| „Bildschirmzeit unverändert (keine gültige Zahl angegeben).“ | die Antwort war keine ganze Zahl ab 0 |
| „Unbekannter Plan '{0}'. Möglich: 1, 2 oder 3.“ | falsche Antwort auf die Frage nach dem Plan – 1, 2 oder 3 antworten |
| „Energieplan konnte nicht gesetzt werden. Auf diesem Gerät ist er evtl. gesperrt.“ | `powercfg` hat abgelehnt, oft weil eine Firmenrichtlinie den Plan festlegt |
| „Unbekannte Aktion '{0}'.“ | nur von Hand möglich |

Die beiden Fehler zum Plan erscheinen mit „Invoke-Install :“ davor, zum Beispiel „Invoke-Install : Unbekannter Plan
'9'. Möglich: 1, 2 oder 3. (Code 1)“.

**WindowGrid**

| Meldung | Bedeutung / was tun |
|---|---|
| „WindowGrid 1.3.1.1 ist schon installiert.“ | nichts heruntergeladen; Verknüpfung und Autostart werden neu gesetzt |
| „Lade WindowGrid 1.3.1.1 herunter...“ / „Installiert nach: {0}“ | Fortschritt |
| „Startet mit Windows (in Administratorkonten).“ / „Startet nicht mit Windows.“ | die Antwort zum Autostart |
| „Beim ersten Start die Frage nach dem Setup mit Nein beantworten.“ | das eigene Setup von WindowGrid würde allen Benutzern Schreibrechte auf seinen Ordner geben |
| „Download fehlgeschlagen: {0}“ | drei Versuche sind gescheitert – die Verbindung prüfen |
| „Die Prüfsumme des Downloads stimmt nicht. Abgebrochen.“ | die Datei bei Bitbucket hat sich geändert – nicht benutzen; es wurde nichts installiert |
| „WindowGrid entfernt.“ | erledigt |
| „Dateien sind noch in Gebrauch. Windows neu starten und erneut deinstallieren.“ | WindowGrid ließ sich nicht ganz schließen |
| „Unbekannte Aktion '{0}'.“ | nur von Hand möglich |

**Autodesk Fusion**

| Meldung | Bedeutung / was tun |
|---|---|
| „Autodesk Fusion {0} ist schon installiert. Es aktualisiert sich bei jedem Start selbst.“ | nichts zu tun |
| „Autodesk Fusion {0} ist installiert.“ | erledigt |
| „Download von Autodesk fehlgeschlagen: {0}“ | die Verbindung prüfen |
| „Der Downloader ist nicht gültig von Autodesk signiert. Abgebrochen.“ | der heruntergeladenen Datei ist nicht zu trauen; es wurde nichts gestartet |
| „Fusion wurde nicht installiert. Protokoll in %LOCALAPPDATA%\Autodesk“ | der Downloader lief, aber Fusion ist danach nicht eingetragen – das Protokoll von Autodesk dort ansehen |
| „Autodesk Fusion ist nicht installiert.“ | Entfernen: nichts zu tun |
| „Autodesk Fusion ist entfernt.“ | erledigt |
| „Fusion konnte nicht entfernt werden. Ist es noch geöffnet?“ | Fusion schließen und noch einmal versuchen |
| „Das Deinstallationsprogramm von Fusion (streamer.exe) fehlt.“ | Fusion über Windows-Einstellungen → Apps entfernen |
| „Unbekannte Aktion '{0}'.“ | nur von Hand möglich |

**VMware Workstation Pro**

| Meldung | Bedeutung / was tun |
|---|---|
| „Kein VMware-Installer in Downloads gefunden.“ | zuerst den Installer herunterladen ([usage.md](usage.md#vmware-workstation-pro-vmwareworkstation)) |
| „Installer ohne gültige VMware-Signatur - nicht gestartet.“ | die Datei ist nicht von VMware oder Broadcom, oder beschädigt – neu herunterladen |
| „Das VMware-Setup endete mit Code {0}.“ | das Setup ist gescheitert; der Code stammt vom Installer von VMware |
| „VMware Workstation installiert (Build {0}).“ | erledigt |
| „VMware Workstation ist schon installiert (Build {0}).“ | derselbe oder ein neuerer Build ist schon da |
| „VMware Workstation entfernt.“ / „VMware Workstation ist nicht installiert.“ | Entfernen: erledigt / nichts zu tun |
| „Unbekannte Aktion '{0}'.“ | nur von Hand möglich |

## Exit-Codes

Was uwh beim Beenden zurückgibt – nützlich für Skripte, die uwh aufrufen:

| Code | Bedeutung |
|---|---|
| 0 | Alles hat geklappt, oder es gab nichts zu tun; auch nach „Abgebrochen.“, nach dem Beenden des Menüs und nach `-Version`, `-List` und `-Doctor` mit winget. |
| 1 | Mindestens ein Schritt ist gescheitert; oder ein unerwarteter Fehler; oder `-Doctor` ohne winget. |
| 2 | Falsche Benutzung: unbekannte Sprache, ungültige oder unbekannte Lauf-Kennung, ein Problem mit dem Profil, nichts auszuführen, Administratorrechte verweigert. |

Hat ein zweites Fenster mit Administratorrechten den Lauf erledigt, endet uwh mit dessen Code. Nach einer
Selbstaktualisierung mit dem Code des neu gestarteten uwh.

Ein unerwarteter Fehler zeigt seine Meldung nach FEHL. Die technischen Einzelheiten gehen als `TRAP` ins Protokoll –
wenn der Lauf schon ein Protokoll hat.

## Bekannte Grenzen

- Im Modus Aktualisieren sieht eine gescheiterte Aktualisierung aus wie „Bereits aktuell“ (siehe oben).
- Das Protokoll eines Laufs beginnt mit dem Plan; Probleme mit der Aktualisierung oder den eigenen Repos davor stehen
  nur auf dem Bildschirm.
- Ein unterbrochener Lauf lässt sich 30 Tage lang fortsetzen.
- Fragen nützen nur bei Skripten; Antworten gehen nicht an winget.
- Der Installer und die Selbstaktualisierung laden das ganze Projekt (etwa 20 MB, samt ulh für Linux) und kopieren
  auch die Dateien von ulh.

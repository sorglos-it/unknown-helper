# Bedienung

## uwh starten

- Doppelklick auf die Verknüpfung **uwh** auf dem Desktop (vom Installer angelegt), oder
- Doppelklick auf `uwh.cmd` im Ordner `apps\cli-uwh`, oder
- in PowerShell oder der Eingabeaufforderung im Ordner `apps\cli-uwh`: `.\uwh.cmd`, auf Wunsch mit Schaltern dahinter
  (siehe [Schalter beim Aufruf](#schalter-beim-aufruf)).

`uwh.cmd` startet Windows PowerShell mit „ExecutionPolicy Bypass“. So blockiert Windows die Skripte von uwh nicht, und
dafür muss in Windows nichts umgestellt werden.

Beim Start

1. aktualisiert uwh die eigenen Repos und sich selbst, wenn es etwas Neues gibt (siehe [installation.md](installation.md#aktualisierungen)),
2. zeigt „Einen Moment - vorhandene Programme werden gesucht...“, während es winget fragt, was installiert ist,
3. öffnet das Menü.

## Das Menü

```text
+============================================================================+
|  uwh - unknown windows helper                                    v0.3.0.0  |
+============================================================================+
|  Was soll installiert werden?                                              |
+============================================================================+
|                                                                            |
|  GRUNDAUSSTATTUNG                                                          |
|    [x] 7-Zip                    Packt und entpackt Archive                 |
|  > [ ] Everything               Findet Dateien sofort                      |
|    [x] Notepad++                Texteditor                      installiert|
|                                                                            |
+============================================================================+
|  Pfeile Bewegen   LEER An/Aus   ENTER Weiter   / Suchen   ESC Beenden      |
|  A alle an/aus  P Profil laden  M Modus: Installieren                      |
|  L Sprache: Deutsch                                          2 ausgewählt  |
+============================================================================+
```

Von oben nach unten:

- **Kopf:** Name und Version von uwh.
- **Frage:** was der aktuelle Modus tut – „Was soll installiert werden?“, „Was soll aktualisiert werden?“ oder „Was
  soll entfernt werden?“. Während einer Suche steht dort stattdessen „Suche: …“ mit dem Suchwort.
- **Liste:** die Einträge, nach Kategorien gruppiert (Kategorienamen in Großbuchstaben), nach Namen sortiert. In
  jeder Zeile:
  - `>` markiert den Cursor,
  - `[x]` heißt angekreuzt, `[ ]` nicht angekreuzt,
  - Name und kurze Beschreibung,
  - **installiert**, wenn das Programm schon da ist. Das geht nur bei Programmen aus winget und dem Microsoft Store
    und nur in einem Fenster, das breit genug ist (etwa 73 Zeichen).
- **Tasten** unten, der aktuelle Modus, die Sprache und wie viele Einträge angekreuzt sind („2 ausgewählt“).

Der Rahmen ist höchstens 78 Zeichen breit und wird bei schmalen Fenstern schmaler (bis 46 Zeichen). Namen und
Beschreibungen, die nicht passen, enden mit einem Punkt. Ist die Liste länger als das Fenster, rollt sie mit dem
Cursor mit.

Wenn das Menü aufgeht, hat uwh die empfohlenen Einträge, die noch nicht installiert sind, schon angekreuzt. In
Version 0.3.0.0 sind das 7-Zip, Notepad++, Windows Terminal, Mozilla Firefox und VLC media player.

### Tasten

| Taste | Was sie tut |
|---|---|
| Pfeil hoch / Pfeil runter | Den Cursor einen Eintrag weiter bewegen. |
| Bild hoch / Bild runter | Den Cursor fünf Einträge weiter bewegen. |
| Pos1 / Ende | Zum ersten / letzten Eintrag springen. |
| Leertaste | Den Eintrag unter dem Cursor ankreuzen oder das Kreuz entfernen. |
| Enter | Mit den angekreuzten Einträgen weitermachen. Solange nichts angekreuzt ist, tut Enter nichts. |
| `/` | Suchen: unten ein Wort eingeben („Suchen nach:“) und Enter drücken. Enter ohne Wort beendet die Suche. |
| `A` | Alle Einträge der Liste ankreuzen. Sind schon alle angekreuzt, alle Kreuze entfernen. Während einer Suche betrifft das nur die Treffer. |
| `P` | Ein gespeichertes Profil laden (siehe [unten](#ein-profil-im-menü-laden)). |
| `M` | Den Modus wechseln: Installieren → Aktualisieren → Entfernen → Installieren … Beim Wechsel verschwinden alle Kreuze. |
| `L` | Die Sprache wechseln: Deutsch → English → Français → Italiano → Español → Deutsch … Die Kreuze bleiben. uwh merkt sich die Sprache für den nächsten Start (in `config\settings.yaml`). |
| Esc | Während einer Suche: die Suche beenden. Sonst: uwh beenden. |

Buchstaben gehen klein und groß.

### Suche

Die Suche findet jeden Eintrag, dessen Name, Kennung, Beschreibung oder Kategorie das Wort enthält – in der
angezeigten Sprache und im englischen Grundtext. Groß- und Kleinschreibung spielt keine Rolle. Beispiel: `/` drücken,
`pdf` eingeben, Enter drücken.

Passt nichts, zeigt die Liste „Nichts gefunden. ESC löscht die Suche.“

### Modi

| Modus | Was er zeigt |
|---|---|
| Installieren | jeden Eintrag, der sich installieren lässt |
| Aktualisieren | nur Einträge, die sich aktualisieren lassen: Programme aus winget und dem Microsoft Store, PowerShell-Module |
| Entfernen | nur Einträge, die sich entfernen lassen |

Einträge, die nicht können, was der Modus tut, erscheinen in diesem Modus nicht. Beispiele: „.NET Frameworks“ und
„C++ Runtimes“ lassen sich mit uwh nicht entfernen, weil andere Programme sie brauchen. „Explorer aufräumen“ und
„Energieplan“ sind Einstellungen – es gibt sie nur im Modus Installieren.

### Ein Profil im Menü laden

`P` öffnet „Profil laden“ mit einer nummerierten Liste der gespeicherten Profile und der Zeile „Nummer (oder ENTER für
zurück):“. Die Nummer eingeben und Enter drücken. Enter ohne Nummer, oder eine Nummer, die nicht in der Liste steht,
geht zurück.

Das Profil ersetzt alle Kreuze. Seine Antworten dienen als Vorschläge für die Fragen (siehe unten). Die Optionen eines
Profils (`unattended`, `continue_on_error`, `reboot`) zählen im Menü nicht – sie gelten nur, wenn ein Profil mit
`-Profile` gestartet wird.

Gibt es noch kein Profil, zeigt uwh „Noch keine Profile vorhanden.“ und wie eines entsteht: „Ein Profil entsteht im
Menü: auswählen, dann "Auswahl vorher als Profil speichern?" mit j bestätigen.“ Dann „Weiter mit einer beliebigen
Taste...“.

## Fragen

Manche Einträge brauchen Angaben. „Explorer aufräumen“ fragt zum Beispiel, ob Dateiendungen angezeigt werden sollen.
Alle Fragen kommen, **bevor** etwas installiert wird, unter dem Titel „Ein paar Angaben werden gebraucht“ mit der
Zeile „Danach läuft alles ohne Unterbrechung durch.“ Über den Fragen steht jeweils der Name des Eintrags.

Es gibt drei Arten von Fragen:

| Art | So wird geantwortet |
|---|---|
| ja / nein | `[J/n]` heißt: Enter = ja. `[j/N]` heißt: Enter = nein. Ja ist j, ja, y, yes, o, oui, s, si, sí, sì oder true; nein ist n, nein, no, non oder false – in jeder Sprache der Oberfläche. Alles andere: „Bitte j oder n eingeben.“ |
| Text | Ein Vorschlag in eckigen Klammern, etwa `[15]`, wird mit Enter übernommen. Ohne Vorschlag ist eine Antwort nötig: „Ohne Angabe geht es hier nicht weiter.“ und „Abbrechen mit Strg+C.“ |
| geheim | Für Kennwörter. Was getippt wird, ist nicht zu sehen. Geheime Antworten werden nie in einem Profil gespeichert. |

Hat ein Profil schon eine Antwort, wird sie als Vorschlag gezeigt.

## Zusammenfassung und Start

Dann kommt „Das wird jetzt gemacht“: jeder Eintrag mit dem, was mit ihm passiert (installieren, aktualisieren oder
entfernen), die Zahl der Schritte („1 Schritt“, „4 Schritte“) und, wenn es zutrifft:

- „Windows fragt gleich nach Administratorrechten.“
- „Ein Neustart kann nötig sein - uwh macht danach allein weiter.“

Dann „Jetzt starten?“. Enter heißt ja – außer es wird etwas entfernt: Dann heißt Enter nein, damit nichts aus
Versehen entfernt wird.

- **Nein:** uwh fragt „Auswahl als Profil speichern?“ (Enter = nein) und endet mit „Abgebrochen.“
- **Ja:** uwh fragt „Auswahl vorher als Profil speichern?“ (Enter = nein) und startet dann den Lauf.

### Ein Profil speichern

Nach einem Ja auf eine der beiden Fragen fragt uwh „Name für das Profil:“.

- Erlaubt: Buchstaben (auch mit Akzenten, etwa Büro oder Oficina), Ziffern, Leerzeichen, `-` und `_`, höchstens 64
  Zeichen, am Anfang ein Buchstabe oder eine Ziffer. Nicht erlaubt sind die Namen, die Windows für Geräte reserviert:
  CON, PRN, AUX, NUL, COM0 bis COM9, LPT0 bis LPT9.
- Ein falscher Name ergibt „Profilname '…' ist nicht erlaubt.“ und „Erlaubt: Buchstaben, Ziffern, Leerzeichen, - und
  _ (höchstens 64 Zeichen).“ – dann einen anderen eingeben.
- Enter ohne Namen: Es wird kein Profil gespeichert.
- Ein Profil mit demselben Namen wird ersetzt.

uwh zeigt „Gespeichert: …“ mit dem Pfad der Datei. Was ein Profil enthält: [settings.md](settings.md#profile).

## Der Lauf

### Administratorrechte

Die meisten Programme brauchen Administratorrechte. Hat uwh sie nicht, zeigt es „Für die Installation werden
Administratorrechte gebraucht.“, und Windows fragt um Erlaubnis.

- **Ja:** Ein zweites uwh-Fenster geht mit Administratorrechten auf und erledigt den Lauf. Das erste Fenster wartet,
  bis es fertig ist.
- **Nein:** „Ohne Administratorrechte geht es nicht weiter.“ Es wurde nichts verändert. Eine Taste schließt das
  Fenster.

Werden die Rechte mit einem **anderen** Konto gegeben (Name und Kennwort eines Administrators), vorher
[troubleshooting.md](troubleshooting.md#administratorrechte-von-einem-anderen-konto) lesen.

### Schritte

Das Fenster zeigt „Installation läuft“. Für jeden Schritt:

```text
> [2/5] Mozilla Firefox
  Läuft - das kann ein paar Minuten dauern...
  OK   Mozilla Firefox
```

- die Nummer des Schritts und der Name,
- der Hinweis des Eintrags in Grau, wenn er einen hat (zum Beispiel „Testversion, nach 40 Tagen kostenpflichtig.“ bei
  WinRAR),
- „Läuft - das kann ein paar Minuten dauern...“ – während ein Programm installiert wird, bewegt sich nichts. Das
  Fenster nicht schließen.
- das Ergebnis:

| Plakette | Bedeutung | Text nach dem Namen |
|---|---|---|
| **OK** (grün) | erledigt | nichts, oder „Neustart nötig“ |
| **INFO** (blau) | nichts zu tun | „Bereits installiert“, „Bereits aktuell“, „Nicht installiert“, „Bereits aktiv“, „Nicht aktiv“, „Bereits vorhanden“ oder „Nicht vorhanden“ |
| **FEHL** (rot) | hat nicht geklappt | der Grund, zum Beispiel die letzte Zeile, die winget schrieb, und sein Code |
| **ACHT** (gelb) | eine Warnung, zum Beispiel zu einem Neustart | die Warnung |

In anderen Sprachen haben die Plaketten andere Wörter, aber dieselben Farben.

Skripte zeigen ihre eigene Ausgabe in Grau, wenn sie fertig sind.

Ein fehlgeschlagener Schritt hält den Lauf nicht an; der nächste Schritt folgt. Ein Profil kann das ändern
(`continue_on_error: false`).

### Neustart

Manche Schritte brauchen vor dem nächsten einen Neustart von Windows – Windows-Funktionen zum Beispiel. Dann zeigt
uwh „Für den nächsten Schritt muss Windows neu starten.“ und fragt „Jetzt neu starten und danach automatisch
weitermachen?“ (Enter = ja).

- **Ja:** „Windows startet in 10 Sekunden neu...“ – dann startet Windows neu. **Programme, die noch offen sind, werden
  ohne Rückfrage geschlossen. Vorher die Arbeit speichern.** Nach dem erneuten Anmelden mit demselben Konto startet
  uwh von selbst und macht mit dem nächsten Schritt weiter, in derselben Sprache.
- **Nein:** „Gut - nach dem nächsten Neustart macht uwh von allein weiter.“ Der Lauf hält hier an. Wird Windows später
  selbst neu gestartet, macht uwh nach dem Anmelden weiter.

Kann uwh die automatische Fortsetzung nicht einrichten, zeigt es „Automatische Fortsetzung nicht möglich. Nach dem
Neustart:  uwh.cmd -Resume …“ mit einer Lauf-Kennung. Nach dem Neustart diesen Befehl selbst im Ordner `apps\cli-uwh`
starten.

Ein Profil kann vorab entscheiden: nie neu starten, immer fragen oder ohne Frage neu starten (`reboot`, siehe
[settings.md](settings.md#profile)). Ohne Frage – zum Beispiel in einem unbeaufsichtigten Lauf – startet uwh ohne
Rückfrage neu, außer das Profil sagt `reboot: never`.

### Ende

```text
+============================================================================+
|  Fertig: 3 erledigt, 1 ohne Änderung, 1 fehlgeschlagen                     |
+============================================================================+

  Nicht geklappt hat:
    - Bitdefender Antivirus: …

  Protokoll: C:\Users\Anna\AppData\Local\Programs\uwh\apps\cli-uwh\data\logs\uwh-20261202-140311.log
```

- **erledigt:** gemacht (OK),
- **ohne Änderung:** nichts zu tun (INFO),
- **fehlgeschlagen:** hat nicht geklappt, mit dem Grund unter „Nicht geklappt hat:“ aufgeführt,
- „… noch offen“ erscheint, wenn Schritte nicht erreicht wurden – zum Beispiel nach „Nein“ auf die Frage nach dem
  Neustart, oder wenn ein Profil mit `continue_on_error: false` bei einem Fehler angehalten hat.

„Protokoll:“ zeigt, wo das Protokoll dieses Laufs liegt (siehe [how-it-works.md](how-it-works.md#protokolle)).
Dann „Taste drücken zum Beenden...“.

## Profile

Ein Profil ist eine gespeicherte Auswahl mit ihren Antworten – zum Beispiel „Office“ für jeden Büro-PC. Um es an einem
anderen PC auszuführen, im Ordner `apps\cli-uwh` eingeben:

```powershell
.\uwh.cmd -Profile Office
```

Ein Menü gibt es dann nicht. uwh stellt die Fragen, die das Profil nicht beantwortet, zeigt die Zusammenfassung,
fragt „Jetzt starten?“ und legt los.

Ganz ohne Fragen:

```powershell
.\uwh.cmd -Profile Office -Unattended
```

Oder mit `unattended: true` im Profil. Dann gibt es keine Frage, keine Zusammenfassung und kein „Taste drücken“.
Fragen ohne Antwort im Profil bekommen ihren Vorschlag aus dem Katalog. Ein Schritt, der dann noch keine Antwort hat,
wird übersprungen und gemeldet (siehe [troubleshooting.md](troubleshooting.md#fragen-und-profile)).

**Auf einen anderen PC:** Die Profildatei aus `apps\cli-uwh\data\profiles\` in denselben Ordner auf dem anderen PC
kopieren. Geheime Antworten stehen nicht in der Datei – uwh fragt sie erneut ab oder überspringt den Schritt in einem
unbeaufsichtigten Lauf.

**Das Beispielprofil:** Beim ersten Start legt uwh das Profil `beispiel` an: 7-Zip, Firefox, Notepad++, VLC und
„Explorer aufräumen“. Ausprobieren mit `.\uwh.cmd -Profile beispiel`.

Profile selbst schreiben: [settings.md](settings.md#profile). Die Kennungen aller Einträge: `.\uwh.cmd -List`.

## Eigene Programme

Programme, die im Katalog von uwh fehlen, lassen sich in `apps\cli-uwh\data\eigene\config.yaml` ergänzen. Sie
erscheinen dann im Menü wie alle anderen. Wie das geht: [settings.md](settings.md#eigene-programme). Für mehrere PCs
oder ein Team gibt es eigene Repos ([settings.md](settings.md#eigene-repos)).

## Schalter beim Aufruf

Für `uwh.cmd` im Ordner `apps\cli-uwh`. Groß- und Kleinschreibung spielt keine Rolle.

| Schalter | Was er tut |
|---|---|
| `-Profile <Name>` | Das Profil `data\profiles\<Name>.yaml` ohne Menü ausführen. |
| `-Unattended` | Zusammen mit `-Profile`: keine Fragen, keine Zusammenfassung, kein Warten auf eine Taste. Ohne `-Profile` ändert er weder das Menü noch den Lauf. |
| `-Language <Code>` | Diese Sprache nur für diesen Start nehmen: `de`, `en`, `fr`, `it` oder `es`. Sie wird nicht gespeichert. |
| `-List` | Alle Einträge nach Kategorien ausgeben, jeden mit Kennung und Beschreibung. Dann enden. |
| `-Doctor` | Die Systemprüfung ausführen (siehe unten). Dann enden. |
| `-Version` | Die Version ausgeben, zum Beispiel `uwh 0.3.0.0`. Dann enden. |
| `-NoUpdate` | Ohne Prüfung auf Aktualisierungen und ohne Aktualisieren der eigenen Repos starten. |
| `-NoScan` | Nicht nach installierten Programmen suchen. Der Start geht schneller, aber das Menü zeigt kein „installiert“, und alle empfohlenen Einträge sind angekreuzt. |
| `-Resume <Kennung>` | Einen unterbrochenen Lauf fortsetzen. uwh benutzt das selbst – für das Administratorfenster und nach einem Neustart. |
| `-StateDir <Ordner>` | Zwischenstände und Protokolle von Läufen in diesem Ordner ablegen statt in `data\`. uwh benutzt das selbst, zusammen mit `-Resume`. |

Beispiele:

```powershell
.\uwh.cmd -Language fr
```

```powershell
.\uwh.cmd -Profile Office -Unattended
```

```powershell
.\uwh.cmd -List
```

Was uwh beim Beenden zurückgibt (Exit-Code): [troubleshooting.md](troubleshooting.md#exit-codes).

## Systemprüfung (-Doctor)

```powershell
.\uwh.cmd -Doctor
```

zeigt unter dem Titel „Systemprüfung“:

| Zeile | Was sie zeigt |
|---|---|
| Windows | Edition, Build-Nummer und Prozessortyp, zum Beispiel `Microsoft Windows 11 Pro (Build 26100, AMD64)` |
| PowerShell | Version von Windows PowerShell |
| Administrator | „ja“, wenn uwh mit Administratorrechten läuft, sonst „nein“ |
| winget | wo winget liegt, oder „FEHLT“ |
| Sprache | die Sprache und woher sie kommt: „(wie Windows)“, „(eingestellt)“ in `config\settings.yaml`, oder „(beim Aufruf)“ |
| Ablage | wo Zwischenstände und Protokolle liegen |
| Ordner | wo uwh liegt |
| Netzlaufwerk | nur wenn uwh auf einem Netzlaufwerk liegt: „ja -> erhöht wird \\\\server\\… benutzt“ (der Netzwerkpfad, den Administratorfenster benutzen) |
| git | wo git liegt, oder „fehlt - eigene Repos nur als lokaler Ordner“ |
| Katalog | zum Beispiel „94 Einträge, 16 Kategorien“ – oder „FEHLER: …“, wenn der Katalog nicht lesbar ist |
| Eigene Repos | eine Zeile pro eigenem Repo: Name, „git“ oder „lokal“, und sein Zustand: „aus“, „Ordner fehlt“, „keine config.yaml“ oder „3 Einträge“ (mit „, 1 ersetzen uwh-Einträge“, wenn einige seiner Einträge welche von uwh ersetzen) |
| Fehlerhafte Einträge: | jeder Eintrag, der einen Fehler hat, mit dem Grund. Diese Einträge fehlen im Menü. |

Am Ende, wenn winget fehlt: „winget fehlt. Im Microsoft Store "App Installer" installieren.“

## Was im Katalog steht

16 Kategorien, in dieser Reihenfolge: Grundausstattung, Browser, Büro, Entwicklung, Laufzeitumgebungen, 3D-Druck und
CAD, Medien, ArtCraft, Spiele, Geräte, Fernzugriff und Netzwerk, Virtualisierung, Kommunikation, Sicherheit,
Windows-Funktionen, Windows-Einstellungen. Eigene Kategorien folgen am Ende.

Die aktuelle Liste mit allen Kennungen:

```powershell
.\uwh.cmd -List
```

### Einträge mit Hinweis

Diese Einträge zeigen vor dem Ausführen einen Hinweis in Grau (Version 0.3.0.0):

| Eintrag | Hinweis |
|---|---|
| WinRAR | Testversion, nach 40 Tagen kostenpflichtig. |
| WindowGrid | Läuft nur in Administratorkonten. Bitte sein ungesichertes Auto-Update abschalten. |
| DeepL | Zum Anmelden ist ein kostenloses DeepL-Konto nötig. |
| PhraseExpress | Nur privat kostenlos. Geschäftlich ist eine Lizenz nötig. |
| AusweisApp | Braucht ein Kartenlesegerät oder ein NFC-Smartphone. |
| Docker Desktop | Braucht WSL2. Bitte vorher mit auswählen. |
| C++ Runtimes | Installiert auch die Versionen 2005-2013, die keine Sicherheitsupdates mehr bekommen. |
| .NET Frameworks | Installiert auch .NET 8, das keine Sicherheitsupdates mehr bekommt. |
| Autodesk Fusion | Braucht ein Autodesk-Konto. Nur privat kostenlos, geschäftlich kostenpflichtig. |
| EasyEDA Pro | Braucht zum Aktivieren ein kostenloses EasyEDA-Konto. |
| Steam | Zum Spielen ist ein kostenloses Steam-Konto nötig. |
| Epic Games Launcher | Ein kostenloses Epic-Games-Konto ist nötig. |
| GOG Galaxy | Ein kostenloses GOG-Konto ist nötig. |
| EA app | Ein kostenloses EA-Konto ist nötig. |
| Ubisoft Connect | Ein kostenloses Ubisoft-Konto ist nötig. |
| Battle.net | Ein kostenloses Battle.net-Konto ist nötig. |
| Razer Synapse 4 | Öffnet den Razer-Installer. Bitte dort Installieren klicken. |
| VMware Workstation Pro | Vorher den Installer von support.broadcom.com (kostenloses Konto) nach Downloads laden. |
| Bitdefender Antivirus | Braucht Klicks bei der Installation und ein Bitdefender-Konto. |
| Hyper-V | Nur in Windows Pro und Enterprise verfügbar. |

„C++ Runtimes“ und „.NET Frameworks“ bringen weitere Pakete mit: die C++-Laufzeiten 2005 bis 2013 und die
2015+-Laufzeit für 32-Bit-Programme, sowie .NET 8 und .NET 11. IrfanView kommt mit seinen Plugins.

## Die eingebauten Skripte

Fünf Einträge sind keine Pakete, sondern kleine Skripte, die mit uwh kommen (in `apps\cli-uwh\assets\`).

### Explorer aufräumen (`explorer`)

Kategorie Windows-Einstellungen. Nur Modus Installieren („Einstellungen setzen“). Keine Administratorrechte; es
ändert nur die Einstellungen des angemeldeten Benutzers.

| Frage | Vorschlag |
|---|---|
| Dateiendungen immer anzeigen? | ja |
| Versteckte Dateien anzeigen? | nein |

Es zeigt, was es gesetzt hat („Dateiendungen: sichtbar“, „Versteckte Dateien: ausgeblendet“ …) und „Wirksam nach dem
nächsten Anmelden oder Neustart des Explorers.“

### Energieplan (`energie`)

Kategorie Windows-Einstellungen. Nur Modus Installieren („Energieplan setzen“). Braucht Administratorrechte.

| Frage | Vorschlag |
|---|---|
| Plan: 1 = Ausbalanciert, 2 = Höchstleistung, 3 = Energiesparmodus | 1 |
| Bildschirm aus nach wie vielen Minuten? (0 = nie) | 15 |

Die Bildschirmzeit gilt am Netz und im Akkubetrieb. Ohne gültige Zahl bleibt die Bildschirmzeit, wie sie ist
(„Bildschirmzeit unverändert (keine gültige Zahl angegeben).“). Alte Profile mit den Antworten `ausgewogen`,
`hoechstleistung` oder `energiesparen` gehen weiterhin.

### WindowGrid (`windowgrid`)

Kategorie Grundausstattung. Installieren und Entfernen. Braucht Administratorrechte. WindowGrid ordnet Fenster mit der
Maus auf einem Raster an. Es läuft nur in Administratorkonten.

- Lädt WindowGrid 1.3.1.1 (die letzte Version, vom Mai 2016) aus dem Speicher des Herstellers bei Bitbucket, prüft den
  Download gegen eine feste Prüfsumme und legt `WindowGrid.exe` nach `C:\Program Files\WindowGrid`, mit einer
  Verknüpfung im Startmenü für alle Benutzer.
- Frage „WindowGrid mit Windows starten?“ (Vorschlag: ja). Ja: Eine geplante Aufgabe „WindowGrid“ startet es bei jeder
  Anmeldung eines Administrators, mit vollen Rechten. Nein: Diese Aufgabe wird entfernt.
- Beim ersten Start fragt WindowGrid nach seinem eigenen Setup. Mit **Nein** antworten – uwh erinnert daran: „Beim
  ersten Start die Frage nach dem Setup mit Nein beantworten.“
- WindowGrid holt seine eigenen Updates über eine ungesicherte Verbindung (http). Das in WindowGrid abschalten.
- Entfernen: beendet WindowGrid, entfernt die Aufgabe, die Verknüpfung und den Ordner.

### Autodesk Fusion (`fusion`)

Kategorie 3D-Druck und CAD. Installieren und Entfernen; kein Aktualisieren – Fusion aktualisiert sich bei jedem Start
selbst. Keine Administratorrechte: Fusion wird nur für den angemeldeten Benutzer installiert, wie beim Download von
autodesk.com.

- Lädt den „Fusion Client Downloader“ von Autodesk, prüft, dass er gültig von Autodesk, Inc. signiert ist, und führt
  ihn ohne Fenster aus. Er gilt nur als erledigt, wenn Fusion danach als installiert eingetragen ist.
- Schon installiert: „Autodesk Fusion … ist schon installiert. Es aktualisiert sich bei jedem Start selbst.“
- Entfernen: führt das eigene Deinstallationsprogramm von Fusion ohne Fenster aus.
- Ein Autodesk-Konto ist nötig. Nur privat kostenlos.

### VMware Workstation Pro (`vmwareworkstation`)

Kategorie Virtualisierung. Installieren und Entfernen. Braucht Administratorrechte; ein Neustart kann folgen.

Broadcom gibt den Installer nur nach dem Anmelden heraus, deshalb kann uwh ihn nicht herunterladen:

1. Bei support.broadcom.com anmelden (ein kostenloses Konto) und VMware Workstation Pro für Windows in den Ordner
   **Downloads** laden. Die Datei heißt etwa `VMware-Workstation-Full-26H1-25388281.exe`.
2. uwh starten und VMware Workstation Pro ankreuzen.

uwh nimmt die Datei mit der höchsten Build-Nummer (der Zahl am Ende), startet sie nur, wenn sie gültig von VMware oder
Broadcom signiert ist, und installiert ohne Fenster. Dabei **akzeptiert es die Lizenzbedingungen von VMware** für den
Benutzer und schaltet die automatischen Software-Updates und die Datensammlung von VMware ab. Der Installer startet
Windows nicht von selbst neu; ist ein Neustart nötig, kümmert sich uwh darum.

Schon mit demselben oder einem neueren Build installiert: „VMware Workstation ist schon installiert (Build …).“
Entfernen: mit Windows Installer, ohne Fenster.

# uwh - unknown windows helper

[![Platform](https://img.shields.io/badge/platform-Windows-0078D6?logo=windows&logoColor=white)](#)
[![License: MIT](https://img.shields.io/badge/License-MIT-green.svg)](../../../LICENSE)
[![Donate with PayPal](https://img.shields.io/badge/Donate-PayPal-00457C?logo=paypal&logoColor=white)](https://www.paypal.com/donate/?hosted_button_id=6CDEVZGJWTNQQ)

[English](../README.md) · **Deutsch** · [Français](../fr/README.md) · [Italiano](../it/README.md) · [Español](../es/README.md)

Software für Windows auswählen und in einem Rutsch installieren. Die Auswahl
lässt sich als Profil speichern und auf dem nächsten PC wiederholen.
Das Gegenstück für Windows zu [ulh](../../ulh/README.md).

**Vollständige Dokumentation** auf Deutsch: [index.md](index.md) – andere Sprachen: [../index.md](../index.md).

| Ordner | Zweck | Sprache | Start | Bauen |
|---|---|---|---|---|
| `apps/cli-uwh` | Software auswählen und installieren | PowerShell 5.1 | `apps\cli-uwh\uwh.cmd` | `tools\uwh\build.ps1` (Tests + Release-Zip) |

## Start in 3 Schritten

1. **PowerShell** öffnen: Startmenü, `PowerShell` tippen, Enter.
2. Diese Zeile einfügen, Enter:
   ```powershell
   irm https://raw.githubusercontent.com/sorglos-it/unknown-helper/main/tools/uwh/install.ps1 | iex
   ```
3. Danach genügt ein Doppelklick auf **uwh** auf dem Desktop.

Schon eine Kopie des Ordners da – zum Beispiel `uwh-<version>.zip` aus den
[Releases](https://github.com/sorglos-it/unknown-helper/releases), entpackt? Dann
genügt ein Doppelklick auf **`apps\cli-uwh\uwh.cmd`**.

## Bedienung

uwh spricht Deutsch, Englisch, Französisch, Italienisch und Spanisch – dieselbe
Sprache wie Windows. `L` wechselt die Sprache, und uwh merkt sich die Wahl.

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

| Taste | Wirkung |
|---|---|
| Pfeile | hoch und runter |
| Leertaste | an- und abwählen |
| Enter | weiter |
| `/` | suchen |
| `A` | alle an oder aus |
| `P` | Profil laden |
| `M` | Modus: Installieren → Aktualisieren → Entfernen |
| `L` | Sprache: Deutsch → English → Français → Italiano → Español |
| Esc | beenden |

Eine feste Sprache für einen Lauf, z. B. Französisch: `.\uwh.cmd -Language fr`.

Alle Fragen kommen zuerst. Danach läuft alles von allein durch, auch über einen
Neustart.

## Profile

Nach der Auswahl fragt uwh, ob sie als Profil gespeichert werden soll. Ein
gespeichertes Profil, z. B. „Office“, wieder ausführen – im Ordner `apps\cli-uwh`:

```powershell
.\uwh.cmd -Profile Office
```

Profile liegen in `apps\cli-uwh\data\profiles\`. Kennwörter werden nie gespeichert.

## Eigene Programme

In `apps\cli-uwh\data\eigene\config.yaml` eintragen – oben in der Datei steht, wie.
Übersetzungen sind freiwillig: `description` gilt für jede Sprache,
`descriptionDE`, `descriptionFR` und so weiter ersetzen sie.
`apps\cli-uwh\data\` und `apps\cli-uwh\config\` sind für Eigenes da: Ein Update von
uwh fasst sie nie an.

Mehrere PCs oder ein Team: eigene Repos per git, eingetragen in
`apps\cli-uwh\config\repo.yaml` – genau wie bei ulh.

## Wenn etwas schiefgeht

Im Ordner `apps\cli-uwh`:

```powershell
.\uwh.cmd -Doctor
```

Protokolle liegen in `apps\cli-uwh\data\logs\`.

Braucht Windows 10 oder 11 und winget (gehört zu Windows 11; unter Windows 10
kommt es als „App-Installer“ aus dem Microsoft Store).

## Spenden per PayPal

Spart uwh beim Einrichten eines PCs Zeit, ist eine Spende sehr willkommen. Danke!

[![Donate with PayPal](https://img.shields.io/badge/Donate-PayPal-00457C?logo=paypal&logoColor=white&style=for-the-badge)](https://www.paypal.com/donate/?hosted_button_id=6CDEVZGJWTNQQ)

## Lizenz

[MIT](../../../LICENSE)

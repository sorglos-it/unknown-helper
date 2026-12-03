# uwh - unknown windows helper

[![Platform](https://img.shields.io/badge/platform-Windows-0078D6?logo=windows&logoColor=white)](#)
[![License: MIT](https://img.shields.io/badge/License-MIT-green.svg)](../../../LICENSE)
[![Donate with PayPal](https://img.shields.io/badge/Donate-PayPal-00457C?logo=paypal&logoColor=white)](https://www.paypal.com/donate/?hosted_button_id=6CDEVZGJWTNQQ)

[English](../README.md) · [Deutsch](../de/README.md) · [Français](../fr/README.md) · **Italiano** · [Español](../es/README.md)

Scegliere software per Windows e installarlo in un colpo solo. La selezione si
può salvare come profilo e ripetere sul PC successivo.
La controparte per Windows di [ulh](../../ulh/README.md).

**Documentazione completa** in italiano: [index.md](index.md) – altre lingue: [../index.md](../index.md).

| Cartella | Scopo | Linguaggio | Avvio | Build |
|---|---|---|---|---|
| `apps/cli-uwh` | scegliere e installare software | PowerShell 5.1 | `apps\cli-uwh\uwh.cmd` | `tools\uwh\build.ps1` (test + archivio della release) |

## Avvio in 3 passi

1. Aprire **PowerShell**: menu Start, digitare `PowerShell`, Invio.
2. Incollare questa riga, Invio:
   ```powershell
   irm https://raw.githubusercontent.com/sorglos-it/unknown-helper/main/tools/uwh/install.ps1 | iex
   ```
3. Da quel momento basta un doppio clic su **uwh** sul desktop.

C'è già una copia della cartella – per esempio `uwh-<version>.zip` dalle
[release](https://github.com/sorglos-it/unknown-helper/releases), estratta? Allora
basta un doppio clic su **`apps\cli-uwh\uwh.cmd`**.

## Uso

uwh parla italiano, inglese, tedesco, francese e spagnolo – la stessa lingua di
Windows. `L` cambia la lingua, e uwh ricorda la scelta.

```text
+============================================================================+
|  uwh - unknown windows helper                                    v0.3.0.0  |
+============================================================================+
|  Cosa installare?                                                          |
+============================================================================+
|                                                                            |
|  ESSENZIALI                                                                |
|    [x] 7-Zip                    Comprime ed estrae archivi                 |
|  > [ ] Everything               Trova i file all'istante                   |
|    [x] Notepad++                Editor di testo                 installato |
|                                                                            |
+============================================================================+
|  Frecce Sposta   SPAZIO Seleziona   INVIO Avanti   / Cerca   ESC Esci      |
|  A Seleziona tutti  P Profili  M Modalità: Installa  L Lingua: Italiano    |
|                                                            Selezionati: 2  |
+============================================================================+
```

| Tasto | Azione |
|---|---|
| Frecce | su e giù |
| Spazio | selezionare e deselezionare |
| Invio | avanti |
| `/` | cercare |
| `A` | selezionare o deselezionare tutti |
| `P` | caricare un profilo |
| `M` | modalità: Installa → Aggiorna → Rimuovi |
| `L` | lingua: Deutsch → English → Français → Italiano → Español |
| Esc | uscire |

Una lingua fissa per un'esecuzione, per esempio il francese: `.\uwh.cmd -Language fr`.

Tutte le domande vengono prima. Dopo, tutto procede da solo, anche attraverso un
riavvio.

## Profili

Dopo la selezione, uwh chiede se salvarla come profilo. Per eseguire di nuovo un
profilo salvato, per esempio “Office”, nella cartella `apps\cli-uwh`:

```powershell
.\uwh.cmd -Profile Office
```

I profili si trovano in `apps\cli-uwh\data\profiles\`. Le password non vengono mai
salvate.

## Programmi propri

Aggiungerli in `apps\cli-uwh\data\eigene\config.yaml` – all'inizio del file è
spiegato come. Le traduzioni sono facoltative: `description` vale per ogni
lingua, `descriptionDE`, `descriptionFR` e così via la sostituiscono.
`apps\cli-uwh\data\` e `apps\cli-uwh\config\` restano dell'utente: un
aggiornamento di uwh non li tocca mai.

Più PC o un team: repo propri via git, elencati in
`apps\cli-uwh\config\repo.yaml` – proprio come con ulh.

## Se qualcosa va storto

Nella cartella `apps\cli-uwh`:

```powershell
.\uwh.cmd -Doctor
```

I log si trovano in `apps\cli-uwh\data\logs\`.

Richiede Windows 10 o 11 e winget (incluso in Windows 11; su Windows 10 arriva
come “App Installer” dal Microsoft Store).

## Donare con PayPal

Se uwh fa risparmiare tempo nella configurazione di un PC, una donazione è molto
gradita. Grazie!

[![Donate with PayPal](https://img.shields.io/badge/Donate-PayPal-00457C?logo=paypal&logoColor=white&style=for-the-badge)](https://www.paypal.com/donate/?hosted_button_id=6CDEVZGJWTNQQ)

## Licenza

[MIT](../../../LICENSE)

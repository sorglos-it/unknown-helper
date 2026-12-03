# Installazione

## Requisiti

- **Windows 10 o Windows 11.**
- **Windows PowerShell 5.1.** È incluso in Windows 10 e 11. PowerShell 7 non serve: uwh avvia sempre il Windows
  PowerShell fornito con Windows.
- **winget**, il gestore di pacchetti di Windows. Arriva con l'app “App Installer”. Windows 11 lo ha. Su Windows 10,
  installare “App Installer” dal Microsoft Store se manca.
  Per verificarlo, digitare `winget --version` in PowerShell – oppure avviare uwh con `-Doctor` (vedere [usage.md](usage.md#controllo-del-sistema--doctor)).
- **Internet** per l'installazione, gli aggiornamenti e la maggior parte delle installazioni di programmi.
- **Diritti di amministratore** per la maggior parte dei programmi. Windows li chiede una volta per esecuzione.
- **git** solo se si vogliono scaricare repo personali da un server (vedere
  [settings.md](settings.md#repo-personali)). Senza git tutto il resto funziona.

## Installare con una riga (consigliato)

1. Aprire **PowerShell**: menu Start, digitare `PowerShell`, premere Invio. I diritti di amministratore non servono.
2. Incollare questa riga e premere Invio:
   ```powershell
   irm https://raw.githubusercontent.com/sorglos-it/unknown-helper/main/tools/uwh/install.ps1 | iex
   ```
3. L'installer
   - scarica lo stato attuale del progetto da GitHub come file ZIP (git non serve),
   - lo estrae in `%LOCALAPPDATA%\Programs\uwh` – per esempio `C:\Users\Anna\AppData\Local\Programs\uwh`,
   - crea il collegamento **uwh** sul desktop,
   - avvia uwh.

Da quel momento basta un doppio clic su **uwh** sul desktop.

L'installer parla la lingua di Windows se è tedesco, inglese, francese, italiano o spagnolo, altrimenti l'inglese.

Buono a sapersi: il file ZIP di GitHub contiene l'intero progetto, compreso ulh, l'equivalente per Linux (circa 20 MB
in tutto). uwh usa solo la cartella `apps\cli-uwh`.

## Installare dallo ZIP di una versione

Per una versione precisa, o per un PC senza accesso a Internet durante l'installazione:

1. Scaricare `uwh-<versione>.zip` dalle [release](https://github.com/sorglos-it/unknown-helper/releases).
2. Estrarlo, per esempio in `C:\Tools`.
3. Fare doppio clic su `apps\cli-uwh\uwh.cmd` nella cartella estratta.

In questo modo non viene creato alcun collegamento. uwh funziona da quella cartella e poi si aggiorna da solo da
GitHub come ogni altra installazione, appena ha accesso a Internet (vedere [Aggiornamenti](#aggiornamenti)).

Con un collegamento e nella cartella abituale: avviare l'installer dallo ZIP estratto e indicargli lo ZIP come
sorgente. In PowerShell, nella cartella estratta:

```powershell
powershell -ExecutionPolicy Bypass -File tools\uwh\install.ps1 -Quelle C:\Downloads\uwh-0.3.0.0.zip
```

## Opzioni dell'installer

Queste opzioni funzionano solo quando l'installer viene eseguito come file, come nell'esempio sopra – non con
`irm … | iex`. I nomi sono in tedesco: *Ziel* significa destinazione, *Quelle* significa sorgente.

| Opzione | Cosa fa | Predefinito |
|---|---|---|
| `-Ziel <cartella>` | Installare in questa cartella. | `%LOCALAPPDATA%\Programs\uwh` |
| `-Quelle <ZIP o indirizzo>` | Prendere uwh da questo file ZIP invece che da GitHub: un file locale, un percorso di rete come `\\server\condivisione\uwh.zip`, o un indirizzo https. | il ramo `main` su GitHub |
| `-KeineVerknuepfung` | Non creare il collegamento sul desktop (“nessun collegamento”). | il collegamento viene creato |
| `-KeinStart` | Non avviare uwh alla fine; mostrare invece il comando di avvio (“nessun avvio”). | uwh si avvia |

Esempio per installare più PC da una condivisione di rete, senza collegamento e senza avvio:

```powershell
powershell -ExecutionPolicy Bypass -File \\server\condivisione\uwh-0.3.0.0\tools\uwh\install.ps1 -Quelle \\server\condivisione\uwh-0.3.0.0.zip -KeineVerknuepfung -KeinStart
```

Il collegamento avvia `powershell.exe -NoProfile -ExecutionPolicy Bypass -File "<cartella>\apps\cli-uwh\uwh.ps1"`
nella cartella `apps\cli-uwh`.

### Reinstallare

Eseguire di nuovo l'installer su un'installazione esistente (per ripararla, per esempio) sostituisce i file del
programma, ma non tocca mai ciò che è dell'utente:

- `apps\cli-uwh\data\` – profili, programmi personali, chiavi, registri
- `apps\cli-uwh\config\repo.yaml` – repo personali
- `apps\cli-uwh\config\settings.yaml` – la lingua scelta

Se qualcosa va storto, l'installer mostra un messaggio in parole semplici e, sotto, i dettagli tecnici. I messaggi
sono elencati in [troubleshooting.md](troubleshooting.md#messaggi-dellinstaller).

## Primo avvio

Al primissimo avvio uwh crea i file personali a partire da modelli. I file esistenti non vengono mai sovrascritti.
Tutti i percorsi si trovano in `apps\cli-uwh`:

| File | Creato da | A cosa serve |
|---|---|---|
| `config\repo.yaml` | `config\repo.yaml.example` | repo personali ([settings.md](settings.md#repo-personali)) |
| `config\settings.yaml` | `config\settings.yaml.example` | la lingua ([settings.md](settings.md#lingua)) |
| `data\eigene\config.yaml` | `templates\eigene.yaml` | programmi personali ([settings.md](settings.md#programmi-personali)) |
| `data\profiles\beispiel.yaml` | `templates\beispiel-profil.yaml` | un profilo di esempio – creato solo se la cartella `data\profiles\` non esiste ancora. Se lo si elimina, non torna. |

I commenti di questi file sono in tedesco. (“eigene” significa “propri”, “beispiel” significa “esempio”.)

Poi uwh cerca i programmi già installati e apre il menu: [usage.md](usage.md).

## Aggiornamenti

uwh si mantiene aggiornato da solo. A ogni avvio

1. legge il numero di versione su GitHub (file `apps/cli-uwh/VERSION` nel ramo `main`, aspettando al massimo 8
   secondi),
2. lo confronta con il proprio. Solo se quello su GitHub è più alto, mostra “Download della nuova versione …”,
   scarica il progetto come file ZIP e lo copia sopra l'installazione – anche qui senza toccare `data\`,
   `config\repo.yaml` e `config\settings.yaml`,
3. mostra “Aggiornato alla versione …” e si riavvia con le stesse opzioni.

Senza Internet, o se GitHub non è raggiungibile, uwh si avvia semplicemente con la versione che ha. Se
l'aggiornamento fallisce a metà strada, uwh lo dice e continua con la versione attuale.

Non c'è alcun controllo degli aggiornamenti

- con l'opzione `-NoUpdate`,
- quando un'esecuzione riprende (`-Resume`, per esempio dopo un riavvio),
- con `-Version`, `-Doctor` e `-List` – rispondono prima del controllo,
- in una copia di lavoro git (la cartella del progetto contiene `.git`) – lì aggiorna git,
- quando è stata copiata altrove solo la cartella `apps\cli-uwh`, senza la cartella del progetto attorno – uwh non
  saprebbe dove mettere i nuovi file.

I file che una nuova versione non contiene più non vengono eliminati dall'aggiornamento.

Quale versione è installata? In alto a destra nell'intestazione del menu, oppure:

```powershell
.\uwh.cmd -Version
```

## Rimuovere uwh

Non esiste un programma di disinstallazione. Per rimuovere uwh:

1. Chiudere uwh.
2. Si vogliono conservare i profili? Copiare prima `apps\cli-uwh\data\profiles\` altrove.
3. Eliminare la cartella `%LOCALAPPDATA%\Programs\uwh` – o la cartella in cui uwh è stato estratto.
4. Eliminare il collegamento **uwh** dal desktop.
5. Solo se un'esecuzione è stata interrotta da un riavvio e non è mai terminata: aprire l'Utilità di pianificazione
   ed eliminare le attività il cui nome inizia con `uwh-weiter-` (“weiter” significa “continua”).

I programmi installati da uwh restano installati. Per rimuoverli, usare la modalità **Rimuovi** di uwh prima di
eliminare uwh, oppure Impostazioni di Windows → App.

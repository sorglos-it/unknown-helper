# Impostazioni

Tutti i percorsi di questo file si trovano in `apps\cli-uwh`. Le impostazioni personali sono in `config\` e `data\`.
Un aggiornamento di uwh non le tocca mai.

| File | Contenuto |
|---|---|
| `config\settings.yaml` | la [lingua](#lingua) |
| `data\profiles\<nome>.yaml` | i [profili](#profili) |
| `data\eigene\config.yaml` | i [programmi personali](#programmi-personali) |
| `config\repo.yaml` | i [repo personali](#repo-personali) |
| `data\keys\` | le chiavi SSH per i repo personali |

uwh crea i primi tre file da modelli al primo avvio ([installation.md](installation.md#primo-avvio)). I loro commenti
sono in tedesco.

## Modificare i file

I file sono testo semplice in una forma semplice di YAML. Basta il Blocco note. Salvarli in UTF-8. Le regole:

- Un'impostazione per riga: `nome: valore` – con uno spazio dopo i due punti.
- Rientrare con **spazi**, mai con il tasto Tab. Una tabulazione dà “La riga … contiene una tabulazione. YAML ammette
  solo spazi.”
- Le righe che appartengono a un'impostazione sono rientrate più dell'impostazione.
- Elenchi: ogni elemento su una propria riga, che inizia con `- `. Gli elenchi brevi stanno anche su una riga:
  `[install, update]`.
- `#` inizia un commento – a inizio riga o dopo uno spazio.
- Mettere un testo tra virgolette se contiene `: ` o ` #`, o se inizia con `[`, `"` o `'`:
  `question: "Piano: 1 = Bilanciato"`. Tra virgolette doppie, `\"` è una virgoletta e `\\` una barra rovesciata; tra
  virgolette singole, `''` è un apostrofo.
- `true` e `false` sono sì e no. I numeri sono numeri. Niente, `~` o `null` significa “vuoto”.
- Non riconosciuti: testo su più righe (`|`, `>`), `{chiave: valore}` su una riga, ancore (`&`, `*`).

Dopo una modifica, controllare i file con:

```powershell
.\uwh.cmd -Doctor
```

Gli errori sono elencati sotto “Voci con errori” (vedere
[troubleshooting.md](troubleshooting.md#messaggi-sui-file-del-catalogo)).

## Lingua

File `config\settings.yaml`:

```yaml
language: fr
```

| Impostazione | Significato | Predefinito | Valori ammessi |
|---|---|---|---|
| `language` | lingua di uwh | vuoto = come Windows | `de`, `en`, `fr`, `it`, `es` |

Come uwh sceglie la lingua, vince la prima corrispondenza:

1. `-Language` da riga di comando (solo per questo avvio),
2. `language` in `config\settings.yaml`,
3. la lingua di visualizzazione di Windows,
4. l'inglese, se la lingua di Windows non è nessuna delle cinque.

Il tasto `L` del menu scrive la nuova lingua in questo file. Cambia solo la riga `language:`; i commenti e le altre
righe restano come sono. Un valore errato nel file conta come un valore vuoto.

La lingua decide inoltre

- in quale lingua vengono installati i programmi che esistono in più lingue (Firefox e Thunderbird, per esempio),
- quale lingua parlano gli script di uwh (la ricevono in `UWH_LANG`),
- i commenti in testa a un profilo salvato.

Un'esecuzione che riprende dopo un riavvio mantiene la lingua con cui è iniziata.

Se in una lingua manca un testo, uwh usa quello inglese.

## Profili

Un profilo è un file `data\profiles\<nome>.yaml`. Il nome del file è il nome del profilo: `Office.yaml` si avvia con
`-Profile Office`. Nomi di profilo: lettere (anche accentate), cifre, spazi, `-` e `_`, al massimo 64 caratteri,
iniziando con una lettera o una cifra; non CON, PRN, AUX, NUL, COM0–COM9, LPT0–LPT9.

Esempio – il profilo `beispiel` che uwh crea al primo avvio:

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

| Impostazione | Significato | Predefinito | Valori ammessi |
|---|---|---|---|
| `name` | nome del profilo | – | testo. Solo per chi legge: uwh si basa sul nome del file. |
| `description` | a cosa serve il profilo | – | testo. Solo per chi legge: uwh non lo mostra. |
| `extends` | prendere prima tutto da quest'altro profilo, poi aggiungere questo | – | il nome di un altro profilo |
| `select` | le voci, nell'ordine in cui devono essere eseguite | – | elenco, vedere sotto |
| `options` → `unattended` | eseguire senza alcuna domanda | `false` | sì o no |
| `options` → `continue_on_error` | continuare dopo un passaggio non riuscito | `true` | sì o no. `false` ferma l'esecuzione al primo errore. |
| `options` → `reboot` | cosa fare quando Windows deve riavviarsi | `ask` | `never`, `ask`, `auto` |

### select

Ogni elemento di `select` è o solo un ID, o un blocco con altre informazioni:

```yaml
select:
  - vlc
  - key: explorer
    action: install
    answers:
      ENDUNGEN: ja
```

| Impostazione | Significato | Predefinito | Valori ammessi |
|---|---|---|---|
| `key` | quale voce | – (obbligatorio) | un ID da `.\uwh.cmd -List` |
| `action` | cosa fare | `install` | `install`, `update`, `uninstall` |
| `answers` | risposte alle domande di questa voce | – | `VARIABILE: risposta`, una per riga |

- I nomi delle variabili si trovano nel catalogo (`variable:`, vedere [Domande](#domande)). Per gli script integrati
  sono elencati sotto.
- Le risposte a domande che la voce non pone vengono ignorate.
- Se lo stesso ID compare due volte (anche tramite `extends`), conta l'`action` successiva, e le risposte vengono
  unite.
- Gli ID sconosciuti vengono saltati con un avviso (“La voce sconosciuta '…' viene saltata.”), così come le azioni
  che la voce non ha (“'…' non supporta l'azione '…'.”).

Variabili degli script integrati:

| Voce | Variabile | Domanda | Risposta |
|---|---|---|---|
| `explorer` | `ENDUNGEN` | Mostrare sempre le estensioni dei file? | sì o no |
| `explorer` | `VERSTECKT` | Mostrare i file nascosti? | sì o no |
| `energie` | `PLAN` | Piano: 1 = Bilanciato, 2 = Prestazioni elevate, 3 = Risparmio di energia | `1`, `2` o `3` |
| `energie` | `BILDSCHIRM` | Spegnere lo schermo dopo quanti minuti? (0 = mai) | un numero |
| `windowgrid` | `AUTOSTART` | Avviare WindowGrid con Windows? | sì o no |

### Sì e no

Ovunque si intenda sì o no (`unattended`, `continue_on_error`, risposte alle domande sì/no), uwh capisce:

- sì: `true`, `1`, `y`, `yes`, `j`, `ja`, `o`, `oui`, `s`, `si`, `sí`, `sì`
- no: `false`, `0`, `n`, `no`, `nein`, `non`

I profili salvati usano sempre `ja` e `nein` per le risposte – così le ricevono gli script, qualunque sia la lingua.
Qualsiasi altro valore conta come no in `unattended`, come sì in `continue_on_error`.

### reboot

| Valore | Cosa succede quando un passaggio richiede un riavvio |
|---|---|
| `never` (anche `0` e ogni “no”) | uwh avvisa “Riavvio necessario - saltato. Riavviare più tardi manualmente.” e prosegue. |
| `ask` (anche ogni altro valore) | uwh chiede. In un'esecuzione non presidiata nessuno può rispondere, quindi uwh si riavvia senza chiedere. |
| `auto` (anche `1` e ogni “sì”) | uwh si riavvia senza chiedere. |

Un errore di battitura non porta mai ad `auto`.

### extends

```yaml
name: Office-Contabilita
extends: Office
select:
  - key: firefox
    action: uninstall
```

uwh carica prima `Office`, poi aggiunge questo profilo: le sue voci vengono dopo quelle di `Office`; per lo stesso
ID vince questo profilo. Anche le opzioni vengono prima da `Office` e qui si possono sovrascrivere. Un profilo può
estenderne uno che ne estende un altro, fino a cinque livelli. Un profilo non deve ricondurre a se stesso (“Il
profilo '…' rimanda a se stesso.”).

### Cosa scrive uwh quando salva un profilo

Quando si salva un profilo nel menu, uwh scrive

- commenti in testa, nella lingua di uwh:
  ```yaml
  # Profilo uwh 'Office'
  # Creato il 2026-12-02 14:03
  #
  # Per eseguirlo:  uwh.cmd -Profile Office
  # Per sicurezza le password non vengono salvate.
  ```
- `name`, `select` e `options` con `unattended: false`, `continue_on_error: true`, `reboot: ask`,
- ogni voce come semplice ID, o come blocco con `key`, `action` e `answers` se ha risposte o un'altra azione.

Mai salvate:

- le risposte alle domande di tipo `secret`,
- le risposte il cui nome di variabile contiene `pass`, `pwd`, `kennwort`, `secret`, `token`, `credential`, `geheim`
  o `schluessel`, oppure termina con `key` o `pin` – nel caso in cui una voce del catalogo abbia dimenticato
  `type: secret`.

## Programmi personali

File `data\eigene\config.yaml`. Ha la stessa forma del catalogo di uwh (`assets\catalog.yaml`). Esempio:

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

- Tutto ciò che sta sotto `scripts:` è una voce per ID. Qui l'ID è `treesize`: lettere, cifre, spazi, `-` e `_`, al
  massimo 64 caratteri, iniziando con una lettera o una cifra. I profili usano l'ID.
- **Stesso ID di una voce di uwh:** la voce personale sostituisce quella di uwh.
- `category` qui è facoltativo. Senza, la voce finisce in una categoria con il nome del repo – per questo file “I miei
  programmi” (in inglese “My programs”, vedere `config\repo.yaml`). I nomi delle categorie di uwh funzionano in ogni
  lingua: `Essenziali` è lo stesso di `Essentials`. Un nome nuovo crea una nuova categoria in fondo all'elenco.
- Gli script personali vanno in `data\eigene\scripts\` (vedere [Scrivere uno script](#scrivere-uno-script)).
- Controllare con `.\uwh.cmd -Doctor`. Una voce con errori viene esclusa; tutte le altre funzionano comunque.

Per trovare l'ID di un pacchetto winget: digitare `winget search treesize` in PowerShell e prendere il valore nella
colonna “ID”.

Tecnicamente `data\eigene\` è un repo personale senza indirizzo (vedere [Repo personali](#repo-personali)). Se lo si
toglie da `config\repo.yaml`, il file non viene più letto.

### Campi di una voce

| Campo | Significato | Predefinito | Valori ammessi |
|---|---|---|---|
| `provider` | come viene installato ([dettagli](how-it-works.md#modalità-di-installazione)) | – (obbligatorio) | `winget`, `msstore`, `feature`, `capability`, `url`, `psmodule`, `script` |
| `id` | ID del pacchetto (winget, msstore), nome della funzionalità di Windows (feature), del componente (capability) o del modulo (psmodule) | – (obbligatorio per questi cinque) | lettere, cifre e `.` `_` `~` `+` `-`, iniziando con una lettera o una cifra |
| `name` | nome nel menu | l'ID | testo. In una finestra a tutta larghezza stanno 24 caratteri. |
| `description` | breve descrizione nel menu | vuoto | testo. In una finestra a tutta larghezza stanno 31 caratteri. |
| `category` | categoria | nel catalogo di uwh: obbligatorio; nei file personali: il nome del repo | testo |
| `scope` | per tutti gli utenti, o solo per l'utente connesso | `machine` | `machine`, `user` |
| `admin` | richiede i diritti di amministratore | `feature`, `capability`, `url`: sì; `winget`, `msstore`, `psmodule`: sì con `scope: machine`, no con `scope: user`; `script`: no | `true`, `false` |
| `reboot` | annunciare nel riepilogo che può servire un riavvio | – | `required` |
| `recommended` | selezionare nel menu se non installato | `false` | `true`, `false` |
| `note` | nota mostrata in grigio prima del passaggio | – | testo |
| `with` | altri pacchetti che vengono installati, aggiornati e rimossi insieme a `id` | – | elenco di ID di pacchetti; solo con `winget` e `msstore` |
| `url` | indirizzo di download | – (obbligatorio per `url`) | un indirizzo `https://` |
| `sha256` | checksum del download | – (obbligatorio per `url`) | 64 caratteri 0–9 e A–F |
| `args` | opzioni che fanno girare il programma di installazione scaricato senza finestre | `/S` per un .exe, `/qn /norestart` per un .msi | testo |
| `file` | nome del file dello script | – (obbligatorio per `script`) | `nome.ps1`, senza cartella |
| `actions` | quali azioni offre la voce, con domande se necessario | tutte le azioni del provider | vedere [Azioni](#azioni) |

`reboot: required` cambia solo il riepilogo. Se Windows si riavvia davvero dipende da cosa segnala il passaggio
([usage.md](usage.md#riavvio)).

### Traduzioni

I testi senza indicazione di lingua valgono per ogni lingua che non ha un testo proprio. Una traduzione riceve il
codice della lingua in maiuscolo alla fine del nome del campo:

```yaml
    description: Text editor
    descriptionDE: Texteditor
    descriptionFR: Éditeur de texte
```

Funziona per `name`, `description`, `category`, `note`, `id`, e per `description` e `question` nelle azioni. Codici:
`DE`, `EN`, `FR`, `IT`, `ES`.

Un `id` separato per lingua serve solo quando il produttore offre un pacchetto per lingua, come Mozilla:
`id: Mozilla.Firefox`, `idDE: Mozilla.Firefox.de`. Installa prende il pacchetto della lingua attuale; Aggiorna e
Rimuovi trovano quello installato, qualunque sia la sua lingua.

### Azioni

Quali azioni offre un provider di per sé:

| Provider | Installa | Aggiorna | Rimuovi |
|---|---|---|---|
| `winget`, `msstore`, `psmodule` | sì | sì | sì |
| `feature`, `capability` | sì | – | sì |
| `url` | sì | – | – |
| `script` | sì | – | – |

I nomi interni sono `install`, `update` e `uninstall`. Con `actions` una voce offre solo le azioni elencate:

```yaml
    actions: [install, update]
```

Uno script può offrirle tutte e tre; uwh passa il nome dell'azione allo script. La `description` di un'azione viene
letta, ma al momento non viene mostrata da nessuna parte.

### Domande

Le domande appartengono a un'azione:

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

| Campo | Significato | Predefinito | Valori ammessi |
|---|---|---|---|
| `question` | la domanda; si può tradurre (`questionIT` …) | – | testo |
| `variable` | nome con cui lo script riceve la risposta | – (obbligatorio) | lettere, cifre e `_`, senza cifra iniziale |
| `type` | tipo di domanda ([usage.md](usage.md#domande)) | `text` | `text`, `yesno`, `secret` |
| `default` | proposta | – | testo; per `yesno` sì o no |

Solo gli script ricevono le risposte. Le domande nelle voci di altri provider vengono poste, ma non hanno effetto.

### Scrivere uno script

Il modello è `templates\script-template.ps1` (commenti in tedesco). Mettere il proprio script in
`data\eigene\scripts\` (o accanto al `config.yaml` del proprio repo) e aggiungere una voce con `provider: script` e
`file: nome.ps1`.

Come lo chiama uwh:

```text
powershell.exe -NoProfile -ExecutionPolicy Bypass -File <script> -Action install
```

- `-Action` è `install`, `update` o `uninstall`.
- Gira in un processo a sé – con i diritti di amministratore se l'esecuzione li ha.
- Le risposte arrivano come variabili d'ambiente: `$env:ORDNER`. Le risposte alle domande sì/no sono sempre `ja` o
  `nein`.
- `$env:UWH_LANG` contiene la lingua di uwh: `de`, `en`, `fr`, `it` o `es`.
- Lo script riceve solo le variabili che la sua voce chiede in questa azione – nulla di ciò che un profilo aggiunge in
  più.
- Codice di uscita `0`: fatto. `3010`: fatto, Windows deve riavviarsi – uwh si riavvia e prosegue. Qualsiasi altro:
  non riuscito.
- Tutto ciò che lo script scrive viene mostrato in grigio dopo la sua fine.
- In caso di errore uwh mostra la prima riga significativa dell'output di errore (al massimo 90 caratteri) e il
  codice. Un messaggio scritto con `throw` compare senza il nome della funzione davanti; con `Write-Error` dentro una
  funzione, il nome della funzione viene prima (“Invoke-Install : …”).
- Non chiedere nulla dentro lo script: il suo output compare solo alla fine, nessuno vedrebbe la domanda. Le domande
  vanno nel catalogo – così uwh le pone in anticipo e può salvarle nei profili.

## Repo personali

Per più PC o un team: una cartella con il proprio `config.yaml` (stessa forma del catalogo) e una cartella
`scripts\`, scaricata con git o riempita a mano. Ogni repo è una cartella sotto `data\`. Le sue voci compaiono nel
menu come quelle di uwh.

File `config\repo.yaml`:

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

### Impostazioni di un repo

| Impostazione | Significato | Predefinito | Valori ammessi |
|---|---|---|---|
| chiave (qui `firma`) | ID del repo | – | lettere, cifre, spazi, `-`, `_`, al massimo 64 caratteri |
| `name` | nome; anche la categoria per le sue voci che non ne hanno una. Si può tradurre (`nameIT` …). | la chiave | testo |
| `url` | da dove git scarica il repo | vuoto: una cartella locale da riempire da sé | `https://…`, `ssh://…`, `git@host:…`, `file:///…` – mai `http://` |
| `path` | nome della cartella sotto `data\` | la chiave | un semplice nome di cartella, non `profiles`, `keys`, `state` o `logs` |
| `enabled` | mostrare le sue voci; se la cartella manca e `url` è impostato, scaricarla | disattivato | interruttore |
| `auto_update` | aggiornarlo con git a ogni avvio | disattivato | interruttore |
| `auth_method` | come accedere | `none` | `none`, `ssh`, `https_token`, `https_basic` |
| `ssh_key` | file della chiave per `ssh` | le solite chiavi SSH | un nome di file, cercato in `data\keys\` e poi in `%USERPROFILE%\.ssh\`; oppure un percorso completo |
| `token` | token di accesso per `https_token` | – | scrivere `${NOME}`, vedere sotto |
| `username`, `password` | per `https_basic` | – | scrivere `${NOME}`, vedere sotto |

**Gli interruttori** funzionano con la loro presenza: `enabled:` senza valore è attivo. `false`, `no`, `nein`, `0`,
`off` o `aus` lo disattivano. Se manca, è disattivato.

### update_settings

| Impostazione | Significato | Predefinito | Valori ammessi |
|---|---|---|---|
| `auto_update_on_start` | scaricare e aggiornare i repo a ogni avvio | attivo (anche se manca) | interruttore |
| `retry_on_failure` | tentativi per il primo scaricamento | `3` | da `1` a `10` |
| `retry_delay_seconds` | pausa tra i tentativi | `5` | da `0` a `60` |

I valori fuori intervallo contano come il predefinito. L'aggiornamento di un repo già presente viene tentato una
volta; se fallisce, uwh prosegue con la copia che ha.

### Quando vengono scaricati i repo

A ogni avvio normale – non con `-NoUpdate`, `-Resume`, `-Doctor`, `-List` o `-Version`:

| Situazione | Cosa fa uwh |
|---|---|
| cartella presente, è una copia git, `auto_update` attivo, `url` impostato | `git pull` (solo avanzamento rapido) |
| cartella presente, negli altri casi | niente |
| cartella mancante, `enabled` attivo, `url` impostato | `git clone` |
| cartella mancante, negli altri casi | niente |

Senza git i repo locali funzionano comunque. I repo con un indirizzo non vengono allora scaricati, e uwh avvisa una
volta.

### Password e token

Non scrivere mai un token o una password in `repo.yaml`. Scrivere invece `${NOME}` e impostare una variabile
d'ambiente `NOME`:

```yaml
    auth_method: https_token
    token: ${UWH_TOKEN}
```

uwh sostituisce `${NOME}` con il valore della variabile d'ambiente quando esegue git. Funziona in `token`,
`username`, `password` e `ssh_key`.

- `https_token`: il token viene inviato come nome utente, con una password vuota (così GitHub accetta i token).
- `https_basic`: nome utente e password.
- uwh li passa a git tramite l'ambiente, non nell'indirizzo. Così non finiscono né in `.git\config` del repo
  scaricato, né nell'elenco dei processi in esecuzione. Serve git 2.31 o più recente.
- `ssh`: git non aspetta mai un input. La chiave di un server mai contattato prima viene accettata automaticamente al
  primo contatto.

Le chiavi SSH vanno in `data\keys\`.

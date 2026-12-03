# Risoluzione dei problemi

## Primi passi

1. Eseguire il controllo del sistema nella cartella `apps\cli-uwh`:
   ```powershell
   .\uwh.cmd -Doctor
   ```
   Mostra se winget è presente, quale lingua è impostata, e ogni voce con errori ([usage.md](usage.md#controllo-del-sistema--doctor)).
2. Leggere il registro dell'esecuzione. Il suo percorso viene mostrato alla fine dell'esecuzione (“Registro: …”); tutti
   i registri si trovano in `apps\cli-uwh\data\logs\`. Le righe con `[CMD]` e `[OUT]` mostrano cosa hanno fatto
   davvero winget o uno script ([how-it-works.md](how-it-works.md#registri)).
3. Avviare di nuovo l'esecuzione. I passaggi già fatti mostrano INFO (“Già installato”) e non costano tempo.

Nelle tabelle seguenti, `{0}`, `{1}` e `{2}` stanno per nomi, numeri o testi che uwh inserisce.

## Problemi frequenti

### winget non è presente

winget arriva con l'app “App Installer”. Aprire il Microsoft Store, cercare “App Installer”, installarla o
aggiornarla. Poi verificare con `winget --version`. Su Windows 10 senza Microsoft Store (alcune edizioni aziendali o
LTSC), winget va installato in altro modo – uwh non può farlo.

### La finestra si chiude subito, oppure Windows rifiuta di eseguire lo script

Avviare uwh con `uwh.cmd` o con il collegamento sul desktop, non con un doppio clic su `uwh.ps1`. Entrambi avviano
PowerShell con “ExecutionPolicy Bypass”. Dopo un errore uwh aspetta un tasto, così il messaggio resta leggibile.

### Invio non fa nulla

Non è selezionato nulla. Selezionare almeno una voce con Spazio.

### Una voce manca nel menu

- La modalità: in Aggiorna e Rimuovi compaiono solo le voci che lo permettono ([usage.md](usage.md#modalità)).
  Premere `M`.
- È attiva una ricerca: la seconda riga mostra “Ricerca: …”. Premere Esc.
- La voce ha un errore: `-Doctor` la elenca sotto “Voci con errori”.
- Una voce personale: il suo repo è attivato (`enabled:`) in `config\repo.yaml`, e nella sua cartella c'è un
  `config.yaml`? `-Doctor` mostra lo stato di ogni repo.

### La colonna installato non compare

- La finestra è troppo stretta: allargarla ad almeno circa 73 caratteri.
- uwh è stato avviato con `-NoScan`.
- La voce non è un programma winget o del Microsoft Store. Per funzionalità, componenti di Windows, script e simili,
  uwh controlla solo durante l'esecuzione.

### uwh non si aggiorna

Vedere [installation.md](installation.md#aggiornamenti): niente Internet, `-NoUpdate`, una copia di lavoro git, oppure
`apps\cli-uwh` è stata copiata fuori dalla cartella del progetto. La versione è mostrata nell'intestazione del menu e
con `-Version`.

### Un programma non si installa

- Leggere il motivo dopo ERRORE e le righe `[OUT]` nel registro.
- Provare la stessa cosa con winget a mano, in PowerShell come amministratore, per esempio:
  `winget install --id Mozilla.Firefox --exact --source winget`
- Alcuni programmi di installazione vogliono clic anche quando devono girare senza finestre (Razer Synapse,
  Bitdefender). La nota della voce lo dice. Fare attenzione a finestre dietro quella di uwh.
- Gli ID dei pacchetti cambiano: i produttori rinominano o ritirano pacchetti. Allora la voce del catalogo va
  aggiornata.

### L'aggiornamento dice Già aggiornato, ma esiste una versione più recente

uwh non sa distinguere “niente da aggiornare” da “l'aggiornamento non è riuscito”: quando `winget upgrade` non termina
con successo, uwh mostra “Già aggiornato” per un programma installato. Il registro mostra cosa ha detto davvero winget.

### Il PC si è riavviato senza chiedere

L'esecuzione era non presidiata (`-Unattended` o `unattended: true`) e il profilo aveva `reboot: ask` o
`reboot: auto`. In un'esecuzione non presidiata, `ask` non può chiedere e riavvia. Usare `reboot: never` se il PC non
deve riavviarsi ([settings.md](settings.md#reboot)).

### Dopo il riavvio uwh non ha proseguito

- Accedere con lo **stesso** account che ha avviato l'esecuzione. La ripresa parte solo all'accesso di quell'account.
- Cercare nell'Utilità di pianificazione un'attività `uwh-weiter-<id>`. La parte dopo `uwh-weiter-` è l'ID
  dell'esecuzione.
- Avviare la ripresa a mano nella cartella `apps\cli-uwh`:
  ```powershell
  .\uwh.cmd -Resume <id>
  ```
- Gli stati intermedi vengono conservati per 30 giorni. Dopo, l'esecuzione non può più riprendere – avviarla di nuovo.

### Diritti di amministratore da un altro account

Se Windows chiede **nome e password** di un amministratore e si inserisce un altro account, l'esecuzione avviene con
quell'altro account. Allora:

- Le risposte non si possono leggere: i passaggi con risposte falliscono con “Risposte non leggibili - i diritti di
  amministratore provenivano da un altro account.” Le risposte sono cifrate per l'account che ha avviato uwh.
- Le impostazioni per “l'utente connesso” (Sistemare Esplora file, Autodesk Fusion, programmi con `scope: user`)
  finiscono nell'altro account. Questo deriva da come funziona Windows e **non è stato provato** con uwh.
- Dopo un riavvio, la ripresa aspetta che acceda l'altro account (anche questo **non provato**).

Meglio: lavorare con un account che sia esso stesso amministratore, e rispondere “Sì” alla domanda di Windows.

### uwh si trova su un'unità di rete

Funziona. Windows non dà alle finestre con diritti di amministratore le unità di rete dell'utente, per questo uwh lì
usa il percorso di rete (`\\server\condivisione\…`). `-Doctor` lo mostra alla voce “Unità di rete”. L'account con
diritti di amministratore deve poter leggere e scrivere in quella condivisione.

### Domande e profili

- Un'esecuzione non presidiata salta un passaggio la cui domanda non ha né risposta né proposta: “{0} viene saltato -
  Nessuna risposta per: {1}” nell'avviso, e il passaggio conta come non riuscito. Aggiungere la risposta al profilo
  (`answers`), o eseguire senza `-Unattended`.
- Le risposte segrete non sono mai nei profili. In un'esecuzione non presidiata, un passaggio del genere viene sempre
  saltato – salvo che il catalogo abbia una proposta per esso.

## Messaggi

### All'avvio

| Messaggio | Causa | Cosa fare |
|---|---|---|
| “Lingua sconosciuta '{0}'. Disponibili: {1}” | `-Language` con un valore diverso da de, en, fr, it, es. | Usare uno dei cinque codici. |
| “ID di esecuzione non valido.” | `-Resume` con caratteri che un ID di esecuzione non ha mai. | Copiare l'ID esattamente dal messaggio o dal nome dell'attività. |
| “Nessuna esecuzione trovata con l'ID '{0}'.” | Lo stato intermedio di questa esecuzione non esiste (più): conclusa, più vecchia di 30 giorni, o un'altra cartella dati. | Avviare di nuovo l'esecuzione. |
| “Catalogo: {0}” | Una voce o un file di un catalogo ha un errore; {0} lo indica. La voce viene esclusa. | Vedere [Messaggi sui file del catalogo](#messaggi-sui-file-del-catalogo). |
| “Nessuna selezione.” | Nessuna delle voci selezionate può essere eseguita (tutte sconosciute, per esempio). | Selezionare voci che esistono. |
| “Il profilo non contiene nulla da eseguire.” | Tutte le voci del profilo sono sconosciute o non supportano l'azione. | Controllare gli ID con `-List`. |
| “Annullato.” | Si è risposto “No” a “Avviare ora?”. Non è stato cambiato nulla. | – |

### Menu e inserimento

| Messaggio | Causa | Cosa fare |
|---|---|---|
| “Nessun risultato. ESC cancella la ricerca.” | Nessuna voce corrisponde alla parola cercata in questa modalità. | Esc, poi cercare di nuovo, o cambiare modalità. |
| “Rispondere con s o n.” | Una domanda sì/no ha ricevuto un'altra risposta. | Digitare s o n (o la parola della propria lingua). |
| “Serve una risposta per continuare.” / “Annullare con Ctrl+C.” | Una domanda di testo senza proposta ha ricevuto una risposta vuota. | Digitare una risposta. Ctrl+C chiude uwh; non è ancora stato installato nulla. |

### Profili

| Messaggio | Causa | Cosa fare |
|---|---|---|
| “Il profilo '{0}' non esiste.” | Non c'è alcun file `data\profiles\{0}.yaml`. Sotto, uwh elenca i “Profili disponibili:”, o dice “Ancora nessun profilo.” | Controllare il nome. Maiuscole e minuscole non contano. |
| “Il profilo '{0}' è vuoto.” | Il file è vuoto o contiene solo commenti. | Aggiungere `select:` con delle voci. |
| “Il nome profilo '{0}' non è consentito.” | Il nome contiene caratteri non consentiti, o è un nome riservato come CON. | “Consentiti: lettere, cifre, spazi, - e _ (al massimo 64 caratteri).” |
| “Il profilo '{0}' rimanda a se stesso.” | `extends` gira in cerchio. | Togliere un `extends`. |
| “Troppi profili annidati.” | Più di cinque profili si estendono a vicenda. | Accorciare la catena. |
| “Voce in 'select' senza 'key'.” | Un blocco in `select` non ha la riga `key:`. | Aggiungere `key:` o scrivere solo l'ID. |
| “La voce sconosciuta '{0}' viene saltata.” | Un ID del profilo non è nel catalogo. | Controllare con `-List`. Il repo personale con questa voce è attivato? |
| “'{0}' non supporta l'azione '{1}'.” | La voce {0} non può fare {1} (per esempio `uninstall` per “.NET Frameworks”). | Cambiare `action`. |

### Domande

| Messaggio | Causa | Cosa fare |
|---|---|---|
| “{0} viene saltato - {1}” con {1} = “Nessuna risposta per: {0}” | Esecuzione non presidiata, una domanda senza risposta e senza proposta. Il passaggio conta come non riuscito. | Vedere [Domande e profili](#domande-e-profili). |

### L'esecuzione

| Messaggio | Causa | Cosa fare |
|---|---|---|
| “Per l'installazione servono i diritti di amministratore.” | Informazione prima che Windows chieda. | Rispondere “Sì” nella finestra di Windows. |
| “Impossibile continuare senza diritti di amministratore.” | Alla domanda di Windows si è risposto “No” o la si è chiusa. Non è stato cambiato nulla. Codice di uscita 2. | Avviare di nuovo e rispondere “Sì”. Oppure selezionare solo voci che non richiedono diritti. |
| “Risposte non leggibili - i diritti di amministratore provenivano da un altro account.” | Vedere [Diritti di amministratore da un altro account](#diritti-di-amministratore-da-un-altro-account). | Avviare di nuovo in un account amministratore. |
| “Non è più nel catalogo” | Un'esecuzione interrotta riprende, ma la voce non è più nel catalogo (un aggiornamento l'ha tolta, o il suo repo è disattivato). | Compare nel resoconto finale. Installarla in altro modo, o riattivare il repo. |

### Riavvio

| Messaggio | Causa | Cosa fare |
|---|---|---|
| “Windows deve riavviarsi per il passaggio successivo.” / “Riavviare ora e poi continuare automaticamente?” | Un passaggio richiede un riavvio. | Salvare il proprio lavoro, poi Invio. Oppure “n” per riavviare più tardi da sé. |
| “Windows si riavvia tra 10 secondi...” | Segue il riavvio. | Salvare subito il proprio lavoro. |
| “D'accordo - uwh proseguirà da solo dopo il prossimo riavvio.” | Si è scelto di riavviare più tardi. | Riavviare quando conviene, e accedere con lo stesso account. |
| “Riavvio necessario - saltato. Riavviare più tardi manualmente.” | Il profilo dice `reboot: never`. L'esecuzione continua. | Riavviare Windows quando l'esecuzione è finita. |
| “Impossibile continuare automaticamente. Dopo il riavvio:  uwh.cmd -Resume {0}” | Non è stato possibile creare l'attività pianificata. | Dopo il riavvio, eseguire il comando mostrato in `apps\cli-uwh`. |

### Risultati di un passaggio

| Messaggio | Etichetta | Significato |
|---|---|---|
| “Riavvio necessario” | OK | Fatto; Windows deve riavviarsi. |
| “Già installato” | INFO | winget ha segnalato un problema, ma il pacchetto è installato. |
| “Già aggiornato” | INFO | Niente da aggiornare – oppure l'aggiornamento non è riuscito, vedere [sopra](#laggiornamento-dice-già-aggiornato-ma-esiste-una-versione-più-recente). |
| “Non installato” | INFO | Aggiorna o Rimuovi di qualcosa che non è installato. |
| “Già attivo” / “Non attivo” | INFO | La funzionalità di Windows è già attiva / già disattivata. |
| “Già presente” / “Non presente” | INFO | Il componente di Windows o il modulo PowerShell c'è già / non c'è. |

| Messaggio | Causa | Cosa fare |
|---|---|---|
| “winget non è presente. Installare "App Installer" dal Microsoft Store.” | winget non è stato trovato, né nel percorso di ricerca né nella cartella delle app di Windows. | Vedere [winget non è presente](#winget-non-è-presente). |
| “L'azione '{0}' non è disponibile qui.” | La modalità di installazione non supporta questa azione (per esempio Aggiorna per una funzionalità di Windows). | Usare un'altra azione. |
| “{testo} (Code {0})” o “winget restituisce il codice {0}” | winget non è riuscito. Il testo è l'ultima riga scritta da winget; se manca, solo il codice. | Vedere [Un programma non si installa](#un-programma-non-si-installa). |
| “Link https non valido.” | Download diretto con un indirizzo che non è https. | Correggere `url` nella voce. |
| “Il checksum non corrisponde. Download scartato.” | Il file scaricato non è quello descritto dalla voce. Non è stato avviato nulla. | Download cambiato presso il produttore: la voce ha bisogno di un nuovo `sha256`. Se non ci si aspettava un cambiamento, non fidarsi del file. |
| “Il programma di installazione restituisce il codice {0}” | Il programma di installazione scaricato è terminato con questo codice. | Cercare il codice di quel programma; controllare `args`. |
| “Provider NuGet mancante: {0}” | I moduli PowerShell richiedono il provider NuGet, e non è stato possibile installarlo. | Controllare la connessione a Internet; provare a mano `Install-PackageProvider -Name NuGet`. |
| “Script non trovato: {0}” | Il file dello script non è né accanto al catalogo né nella sua cartella `scripts\`. | Mettere lì il file, o correggere `file`. |
| “Lo script restituisce il codice {0}” | Lo script non è riuscito, senza un testo di errore. | Guardare le righe `[OUT]` nel registro. |
| “{testo} (Code {0})” | Uno script non è riuscito; il testo è la prima riga significativa del suo output di errore. | Leggere il testo; l'output completo è nel registro. |

### Messaggi sui file del catalogo

Compaiono come “Catalogo: …” all'avvio e sotto “Voci con errori” in `-Doctor`. Quasi tutti iniziano con l'ID della
voce, e per i repo personali con il nome del repo.

| Messaggio | Causa | Cosa fare |
|---|---|---|
| “Catalogo non trovato: {0}” | Manca `assets\catalog.yaml` – l'installazione è danneggiata. | Reinstallare uwh ([installation.md](installation.md#reinstallare)). |
| “Il catalogo non ha una sezione 'scripts'.” | Il catalogo di uwh non ha `scripts:`. | Reinstallare uwh. |
| “La voce è vuota.” | Una voce non ha campi. | Aggiungere i campi o togliere l'ID. |
| “L'ID '{0}' contiene caratteri non consentiti.” | Un ID, un `id` o un pacchetto in `with` contiene caratteri diversi da lettere, cifre e `. _ ~ + -` (ID delle voci: lettere, cifre, spazi, `-`, `_`). | Correggere il nome. |
| “Manca il campo 'provider'.” | La voce non ha `provider`. | Aggiungerne uno ([settings.md](settings.md#campi-di-una-voce)). |
| “provider '{0}' sconosciuto.” | `provider` ha un valore che uwh non conosce. | winget, msstore, feature, capability, url, psmodule o script. |
| “Manca il campo 'id' per il provider '{0}'.” | winget, msstore, feature, capability e psmodule richiedono un `id`. | Aggiungere `id`. |
| “Il campo 'url' manca o non è un link https.” | Provider url senza un indirizzo https valido. | Correggere `url`. |
| “Il campo 'sha256' manca o non è valido - senza checksum non viene scaricato nulla.” | Provider url senza un checksum valido (64 caratteri 0–9, A–F). | Aggiungere il checksum: `Get-FileHash <file>` in PowerShell. |
| “Manca il campo 'file' per il provider 'script'.” | Provider script senza `file`. | Aggiungere `file: nome.ps1`. |
| “Il nome file '{0}' non deve contenere un percorso.” | `file` contiene `\`, `/` o `..`. | Solo il nome del file. |
| “Il nome file '{0}' deve terminare con .ps1.” | `file` non è uno script PowerShell. | Rinominarlo. |
| “Il campo 'scope' deve essere 'machine' o 'user'.” | Un altro valore in `scope`. | Correggerlo. |
| “Azione senza 'name'.” | Un blocco in `actions` non ha `name:`. | Aggiungere `name: install` (o update, uninstall). |
| “Domanda senza 'variable'.” | Una domanda in `prompts` non ha `variable:`. | Aggiungerla. |
| “Il nome di variabile '{0}' non è consentito.” | Il nome della variabile contiene caratteri diversi da lettere, cifre e `_`, o inizia con una cifra. | Rinominarla. |
| “Tipo di domanda sconosciuto '{0}'.” | `type` non è text, yesno o secret. | Correggerlo. |
| “Il campo 'with' funziona solo con il provider winget o msstore.” | `with` in una voce di un altro provider. | Togliere `with`, o creare voci separate. |
| “Il file '{0}' contiene errori: {1}” | Un file YAML non si può leggere; {1} dice perché. Un catalogo personale o `repo.yaml` viene allora escluso; un profilo non viene eseguito; se è il catalogo di uwh, uwh si ferma (codice di uscita 1). | Correggere la riga indicata in {1}. |
| “La riga {0} contiene una tabulazione. YAML ammette solo spazi.” | Un carattere di tabulazione nel file. | Sostituire le tabulazioni con spazi. |
| “Riga {0}: '{1}' non è una voce valida.” | Una riga senza `nome: valore` dove ce ne vuole una. | Controllare i due punti e il rientro ([settings.md](settings.md#modificare-i-file)). |

### Repo personali

| Messaggio | Causa | Cosa fare |
|---|---|---|
| “L'ID contiene caratteri non consentiti.” | La chiave di un repo in `repo.yaml` contiene caratteri diversi da lettere, cifre, spazi, `-`, `_`. | Rinominarla. |
| “path '{0}' deve essere un semplice nome di cartella.” | `path` contiene un separatore di cartelle o altri caratteri. | Solo un nome di cartella: il repo sta sempre in `data\`. |
| “path '{0}' è riservato a uwh.” | `path` è `profiles`, `keys`, `state` o `logs`. | Scegliere un altro nome. |
| “url '{0}' non è un indirizzo consentito (https, ssh, git@... o file:///).” | Per esempio `http://`. | Usare https o ssh. |
| “auth_method '{0}' non esiste.” | Un valore diverso da none, ssh, https_token, https_basic. | Correggerlo. |
| “git non è presente - i repo personali in rete non vengono scaricati. I repo locali funzionano comunque.” | Un repo ha un `url`, ma git non è installato. | Installare git (per esempio con uwh: categoria Sviluppo), o riempire la cartella a mano. |
| “Scaricamento del repo personale '{0}'...” / “Aggiornamento del repo personale '{0}'...” | Informazione all'avvio. | – |
| “Impossibile scaricare il repo personale '{0}'. Controllare indirizzo e accesso in config\repo.yaml.” | `git clone` non è riuscito dopo tutti i tentativi. | Controllare `url`, i diritti di accesso, la chiave o il token. Provare a mano `git clone <url>`. |
| “Impossibile aggiornare il repo personale '{0}' - uwh continua con la copia esistente.” | `git pull` non è riuscito – niente rete, o modifiche locali nella cartella del repo. | Niente di urgente. Per fare pulizia, eliminare la cartella; verrà scaricata di nuovo al prossimo avvio. |

In `-Doctor`, un repo può mostrare: “disattivato” (non attivato), “cartella mancante” (non ancora scaricato, o un repo
locale senza la sua cartella), “nessun config.yaml” (la cartella non ha un file di catalogo), “voci: {0}”, “, {0} in
sostituzione di voci di uwh”.

### Aggiornamento automatico

| Messaggio | Causa | Cosa fare |
|---|---|---|
| “Download della nuova versione {0} (attuale: {1})...” | Su GitHub c'è una versione più recente. | Aspettare. |
| “Aggiornato alla versione {0}.” | Fatto; uwh si riavvia. | – |
| “Aggiornamento non riuscito - uwh continua con la versione attuale.” | Download o copia non riusciti (niente rete, cartella bloccata, disco pieno). | Niente di urgente – uwh riprova al prossimo avvio. Se continua a fallire: reinstallarlo. |

### Controllo del sistema

| Messaggio | Causa | Cosa fare |
|---|---|---|
| “MANCANTE” accanto a winget, e “winget non è presente. Installare "App Installer" dal Microsoft Store.” | Niente winget. Codice di uscita 1. | Vedere [winget non è presente](#winget-non-è-presente). |
| “mancante - repo personali solo come cartella locale” accanto a git | git non è installato. | Serve solo per i repo personali da un server. |
| “ERRORE: {0}” accanto a Catalogo | Il catalogo non si può leggere affatto. | Leggere {0}; se è il catalogo di uwh, reinstallare uwh. |

### Messaggi dell'installer

L'installer (`tools\uwh\install.ps1`) mostra “Installazione non riuscita.” e poi uno di questi, più “Dettagli tecnici:
…”:

| Messaggio | Causa | Cosa fare |
|---|---|---|
| “Occorre almeno Windows PowerShell 5.1.” | Un Windows PowerShell molto vecchio. | Aggiornare Windows. |
| “uwh non è stato trovato all'indirizzo indicato.” – “Possibili cause:” – “il repository non è (ancora) pubblico” – “l'indirizzo nello script non è più valido” | L'indirizzo di download risponde “non trovato” (404). | Controllare l'indirizzo, o usare lo ZIP della versione. |
| “Accesso negato. Probabilmente il repository non è pubblico.” | Il server rifiuta (401/403). | Usare lo ZIP della versione. |
| “Nessuna connessione a Internet, oppure il server non è raggiungibile.” | Nessuna risoluzione dei nomi – niente rete. | Controllare la connessione; oppure usare `-Quelle` con uno ZIP. |
| “Impossibile stabilire la connessione sicura.” – “Di solito la causa è un firewall o un antivirus che controlla la connessione.” | TLS non è riuscito. | Chiedere a chi gestisce il firewall o l'antivirus. |
| “Non è consentito scrivere nella cartella di destinazione.” – “uwh è aperto? In tal caso, chiuderlo prima.” | I file nella cartella di destinazione sono bloccati o protetti. | Chiudere uwh, riprovare. |
| “L'archivio non contiene alcuna cartella.” | Il file ZIP non è un archivio di uwh. | Usare uno ZIP da GitHub o dalle release. |
| “Controllare la connessione a Internet e riprovare.” | Qualsiasi altro problema. | Leggere i dettagli tecnici. |

Altre righe dell'installer: “Download di uwh in corso...”, “Recupero di uwh da {0} ...”, “Installato in: {0}”,
“Collegamento creato sul desktop.”, “Impossibile creare il collegamento.” (uwh funziona comunque; avviarlo con
`uwh.cmd`), “Avvio di uwh in corso...”, “Per avviare:  {0}” (con `-KeinStart`). La descrizione del collegamento è “uwh
- scegliere e installare software”.

### Messaggi degli script integrati

Compaiono dopo ERRORE, o in grigio dopo OK.

**Sistemare Esplora file**

| Messaggio | Significato |
|---|---|
| “Estensioni dei file: visibili” / “Estensioni dei file: nascoste” | cosa è stato impostato |
| “File nascosti: visibili” / “File nascosti: non visibili” | cosa è stato impostato |
| “Attivo dal prossimo accesso o dopo il riavvio di Esplora file.” | disconnettersi e accedere di nuovo |
| “Azione sconosciuta '{0}'.” | lo script è stato chiamato con un'azione diversa da install – possibile solo a mano |

**Piano energetico**

| Messaggio | Significato / cosa fare |
|---|---|
| “Piano energetico: {0}” | il piano ora attivo: Bilanciato, Prestazioni elevate o Risparmio di energia |
| “Schermo: resta acceso” / “Schermo spento dopo: {0} minuti” | il tempo dello schermo impostato |
| “Spegnimento dello schermo invariato (nessun numero valido).” | la risposta non era un numero intero da 0 in su |
| “Piano sconosciuto '{0}'. Possibili: 1, 2 o 3.” | risposta errata alla domanda sul piano – rispondere 1, 2 o 3 |
| “Impossibile impostare il piano energetico. Potrebbe essere bloccato su questo dispositivo.” | `powercfg` ha rifiutato, spesso perché un criterio aziendale imposta il piano |
| “Azione sconosciuta '{0}'.” | possibile solo a mano |

I due errori sul piano compaiono con “Invoke-Install :” davanti, per esempio “Invoke-Install : Piano sconosciuto '9'.
Possibili: 1, 2 o 3. (Code 1)”.

**WindowGrid**

| Messaggio | Significato / cosa fare |
|---|---|
| “WindowGrid 1.3.1.1 è già installato.” | niente scaricato; collegamento e avvio automatico vengono impostati di nuovo |
| “Download di WindowGrid 1.3.1.1...” / “Installato in: {0}” | avanzamento |
| “Si avvia con Windows (account amministratore).” / “Non si avvia con Windows.” | la risposta sull'avvio automatico |
| “Al primo avvio rispondere No alla domanda sull'installazione.” | l'installazione propria di WindowGrid darebbe a tutti gli utenti il diritto di scrittura sulla sua cartella |
| “Download non riuscito: {0}” | tre tentativi non riusciti – controllare la connessione |
| “Il checksum del download non corrisponde. Interrotto.” | il file su Bitbucket è cambiato – non usarlo; non è stato installato nulla |
| “WindowGrid rimosso.” | fatto |
| “Alcuni file sono ancora in uso. Riavviare Windows e disinstallare di nuovo.” | non è stato possibile chiudere completamente WindowGrid |
| “Azione sconosciuta '{0}'.” | possibile solo a mano |

**Autodesk Fusion**

| Messaggio | Significato / cosa fare |
|---|---|
| “Autodesk Fusion {0} è già installato. Si aggiorna da solo a ogni avvio.” | niente da fare |
| “Autodesk Fusion {0} è installato.” | fatto |
| “Download da Autodesk non riuscito: {0}” | controllare la connessione |
| “Il programma di download non ha una firma Autodesk valida. Annullato.” | il file scaricato non è affidabile; non è stato avviato nulla |
| “Fusion non è stato installato. Registro in %LOCALAPPDATA%\Autodesk” | il programma di download è stato eseguito, ma poi Fusion non risulta registrato – vedere lì il registro di Autodesk |
| “Autodesk Fusion non è installato.” | Rimuovi: niente da fare |
| “Autodesk Fusion è stato rimosso.” | fatto |
| “Impossibile rimuovere Fusion. È ancora aperto?” | chiudere Fusion e riprovare |
| “Il programma di disinstallazione di Fusion (streamer.exe) non è stato trovato.” | rimuovere Fusion da Impostazioni di Windows → App |
| “Azione sconosciuta '{0}'.” | possibile solo a mano |

**VMware Workstation Pro**

| Messaggio | Significato / cosa fare |
|---|---|
| “Nessun installer VMware nella cartella Download.” | scaricare prima l'installer ([usage.md](usage.md#vmware-workstation-pro-vmwareworkstation)) |
| “Installer senza firma VMware valida - non avviato.” | il file non viene da VMware o Broadcom, o è danneggiato – scaricarlo di nuovo |
| “L'installazione di VMware è terminata con codice {0}.” | l'installazione non è riuscita; il codice viene dall'installer di VMware |
| “VMware Workstation installato (build {0}).” | fatto |
| “VMware Workstation è già installato (build {0}).” | c'è già la stessa build o una più recente |
| “VMware Workstation disinstallato.” / “VMware Workstation non è installato.” | Rimuovi: fatto / niente da fare |
| “Azione sconosciuta '{0}'.” | possibile solo a mano |

## Codici di uscita

Cosa restituisce uwh quando termina – utile per gli script che chiamano uwh:

| Codice | Significato |
|---|---|
| 0 | Tutto ha funzionato, o non c'era niente da fare; anche dopo “Annullato.”, dopo l'uscita dal menu, e dopo `-Version`, `-List` e `-Doctor` con winget. |
| 1 | Almeno un passaggio non è riuscito; oppure un errore imprevisto; oppure `-Doctor` senza winget. |
| 2 | Uso errato: lingua sconosciuta, ID di esecuzione non valido o sconosciuto, un problema con il profilo, niente da eseguire, diritti di amministratore negati. |

Quando l'esecuzione l'ha fatta una seconda finestra con diritti di amministratore, uwh termina con il codice di quella
finestra. Dopo un aggiornamento automatico, con il codice dell'uwh riavviato.

Un errore imprevisto mostra il suo messaggio dopo ERRORE. I dettagli tecnici finiscono nel registro come `TRAP` – se
l'esecuzione ha già un registro.

## Limiti noti

- In modalità Aggiorna, un aggiornamento non riuscito sembra “Già aggiornato” (vedere sopra).
- Il registro di un'esecuzione inizia con il piano; i problemi con l'aggiornamento o con i repo personali prima di
  allora compaiono solo sullo schermo.
- Un'esecuzione interrotta può riprendere per 30 giorni.
- Le domande servono solo agli script; le risposte non vengono passate a winget.
- L'installer e l'aggiornamento automatico scaricano l'intero progetto (circa 20 MB, compreso ulh per Linux) e copiano
  anche i file di ulh.

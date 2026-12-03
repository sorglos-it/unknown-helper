# Come funziona

## Componenti

uwh è un insieme di script PowerShell per Windows PowerShell 5.1. Non richiede moduli aggiuntivi né altri programmi –
a parte winget per installare, e git per i repo personali su un server.

```text
apps\cli-uwh\
├── uwh.cmd           file di avvio: chiama uwh.ps1 con "ExecutionPolicy Bypass"
├── uwh.ps1           programma principale: opzioni, sequenza di avvio, menu, profilo, esecuzione
├── VERSION           numero di versione
├── classes\
│   ├── core.ps1      output, registri, diritti di amministratore, percorsi, controllo degli input, cifratura
│   ├── yaml.ps1      lettura e scrittura dei file YAML
│   ├── lang.ps1      lingue e testi
│   ├── repos.ps1     repo personali: repo.yaml, git
│   ├── catalog.ps1   lettura, controllo e unione dei cataloghi
│   ├── providers.ps1 le modalità di installazione: winget, funzionalità, download …
│   ├── menu.ps1      menu, domande, riepilogo
│   ├── execute.ps1   piano, esecuzione, riavvio, resoconto
│   ├── profiles.ps1  lettura e salvataggio dei profili
│   └── update.ps1    aggiornamento automatico
├── lang\             i testi: de.yaml, en.yaml, fr.yaml, it.yaml, es.yaml
├── assets\           catalog.yaml e gli script integrati
├── templates\        modelli per i file personali
├── config\           *.example di uwh; i propri repo.yaml e settings.yaml
├── data\             dell'utente: profili, programmi personali, chiavi, registri, stati intermedi
└── tests\            controlli automatici
```

## Sequenza di avvio

1. `uwh.cmd` avvia `powershell.exe -NoProfile -ExecutionPolicy Bypass -File uwh.ps1` con le opzioni indicate. Il
   criterio di esecuzione viene aggirato solo per questo processo; in Windows non cambia nulla.
2. La console passa a UTF-8, il titolo della finestra diventa “uwh - unknown windows helper”, e TLS 1.2 viene
   attivato per i download.
3. Al primo avvio, i file personali vengono creati dai modelli ([installation.md](installation.md#primo-avvio)).
4. Viene scelta la lingua ([settings.md](settings.md#lingua)).
5. `-Version`, `-Doctor` e `-List` rispondono e terminano qui.
6. Salvo con `-NoUpdate` o `-Resume`: i repo personali vengono scaricati o aggiornati, poi uwh cerca una nuova
   versione di se stesso. Dopo un aggiornamento, uwh si riavvia con le stesse opzioni più `-NoUpdate`, e il vecchio
   processo termina con il codice di uscita del nuovo.
7. Con `-Resume`: l'esecuzione salvata riprende ([Riavvio e ripresa](#riavvio-e-ripresa)).
8. Pulizia: dei registri vengono tenuti solo i 20 più recenti; gli stati intermedi più vecchi di 30 giorni vengono
   eliminati.
9. Viene caricato il catalogo. Le voci con errori vengono segnalate (“Catalogo: …”) ed escluse.
10. Con `-Profile`: il profilo viene eseguito. Altrimenti uwh chiede una volta a winget cosa è installato
    (`winget export`) e apre il menu.

## Il catalogo

uwh legge `assets\catalog.yaml` e poi il `config.yaml` di ogni repo personale attivato, nell'ordine di
`config\repo.yaml`.

- Una voce con lo stesso ID di una precedente la sostituisce. Così le voci personali vincono su quelle di uwh.
- Ogni voce viene controllata: caratteri consentiti negli ID, un provider noto, i campi di cui il provider ha bisogno,
  un indirizzo https con checksum per i download, un semplice nome di file `.ps1` per gli script, domande valide. Una
  voce con errori viene esclusa con un messaggio; le altre funzionano comunque.
- Categorie: prima l'elenco di uwh nel suo ordine, poi le nuove categorie dei repo personali, poi le categorie che
  compaiono solo nelle voci. Il nome di una categoria in qualsiasi lingua indica la stessa categoria.
- Nel menu, le voci sono ordinate per nome all'interno della loro categoria, nella lingua mostrata.

## Il piano

Dopo Invio nel menu, o con `-Profile`, uwh prepara un piano:

- i passaggi in ordine – voce, azione e risposte,
- un ID di 12 caratteri,
- la lingua,
- se servono i diritti di amministratore – se almeno una voce ne ha bisogno,
- se può servire un riavvio – se una voce indica `reboot: required` o è una funzionalità o un componente di Windows,
- il file di registro.

Poi vengono raccolte le domande ([usage.md](usage.md#domande)). In un'esecuzione non presidiata, uwh prende le
risposte dal profilo, poi le proposte dal catalogo. Un passaggio la cui domanda di testo o segreta non ha ancora una
risposta viene subito segnato come non riuscito (“Nessuna risposta per: …”) e non verrà eseguito. Le risposte sì/no
diventano sempre `ja` o `nein`.

## Diritti di amministratore

uwh si avvia senza diritti di amministratore. Se il piano ne ha bisogno, uwh

1. salva il piano come stato intermedio,
2. avvia un secondo uwh con “Esegui come amministratore”, e Windows chiede il permesso,
3. passa `-Resume <id> -StateDir <cartella> -NoUpdate -Language <codice>`,
4. aspetta e termina con il codice di uscita della seconda finestra.

Se il permesso viene negato, lo stato intermedio viene di nuovo eliminato.

Un processo con diritti di amministratore non vede le unità di rete (come `Z:`) dell'utente connesso. Per questo uwh
usa il percorso di rete (`\\server\condivisione\…`) per se stesso e per i suoi dati quando si trova su un'unità di
rete. `-Doctor` lo mostra.

## L'esecuzione

Per ogni passaggio, uwh

1. mostra il passaggio e la nota della voce,
2. esegue la modalità di installazione della voce (vedere sotto),
3. mostra il risultato: OK (fatto), INFO (niente da fare) o ERRORE (non ha funzionato),
4. salva lo stato intermedio,
5. gestisce un riavvio se il passaggio ne ha segnalato uno.

Un errore imprevisto in un passaggio conta come ERRORE per quel passaggio; l'esecuzione continua. Con
`continue_on_error: false` l'esecuzione si ferma dopo il primo errore; i passaggi successivi restano in sospeso.

Se la voce di un passaggio non è più nel catalogo quando l'esecuzione riprende (dopo un riavvio, per esempio), il
passaggio fallisce con “Non è più nel catalogo”.

## Modalità di installazione

Il campo `provider` di una voce decide la modalità.

### winget e Microsoft Store (`winget`, `msstore`)

Installa:

```text
winget install --id <id> --exact --source winget --accept-source-agreements --disable-interactivity --silent --accept-package-agreements --scope machine
```

`msstore` usa `--source msstore`. Con `scope: user` non c'è `--scope`. Se l'installazione con `--scope machine`
fallisce, uwh riprova una volta senza, perché alcuni pacchetti esistono solo per l'utente connesso.

| winget termina con | Risultato |
|---|---|
| il codice 0 | OK |
| il codice 3010 o 1641 | OK, “Riavvio necessario” – segue il riavvio |
| un altro codice, ma il pacchetto è installato | INFO “Già installato” |
| un altro codice | ERRORE con l'ultima riga scritta da winget e il codice, per esempio “… (Code -1978335212)” |

Aggiorna usa `winget upgrade` con le stesse opzioni. Se non termina con 0 o con un codice di riavvio, il risultato è
INFO: “Già aggiornato” se il pacchetto era installato all'avvio di uwh, altrimenti “Non installato”. Rimuovi usa
`winget uninstall`; se fallisce e il pacchetto non c'è, il risultato è INFO “Non installato”, altrimenti ERRORE.

uwh accetta per conto dell'utente i contratti delle sorgenti dei pacchetti e le licenze dei pacchetti
(`--accept-source-agreements`, `--accept-package-agreements`).

**Versioni linguistiche:** se una voce ha un `id` per lingua, Installa prende quello della lingua attuale. Aggiorna e
Rimuovi cercano quello installato.

**Cosa è installato** viene chiesto una volta per avvio con `winget export` in un file temporaneo. Serve per la
colonna “installato”, per la preselezione e per le versioni linguistiche.

**`with`:** gli altri pacchetti vengono dopo il pacchetto principale e se ne vanno prima di lui:

| Azione | Ordine | Nota |
|---|---|---|
| Installa | pacchetto principale, poi gli altri | se il pacchetto principale fallisce, gli altri non vengono tentati |
| Aggiorna | pacchetto principale, poi gli altri | gli altri vengono di nuovo *installati*, perché `winget upgrade` non li vede tutti (i plugin di IrfanView, per esempio) |
| Rimuovi | gli altri, poi il pacchetto principale | ogni pacchetto viene tentato |

Se uno degli altri pacchetti fallisce, il passaggio fallisce con un messaggio che inizia con il suo ID di pacchetto.

### Funzionalità di Windows (`feature`)

Installa: se la funzionalità è già attiva, INFO “Già attivo”. Altrimenti `Enable-WindowsOptionalFeature -Online -All
-NoRestart` (con tutto ciò da cui dipende). Rimuovi: se è disattivata, INFO “Non attivo”; altrimenti
`Disable-WindowsOptionalFeature -Online -NoRestart`. Se Windows segnala che serve un riavvio, il riavvio segue.

### Componenti facoltativi di Windows (`capability`)

Installa: se presente, INFO “Già presente”; altrimenti `Add-WindowsCapability -Online`. Rimuovi: se manca, INFO “Non
presente”; altrimenti `Remove-WindowsCapability -Online`. Un riavvio segue se Windows lo chiede.

### Download diretto (`url`)

Solo Installa. uwh scarica il file dall'indirizzo https nella cartella temporanea e confronta il suo checksum SHA-256
con `sha256`. Se sono diversi: ERRORE “Il checksum non corrisponde. Download scartato.” – non viene avviato nulla.

- Un indirizzo che termina con `.msi` viene avviato con `msiexec.exe /i <file>` e `args` (predefinito
  `/qn /norestart`).
- Tutto il resto viene trattato come un `.exe` e avviato con `args` (predefinito `/S`).
- Codice 0: OK. Codice 3010 o 1641: OK, segue il riavvio. Altri codici: ERRORE “Il programma di installazione
  restituisce il codice …”.
- Il file scaricato viene poi eliminato.

Nessuna voce del catalogo di uwh usa questa modalità (versione 0.3.0.0).

### Moduli PowerShell (`psmodule`)

Prima uwh si assicura che il provider di pacchetti NuGet sia presente (per l'utente connesso con `scope: user`,
altrimenti per tutti gli utenti).

- Installa: se il modulo c'è, INFO “Già presente”. Altrimenti `Install-Module -Force -AllowClobber`, più
  `-AcceptLicense` se il PowerShellGet installato lo conosce – così la licenza del modulo viene accettata per conto
  dell'utente.
- Aggiorna: `Update-Module -Force`.
- Rimuovi: `Uninstall-Module -AllVersions -Force`.

Nessuna voce del catalogo di uwh usa questa modalità (versione 0.3.0.0).

### Script (`script`)

uwh cerca il file accanto al file del catalogo, poi nella sua cartella `scripts\`. Lo esegue in un processo a sé:
`powershell.exe -NoProfile -ExecutionPolicy Bypass -File <script> -Action <azione>`. Le risposte arrivano come
variabili d'ambiente – solo quelle che la voce chiede in questa azione – più `UWH_LANG`. Il codice 0 vale OK, 3010 vale
OK con riavvio, tutto il resto vale ERRORE. Regole per scrivere gli script:
[settings.md](settings.md#scrivere-uno-script).

## Riavvio e ripresa

1. Dopo ogni passaggio, il piano viene salvato come stato intermedio.
2. Un passaggio segnala che Windows deve riavviarsi. Allora dipende da `reboot` ([settings.md](settings.md#reboot)):
   - `never`: un avviso, e l'esecuzione continua.
   - `ask` con qualcuno al PC: uwh chiede. Con “No” prepara la ripresa (sotto) e ferma l'esecuzione.
   - `auto`, o `ask` in un'esecuzione non presidiata: nessuna domanda.
3. uwh crea un'attività pianificata `uwh-weiter-<id>`: quando lo stesso utente accede, eseguire con i privilegi più
   elevati
   `powershell.exe -NoProfile -ExecutionPolicy Bypass -File "<uwh.ps1>" -Resume <id> -StateDir "<cartella>" -Language <codice>`.
   Funziona anche a batteria e viene fermata al più tardi dopo 4 ore.
4. “Windows si riavvia tra 10 secondi...” – poi Windows si riavvia forzatamente: i programmi aperti vengono chiusi
   senza chiedere.
5. Dopo l'accesso, l'attività avvia uwh. uwh elimina l'attività, carica lo stato intermedio e continua con il
   passaggio successivo, nella lingua dell'esecuzione.
6. Quando non resta più alcun passaggio in sospeso, lo stato intermedio viene eliminato.

## Stato intermedio

`data\state\<id>.json` contiene il piano: i passaggi con il loro stato (`offen` = in sospeso, `ok`, `nichts` = niente
da fare, `fehler` = non riuscito) e il loro messaggio, le opzioni, la lingua, il file di registro – e le risposte.

Le risposte sono **cifrate** con la protezione dei dati di Windows (DPAPI). Solo lo stesso utente sullo stesso PC può
leggerle. Se la cifratura fallisce, la risposta non viene salvata affatto, invece di essere salvata in chiaro. Se i
diritti di amministratore li ha forniti un altro account, quell'account non può leggerle (vedere
[troubleshooting.md](troubleshooting.md#diritti-di-amministratore-da-un-altro-account)).

Gli stati intermedi delle esecuzioni concluse vengono eliminati. Quelli delle esecuzioni mai concluse vengono eliminati
dopo 30 giorni.

## Registri

Ogni esecuzione scrive un registro: `data\logs\uwh-<data>-<ora>.log`, per esempio `uwh-20261202-140311.log`.
L'esecuzione con diritti di amministratore e la ripresa dopo un riavvio scrivono nello stesso file. Il registro inizia
quando viene preparato il piano; ciò che accade prima (aggiornamento, repo personali, avvisi sul catalogo) non ci
finisce.

Ogni riga contiene l'ora, un tipo e il testo:

```text
2026-12-02 14:03:15 [STEP] [2/5] Mozilla Firefox
2026-12-02 14:03:15 [CMD] C:\…\winget.exe install --id Mozilla.Firefox --exact …
```

| Tipo | Contenuto |
|---|---|
| `RUN` | inizio dell'esecuzione: ID, numero di passaggi, da dove inizia |
| `STEP` | inizia un passaggio |
| `CMD` | un comando eseguito da uwh. Nome utente e password negli indirizzi vengono sostituiti da `***`. |
| `OUT` | ciò che quel comando ha scritto |
| `OK`, `INFO`, `WARN`, `ERROR` | i messaggi che erano anche sullo schermo |
| `TRAP` | un errore imprevisto, con dettagli tecnici |

uwh conserva i 20 registri più recenti ed elimina quelli più vecchi all'avvio.

## Aggiornamento automatico

1. Leggere `https://raw.githubusercontent.com/sorglos-it/unknown-helper/main/apps/cli-uwh/VERSION` (al massimo 8
   secondi).
2. Confrontarlo come numero di versione con il `VERSION` locale. Conta solo un numero più alto.
3. Scaricare `https://codeload.github.com/sorglos-it/unknown-helper/zip/refs/heads/main` ed estrarlo nella cartella
   temporanea.
4. Copiarlo file per file sopra la cartella del progetto, saltando `apps\cli-uwh\data`, `apps\cli-uwh\config\repo.yaml`
   e `apps\cli-uwh\config\settings.yaml`. Non viene eliminato nulla.
5. Riavviarsi.

Quando non avviene: [installation.md](installation.md#aggiornamenti).

## Sicurezza

- Chiavi, ID di pacchetto, nomi di file e nomi di variabili vengono controllati: passano solo i caratteri consentiti.
  Così i dati di un catalogo o di un profilo non possono infilare opzioni extra in una riga di comando.
- Download diretti solo tramite https, e solo con un checksum. Un download con un checksum errato non viene mai
  avviato.
- Gli script girano in un processo a sé e ricevono solo le variabili che la loro voce chiede. Un profilo arrivato da
  altrove non può impostare, per esempio, `PATH` per uno script con diritti di amministratore.
- Le risposte segrete non finiscono mai nei profili. Le risposte negli stati intermedi sono cifrate.
- Le credenziali per i repo personali arrivano solo da variabili d'ambiente e vanno a git tramite l'ambiente – non
  nell'indirizzo, non nella riga di comando. Nei registri, le credenziali negli indirizzi sono nascoste.
- I repo personali possono trovarsi solo in cartelle sotto `data\`.
- L'aggiornamento non tocca mai `data\` né i due file di impostazioni personali.
- Script integrati: il programma di download di Fusion e l'installer di VMware vengono eseguiti solo con una firma
  valida di Autodesk o di VMware/Broadcom; WindowGrid solo con i checksum attesi.
- **uwh accetta licenze per conto dell'utente:** i contratti dei pacchetti e delle sorgenti winget, le licenze dei
  moduli PowerShell e le condizioni di licenza di VMware. Selezionare solo ciò che si ha il diritto di installare.
- SSH per i repo personali accetta automaticamente la chiave di un nuovo server al primo contatto.
- Per `git pull` nei repo personali, uwh consente cartelle che appartengono a un altro account (`safe.directory`),
  solo per questo comando – per i repo su un NAS.

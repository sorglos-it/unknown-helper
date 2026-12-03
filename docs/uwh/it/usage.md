# Utilizzo

## Avviare uwh

- Doppio clic sul collegamento **uwh** sul desktop (creato dall'installer), oppure
- doppio clic su `uwh.cmd` nella cartella `apps\cli-uwh`, oppure
- in PowerShell o nel prompt dei comandi, nella cartella `apps\cli-uwh`: `.\uwh.cmd`, seguito eventualmente da
  opzioni (vedere [Opzioni da riga di comando](#opzioni-da-riga-di-comando)).

`uwh.cmd` avvia Windows PowerShell con “ExecutionPolicy Bypass”. Così Windows non blocca gli script di uwh, e non
serve cambiare nulla in Windows.

All'avvio uwh

1. aggiorna i repo personali e sé stesso, se c'è qualcosa di nuovo (vedere [installation.md](installation.md#aggiornamenti)),
2. mostra “Un momento - ricerca dei programmi installati...” mentre chiede a winget cosa è installato,
3. apre il menu.

## Il menu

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

Dall'alto in basso:

- **Intestazione:** nome e versione di uwh.
- **Domanda:** cosa fa la modalità attuale – “Cosa installare?”, “Cosa aggiornare?” o “Cosa rimuovere?”. Durante una
  ricerca mostra invece “Ricerca: …” con la parola cercata.
- **Elenco:** le voci, raggruppate per categoria (nomi delle categorie in maiuscolo), ordinate per nome. In ogni riga:
  - `>` indica il cursore,
  - `[x]` significa selezionato, `[ ]` non selezionato,
  - nome e breve descrizione,
  - **installato** se il programma è già presente. Funziona solo per i programmi di winget e del Microsoft Store, e
    solo in una finestra abbastanza larga (circa 73 caratteri).
- **Tasti** in basso, la modalità attuale, la lingua e quante voci sono selezionate (“Selezionati: 2”).

La cornice è larga al massimo 78 caratteri e si restringe nelle finestre strette (fino a 46 caratteri). Nomi e
descrizioni troppo lunghi terminano con un punto. Se l'elenco è più lungo della finestra, scorre con il cursore.

All'apertura del menu, uwh ha già selezionato le voci consigliate non ancora installate. Nella versione 0.3.0.0 sono
7-Zip, Notepad++, Windows Terminal, Mozilla Firefox e VLC media player.

### Tasti

| Tasto | Cosa fa |
|---|---|
| Freccia su / freccia giù | Spostare il cursore di una voce. |
| Pagina su / pagina giù | Spostare il cursore di cinque voci. |
| Home / Fine | Andare alla prima / ultima voce. |
| Barra spaziatrice | Selezionare o deselezionare la voce sotto il cursore. |
| Invio | Continuare con le voci selezionate. Finché non c'è nulla di selezionato, Invio non fa nulla. |
| `/` | Cercare: digitare una parola in basso (“Cerca:”) e premere Invio. Invio senza parola termina la ricerca. |
| `A` | Selezionare tutte le voci dell'elenco. Se sono già tutte selezionate, deselezionarle tutte. Durante una ricerca riguarda solo i risultati. |
| `P` | Caricare un profilo salvato (vedere [sotto](#caricare-un-profilo-nel-menu)). |
| `M` | Cambiare modalità: Installa → Aggiorna → Rimuovi → Installa … Il cambio cancella tutte le selezioni. |
| `L` | Cambiare lingua: Deutsch → English → Français → Italiano → Español → Deutsch … Le selezioni restano. uwh ricorda la lingua per l'avvio successivo (in `config\settings.yaml`). |
| Esc | Durante una ricerca: terminare la ricerca. Altrimenti: uscire da uwh. |

Le lettere funzionano sia minuscole sia maiuscole.

### Ricerca

La ricerca trova ogni voce il cui nome, ID, descrizione o categoria contiene la parola – nella lingua visualizzata e
nel testo di base inglese. Maiuscole e minuscole non contano. Esempio: premere `/`, digitare `pdf`, premere Invio.

Se non corrisponde nulla, l'elenco mostra “Nessun risultato. ESC cancella la ricerca.”

### Modalità

| Modalità | Cosa mostra |
|---|---|
| Installa | ogni voce che si può installare |
| Aggiorna | solo le voci che si possono aggiornare: programmi di winget e del Microsoft Store, moduli PowerShell |
| Rimuovi | solo le voci che si possono rimuovere |

Le voci che non sanno fare ciò che fa la modalità non compaiono in quella modalità. Esempi: “.NET Frameworks” e
“C++ Runtimes” non si possono rimuovere con uwh, perché altri programmi ne hanno bisogno. “Sistemare Esplora file” e
“Piano energetico” sono impostazioni – esistono solo nella modalità Installa.

### Caricare un profilo nel menu

`P` apre “Carica profilo” con un elenco numerato dei profili salvati e la riga “Numero (o INVIO per tornare
indietro):”. Digitare il numero e premere Invio. Invio senza numero, o un numero non presente nell'elenco, torna
indietro.

Il profilo sostituisce tutte le selezioni. Le sue risposte servono da proposte per le domande (vedere sotto). Le
opzioni di un profilo (`unattended`, `continue_on_error`, `reboot`) non contano nel menu – valgono solo quando un
profilo viene avviato con `-Profile`.

Se non c'è ancora alcun profilo, uwh mostra “Ancora nessun profilo.” e come crearne uno: “Un profilo si crea nel
menu: selezionare, poi confermare "Salvare prima la selezione come profilo?" con s.” Poi “Premere un tasto per
continuare...”.

## Domande

Alcune voci hanno bisogno di informazioni. “Sistemare Esplora file”, per esempio, chiede se mostrare le estensioni
dei file. Tutte le domande arrivano **prima** che venga installato qualcosa, sotto il titolo “Servono alcune
informazioni” con la riga “Poi tutto procede senza interruzioni.” Il nome di ogni voce sta sopra le sue domande.

Ci sono tre tipi di domande:

| Tipo | Come rispondere |
|---|---|
| sì / no | `[S/n]` significa: Invio = sì. `[s/N]` significa: Invio = no. Sì è s, si, sì, y, yes, j, ja, o, oui, sí o true; no è n, no, nein, non o false – in ogni lingua dell'interfaccia. Qualsiasi altra risposta: “Rispondere con s o n.” |
| testo | Una proposta tra parentesi quadre, come `[15]`, si accetta con Invio. Senza proposta serve una risposta: “Serve una risposta per continuare.” e “Annullare con Ctrl+C.” |
| segreto | Per le password. Ciò che si digita non viene mostrato. Le risposte segrete non vengono mai salvate in un profilo. |

Se un profilo contiene già una risposta, viene mostrata come proposta.

## Riepilogo e avvio

Segue “Ecco cosa verrà fatto”: ogni voce con ciò che le succederà (installare, aggiornare o rimuovere), il numero
di passaggi (“1 passaggio”, “4 passaggi”) e, se è il caso:

- “Windows chiederà a breve i diritti di amministratore.”
- “Potrebbe servire un riavvio - poi uwh prosegue da solo.”

Poi “Avviare ora?”. Invio significa sì – a meno che qualcosa venga rimosso: allora Invio significa no, perché nulla
venga rimosso per errore.

- **No:** uwh chiede “Salvare la selezione come profilo?” (Invio = no) e termina con “Annullato.”
- **Sì:** uwh chiede “Salvare prima la selezione come profilo?” (Invio = no) e poi avvia l'esecuzione.

### Salvare un profilo

Dopo un sì a una delle due domande, uwh chiede “Nome del profilo:”.

- Consentiti: lettere (anche accentate, come Büro o Oficina), cifre, spazi, `-` e `_`, al massimo 64 caratteri,
  iniziando con una lettera o una cifra. Non consentiti sono i nomi che Windows riserva ai dispositivi: CON, PRN,
  AUX, NUL, da COM0 a COM9, da LPT0 a LPT9.
- Un nome errato dà “Il nome profilo '…' non è consentito.” e “Consentiti: lettere, cifre, spazi, - e _ (al massimo
  64 caratteri).” – digitarne allora un altro.
- Invio senza nome: nessun profilo viene salvato.
- Un profilo con lo stesso nome viene sostituito.

uwh mostra “Salvato: …” con il percorso del file. Cosa contiene un profilo: [settings.md](settings.md#profili).

## L'esecuzione

### Diritti di amministratore

La maggior parte dei programmi richiede i diritti di amministratore. Se uwh non li ha, mostra “Per l'installazione
servono i diritti di amministratore.” e Windows chiede il permesso.

- **Sì:** si apre una seconda finestra di uwh con i diritti di amministratore che esegue tutto. La prima finestra
  aspetta finché non ha finito.
- **No:** “Impossibile continuare senza diritti di amministratore.” Non è stato modificato nulla. Premere un tasto per
  chiudere.

Se i diritti vengono concessi con un account **diverso** (nome e password di un amministratore), leggere prima
[troubleshooting.md](troubleshooting.md#diritti-di-amministratore-da-un-altro-account).

### Passaggi

La finestra mostra “Installazione in corso”. Per ogni passaggio:

```text
> [2/5] Mozilla Firefox
  In corso - può richiedere qualche minuto...
   OK    Mozilla Firefox
```

- il numero del passaggio e il nome,
- la nota della voce in grigio, se ne ha una (per esempio “Versione di prova, a pagamento dopo 40 giorni.” per
  WinRAR),
- “In corso - può richiedere qualche minuto...” – mentre un programma viene installato non si muove nulla. Non
  chiudere la finestra.
- il risultato:

| Etichetta | Significato | Testo dopo il nome |
|---|---|---|
| **OK** (verde) | fatto | niente, oppure “Riavvio necessario” |
| **INFO** (blu) | niente da fare | “Già installato”, “Già aggiornato”, “Non installato”, “Già attivo”, “Non attivo”, “Già presente” o “Non presente” |
| **ERRORE** (rosso) | non ha funzionato | il motivo, per esempio l'ultima riga scritta da winget e il suo codice |
| **AVVISO** (giallo) | un avviso, per esempio su un riavvio | l'avviso |

In altre lingue le etichette hanno altre parole, ma gli stessi colori.

Gli script mostrano il proprio output in grigio quando hanno finito.

Un passaggio non riuscito non ferma l'esecuzione; segue il passaggio successivo. Un profilo può cambiare questo
comportamento (`continue_on_error: false`).

### Riavvio

Alcuni passaggi richiedono un riavvio di Windows prima del successivo – le funzionalità di Windows, per esempio.
Allora uwh mostra “Windows deve riavviarsi per il passaggio successivo.” e chiede “Riavviare ora e poi continuare
automaticamente?” (Invio = sì).

- **Sì:** “Windows si riavvia tra 10 secondi...” – poi Windows si riavvia. **I programmi ancora aperti vengono chiusi
  senza chiedere. Salvare prima il proprio lavoro.** Dopo aver effettuato di nuovo l'accesso con lo stesso account,
  uwh si avvia da solo e continua con il passaggio successivo, nella stessa lingua.
- **No:** “D'accordo - uwh proseguirà da solo dopo il prossimo riavvio.” L'esecuzione si ferma qui. Quando più tardi
  si riavvia Windows manualmente, uwh prosegue dopo l'accesso.

Se uwh non riesce a predisporre la ripresa automatica, mostra “Impossibile continuare automaticamente. Dopo il
riavvio:  uwh.cmd -Resume …” con un ID di esecuzione. Dopo il riavvio, avviare questo comando manualmente nella
cartella `apps\cli-uwh`.

Un profilo può decidere in anticipo: non riavviare mai, chiedere sempre, oppure riavviare senza chiedere (`reboot`,
vedere [settings.md](settings.md#profili)). Senza domanda – in un'esecuzione non presidiata, per esempio – uwh si
riavvia senza chiedere, a meno che il profilo non indichi `reboot: never`.

### Fine

```text
+============================================================================+
|  Fatto. Riusciti: 3, senza modifiche: 1, non riusciti: 1                   |
+============================================================================+

  Non ha funzionato:
    - Bitdefender Antivirus: …

  Registro: C:\Users\Anna\AppData\Local\Programs\uwh\apps\cli-uwh\data\logs\uwh-20261202-140311.log
```

- **Riusciti:** fatto (OK),
- **senza modifiche:** niente da fare (INFO),
- **non riusciti:** non ha funzionato, elencati sotto “Non ha funzionato:” con il motivo,
- “Ancora in sospeso: …” compare se alcuni passaggi non sono stati raggiunti – dopo un “No” alla domanda sul
  riavvio, per esempio, o quando un profilo con `continue_on_error: false` si è fermato su un errore.

“Registro:” mostra dove si trova il registro di questa esecuzione (vedere [how-it-works.md](how-it-works.md#registri)).
Poi “Premere un tasto per uscire...”.

## Profili

Un profilo è una selezione salvata con le sue risposte – per esempio “Office” per ogni PC d'ufficio. Per eseguirlo su
un altro PC, digitare nella cartella `apps\cli-uwh`:

```powershell
.\uwh.cmd -Profile Office
```

Non c'è alcun menu. uwh pone le domande a cui il profilo non risponde, mostra il riepilogo, chiede “Avviare ora?” ed
esegue.

Del tutto senza domande:

```powershell
.\uwh.cmd -Profile Office -Unattended
```

Oppure con `unattended: true` nel profilo. Allora non c'è nessuna domanda, nessun riepilogo e nessun “Premere un
tasto”. Le domande senza risposta nel profilo ricevono la proposta dal catalogo. Un passaggio che non ha ancora una
risposta viene saltato e segnalato (vedere [troubleshooting.md](troubleshooting.md#domande-e-profili)).

**Su un altro PC:** copiare il file del profilo da `apps\cli-uwh\data\profiles\` nella stessa cartella sull'altro PC.
Le risposte segrete non sono nel file – uwh le chiede di nuovo, oppure salta il passaggio in un'esecuzione non
presidiata.

**Il profilo di esempio:** al primo avvio uwh crea il profilo `beispiel` (“esempio”): 7-Zip, Firefox, Notepad++, VLC
e “Sistemare Esplora file”. Provarlo con `.\uwh.cmd -Profile beispiel`.

Scrivere profili da sé: [settings.md](settings.md#profili). Gli ID di tutte le voci: `.\uwh.cmd -List`.

## Programmi personali

I programmi che mancano nel catalogo di uwh si possono aggiungere in `apps\cli-uwh\data\eigene\config.yaml`.
Compaiono poi nel menu come tutti gli altri. Come fare: [settings.md](settings.md#programmi-personali). Per più PC o
un team ci sono i repo personali ([settings.md](settings.md#repo-personali)).

## Opzioni da riga di comando

Per `uwh.cmd` nella cartella `apps\cli-uwh`. Maiuscole e minuscole non contano.

| Opzione | Cosa fa |
|---|---|
| `-Profile <nome>` | Eseguire il profilo `data\profiles\<nome>.yaml` senza il menu. |
| `-Unattended` | Insieme a `-Profile`: nessuna domanda, nessun riepilogo, nessuna attesa di un tasto. Senza `-Profile` non cambia né il menu né l'esecuzione. |
| `-Language <codice>` | Usare questa lingua solo per questo avvio: `de`, `en`, `fr`, `it` o `es`. Non viene salvata. |
| `-List` | Elencare tutte le voci per categoria, ciascuna con il suo ID e la descrizione. Poi terminare. |
| `-Doctor` | Eseguire il controllo del sistema (vedere sotto). Poi terminare. |
| `-Version` | Mostrare la versione, per esempio `uwh 0.3.0.0`. Poi terminare. |
| `-NoUpdate` | Avviare senza controllo degli aggiornamenti e senza aggiornare i repo personali. |
| `-NoScan` | Non cercare i programmi installati. L'avvio è più rapido, ma il menu non mostra “installato”, e tutte le voci consigliate sono selezionate. |
| `-Resume <id>` | Riprendere un'esecuzione interrotta. uwh lo usa da sé – per la finestra di amministratore e dopo un riavvio. |
| `-StateDir <cartella>` | Tenere gli stati intermedi e i registri delle esecuzioni in questa cartella invece che in `data\`. uwh lo usa da sé, insieme a `-Resume`. |

Esempi:

```powershell
.\uwh.cmd -Language fr
```

```powershell
.\uwh.cmd -Profile Office -Unattended
```

```powershell
.\uwh.cmd -List
```

Cosa restituisce uwh quando termina (codice di uscita): [troubleshooting.md](troubleshooting.md#codici-di-uscita).

## Controllo del sistema (-Doctor)

```powershell
.\uwh.cmd -Doctor
```

mostra sotto il titolo “Controllo del sistema”:

| Riga | Cosa mostra |
|---|---|
| Windows | edizione, numero di build e tipo di processore, per esempio `Microsoft Windows 11 Pro (Build 26100, AMD64)` |
| PowerShell | versione di Windows PowerShell |
| Amministratore | “sì” se uwh gira con i diritti di amministratore, altrimenti “no” |
| winget | dove si trova winget, oppure “MANCANTE” |
| Lingua | la lingua e da dove viene: “(come Windows)”, “(impostata)” in `config\settings.yaml`, oppure “(da riga di comando)” |
| Cartella dati | dove vengono tenuti gli stati intermedi e i registri |
| Cartella | dove si trova uwh |
| Unità di rete | solo se uwh si trova su un'unità di rete: “sì -> come amministratore, uwh usa \\\\server\\…” (il percorso di rete usato dalle finestre di amministratore) |
| git | dove si trova git, oppure “mancante - repo personali solo come cartella locale” |
| Catalogo | per esempio “94 voci, 16 categorie” – oppure “ERRORE: …” se il catalogo non si può leggere |
| Repo personali | una riga per ogni repo personale: nome, “git” o “locale”, e il suo stato: “disattivato”, “cartella mancante”, “nessun config.yaml” o “voci: 3” (con “, 1 in sostituzione di voci di uwh” se alcune sue voci sostituiscono quelle di uwh) |
| Voci con errori: | ogni voce che contiene un errore, con il motivo. Queste voci mancano nel menu. |

Alla fine, se winget manca: “winget non è presente. Installare "App Installer" dal Microsoft Store.”

## Contenuto del catalogo

16 categorie, in quest'ordine: Essenziali, Browser, Ufficio, Sviluppo, Ambienti di runtime, Stampa 3D e CAD,
Multimedia, ArtCraft, Giochi, Dispositivi, Accesso remoto e rete, Virtualizzazione, Comunicazione, Sicurezza,
Funzionalità di Windows, Impostazioni di Windows. Le categorie personali seguono alla fine.

L'elenco attuale con tutti gli ID:

```powershell
.\uwh.cmd -List
```

### Voci con una nota

Queste voci mostrano una nota in grigio prima di essere eseguite (versione 0.3.0.0):

| Voce | Nota |
|---|---|
| WinRAR | Versione di prova, a pagamento dopo 40 giorni. |
| WindowGrid | Funziona solo negli account amministratore. Disattivare il suo aggiornamento automatico non sicuro. |
| DeepL | Per accedere serve un account DeepL gratuito. |
| PhraseExpress | Gratuito solo per uso privato. Per uso aziendale serve una licenza. |
| AusweisApp | Serve un lettore di carte o uno smartphone NFC. |
| Docker Desktop | Richiede WSL2. Selezionarlo insieme. |
| C++ Runtimes | Installa anche le versioni 2005-2013, che non ricevono più aggiornamenti di sicurezza. |
| .NET Frameworks | Installa anche .NET 8, che non riceve più aggiornamenti di sicurezza. |
| Autodesk Fusion | Richiede un account Autodesk. Gratuito solo per uso privato; l'uso aziendale è a pagamento. |
| EasyEDA Pro | Richiede un account EasyEDA gratuito per l'attivazione. |
| Steam | Per giocare serve un account Steam gratuito. |
| Epic Games Launcher | Serve un account Epic Games gratuito. |
| GOG Galaxy | Serve un account GOG gratuito. |
| EA app | Serve un account EA gratuito. |
| Ubisoft Connect | Serve un account Ubisoft gratuito. |
| Battle.net | Serve un account Battle.net gratuito. |
| Razer Synapse 4 | Apre l'installer di Razer. Fare clic su Installa. |
| VMware Workstation Pro | Prima scaricare l'installer da support.broadcom.com (account gratuito) in Download. |
| Bitdefender Antivirus | Richiede clic durante l'installazione e un account Bitdefender. |
| Hyper-V | Disponibile solo in Windows Pro ed Enterprise. |

“C++ Runtimes” e “.NET Frameworks” portano con sé altri pacchetti: i runtime C++ dal 2005 al 2013 e il runtime 2015+
per i programmi a 32 bit, oltre a .NET 8 e .NET 11. IrfanView arriva con i suoi plugin.

## Gli script integrati

Cinque voci non sono pacchetti ma piccoli script forniti con uwh (in `apps\cli-uwh\assets\`).

### Sistemare Esplora file (`explorer`)

Categoria Impostazioni di Windows. Solo modalità Installa (“Applica impostazioni”). Nessun diritto di
amministratore; modifica solo le impostazioni dell'utente connesso.

| Domanda | Proposta |
|---|---|
| Mostrare sempre le estensioni dei file? | sì |
| Mostrare i file nascosti? | no |

Mostra cosa ha impostato (“Estensioni dei file: visibili”, “File nascosti: non visibili” …) e “Attivo dal prossimo
accesso o dopo il riavvio di Esplora file.”

### Piano energetico (`energie`)

Categoria Impostazioni di Windows. Solo modalità Installa (“Imposta il piano energetico”). Richiede i diritti di
amministratore.

| Domanda | Proposta |
|---|---|
| Piano: 1 = Bilanciato, 2 = Prestazioni elevate, 3 = Risparmio di energia | 1 |
| Spegnere lo schermo dopo quanti minuti? (0 = mai) | 15 |

Il tempo dello schermo vale sia con l'alimentazione di rete sia a batteria. Senza un numero valido il tempo dello
schermo resta com'è (“Spegnimento dello schermo invariato (nessun numero valido).”). I vecchi profili con le risposte
`ausgewogen`, `hoechstleistung` o `energiesparen` funzionano ancora.

### WindowGrid (`windowgrid`)

Categoria Essenziali. Installa e Rimuovi. Richiede i diritti di amministratore. WindowGrid dispone le finestre su una
griglia con il mouse. Funziona solo negli account amministratore.

- Scarica WindowGrid 1.3.1.1 (l'ultima versione, del maggio 2016) dallo spazio di archiviazione del produttore su
  Bitbucket, controlla il download con un checksum fisso e mette `WindowGrid.exe` in `C:\Program Files\WindowGrid`,
  con un collegamento nel menu Start per tutti gli utenti.
- Domanda “Avviare WindowGrid con Windows?” (proposta: sì). Sì: un'attività pianificata “WindowGrid” lo avvia a ogni
  accesso di un amministratore, con tutti i diritti. No: questa attività viene rimossa.
- Al primo avvio WindowGrid chiede della propria installazione. Rispondere **No** – uwh lo ricorda: “Al primo avvio
  rispondere No alla domanda sull'installazione.”
- WindowGrid scarica i propri aggiornamenti tramite una connessione non sicura (http). Disattivarli in WindowGrid.
- Rimuovi: chiude WindowGrid, rimuove l'attività, il collegamento e la cartella.

### Autodesk Fusion (`fusion`)

Categoria Stampa 3D e CAD. Installa e Rimuovi; niente Aggiorna – Fusion si aggiorna da solo a ogni avvio. Nessun
diritto di amministratore: Fusion viene installato solo per l'utente connesso, come con il download da autodesk.com.

- Scarica il “Fusion Client Downloader” di Autodesk, controlla che abbia una firma valida di Autodesk, Inc., e lo
  esegue senza finestre. Il passaggio conta come fatto solo se poi Fusion risulta registrato come installato.
- Già installato: “Autodesk Fusion … è già installato. Si aggiorna da solo a ogni avvio.”
- Rimuovi: esegue il programma di disinstallazione di Fusion senza finestre.
- Serve un account Autodesk. Gratuito solo per uso privato.

### VMware Workstation Pro (`vmwareworkstation`)

Categoria Virtualizzazione. Installa e Rimuovi. Richiede i diritti di amministratore; può seguire un riavvio.

Broadcom fornisce l'installer solo dopo l'accesso, quindi uwh non può scaricarlo:

1. Accedere su support.broadcom.com (un account gratuito) e scaricare VMware Workstation Pro per Windows nella
   cartella **Download**. Il file si chiama per esempio `VMware-Workstation-Full-26H1-25388281.exe`.
2. Avviare uwh e selezionare VMware Workstation Pro.

uwh prende il file con il numero di build più alto (il numero alla fine), lo avvia solo se ha una firma valida di
VMware o Broadcom, e installa senza finestre. In questo modo **accetta per conto dell'utente le condizioni di licenza
di VMware**, e disattiva gli aggiornamenti software automatici e la raccolta dati di VMware. L'installer non riavvia
Windows da solo; se serve un riavvio, se ne occupa uwh.

Già installato con la stessa build o una più recente: “VMware Workstation è già installato (build …).” Rimuovi: con
Windows Installer, senza finestre.

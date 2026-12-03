# Sviluppo

## Cartelle

uwh condivide il repository `unknown-helper` con ulh, il suo equivalente per Linux. Le parti di uwh:

```text
unknown-helper\
├── apps\cli-uwh\        il programma (struttura: how-it-works.md)
│   └── tests\           controlli automatici
├── tools\uwh\
│   ├── install.ps1      l'installer (anche quello a una riga irm … | iex)
│   └── build.ps1        controlli e archivio di rilascio
├── docs\uwh\            README in cinque lingue, CHANGELOG, questa documentazione
└── dist\                archivi creati – non in git
```

Non in git (vedere `.gitignore`): `apps\cli-uwh\data\` e tutto ciò che sta in `apps\cli-uwh\config\` tranne i file
`*.example`. Appartengono all'utente.

## Requisiti

- Windows con Windows PowerShell 5.1. uwh deve funzionare in 5.1 – anche i controlli girano lì.
- git.
- 7-Zip in `C:\Program Files\7-Zip` per l'archivio più piccolo. Senza, `build.ps1` usa `Compress-Archive`.
- Internet solo per il controllo online.

## Test

Ogni file di test gira da solo, dalla cartella `apps\cli-uwh`:

```powershell
powershell -ExecutionPolicy Bypass -File tests\ablauf.tests.ps1
```

Ogni file termina con “… bestanden, … fehlgeschlagen” (“superati”, “falliti”) e con il codice di uscita 0 o 1.

| File | Cosa controlla | Controlli nella 0.3.0.0 |
|---|---|---|
| `ablauf.tests.ps1` | l'intero flusso: catalogo, piano, domande, esecuzione, resoconto, profili, tasti del menu, confronto delle versioni, le regole per i testi del catalogo. La modalità di installazione è sostituita da un sostituto. | 71 |
| `eigene.tests.ps1` | programmi personali e repo personali: `repo.yaml`, interruttori, scaricamento e aggiornamento con un vero git contro un repo locale (`file:///`), protezione delle credenziali. Senza git, le parti git vengono saltate. | 26 |
| `einrichtung.tests.ps1` | installer e aggiornamento automatico: viene creato un archivio simile a quello di GitHub e servito in locale. Niente viene scaricato, installato o collegato. | 20 |
| `fortsetzen.tests.ps1` | stato intermedio, cifratura, finestra con diritti di amministratore e ripresa dopo un riavvio. Il riavvio è sostituito da un sostituto. | 22 |
| `provider.tests.ps1` | funzionalità di Windows, componenti di Windows e moduli PowerShell, con i comandi di Windows sostituiti da sostituti. | 27 |
| `sprache.tests.ps1` | le cinque lingue: stesse chiavi e stessi segnaposto ovunque, i testi entrano nella cornice, catalogo tradotto, riconoscimento della lingua, salvataggio e trasmissione. | 20 |
| `yaml.tests.ps1` | lettura e scrittura del sottoinsieme YAML. | 15 |
| `online.tests.ps1` | richiede Internet, dura da uno a due minuti: ogni ID di pacchetto del catalogo esiste, e ogni download diretto mantiene il suo checksum? | – |

Eseguire `online.tests.ps1` ogni volta che si aggiunge qualcosa al catalogo. Gli ID dei pacchetti cambiano; quando il
catalogo è stato creato, 5 su 46 erano errati.

**Hook di git:** se il proprio git installa hook nei nuovi repository (una cartella modello, `init.templateDir`),
`eigene.tests.ps1` può fallire, perché anche i suoi repo di test ricevono quegli hook. Eseguirlo con una cartella
modello vuota:

```powershell
$env:GIT_TEMPLATE_DIR = 'C:\Temp\empty-git-template'
```

(la cartella deve esistere ed essere vuota).

## Build

```powershell
powershell -ExecutionPolicy Bypass -File tools\uwh\build.ps1
```

1. Esegue ogni file di test tranne quello online in Windows PowerShell 5.1 e mostra una riga per file. Se uno
   fallisce, mostra i controlli non riusciti e si ferma: nessun archivio.
2. Avvisa se ci sono modifiche non ancora registrate con commit – l'archivio contiene solo l'ultimo commit.
3. Prende l'ultimo commit con `git archive`, ma solo le parti di uwh: `apps/cli-uwh`, `tools/uwh`, `docs/uwh`,
   `README.md`, `CHANGELOG.md`, `LICENSE`. (Con ulh e i suoi programmi yq, l'archivio sarebbe di 20,7 MB invece di
   circa 160 KB.)
4. Controlla che `VERSION` nel commit sia la versione che si sta creando.
5. Crea `dist\uwh-<versione>.zip` con una cartella `uwh-<versione>\` in cima, come gli archivi di GitHub – con 7-Zip
   all'impostazione più alta, come un normale ZIP che ogni Windows sa aprire.

L'archivio funziona anche come sorgente per l'installer: `.\tools\uwh\install.ps1 -Quelle dist\uwh-<versione>.zip`.

## Numeri di versione

- Quattro numeri: `0.3.0.0`. Il file `apps\cli-uwh\VERSION` lo contiene, senza a capo finale (LF).
- L'intestazione del menu e `-Version` lo mostrano.
- L'aggiornamento automatico lo confronta come numero di versione: ogni uwh installato si aggiorna appena `VERSION`
  nel ramo `main` è più alto. **Alzare `VERSION` su `main` è il rilascio per tutti.**
- Tornare indietro: non esiste un downgrade. Annullare la modifica e pubblicare un numero più alto (per esempio
  `0.3.0.1`).
- Tag: `uwh-v<versione>`, per esempio `uwh-v0.3.0.0` – il repository contiene più di un programma.

## Rilascio

1. Alzare `apps\cli-uwh\VERSION`.
2. Scrivere le modifiche in `docs\uwh\CHANGELOG.md` (in tedesco).
3. Controllare questa documentazione rispetto al codice, poi creare di nuovo le versioni tedesca, francese, italiana e
   spagnola da quella inglese – per intero, non a mano a pezzi. Lo stesso vale per il README (`docs\uwh\README.md` e
   `docs\uwh\<lingua>\README.md`).
4. Eseguire `tools\uwh\build.ps1` e `tests\online.tests.ps1`.
5. Unire in `main`.
6. Creare il tag `uwh-v<versione>` e una release su GitHub con `dist\uwh-<versione>.zip` come allegato.

## Testi e traduzioni

- Tutti i testi di uwh si trovano in `apps\cli-uwh\lang\<codice>.yaml`, un file per lingua, con le stesse chiavi.
  L'inglese fa da riserva per i testi mancanti.
- I segnaposto `{0}`, `{1}` … devono esserci in ogni traduzione. Valori sempre tra virgolette doppie.
- Le etichette (OK, INFO …) hanno al massimo 6 caratteri, le diciture del controllo del sistema al massimo 17.
- I testi del catalogo si trovano nelle voci stesse (`descriptionDE` …, vedere
  [settings.md](settings.md#traduzioni)). `sprache.tests.ps1` controlla che ogni voce sia tradotta e ci stia.
- L'installer ha i suoi testi dentro `install.ps1`. Deve restare in puro ASCII e senza BOM, perché `irm … | iex` si
  rompe con un BOM e Windows PowerShell 5.1 leggerebbe come ANSI un file senza BOM. Per questo lettere come ü sono
  scritte come `\u00fc`.
- Gli script integrati portano con sé i testi per tutte e cinque le lingue e li scelgono con `UWH_LANG`.

## Regole del catalogo

- `name` al massimo 24 caratteri, `description` al massimo 31 – in ogni lingua (controllato da `ablauf.tests.ps1`).
- Nomi delle categorie al massimo 40 caratteri (controllato da `sprache.tests.ps1`).
- Ogni `category` deve essere nell'elenco `categories:` in alto.
- Nessun download diretto senza `sha256`.
- Dopo le modifiche: `.\uwh.cmd -Doctor`, `tests\sprache.tests.ps1`, `tests\online.tests.ps1`.

## Convenzioni del codice

- Windows PowerShell 5.1, `Set-StrictMode -Version 2.0`, `$ErrorActionPreference = 'Stop'`.
- Nomi delle funzioni `Verb-Uwh…`; dentro le funzioni, nomi e commenti sono in tedesco.
- I commenti spiegano il perché, non il cosa.
- Fine riga: CRLF per `.ps1`, `.cmd`, i file YAML e Markdown di uwh; LF per `VERSION` (vedere `.gitattributes`).

## Decisioni e motivi

| Decisione | Motivo |
|---|---|
| File personali in `config\` e `data\` accanto al programma, non in AppData | uwh resta portatile: si copia la cartella, e tutto viene con lei. L'aggiornamento non tocca nessuna delle due. |
| Aggiornamento automatico con uno ZIP, senza git | Su Windows git spesso manca. |
| Nessun aggiornamento automatico in una copia di lavoro git | Copiare sopra sovrascriverebbe le modifiche non registrate. |
| Nessun aggiornamento automatico quando `apps\cli-uwh` non è dentro la cartella del suo progetto | Altrimenti l'intero progetto verrebbe copiato in una cartella estranea. |
| Lettore YAML proprio per un piccolo sottoinsieme | Nessun modulo aggiuntivo, niente da scaricare. |
| Tutte le domande prima del primo passaggio | Dopo, l'esecuzione non ha bisogno di nessuno – anche attraverso un riavvio. |
| Risposte nello stato intermedio cifrate con DPAPI | Un'esecuzione interrotta non lascia sul disco nessuna password leggibile. |
| Script in un processo a sé, solo con le variabili richieste | Uno script non può rompere uwh, e un profilo arrivato da altrove non può impostare `PATH` o simili per uno script con diritti di amministratore. |
| Download diretti solo con checksum | Altrimenti qualunque cosa il server consegni verrebbe eseguita con diritti di amministratore. |
| Codici di winget: vengono interpretati solo 0, 3010 e 1641; per il resto uwh chiede cosa è installato | I codici di winget cambiano tra le versioni e significano cose diverse per ogni comando. |
| Secondo tentativo senza `--scope machine` | Alcuni pacchetti esistono solo per l'utente connesso. |
| I pacchetti `with` vengono installati di nuovo all'aggiornamento | `winget upgrade` non vede i plugin di IrfanView, perché non compaiono tra le “App installate”. |
| Nessun Rimuovi per i runtime .NET e C++ | Rimuoverli romperebbe i programmi che ne hanno bisogno. |
| Rimuovi chiede con “No” come predefinito | Un Invio accidentale non deve disinstallare nulla. |
| Riavvio solo con un “sì” chiaro o con `auto` | Un errore di battitura in un profilo non deve mai riavviare un PC senza chiedere. |
| Repo personali solo sotto `data\` (ulh consente qualsiasi percorso) | Così stanno esattamente dove l'aggiornamento non scrive mai. |
| Interruttori per presenza (`enabled:`), come in ulh – ma `false` disattiva | Familiare per chi usa ulh, nessuna trappola per gli altri. |
| Credenziali a git tramite l'ambiente (ulh le mette nell'indirizzo) | Nell'indirizzo finirebbero leggibili in `.git\config`. |
| L'aggiornamento dei repo personali viene tentato una volta, lo scaricamento tre volte | Senza rete, altrimenti ogni avvio aspetterebbe 10 secondi per repo. |
| Barra di avanzamento disattivata per i download | In Windows PowerShell 5.1 rende i download fino a cento volte più lenti. |
| Elenco dei pacchetti una volta per avvio (`winget export`) | `winget list` per ogni pacchetto costa circa un secondo ciascuno. |
| Archivio di rilascio solo con le parti di uwh | 159 KB invece di 20,7 MB. |
| Fusion senza `--globalinstall` | Installato così, Fusion non ha alcuna voce tra le “App installate” e non si potrebbe più rimuovere. |
| WindowGrid senza il suo installer | Il suo installer dà a tutti gli utenti il diritto di scrittura sulla cartella del programma; così chiunque potrebbe sostituire il programma che gli amministratori avviano con pieni diritti. |

## Punti aperti

- `install.ps1` e l'aggiornamento automatico scaricano l'intero progetto (circa 20 MB con ulh) e copiano i file di ulh
  in un'installazione Windows.
- I commenti in testa a `install.ps1` indicano ancora il vecchio percorso `tools\install.ps1`.
- Il workflow di GitHub (`.github/workflows/linux.yml`) controlla solo ulh. I controlli di uwh girano in locale con
  `build.ps1`.
- I 42 programmi aggiunti nella 0.3.0.0 non sono ancora stati installati né rimossi con uwh.

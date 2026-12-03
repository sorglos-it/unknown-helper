# uwh – documentazione

uwh (unknown windows helper) è un menu per Windows. Si selezionano i programmi desiderati, si risponde a qualche
domanda all'inizio, e uwh installa tutto in un colpo solo – anche attraverso un riavvio di Windows. La selezione può
essere salvata come profilo e ripetuta sul PC successivo.

Questa documentazione descrive la versione **0.3.0.0**.

## Indice

| File | Contenuto |
|---|---|
| [installation.md](installation.md) | Requisiti, installazione, primo avvio, aggiornamenti, rimozione |
| [usage.md](usage.md) | Il menu e ogni tasto, le domande, l'esecuzione, i riavvii, i profili, le opzioni da riga di comando, gli script integrati |
| [settings.md](settings.md) | Ogni impostazione: lingua, profili, programmi personali, repo personali, scrivere script |
| [how-it-works.md](how-it-works.md) | Cosa succede all'interno: avvio, piano, diritti di amministratore, modalità di installazione, riavvio, registri, sicurezza |
| [troubleshooting.md](troubleshooting.md) | Problemi frequenti, ogni messaggio con causa e rimedio, codici di uscita |
| [development.md](development.md) | Cartelle, test, build, numeri di versione, rilascio, decisioni e motivi |

## In breve

| | |
|---|---|
| Funziona su | Windows 10 e Windows 11, in Windows PowerShell 5.1 (incluso in Windows) |
| Richiede | winget, il gestore di pacchetti di Windows (app “App Installer”). git solo per i repo personali su un server. |
| Catalogo | 94 voci in 16 categorie (versione 0.3.0.0) |
| Modalità di installazione | winget, Microsoft Store, funzionalità di Windows, componenti facoltativi di Windows, download diretto, moduli PowerShell, script |
| Lingue dell'interfaccia | tedesco, inglese, francese, italiano, spagnolo |
| Installato in | `%LOCALAPPDATA%\Programs\uwh` (con l'installazione a una riga) |
| Licenza | MIT, vedere [LICENSE](../../../LICENSE) |
| Autore | Sorglos Thomas Weirich |

## Stato dei test

- **Controlli automatici:** 201 controlli in 7 file di test superati in Windows PowerShell 5.1 (versione 0.3.0.0).
  Sostituiscono winget, le funzionalità di Windows, i riavvii e la richiesta dei diritti di amministratore con
  sostituti. Verificano quindi cosa decide uwh, non cosa fa Windows. Dettagli: [development.md](development.md#test).
- **Controllo online:** ogni ID di pacchetto del catalogo è stato trovato in winget e nel Microsoft Store (versione
  0.3.0.0).
- **Installazione:** l'installazione dallo ZIP della versione in una cartella vuota è stata provata (versione
  0.3.0.0).
- **Non coperto dai controlli automatici:** installazioni reali con winget, la vera richiesta dei diritti di
  amministratore, un vero riavvio con ripresa automatica, repo personali in rete con SSH o token.
- **Non ancora provato:** i 42 programmi aggiunti nella 0.3.0.0 non sono ancora stati installati né rimossi con uwh.

## Termini usati in questa documentazione

| Termine | Significato |
|---|---|
| Catalogo | L'elenco di tutto ciò che uwh può installare: l'elenco di uwh più le voci personali. |
| Voce | Un programma o un'impostazione del catalogo. Ogni voce ha un **ID** breve, per esempio `7zip`. |
| Profilo | Una selezione salvata, con le risposte. Un file in `apps\cli-uwh\data\profiles\`. |
| Esecuzione | Un passaggio attraverso tutto ciò che è stato selezionato. |
| Diritti di amministratore | Diritti per modificare Windows per tutti gli utenti. Windows chiede “Consentire a questa app di apportare modifiche al dispositivo?”. |
| winget | Il gestore di pacchetti di Windows. uwh lo usa per installare la maggior parte dei programmi. |
| Repo | Abbreviazione di repository: una cartella con voci personali, spesso scaricata con git. |

## Vedere anche

- [README](README.md) – breve pagina iniziale
- [CHANGELOG](../CHANGELOG.md) – cosa è cambiato in ogni versione (in tedesco)
- [ulh](../../ulh/README.md) – l'equivalente per Linux

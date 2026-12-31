+++
title = "Vault e gopass: segreti a livelli per agenti che lavorano davvero"
date = 2026-12-31T00:45:00+01:00
description = "Architettura ibrida Vault e gopass: livelli L1 L2 L3, certificati per agente, elevazione temporanea con emittente confinato, rete a minimo privilegio e verifiche a chiavi bloccate."
tags = ["agents", "vault", "security", "lab", "architecture"]
author = "Tazzo"
+++

Nel mio laboratorio gli agenti non sono una demo: girano su macchine diverse, con ruoli diversi, e per lavorare hanno bisogno di credenziali vere. Token per l'infrastruttura, chiavi per i servizi, accessi di emergenza. Per molto tempo il sistema che teneva insieme tutto questo era gopass: segreti cifrati con GPG in un repository Git, chiavi che sblocco io a mano quando serve.

Funzionava, ma aveva un difetto strutturale. La chiave quotidiana, quella che chiamo Daily, è piatta: quando è sbloccata in un container, qualunque processo in quel container può decifrare tutto il namespace quotidiano, senza distinzione tra un segreto banale e uno critico. A riposo è tutto chiuso e cifrato, ma durante la finestra di sblocco il raggio d'impatto di un errore o di una compromissione è l'intero insieme. Con agenti che lavorano in autonomia, questa è la parte debole del disegno, non la cifratura.

L'alternativa ovvia, spostare tutto in HashiCorp Vault, aveva il difetto opposto: Vault diventava l'unico punto da cui passa l'accesso di emergenza, e se Vault è sigillato o irraggiungibile il laboratorio si ferma proprio quando serve intervenire. Non volevo scegliere tra un sistema troppo piatto e uno troppo fragile. Ho quindi costruito un'architettura ibrida. Questo articolo descrive architettura, modello di minaccia, decisioni e verifiche.

![Livelli dei segreti](diagramma-livelli.jpg)

*Livelli crescenti: accesso permanente solo dove serve al ruolo, token temporaneo per le elevazioni.*

## Tre livelli, e una parte che resta fuori

Il primo lavoro è stato catalogare tutto: 60 percorsi di segreti, uno per uno, e decidere per ciascuno dove deve stare. Il risultato è una divisione in livelli dentro un mount dedicato di Vault, `tazlab-kv/`, separato dal mount che uso per i carichi Kubernetes, in modo che le policy larghe di quel mondo non possano mai toccare le credenziali degli agenti.

| Livello | Quanti | A cosa serve |
|---|---:|---|
| L1, base | 6 | Accesso operativo comune degli agenti principali |
| SVC, di servizio | 4 | Token di bot e servizi, isolati per proprietario |
| L2, intermedio | 12 | Segreti operativi di lavoro quotidiano supervisionato |
| L3, critico | 14 | Credenziali infrastrutturali, divise per dominio |
| Fuori da Vault | 24 | Solo gopass, per scelta |

I 24 esclusi sono la parte più importante del disegno. Le chiavi di unseal e di root di Vault, il materiale PKI, le chiavi private delle GitHub App di amministrazione, il materiale offline e di soccorso restano fuori da Vault, in gopass. La ragione è semplice: Vault non può essere la chiave di se stesso. Se un giorno Vault è sigillato, devo poterlo riaprire con qualcosa che non dipende da Vault. Lo stesso vale per la GitHub App quotidiana, che già emette token di un'ora limitati a un elenco di repository: esporre la sua chiave privata dentro un archivio statico avrebbe annullato proprio la protezione che quel meccanismo mi dà.

In Vault sono entrati 36 segreti su 60. Non è una migrazione a metà: è il confine che ho scelto.

## Identità degli agenti: certificati, non password

Ogni agente fuori dal cluster Kubernetes ha un certificato client X.509 proprio, emesso dalla PKI interna di Vault, con nome distinto per ruolo e validità di 90 giorni. Certificato, chiave privata e autorità di certificazione sono montati in sola lettura nel container. L'agente si autentica a Vault con TLS reciproco e riceve un token di servizio breve e rinnovabile, con le policy minime del suo ruolo. Non ci sono password statiche né token personali permanenti: l'identità è il certificato, l'autorizzazione è la policy, l'elevazione è il token temporaneo.

## Chi emette il token non può leggere il segreto

Il cuore del sistema è la separazione tra chi concede un accesso temporaneo e chi lo usa. L'accesso permanente è differenziato per ruolo: il Supervisore ha L1 e L2 permanenti, il Custode solo L1 permanente e per L2 riceve un token temporaneo. L3 è sempre temporaneo per entrambi. Quando serve un'elevazione, un agente esterno dedicato, che gira su Google Cloud e si spegne da solo quando è inattivo, emette un token temporaneo. Lo sveglio io, a mano, ogni volta. Questo risveglio manuale non è un fastidio da eliminare: è il cancello operativo che rende l'elevazione un atto deliberato.

L'emittente è confinato dalle policy di Vault. Può creare token solo per ruoli predefiniti e approvati, depositarli in una casella di consegna dell'agente destinatario e revocare ciò che ha emesso. Non può leggere nessun segreto L1, L2, L3 o di servizio, non può scrivere policy nuove, non può modificare i ruoli. Se potesse fare anche solo una di queste cose, potrebbe costruirsi da solo l'accesso che gli manca. La regola che riassume il disegno è: chi emette non legge.

Il token emesso vive al massimo un'ora, non è rinnovabile e sopravvive alla revoca del token padre, così posso chiudere subito la sessione dell'emittente senza interrompere il lavoro in corso. La consegna avviene con un involucro monouso: il destinatario lo preleva dalla sua casella, cancella la casella in modo che non restino versioni precedenti, e solo dopo apre l'involucro in memoria. Un secondo tentativo di apertura viene rifiutato. Ogni passaggio è registrato dall'audit di Vault, che ho voluto attivo prima di qualsiasi emissione: senza audit, un sistema di questo tipo non è verificabile, è solo plausibile.

![Elevazione temporanea](diagramma-elevazione.jpg)

*Consegna temporanea: l'emittente deposita un involucro monouso nella casella dell'agente destinatario, ma non può leggere nessun livello.*

Resta un limite che dichiaro apertamente: tra la creazione del token e la sua consegna, l'emittente maneggia per un istante il riferimento all'involucro. Le protezioni sono l'audit obbligatorio, la vita breve dell'involucro e l'apertura monouso, che rende rilevabile un abuso. La fiducia nella macchina emittente resta quindi un elemento reale del sistema, ridotto ma non eliminato.

## Le decisioni che ho preso contro la raccomandazione

Due scelte vanno in direzione opposta a quella più prudente sulla carta, e le ho prese consapevolmente.

La prima: le chiavi GPG restano sulle macchine degli agenti principali, cifrate e chiuse. La raccomandazione era rimuoverle, per ridurre la superficie. Ho deciso di tenerle come via di emergenza completa: se Vault è irraggiungibile, sblocco io a mano e recupero tutto. Il prezzo è che la finestra di sblocco esiste ancora; il beneficio è che il laboratorio non ha un singolo punto di fallimento per l'accesso di soccorso.

La seconda riguarda la sincronizzazione automatica del repository cifrato dei segreti. La raccomandazione era sola lettura dai container, con push manuale. Ho scelto lettura e scrittura, con push automatico. In operatività normale il sistema usa Vault, il repository è solo la copia di emergenza, contiene dati cifrati ed è autoconsistente. L'attrito del push manuale, in un laboratorio domestico, avrebbe prodotto copie non aggiornate proprio nel momento in cui servono.

Questa scelta ha richiesto una compensazione seria, perché il piano gratuito di GitHub non permette di proteggere il branch di un repository privato. Ho quindi aggiunto due controlli indipendenti: un wrapper che accetta solo modifiche attese ai file cifrati e rifiuta tutto il resto, cancellazioni e rinomine comprese, e un backup immutabile del repository su object storage con blocco di 365 giorni, verificato con ripristino e controllo di integrità.

## Fallire in modo esplicito

I primi due consumatori passati al nuovo sistema, l'agente principale del laboratorio e l'helper che genera gli indirizzi firmati per lo scambio file, ora leggono solo da Vault. Se Vault è sigillato o irraggiungibile, falliscono in modo esplicito e mi segnalano il problema. Non c'è nessun ripiego silenzioso su gopass.

È una scelta di disponibilità, e ha un costo dichiarato: un Vault sigillato ferma quei servizi finché non intervengo. La considero la scelta giusta perché il ripiego silenzioso nasconde esattamente i guasti che voglio vedere, e perché la via di emergenza manuale esiste ed è nelle mie mani.

## La verifica: chiavi bloccate, lavoro vero

Un'architettura di sicurezza raccontata senza prove è un'opinione. La verifica finale è stata fatta nelle condizioni che contano: chiavi GPG realmente bloccate, nessun ripiego disponibile, lavoro vero da svolgere.

L'agente principale ha letto da Vault tutti e sette i segreti del suo livello e la sua interfaccia ha superato il controllo visivo su desktop e telefono. Il supervisore ha ottenuto da Vault la credenziale per interrogare il cluster e ha trovato 25 pod in 12 namespace, tutti in stato regolare. L'helper di scambio file ha generato un indirizzo firmato valido e scaricato il file di prova, mentre la credenziale che per scelta resta solo in gopass ha fallito, come doveva, perché la chiave era bloccata. Nei log, nessuna perdita di valori.

A questo si aggiungono le prove negative: tredici tentativi di accesso fuori perimetro dell'emittente, tutti rifiutati; accessi incrociati tra domini critici rifiutati; riuso di un involucro già aperto rifiutato; alla fine di ogni elevazione, verifica che non resti nessun token residuo. E una review indipendente, fatta da un agente che non aveva scritto il sistema e che ha lavorato in sola lettura, ha trovato e fatto chiudere alcuni problemi veri prima della messa in produzione.

## Rete: ogni attore vede solo ciò che deve vedere

I livelli in Vault non sono l'unico confine. Anche la rete privata è stata riconfigurata con lo stesso principio del minimo privilegio: ogni attore ha una propria identità e proprie regole di accesso, e raggiunge solo i servizi necessari al suo ruolo.

In pratica: i dispositivi non più in uso sono stati rimossi, il gruppo degli agenti è stato ristretto, l'agente esterno di Muse raggiunge solo la chat del laboratorio e lo scambio file, il portale dei report è accessibile solo dalla rete privata e non dall'esterno, Vault non è esposto su Internet e non accetta connessioni da chi non deve raggiungerlo. Le regole sono verificate con prove negative: un percorso non autorizzato deve fallire, non solo risultare assente dalla documentazione.

Questo stringe il disegno su due piani indipendenti. Se una policy di Vault fosse troppo larga, la rete limiterebbe comunque chi può arrivare a Vault. Se una regola di rete fosse troppo larga, le policy di Vault e i token brevi limiterebbero comunque cosa si può leggere. Nessuno dei due confini, da solo, deve reggere tutto il sistema.

## Cosa resta aperto

Non presento questo lavoro come chiuso in ogni dettaglio. I segreti in Vault sono ancora statici: un token già letto resta valido fino alla sua scadenza, e i motori dinamici che generano credenziali usa e getta per database e cloud sono un passo successivo. La credenziale amministrativa del cluster è stata divisa in un ruolo operativo quotidiano e uno critico a elevazione temporanea, ma la vecchia credenziale resta nella storia cifrata del repository: ho accettato questo rischio in modo documentato, con il backup immutabile come compensazione, in attesa di una rotazione completa.

La lezione è che in un laboratorio di agenti la gestione dei segreti non è un dettaglio di configurazione, è una parte dell'architettura di governo. Livelli chiari, elevazioni brevi e deliberate, separazione tra chi concede e chi usa, emergenza sempre possibile ma sempre esplicita, e prove fatte nelle condizioni reali, con le chiavi bloccate.

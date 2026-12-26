+++
title = "Da tazvault a memtree: la memoria degli agenti in tre livelli"
date = 2026-12-21T10:00:00+01:00
description = "tazvault è la memoria condivisa dei miei agenti: Markdown sotto Git, struttura a tre livelli presa da Johnny Decimal e adattata al lavoro reale. Da quella regola ho estratto memtree, uno strumento pubblico e riusabile."
tags = ["agenti", "memoria", "tazvault", "memtree", "git", "sicurezza"]
author = "Tazzo"
+++

Nel laboratorio lavoro con più agenti, su macchine diverse, e tutti devono partire dalle stesse informazioni: cosa gira dove, quali regole valgono, quali lavori sono aperti, cosa è stato deciso e perché. Per questo ho costruito tazvault, una base di conoscenza condivisa in Markdown sotto Git: file di testo versionati, sincronizzabili ovunque, leggibili da me e dagli agenti senza intermediari e senza servizi da tenere accesi.

All'inizio bastava una struttura a cartelle organizzata bene. Poi la base è cresciuta: vita personale, progetti tecnici, regole operative, ricerca di lavoro, backlog. Con la crescita è arrivato il problema vero, che non è scrivere le informazioni ma ritrovarle, e soprattutto farle ritrovare a un agente che apre una sessione nuova senza contesto. Una cartella piena di documenti senza una mappa è solo un archivio: la memoria è utile se chi la consulta sa dove guardare, in che ordine, e con quali confini.

## Perché non la memoria vettoriale

La risposta abituale a questo problema è la memoria vettoriale: embedding, ricerca per similarità, un server che indicizza e risponde. L'ho provata, con Mnemosyne e con altre soluzioni, e nel mio caso è risultata scomoda sul piano operativo. Richiede un modello per generare riassunti e vettori, un server raggiungibile, rete tra le macchine degli agenti. Ogni componente in più è una dipendenza in più e un possibile punto di guasto proprio nel momento in cui la memoria serve. C'è poi un problema di governo: quando un agente recupera un frammento per similarità, non è immediato capire perché proprio quello, né correggere la struttura a mano quando il recupero sbaglia.

Gli agenti attuali sanno cercare nei documenti con strumenti ordinari, a condizione che i documenti siano organizzati in modo prevedibile. Ho preferito investire nell'organizzazione e nelle regole di accesso invece che nell'infrastruttura di recupero: meno componenti, comportamento più leggibile, errori più facili da diagnosticare.

## La base: Johnny Decimal

La struttura di partenza viene da Johnny Decimal, il sistema di organizzazione di Johnny Noble. Nella sua forma classica è una gerarchia a tre livelli: le aree, le categorie dentro le aree e gli identificatori numerici assegnati ai singoli elementi. Il principio è lo stesso che cercavo: un numero limitato di livelli, una posizione univoca per ogni cosa, nessuna cartella creata sul momento senza una regola.

La mia struttura prende quel principio ma lo adatta a una memoria di lavoro condivisa con agenti. Johnny Decimal si ferma ai tre livelli: area, categoria, elemento. In tazvault i tre livelli sono il quadro di riferimento, ma sotto il terzo livello c'è tutto quello che serve al lavoro reale: documenti, log, configurazioni, materiali di progetto, con una struttura interna libera perché è lì che le forme cambiano da caso a caso. La rigidità sta dove serve orientarsi, la libertà dove serve lavorare.

## Tre livelli, sempre gli stessi

In tazvault i tre livelli sono dominio, argomento ed elemento: `<dominio>/<argomento>/<elemento>/`. I domini attuali sono `life/`, `tech/` e `work/`, con il `backlog/` dei lavori aperti trattato come area navigabile a parte. I primi due livelli contengono solo metadati, in un file `META.md` che descrive cosa c'è sotto; dal terzo livello in poi la struttura è libera, con una regola semplice: ogni elemento ha un `README.md` conciso e, quando cresce, un indice locale.

![Schema della struttura di memtree: Domain, Topic e Item, con META.md ai primi due livelli e README.md per elemento](structure-it.jpg)

*La struttura a tre livelli. Ai livelli 1 e 2 sta solo `META.md`: la descrizione di cosa contiene il ramo, senza documenti di lavoro. Al livello 3 ogni elemento ha il suo `README.md` e, sotto, la struttura interna è libera.*

Il `META.md` non è un documento in più da mantenere per abitudine: è la scheda che permette a chi entra — persona o agente — di capire in poche righe cosa contiene quel ramo e se vale la pena scendere. Senza, ogni sessione nuova dovrebbe aprire le cartelle una a una per ricostruire la mappa; con, la mappa è già scritta dove serve, e l'indicizzatore la raccoglie nell'indice generale.

Questa prevedibilità ha un effetto pratico preciso sul lavoro degli agenti. Un agente che entra per la prima volta non deve esplorare alla cieca: legge le regole, legge lo stato del laboratorio, guarda i lavori aperti, poi scende nel ramo pertinente. La struttura fa da protocollo di orientamento e riduce il bisogno di un sistema di recupero che indovini il contesto.

A tenere insieme la base ci sono due script, e solo due: un indicizzatore che rigenera la mappa dei contenuti e un controllo dei link che segnala i riferimenti rotti. L'indicizzatore percorre i tre livelli, legge i `META.md` e i `README.md` e produce un `index.md` compatto, una riga per elemento con la sua descrizione: è la mappa che un agente legge all'avvio per orientarsi in una sola lettura, invece di esplorare l'intero albero e consumare contesto. Il controllo dei link verifica che i riferimenti tra documenti puntino a file esistenti, perché una memoria con link rotti è una memoria inaffidabile. Sono Bash puro, senza dipendenze di runtime: niente Python, niente Node, niente database, niente server, niente fase di build. Markdown, Git e strumenti di sistema. Se cambio macchina o agente, la memoria si sposta con un clone e continua a funzionare.

## Da tazvault a memtree

A un certo punto è diventato chiaro che la parte interessante non era più tazvault in sé, ma la regola che lo governa. Quella regola poteva servire anche fuori dal mio laboratorio, a chiunque lavori con agenti che devono condividere una memoria senza dipendere da un servizio esterno. Così l'ho estratta in un progetto separato, memtree: una skill per agenti, pubblica e con licenza MIT, installabile con gli strumenti standard delle skill, con documentazione su [memtree.tazlab.net](https://memtree.tazlab.net). tazvault ne resta l'esempio vivo, la base reale su cui la regola viene provata ogni giorno; i due condividono lo stesso indicizzatore, configurato in tazvault.

Memtree porta con sé anche un explorer offline: un `index.html` generato nella base, che si apre dal file system con un doppio clic, senza server locale, con l'albero completo, ricerca full-text con anteprima dei risultati, anteprime inline dei `README.md`, collegamenti tra documenti e backlink. La ricerca funziona anche senza rete, che per una memoria di lavoro è la condizione normale, non l'eccezione: la consulto in locale, la sincronizzo con Git quando serve, e l'assenza di rete non blocca né la lettura né la scrittura.

![L'explorer offline di memtree nella demo sul sito: albero dei tre livelli a sinistra, scheda dell'elemento con file, anteprima e backlink a destra](explorer-demo.jpg)

*L'explorer offline nella demo su [memtree.tazlab.net](https://memtree.tazlab.net): a sinistra l'albero Domain/Topic/Item con filtro, a destra la scheda dell'elemento selezionato, con i suoi file, l'anteprima inline e i backlink. Lo stesso `index.html` viene generato in ogni base inizializzata e si apre da disco, senza rete.*

## I confini contano quanto la struttura

Una memoria condivisa tra agenti pone un problema di sicurezza evidente: dentro ci sono informazioni personali, di lavoro e del laboratorio. La mia risposta è stata separare i piani. I segreti non stanno in tazvault: stanno in un repository cifrato a parte, con chiavi che apro io. La memoria contiene struttura, regole e stato, non credenziali. Un agente può leggere tutta la base e sapere come è fatto il laboratorio senza poter compiere operazioni che richiedano una chiave.

È lo stesso principio che applico al resto del laboratorio: confini espliciti, accessi che passano da punti definiti, e ciò che deve restare chiuso che resta chiuso anche se il resto viene letto. La comodità di una memoria unica non deve trasformarsi in un unico punto di esposizione.

## Cosa resta quando gli strumenti cambiano

In questo periodo cambio strumenti in continuazione: agenti, interfacce e orchestrazioni durano settimane, poi arriva qualcosa di meglio e si ricomincia. È il ritmo di questo momento e non ha senso fingere che rallenti. Quello che non cambio è la memoria: la struttura a tre livelli, i file di testo, Git. Gli agenti passano, la base di conoscenza resta, e ogni nuovo agente che entra la trova già ordinata, con le regole scritte e i lavori aperti al loro posto.

La lezione che ne traggo è operativa prima che teorica: investire poco negli strumenti, che invecchiano in fretta, e molto nella struttura dei dati e delle regole, che è la parte che sopravvive a ogni cambio. Un'azienda che porta agenti nei propri processi ha lo stesso problema in scala più grande: prima ancora di scegliere il modello o l'interfaccia, deve decidere dove sta la conoscenza, chi la può leggere, con quali confini, e come resta ordinata quando le persone e gli strumenti cambiano.

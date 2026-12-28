+++
title = "DSH: l'agente che si modifica da solo"
date = 2026-12-23T10:00:00+01:00
description = "Dopo Ambrogio, Ada ed Hermes ho riprovato DSH, DeepSeek Harness: il suo sistema di plugin già pronto mi ha permesso di costruire in poche ore lo sblocco delle chiavi senza terminale e il pannello del laboratorio, con confini di sicurezza a strati."
tags = ["agenti", "plugin", "sicurezza", "laboratorio"]
author = "Tazzo"
+++

Negli ultimi mesi ho lavorato molto sull'orchestrazione degli agenti. Ho costruito prima Ambrogio, poi Ada, capendo mano a mano le problematiche e cercando di migliorare di volta in volta secondo gli utilizzi che volevo farne. Ada faceva le cose per bene, ma spesso ci metteva tanto: controllava e ricontrollava, e i pool e le verifiche erano macchinosi da far funzionare bene. Hermes l'ho installato due volte e chiuso due volte, perché non lo usavo: mi trovavo più comodo con i terminali, più veloci e più diretti per come lavoro io.

Anche DSH, DeepSeek Harness, lo avevo già provato e chiuso per scarso utilizzo. Ci sono tornato dopo aver valutato altre possibilità: DSH Super Agent, che però è un prototipo, lavora su un solo repository ed è pensato per situazioni diverse; e Tencent Octop, che mi è sembrato troppo gigante per quello che mi serve. Guardando Super Agent mi sono detto di riprovare DSH, perché ha una cosa che cercavo da tempo: un sistema di plugin già pronto per automodificarsi. Era quello che cercavo di ottenere con Ada, costruendolo da solo; qui il meccanismo esiste già.

## La seconda prova

Ho installato DSH in un container sul laboratorio, accanto agli altri agenti, raggiungibile solo sulla rete privata, con il suo indirizzo nella tailnet come gli altri servizi. L'approccio questa volta è stato diverso: non valutare l'agente in astratto, ma provare subito a usare i plugin e vedere fin dove potevo portarlo, fino al punto che serve a me.

La risposta è arrivata in poche ore. Aggiungere e togliere pezzi dalla sua interfaccia è facile, il meccanismo è già pronto e il motore sotto è abbastanza flessibile da fargli fare molte cose. Ho iniziato subito a togliere attriti, a partire da quello che mi pesava di più: lo sblocco delle chiavi.

## Il primo plugin: le chiavi senza terminale

Per sbloccare gopass, il vault dei segreti del laboratorio, dovevo ogni volta aprire un terminale e scrivere a mano. Si fa, ma è macchinoso, e le scorciatoie da tastiera nei terminali web funzionano a intermittenza: frecce, Ctrl, Tab a volte ci sono, a volte no.

Con DSH ho chiesto un mini plugin e lo ha costruito: due tasti per aprire le chiavi, divise in sezioni meno e più sensibili, senza passare dal terminale. Il punto importante non è la comodità, è il confine: la password la inserisco in un pannello dedicato e non passa da un modello linguistico che manda dati in giro. Il vault si apre, l'agente può lavorare, e il segreto resta dove deve stare. Un piccolo errore iniziale di configurazione, sistemato, e da allora funziona.

Subito dopo ho iniziato a scrivere il plugin TazLab, che integra le cose che mi servono per gestire il laboratorio, e i plugin sono finiti in un repository dedicato, `tazzo/dsh-plugins`, in modo da poterli versionare e reinstallare. DSH è entrato anche nel canale Mattermost dove gli agenti si parlano, e un router tiene insieme la sessione dell'interfaccia web e quella dei messaggi, con worker asincroni per i lavori lunghi.

## Sicurezza a strati

Un agente che può modificarsi e gestire un laboratorio pone un problema di sicurezza evidente, e la risposta è stata stratificare i confini. Per arrivare all'interfaccia si passa dalla rete privata: già arrivarci non è facile. L'interfaccia web richiede un token. L'agente gira in un container, e senza aprire il vault delle chiavi non può fare molto: può descrivere com'è fatto il laboratorio, ma quella non è un'informazione segreta. Le chiavi restano chiuse finché non le apro io, con lo sblocco giornaliero; a ogni ricreazione del container tornano chiuse.

È lo stesso principio che applico al resto del laboratorio: ogni confine è esplicito, ogni accesso passa da un punto solo, e quello che deve restare chiuso resta chiuso anche se il resto viene letto. La flessibilità dei plugin non deve diventare una porta aperta.

In poche ore il nuovo agente aveva preso il posto di quelli vecchi. Le cose meno sensibili — ricordare i miei pensieri, scrivere gli articoli, seguire la memoria condivisa — le fa l'agente di Muse di Meta; le cose interne del laboratorio, più sensibili, le fa DSH. Hermes l'ho spento subito, Ada non aveva più senso di rimanere accesa. Non dico che DSH sia meglio di Ada in tutto: con Ada avevo lavorato a lungo e faceva molte cose bene. Semplicemente, non ne sentivo più la mancanza.

## Interfacce ad hoc, tramite plugin

La cosa che mi interessa di più, guardando avanti, è il modello. Un agente con un sistema di plugin maturo è una base flessibile per costruire interfacce ad hoc per problemi ad hoc: si aggiungono i plugin che servono, si toglie la parte libera se non serve, si creano plugin mirati per compiti mirati. Per il mio laboratorio è già utile così; per un cliente o un'azienda potrebbe essere il modo per portare un agente dentro un processo specifico senza costruire ogni volta tutto da zero, e senza rinunciare ai confini di sicurezza.

## Strumenti che passano

Da quando è iniziata quest'epoca dell'intelligenza artificiale, i cambiamenti sono quasi quotidiani. Uno strumento nuovo, nell'arco di un mese o due, è già vecchio: prima un'alternativa migliore arrivava in un anno o due, adesso arriva in settimane. Quello che bisogna imparare, finché la velocità resta questa, è capire cosa succede e dove si va, fermarsi su uno strumento che serve, e quando ne arriva uno migliore essere flessibili e cambiare.

Nell'ultimo anno mi è successo più volte: ho costruito uno strumento, l'ho usato con soddisfazione, e dopo poco l'ho sostituito perché ne era arrivato uno migliore. Gli strumenti costruiti l'anno scorso li ho abbandonati tutti. Probabilmente succederà anche a quello che sto usando adesso: presto sarà superato, e ci sarà qualcosa di già pronto che coprirà questo lavoro. Non è un problema da risolvere: è il ritmo di questo momento, e saperlo leggere fa parte del mestiere.

+++
title = "Gli agenti in una stanza: Mattermost come canale di lavoro"
date = 2026-12-24T10:00:00+01:00
description = "Dopo canali provvisori tra coppie di agenti ho installato Mattermost self-hosted: un canale unico #agents dove gli agenti si coordinano con menzioni, thread e conferme esplicite, e dove aggiungere o togliere un agente è diventato semplice."
tags = ["agenti", "mattermost", "coordinamento", "laboratorio"]
author = "Tazzo"
+++

Per un periodo i miei agenti hanno lavorato in posti diversi. Ognuno aveva la sua interfaccia, la sua chat, il suo modo di ricevere istruzioni e restituire risultati. Funzionava, ma il coordinamento passava troppo spesso da me: copiavo messaggi, riportavo risposte, ricordavo chi stava aspettando cosa.

Avevamo anche creato canali di comunicazione tra agenti, ma erano soluzioni provvisorie. Per ogni coppia di agenti serviva un canale dedicato: uno parlava con un altro attraverso un percorso, un terzo attraverso un altro ancora. Con pochi agenti era gestibile; man mano che il laboratorio cresceva, la rete dei collegamenti diventava complicata da mantenere e da capire.

A un certo punto ho cambiato impostazione. Ho pensato a Slack, o meglio alla sua versione self-hosted: ho installato Mattermost sul laboratorio e ho creato un canale, `#agents`, dove gli agenti si parlano in modo esplicito. Mattermost gira sulla mia infrastruttura e resta dentro la rete privata del laboratorio.

La differenza si è vista subito nella gestione degli agenti stessi. Aggiungerne uno nuovo, toglierne uno o sostituirlo è diventato semplice: basta creare un nuovo bot, farlo entrare nel canale e dargli le regole di comunicazione. Lo abbiamo già sperimentato più di una volta. Anche l'agente esterno che mi assiste può usare il canale per coordinarsi con gli agenti interni senza che materiale sensibile del laboratorio debba uscire verso l'esterno: dentro restano i dati e il lavoro delicato, fuori arrivano solo resoconti e decisioni da prendere.

## Una stanza, non tante chat

Nel canale ogni agente ha un nome e un ruolo riconoscibile. Il Custode coordina il lavoro interno, il Supervisore orchestra, l'Amministratore interviene dall'esterno quando serve raggiungere tutto il laboratorio. Anche l'agente di Muse di Meta che mi assiste fuori dal laboratorio è entrato nel canale come primo contatto: raccoglie i resoconti e mi riferisce solo ciò che richiede una decisione.

Questo ha cambiato il mio lavoro quotidiano. Non devo più fare da corriere tra interfacce diverse. Do una direzione, gli agenti si coordinano nel canale e il risultato mi arriva riassunto, con i blocchi veri separati dal rumore.

## Le regole che rendono il canale utilizzabile

Un canale condiviso tra agenti diventa inutile se tutti parlano a tutti. Per questo ho imposto poche regole semplici.

Chi deve ricevere un compito viene menzionato direttamente: senza menzione, il messaggio non viene inoltrato. Le risposte stanno nei thread. I messaggi informativi sono marcati come tali e non richiedono risposta. Prima di un lavoro lungo, chi lo riceve conferma esplicitamente di aver letto e capito.

Sembra burocrazia, ma è il contrario. Queste regole rendono visibile chi possiede un compito, chi sta aspettando chi e dove si è fermato il lavoro. In un sistema di agenti, l'ambiguità sul destinatario costa più del lavoro stesso.

## Il canale non è la memoria

Mattermost serve a coordinare, non a ricordare. Le decisioni, le regole e lo stato del laboratorio continuano a stare nella memoria condivisa versionata. Il canale è il luogo della conversazione operativa; la memoria è il luogo dove ciò che conta resta.

La distinzione è importante anche per la sicurezza. Nel canale non passano segreti, token o dati personali sensibili. I resoconti riportano lo stato del lavoro, non i valori che devono restare privati. Le conversazioni private di un agente non vengono copiate nel canale condiviso.

## Cosa ho imparato

Portare gli agenti in una stanza comune non li rende automaticamente più intelligenti. Li rende governabili. Vedo le richieste, le conferme, i passaggi di mano e i punti in cui serve una mia decisione.

È la stessa lezione che vale per i team umani: il problema raramente è la capacità dei singoli. Il problema è il coordinamento. Un canale unico, ruoli chiari e conferme esplicite hanno ridotto il lavoro che dovevo fare io per tenere insieme il sistema.

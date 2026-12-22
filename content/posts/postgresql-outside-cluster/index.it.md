+++
title = "PostgreSQL fuori dal cluster: il database non ha bisogno di un orchestratore"
date = 2026-12-19T10:00:00+01:00
description = "Nel vecchio cluster PostgreSQL girava con l'operatore Crunchy PGO e backup PITR su S3. Sulla nuova macchina singola gira in Docker fuori da K3s, con pgBackRest per backup continui e ripristino a un punto nel tempo: la garanzia sta nello strumento, non nell'orchestratore."
tags = ["postgresql", "kubernetes", "docker", "backup", "infrastruttura"]
author = "Tazzo"
+++

Nel cluster Kubernetes del laboratorio PostgreSQL era un cittadino di prima classe: operatore Crunchy PGO, istanze dichiarate in Git, backup su S3 con PITR, pgAdmin, segreti iniettati da Vault. Era la cosa giusta da imparare, e per un anno ha funzionato. Ma quando a dicembre ho ridisegnato il laboratorio attorno a una sola macchina, con i siti su K3s a nodo singolo e gli agenti in Docker, ho dovuto decidere dove mettere il database. La risposta è stata: fuori dal cluster, in un container Docker sulla stessa macchina, raggiungibile solo dalla rete privata.

## Perché fuori

Un database è un servizio con stato, con un ciclo di vita lungo e dati che devono sopravvivere a tutto il resto. Kubernetes è bravissimo a sostituire pod senza stato; con lo stato, su un nodo solo, aggiunge solo strati: operatore, volumi, segreti, backup orchestrati. Ogni strato è una cosa in più che può rompersi nel momento in cui il database serve davvero.

Fuori dal cluster, PostgreSQL è un container con un volume, una porta sulla rete privata e un nome nella tailnet. Lo aggiorno quando decido io, lo riavvio in secondi, e se K3s è in manutenzione il database resta in piedi per gli agenti che lo usano. La separazione è la stessa che ho applicato al resto della piattaforma: nel cluster ciò che è dichiarativo e sostituibile, fuori ciò che è stateful e personale.

## Chi lo usa

Il database è una risorsa condivisa della macchina, non di un singolo carico. Lo usano gli agenti in Docker, che lo raggiungono dalla rete privata, e i servizi dentro K3s, che lo vedono come un servizio esterno dichiarato nei manifesti: dal punto di vista di un pod, PostgreSQL è un indirizzo stabile con un nome, non importa se gira dentro o fuori. Questa è la parte che mi interessa: il contratto è l'indirizzo e il protocollo, non il luogo dove il processo gira. Se domani il database si sposta su un'altra macchina, cambio un record e i manifesti non se ne accorgono.

## Backup e PITR anche fuori

La parte più preziosa della complessità dell'operatore erano i backup continui con ripristino a un punto nel tempo. Quella garanzia non voglio perderla, e non dipende dall'orchestratore: dipende da un base backup periodico e dall'archiviazione continua dei WAL fuori dalla macchina. Fuori dal cluster la fa pgBackRest, installato nella stessa immagine del database perché è PostgreSQL a chiamarlo a ogni segmento WAL completato.

La configurazione è piccola. PostgreSQL archivia ogni segmento con `archive_command = 'pgbackrest --stanza=main archive-push %p'` e un `archive_timeout` di sessanta secondi, così anche a database quieto perdo al massimo un minuto di scritture. pgBackRest carica su S3 in modo asincrono, cifrando lato client con AES-256: sul bucket arrivano solo dati cifrati. Backup completi e differenziali girano da cron, e la retention scade da sola i WAL più vecchi del backup più vecchio tenuto. Il ripristino a un punto nel tempo è un comando, `pgbackrest restore --type=time`, che rigioca i WAL fino al secondo scelto — per esempio il minuto prima di una migrazione sbagliata.

Due cautele restano. Se l'archiviazione fallisce, PostgreSQL accumula WAL sul disco finché si riempie: va monitorata, è l'incidente classico di questo schema. E un backup mai ripristinato è una speranza, non un backup: una prova di ripristino automatica e periodica, in un container usa e getta, è parte del sistema, non un extra. Accanto, un dump logico settimanale resta la via di fuga portabile tra versioni maggiori.

## Il senso

Non è una critica a PostgreSQL su Kubernetes: su un cluster vero, con più nodi e un team, l'operatore è la scelta giusta. È una questione di proporzione. Su una macchina sola, il database rende meglio come servizio semplice e stabile fuori dall'orchestratore, e il cluster resta leggero per ciò che sa fare bene: dichiarare e sostituire applicazioni senza stato.

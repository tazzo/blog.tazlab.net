+++
title = "K3s su una macchina sola: Kubernetes senza il cluster"
date = 2026-12-18T10:00:00+01:00
description = "Dopo un anno di cluster Kubernetes vero e il ritorno a una sola macchina Docker, ho rimesso i siti pubblici su K3s a nodo singolo con Flux CD: cosa ho tenuto, cosa ho buttato, e perché gli agenti restano fuori in Docker."
tags = ["kubernetes", "k3s", "flux", "docker", "infrastruttura"]
author = "Tazzo"
+++

Per un anno il mio laboratorio è stato un cluster Kubernetes vero: nodi Talos su Hetzner e Proxmox, Longhorn per lo storage distribuito, MetalLB, cert-manager, Prometheus. Funzionava, e mi ha insegnato molto. Ma a dicembre ho ridisegnato tutto attorno a una sola macchina virtuale, e i siti pubblici — blog, wiki, ambrogio, teaching — sono finiti prima in container Docker dietro Caddy.

Docker andava bene, ma mi mancava la parte che nel cluster mi piaceva di più: dichiarare in Git cosa deve girare e lasciare che sia il sistema a riconciliare, con aggiornamenti immagine automatici e rollout senza downtime. La domanda era se Kubernetes avesse senso su una macchina sola, con 4 vCPU e meno di 8 GiB di RAM condivisi con gli agenti AI, Vault e il resto della piattaforma.

La risposta è K3s: la distribuzione leggera di Kubernetes, un singolo binario, pensata anche per l'edge. Dal 18 dicembre i siti girano su K3s a nodo singolo sulla stessa macchina, gestiti da Flux CD come prima.

## Cosa ho tenuto e cosa ho buttato

Prima di migrare ho fatto l'inventario completo dei componenti Flux del vecchio cluster, dividendoli in tre gruppi: da riusare, da rimuovere, da adattare.

Riusati quasi identici: i controller Flux, le definizioni delle applicazioni, l'automazione degli aggiornamenti immagine (ImageRepository, ImagePolicy, ImageUpdateAutomation) che pubblica i rollout con tag immutabili, e Reloader, che riavvia i pod quando cambia un Secret o una ConfigMap.

Rimossi: Longhorn — lo storage distribuito su un nodo solo è peso senza scopo, K3s ha già local-path —, l'operatore PostgreSQL, Dex e oauth2-proxy, lo stack di monitoraggio kube-prometheus, troppo pesante per la macchina, e le applicazioni ritirate. PostgreSQL, quando serve, gira fuori dal cluster in Docker: un database è un servizio con stato, non ha bisogno di un orchestratore per stare in piedi, e tenerlo fuori semplifica backup e ripristino.

Adattati: il vecchio cluster si aspettava un DaemonSet kube-flannel che in K3s non esiste, perché Flannel è dentro il binario — senza togliere quel controllo, Flux restava in attesa per sempre. E Traefik, che prima riceveva un indirizzo dal load balancer cloud, ora sta su una NodePort locale dietro Caddy.

## Caddy davanti, Traefik dentro

La scelta di rete è stata conservativa: Caddy resta sul bordo, sulle porte 80 e 443, gestisce i certificati Let's Encrypt e sta dietro Cloudflare. Inoltra le richieste a Traefik dentro K3s, che continua a smistarle secondo gli Ingress dichiarati in Git. Il salto in loopback costa una frazione di millisecondo, e in cambio ho potuto migrare un sito alla volta senza downtime: prima un sito come pilota, poi gli altri. Se K3s è in manutenzione, il bordo pubblico resta in piedi.

## Dentro K3s i siti, fuori gli agenti

Nel cluster ci sono solo i siti pubblici: applicazioni senza stato, che si possono riavviare, aggiornare e sostituire in qualunque momento. Tutto il resto è rimasto fuori, in container Docker sulla stessa macchina: gli agenti AI, Vault, gli strumenti interni. Non è un ripiego, è una divisione precisa. Gli agenti hanno bisogno di volumi persistenti, di accesso diretto alla rete privata e di cicli di vita lunghi; metterli in Kubernetes aggiungerebbe manifesti e complessità senza dare nulla in cambio. I siti, al contrario, guadagnano dal rollout controllato e dagli aggiornamenti automatici. Ogni carico sta dove rende meglio: K3s per ciò che è dichiarativo e sostituibile, Docker per ciò che è stateful e personale.

## etcd dal primo giorno

K3s di default usa SQLite come datastore. Io l'ho installato con `--cluster-init`, cioè con etcd incorporato, come un cluster vero: costa qualche decina di MiB di RAM in più, ma mi permette di provare ad aggiungere e togliere nodi — server e worker — senza migrare il datastore o ricostruire tutto. Il nodo singolo è la configurazione di oggi, non un vicolo cieco: la struttura dichiarativa è la stessa che girerebbe su tre nodi.

La migrazione è avvenuta in quattro passi verificati in un giorno: bootstrap del cluster e di Flux senza carichi, scheletro della piattaforma, un sito pilota, poi gli altri con probe e limiti di risorse aggiunti dove mancavano. Le probe contano: senza readinessProbe, Kubernetes può mandare traffico a un pod che non è ancora pronto; con le probe, il rollout aspetta e un'immagine rotta si ferma da sola.

## Il senso

Kubernetes su una macchina sola non serve a scalare: serve a mantenere un modo di lavorare. Dichiaro in Git cosa deve esistere, Flux lo applica, le immagini si aggiornano da sole con tag immutabili, i rollout non buttano giù i siti. Il cluster è diventato un dettaglio sostituibile — oggi un nodo, domani tre se serve — e la conoscenza sta nei manifesti, non nella macchina.

È la stessa filosofia del resto del laboratorio: infrastruttura dichiarativa, ricostruibile in fretta su qualunque macchina, senza che il sistema dipenda da un pezzo di hardware particolare.

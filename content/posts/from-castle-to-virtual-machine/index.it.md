+++
title = "Dal castello alla macchina virtuale"
date = 2026-12-20T10:00:00+01:00
description = "Per un anno il laboratorio è stato un cluster Kubernetes su Talos: solido e dichiarativo, ma sproporzionato. A dicembre ho spostato tutto su una sola macchina virtuale, riaprendo Kubernetes in forma ridotta con K3s: stessa architettura, scala giusta."
tags = ["kubernetes", "k3s", "infrastruttura", "docker", "gitops"]
author = "Tazzo"
+++

Per un anno il mio laboratorio è stato un cluster Kubernetes su Talos, su Hetzner: nodi, Flux CD per il GitOps, Vault per i segreti, certificati, rete privata. Un castello: solido, dichiarativo, ricostruibile da zero dai repository. E, come un castello, sproporzionato rispetto a chi ci abita.

## Il problema

Il cluster serviva a imparare e a dimostrare: e in questo ha funzionato. Ma in produzione ci giravano pochi servizi, quasi tutti miei, e il costo — in denaro e in attenzione — era quello di un'infrastruttura pensata per carichi e squadre che non ho. Ogni aggiornamento, ogni nodo, ogni componente della piattaforma era tempo sottratto ai progetti che il laboratorio doveva ospitare: Ada e gli altri agenti.

A dicembre ho spento il castello e ho spostato tutto su una sola macchina virtuale, tazlab-cloud. Per un po' il cluster è rimasto in standby, mentre verificavo che la macchina sola reggesse davvero.

## Cosa ho tenuto

Non ho buttato l'architettura, ho buttato la scala. Sulla macchina virtuale ho riaperto Kubernetes in forma ridotta, con K3s a nodo singolo: stessi manifesti, stesso GitOps con Flux, stessi ingress. Accanto, in Docker, i servizi con stato e gli agenti, che di un orchestratore non hanno bisogno. PostgreSQL fuori dal cluster, la rete privata Tailscale con un indirizzo per servizio, i segreti in Vault: le scelte di fondo sono rimaste quelle del castello.

La differenza è che ora la piattaforma è una macchina sola, e la manutenzione è proporzionata: un sistema operativo da aggiornare, un backup da verificare, nessun nodo da sostituire alle tre di notte.

## Il senso

Un'infrastruttura dichiarativa vale per quello che permette di ricostruire, non per quanto è grande. Il castello mi ha insegnato a costruire; la macchina virtuale mi lascia il tempo di abitarci. Se un domani i carichi cresceranno, i repository sono gli stessi e il cluster si riapre in grande: ma sarà una scelta, non un'abitudine.

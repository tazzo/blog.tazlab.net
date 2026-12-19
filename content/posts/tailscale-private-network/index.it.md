+++
title = "Ogni servizio con il suo indirizzo: la rete privata del laboratorio"
date = 2026-12-16T10:00:00+01:00
description = "Tornato a una sola macchina Docker, ho messo Tailscale come rete privata del laboratorio: un sidecar per servizio, ogni servizio con il suo IP e il suo nome nella tailnet, ACL per ruolo e niente più SSH diretti."
tags = ["tailscale", "rete", "docker", "sicurezza", "infrastruttura"]
author = "Tazzo"
+++

## Da dove venivo

Spento il cluster Kubernetes e tornato a una sola macchina con container Docker, restava da decidere come raggiungere i servizi privati del laboratorio: gli agenti, Vault, il database, gli strumenti di gestione. Il modo vecchio era una somma di SSH diretti e porte esposte, ognuna da proteggere e ricordare. Funzionava, ma la superficie da difendere cresceva con ogni servizio, e la gestione passava sempre dalla macchina, mai dal servizio.

## La decisione: la rete privata come piano di controllo

Ho scelto di usare Tailscale come rete privata del laboratorio e di far passare da lì tutta la gestione. Niente più SSH diretti verso le porte pubbliche: la macchina espone su internet solo il web, dietro Cloudflare, e tutto il resto vive nella tailnet, raggiungibile solo dai miei dispositivi e dai miei agenti.

## Un sidecar per servizio

Ogni servizio privato ha accanto un container sidecar `tailscale/tailscale` che lo registra nella rete con un'identità propria: un indirizzo `100.x`, un nome come `vault.magellanic-gondola.ts.net`, certificati HTTPS automatici. Ada-bot, TazPod, Vault, Hermes, Portainer, PostgreSQL, la homepage e il backlog hanno ognuno il loro indirizzo, come macchine separate, anche se girano tutti sulla stessa cx33.

![Ogni servizio con il suo indirizzo nella tailnet](tailscale-services-it.png)

```yaml
services:
  vault:
    image: hashicorp/vault:1.19.5
    network_mode: service:vault-ts

  vault-ts:
    image: tailscale/tailscale:latest
    hostname: vault
    environment:
      - TS_AUTHKEY=${TS_AUTHKEY_VAULT}
      - TS_EXTRA_ARGS=--advertise-tags=tag:vault-api
    volumes:
      - vault-ts-state:/var/lib/tailscale
```

Il servizio condivide la rete del sidecar: per la tailnet è un nodo a tutti gli effetti, con la sua chiave, il suo nome e le sue regole.

## Le ACL per ruolo

L'identità porta con sé le regole. Ogni nodo ha tag per ruolo — `tag:ai-agent`, `tag:vault-api`, `tag:ops`, `tag:tazlab-db` — e le ACL di Tailscale decidono chi può parlare con chi: gli agenti raggiungono Vault e il database sulle porte giuste, gli strumenti di gestione restano per me, il database non accetta connessioni da chi non deve. La sicurezza si sposta dalla porta esposta all'identità nella rete: non conta più da dove arrivi, conta chi sei.

## Cosa cambia in pratica

Raggiungo ogni servizio da ovunque con il suo nome e HTTPS, senza VPN da accendere e senza ricordarmi porte e tunnel. Gli agenti lavorano sulla stessa rete privata, con gli stessi nomi, ovunque girino. Se sposto un servizio su un'altra macchina, il suo indirizzo lo segue: il nome resta, cambia solo dove gira il container.

## Preparare il terreno

La rete viene prima del cluster. Il cluster tornerà, in una forma diversa da quella di prima — sto sperimentando K3s, che ha una filosofia molto diversa da Talos e merita un articolo suo — ma quando tornerà, i servizi avranno già identità, nomi e rotte nella rete privata. Prima ho messo a posto le strade; le case possono cambiare.

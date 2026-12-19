+++
title = "Da Fly.io a una sola macchina: il web non dorme mai"
date = 2026-12-13T10:00:00+01:00
description = "Ho spostato i siti pubblici su Fly.io per pagare al secondo, ma crawler e bot tenevano la macchina accesa più di metà del tempo. Il ritorno a una sola VM Hetzner cx33, ricostruita senza downtime nonostante fosse fuori stock."
tags = ["fly.io", "hetzner", "cloudflare", "infrastruttura", "bot"]
author = "Tazzo"
+++

## La promessa: pagare al secondo

L'8 dicembre ho spostato i miei cinque siti pubblici — blog, wiki, e le pagine di Ambrogio, didattica e Halloween — dal cluster Kubernetes su Hetzner a Fly.io, e ho spento il cluster. La promessa di Fly.io è semplice: le macchine si pagano al secondo, si spengono quando nessuno visita e si riaccendono alla prima richiesta.

```toml
app = "tazlab-web"
primary_region = "fra"

[http_service]
  auto_stop_machines = true
  auto_start_machines = true
  min_machines_running = 0
```

Per siti statici con poco traffico sembrava la scelta ovvia: niente server acceso ventiquattro ore per servire qualche pagina.

## La misura: la macchina non dorme

Il problema è che sul web non ci sono solo visitatori. Ho estratto gli eventi della macchina Fly dal 7 al 13 dicembre: 3.576 eventi, 588 cicli di accensione e spegnimento. Prima che il DNS pubblico puntasse alla macchina, era accesa il 3,9% del tempo, solo per i miei test. In produzione, dall'8 al 13 dicembre, è stata accesa il 53,5% del tempo, con 576 risvegli e una sessione mediana di 6 minuti e 49 secondi.

![Percentuale di attività giornaliera della macchina Fly.io e numero di risvegli](flyio-uptime-daily-it.png)

Il proxy di Fly spegne la macchina dopo circa cinque minuti senza richieste, ma i crawler esterni — `meta-webindexer`, `DuckDuckBot` e gli altri — colpiscono i domini pubblici ogni trenta-sessanta secondi e la risvegliano subito. Anche di notte: il 12 dicembre alle tre del mattino la macchina è stata accesa 46 minuti in un'ora, svegliata otto volte.

![Attività ora per ora nelle ultime 48 ore su Fly.io](flyio-last-48h-hourly-it.png)

## Il tentativo: filtrare con Cloudflare

Ho provato a correggere il tiro mettendo Cloudflare davanti come proxy, invece del DNS diretto. Ho scritto cinque regole WAF sui bot, più rate limiting e bypass della cache dove serviva: bloccati gli user agent aggressivi e senza scopo, le scansioni verso percorsi inesistenti e le richieste ripetute troppo ravvicinate; lasciati passare i crawler istituzionali e quelli che devono passare, come i motori di ricerca, perché un sito che blocca tutto sparisce dagli indici.

I primi tentativi di filtro avevano funzionato poco: eravamo ancora intorno all'85% di attività. Restringendo le regole sono sceso, ma mai sotto il 40%: il traffico legittimo dei bot buoni basta da solo a tenere sveglia la macchina. Il risparmio teorico del pagamento al secondo, nel mio caso, non esisteva: il traffico automatico è la norma, non l'eccezione.

## La decisione: una sola macchina

Ho deciso di tornare a una sola macchina virtuale Hetzner, una cx33, per web e servizi insieme: prezzo fisso, comportamento prevedibile, una cosa sola da gestire, con Docker, Ansible e Terraform a descrivere tutto. Fly.io è diventato un punto di passaggio, non la destinazione.

Restava un problema pratico: la cx33 era fuori stock da giorni, con un controllo automatico ogni ora che non trovava disponibilità. Non potevo affittarne una seconda per costruire la copia pulita della macchina ristrutturata e poi scambiare i ruoli, come avrei fatto normalmente. E quella che avevo già affittato non volevo perderla: cancellandola, non avrei potuto riaverla.

## I salti: ricostruire senza downtime

Ho affittato una macchina temporanea più grande, una cpx22, e ci ho replicato l'intera nuova struttura: la configurazione è codice, Ansible idempotente e Docker, quindi la stessa ricetta che avrebbe costruito la cx33 ha costruito la macchina temporanea, e lì l'ho validata per intero, servizi compresi. Prima di toccare la cx33 ho preso uno snapshot Restic su Cloudflare R2, così da poter tornare indietro. Poi, dalla macchina temporanea, ho dato il comando per ricostruire la cx33 da zero con la stessa ricetta, tenendo i servizi pubblici attivi durante il passaggio. A ricostruzione verificata, ho spostato il traffico sulla cx33 e cancellato la macchina temporanea.

I servizi non sono mai andati giù, e alla fine mi sono tenuto l'unica cx33 che avevo, ristrutturata. È la stessa filosofia del resto del laboratorio: se la macchina è ricostruibile da codice in modo idempotente, spostarsi e ricostruire sono operazioni, non traumi. E quando il traffico non dorme mai, il prezzo fisso di una macchina semplice batte il prezzo al secondo di una piattaforma che si sveglia a ogni bot.

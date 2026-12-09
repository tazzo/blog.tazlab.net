+++
title = "Oltre il Castello di Kubernetes: Perché Sto Migrando il TazLab sulle MicroVM di Fly.io"
date = 2026-12-09T10:40:00+01:00
draft = true
description = "Dopo quasi un anno su Kubernetes e il trasloco d'emergenza su Hetzner, il laboratorio cambia rotta: perché tre macchine virtuali nel cloud per quattro siti statici non avevano più senso, il limite di KVM sulle VPS condivise per isolare gli agenti e la prima tappa della migrazione su Fly.io."
tags = ["kubernetes", "flyio", "microvm", "caddy", "hetzner", "vault", "devops", "migrazione"]
author = "Tazzo"
+++

Nell'[ultimo articolo](/posts/the-pc-broke-and-the-move-to-hetzner/) avevo raccontato come la rottura termica del PC di casa avesse costretto il **Castello Effimero** a traslocare sul cloud Hetzner nel giro di due ore. Quella notte aveva dimostrato sul campo la bontà della separazione tra Terraform e Flux CD: le macchine fisiche possono cedere, ma l'infrastruttura governata dal codice rinasce altrove senza perdere dati.

A distanza di poche settimane da quel recupero d'emergenza, però, ho preso una decisione netta nella direzione opposta: **spegnere definitivamente il cluster Kubernetes** e iniziare a migrare l'intero ecosistema TazLab su **Fly.io**. Questo articolo racconta il perché di questa svolta, i numeri che l'hanno resa inevitabile, le prime scelte architetturali per spostare il fronte web e la roadmap per portare nella nuova casa anche database, memoria vettoriale e agenti.

---

## Il bilancio di un anno su Kubernetes: quando la teoria incontra la realtà

Il cluster Kubernetes del laboratorio è nato tra ottobre e dicembre 2025. Sapevo fin dal primo giorno che orchestrare nodi Talos Linux, storage distribuito con Longhorn, certificati automatizzati, Ingress Traefik, operatore Tailscale e un'istanza dedicata di **HashiCorp Vault** per servire pochi siti personali fosse una scelta palesemente sovradimensionata.

Ma quello non era un limite del progetto: era il suo scopo. Conoscevo già l'architettura di Kubernetes sulla carta, ma c'è una distanza enorme tra studiare un modello teorico e mantenerlo vivo in produzione davanti ai casi limite reali. Durante quasi un anno di lavoro sul cluster e decine di articoli di laboratorio, il sistema mi ha costretto a confrontarmi con problemi concreti che nessuna guida introduttiva mette in prima pagina:

- **La gestione rigorosa dei segreti e della PKI:** integrare Vault esterno con **Vault Secrets Operator (VSO)** per ruotare credenziali dinamiche su PostgreSQL e rilasciare certificati mTLS ai pod, scoprendo sul campo dettagli come il confronto letterale del claim `bound_issuer` sui token JWT o il troncamento silenzioso dei bundle PEM quando uno script legge solo la prima riga di un segreto.
- **Lo storage stateful e i ripristini reali:** gestire aggiornamenti major su CrunchyData Postgres Operator (passaggio a PostgreSQL 17), verificare l'integrità dei backup differenziali su S3 con `pgBackRest` e trasformare il restore da intervento manuale a procedura dichiarativa nei manifest.
- **L'orchestrazione dei servizi attorno al laboratorio:** collegare la memoria multi-agente (prima il server MCP artigianale **Mnemosyne**, poi **Hindsight** su `pgvector`), esporre in sicurezza gli endpoint interni sulla tailnet e rendere l'intero albero `tazlab-k8s` agnostico rispetto all'infrastruttura sottostante.

Quell'investimento ha centrato il bersaglio: mi ha dato padronanza pratica su sicurezza, networking e gestione dello stato in Kubernetes. Proprio perché quell'obiettivo formativo era ormai raggiunto, però, mantenere accesa l'infrastruttura ha iniziato a presentare il conto — letteralmente.

---

## I due motivi per cambiare rotta (e il muro di KVM)

Finché il cluster girava sul Mini PC di casa, l'unica spesa ricorrente nel cloud era una singola VPS esterna su Hetzner dedicata a Vault. Con l'incidente hardware di fine ottobre e il failover su Hetzner Cloud, la fotografia è cambiata di colpo.

### 1. Tre macchine virtuali nel cloud per servire quattro siti statici
Per mantenere in vita il cluster su Hetzner stavo pagando **tre macchine virtuali cloud** di taglia media (`cx33`): una per Vault (`lushycorp-vm`), una per il Control Plane (`k8s-cp-01`) e una per il Worker (`k8s-wk-01`), oltre ai due volumi Longhorn da 40 GB e a due Load Balancer dedicati.

Sostenere un costo mensile di questo ordine per esporre pubblicamente quattro siti statici (blog, wiki, pagina di Ambrogio e portale principale) più due piccole applicazioni web (`teaching` e `halloween`) non era più giustificabile. La complessità operativa e la spesa fissa erano diventate sproporzionate rispetto al carico reale.

### 2. L'esigenza delle microVM per isolare gli agenti
Il secondo motivo nasce dall'evoluzione stessa del laboratorio. Negli ultimi mesi il focus del TazLab si è spostato sempre più sugli **agenti AI autonomi** (come Ada e gli ambienti operativi di TazPod) che leggono repository, eseguono comandi ed editano codice in autonomia.

Quando gli agenti diventano operativi sul sistema, l'isolamento offerto dai soli container Docker o Podman — per quanto rafforzato da namespace e sandbox **Landlock** — mostra un confine preciso: tutti i container condividono lo stesso kernel dell'host. Cercando un livello di confinamento più stretto ho iniziato a guardare alle **microVM**.

> **Approfondimento — Container, VM e microVM:** Un *container* condivide il kernel del sistema operativo ospite isolando processi e filesystem tramite *namespace* e *cgroups*. Una *macchina virtuale* tradizionale avvia un proprio kernel su hardware virtualizzato completo, ma con consumi elevati di memoria e tempi di boot di decine di secondi. Una **microVM** (come quelle basate su [Firecracker](https://firecracker-microvm.github.io/)) elimina l'emulazione di periferiche superflue e avvia un kernel Linux dedicato in poche centinaia di millisecondi, offrendo isolamento hardware via KVM con un'impronta di memoria minima.

Qui però mi sono scontrato con un vincolo fisico delle VPS tradizionali: sulle istanze condivise di Hetzner la **virtualizzazione annidata (KVM)** non è disponibile. Per avere `/dev/kvm` e lanciare microVM al posto dei container Docker o Podman avrei dovuto passare a macchine dedicate o di fascia ben superiore, aumentando ulteriormente la spesa invece di ridurla.

### La risposta: Fly.io come nuovo terreno di sperimentazione
**Fly.io** incrocia esattamente entrambe le esigenze. È una piattaforma costruita nativamente sopra microVM Firecracker gestite dal provider: ogni workload gira nel proprio kernel isolato senza dover mantenere in piedi un hypervisor proprio, e la piattaforma permette di sospendere automaticamente le macchine quando non c'è traffico (*scale-to-zero*) riducendo drasticamente i costi.

Anche in questo passaggio non manca una componente di sperimentazione consapevole: la configurazione che sto disegnando è più articolata del minimo indispensabile perché voglio capire dal vivo come si comporta una piattaforma basata su microVM — dalle reti private tra macchine alle prestazioni edge fino all'ottimizzazione estrema della spesa — ma con una ridondanza e un costo nettamente inferiori rispetto a un intero cluster Kubernetes.

---

## Fase 1: Migrare il fronte web (`tazlab-web`) senza riscrivere nulla

La prima prova concreta riguardava il livello più esposto ma anche più immediato: portare fuori dal cluster tutti i siti pubblici del dominio `tazlab.net` (blog, wiki, `ambrogio.tazlab.net`, `teaching.tazlab.net` e `halloween.tazlab.net`).

### Le scelte implementative: perché una sola macchina multi-container
Su Fly.io l'approccio istintivo sarebbe stato creare cinque applicazioni distinte, ciascuna con la propria Fly Machine e il proprio indirizzo. Ho valutato questa strada e l'ho scartata per tre motivi pratici:
1. Cinque macchine indipendenti moltiplicano i punti di gestione, i certificati e le finestre di risveglio (*cold start*).
2. I tre siti Hugo compilati da Nginx consumano pochissima memoria a riposo; dedicarvi tre VM separate spreca risorse.
3. Un unico punto di ingresso semplifica il routing per hostname e l'osservabilità dei log HTTP.

Ho scelto quindi di sfruttare il supporto **multi-container all'interno di una singola Fly Machine** (`tazlab-web`, taglio `shared-cpu-1x` con 512 MB di RAM nella regione `fra`):

- **Un container `caddy:2-alpine` davanti a tutti**, in ascolto sulla porta `:80`, che funge da reverse proxy per `Host` e gestisce i redirect permanenti dell'apex (`tazlab.net`, `www.tazlab.net`, `lab.tazlab.net`) verso `blog.tazlab.net`.
- **Tre container Nginx interni** (`tazzo/tazlab-blog`, `tazzo/tazlab-wiki`, `tazzo/tazlab-ambrogio-site`), in ascolto esclusivamente su `127.0.0.1` alle porte `8001`, `8002` e `8003`.
- **Due backend applicativi Python/Uvicorn** (`tazzo/tazlab-teaching` sulla porta `8081` e `tazzo/tazlab-halloween` sulla porta `8082`), anch'essi rilegati su loopback locale.

Poiché tutti i container dentro la stessa Fly Machine condividono il network namespace di loopback, il traffico interno tra Caddy e i cinque servizi viaggia su `127.0.0.1` senza attraversare reti esterne né richiedere mesh aggiuntive.

```toml
app = "tazlab-web"
primary_region = "fra"

machine_config = "machine_config.json"

[http_service]
  internal_port = 80
  force_https = true
  auto_stop_machines = "stop"
  auto_start_machines = true
  min_machines_running = 0

  [[http_service.checks]]
    interval = "30s"
    timeout = "5s"
    grace_period = "15s"
    method = "GET"
    path = "/healthz"

[[vm]]
  size = "shared-cpu-1x"
  memory = "512mb"
```

E nel `Caddyfile` del container `proxy`, il routing resta essenziale e leggibile:

```caddyfile
:80 {
	handle /healthz {
		log_skip
		respond "ok" 200
	}

	@blog_host host blog.tazlab.net
	handle @blog_host {
		reverse_proxy 127.0.0.1:8001
	}

	@blog_redirect host tazlab.net www.tazlab.net lab.tazlab.net
	handle @blog_redirect {
		redir * https://blog.tazlab.net{uri} permanent
	}

	@wiki_host host wiki.tazlab.net
	handle @wiki_host {
		reverse_proxy 127.0.0.1:8002
	}

	@ambrogio_host host ambrogio.tazlab.net
	handle @ambrogio_host {
		reverse_proxy 127.0.0.1:8003
	}

	@teaching_host host teaching.tazlab.net
	handle @teaching_host {
		reverse_proxy 127.0.0.1:8081
	}

	@halloween_host host halloween.tazlab.net
	handle @halloween_host {
		reverse_proxy 127.0.0.1:8082
	}
}
```

### Scale-to-zero e protezione perimetrale su Cloudflare
Impostare `min_machines_running = 0` con `auto_stop_machines = "stop"` significa che, in assenza di richieste, Fly.io ferma la microVM e azzera il consumo di CPU/RAM; alla prima richiesta HTTP successiva la riavvia automaticamente in un paio di secondi.

Questo meccanismo però introduce un dettaglio operativo importante: **se lasci la macchina esposta direttamente agli scanner automatici di Internet, i bot la tengono sveglia tutto il giorno**. Dai log dei primi giorni su Fly era evidente il rumore costante di scansioni verso percorsi tipici di WordPress, `.env` o scanner generici.

La soluzione è stata collocare **Cloudflare** davanti a `tazlab-web` in modalità proxy attivo con regole WAF e **Rate Limiting** configurate sul dominio `tazlab.net`: le scansioni malevole e il traffico automatizzato superfluo vengono bloccati all'edge di Cloudflare prima ancora di raggiungere il proxy di Fly.io, lasciando alla microVM il solo traffico legittimo e consentendole di rimanere spenta per gran parte della giornata.

### La prova sul campo: perché non si è rotto nulla
La transizione del fronte web è stata praticamente indolore. Non è stato necessario riscrivere i siti né modificare le pipeline di build su GitHub Actions: tutte le immagini erano già pronte su Docker Hub e configurate per ricevere traffico HTTP dietro un reverse proxy. È bastato definire il descrittore della macchina multi-container, verificare il comportamento sugli endpoint temporanei e girare i record DNS su Cloudflare.

---

## La chiusura definitiva del cluster Kubernetes

Una volta verificato che tutti i siti rispondevano stabilmente da Fly.io, ho completato lo spegnimento definitivo del cluster Kubernetes su Hetzner seguendo una checklist rigorosa per non lasciare dati o credenziali orfane:

1. **Audit completo e salvataggio dei segreti:** prima di toccare i nodi ho estratto da HashiCorp Vault tutte le chiavi statiche che non erano ancora allineate in `gopass` (credenziali dei database di servizio, segreti OAuth di Dex e OAuth2-Proxy, certificati wildcard, token operativi) e ho aggiornato il token di root nel repository cifrato locale, verificando anche il ripristino del backup automatico su S3 degli snapshot Raft di Vault.
2. **Verifica dei backup stateful:** controllata su S3 (`s3://tazlab-storage/pgbackrest/`) la presenza dell'ultima catena valida di backup completo, differenziali e archivio WAL per PostgreSQL (`mnemosyne`, `hindsight`, `tazlab`, `grafana`).
3. **Teardown infrastrutturale:** eliminati via API Hetzner i nodi `k8s-cp-01` e `k8s-wk-01`, i due volumi Longhorn, i due Load Balancer, la rete privata e il firewall dedicati al cluster, mantenendo invece attiva la sola `lushycorp-vm` di Vault come archivio e servizio di supporto durante la transizione.
4. **Pulizia di DNS e rete:** rimossi da Cloudflare i record obsoleti del cluster (`kube.tazlab.net`, `auth.tazlab.net`, `dex.tazlab.net`) e cancellati da Tailscale i 14 dispositivi offline legati ai vecchi ingress e all'operatore Kubernetes.

---

## La roadmap: trasferire tutto il TazLab su Fly.io

Il fronte web è solo il primo tassello. L'obiettivo è spostare progressivamente l'intero laboratorio su Fly.io, un componente alla volta, verificando a ogni passo costi, prestazioni e affidabilità:

1. **Database PostgreSQL:** ricostruire l'istanza Postgres su Fly appoggiandosi ai backup `pgBackRest` già salvati su S3, mantenendo intatta la continuità dei dati storici.
2. **Memoria vettoriale (`Mnemosyne` / `Hindsight`):** ricollegare il database vettoriale e i servizi MCP/API della memoria multi-agente una volta online il nuovo Postgres.
3. **Ada:** spostare l'assistente e il suo motore durevole su una microVM dedicata, preservando il database SQLite operativo e l'accesso ai workspace dei progetti.
4. **TazPod:** portare infine su microVM anche il mio ambiente di sviluppo personale — su cui ho già avviato le prime prove con volume persistente su Fly — chiudendo il cerchio verso un laboratorio interamente basato su microVM.

---

## Conclusioni: la portabilità paga due volte

A quasi un anno dall'inizio dell'avventura con Kubernetes e poche settimane dopo il trasloco d'emergenza da Proxmox a Hetzner, emerge una lezione che vale ben oltre il singolo provider scelto.

1. **Le scelte architetturali dell'inizio reggono anche al cambio di paradigma:** progettare il TazLab attorno a componenti effimeri, containerizzati e separati dai propri dati ha reso possibili due migrazioni molto diverse in pochissimo tempo. Prima mi ha permesso di spostare un intero cluster da casa al cloud in due ore; oggi mi ha permesso di uscire del tutto da Kubernetes senza dover riscrivere le applicazioni.
2. **Ogni tecnologia ha un ciclo utile chiaro:** Kubernetes è stato uno strumento straordinario per trasformare la teoria in esperienza reale sui problemi di produzione. Riconoscere quando un'infrastruttura ha esaurito il suo ruolo didattico — e avere il coraggio di smontarla quando i costi superano il valore — fa parte della buona ingegneria tanto quanto saperla costruire.
3. **Nessun teardown si improvvisa:** prima di distruggere un cluster, l'unica garanzia reale contro la perdita silenziosa è confrontare ogni segreto attivo con il proprio password manager cifrato e verificare fino all'ultimo WAL la leggibilità dei backup remoti.

Il Castello Effimero non scompare con Kubernetes: cambia semplicemente forma, passando da tre macchine virtuali fisse a microVM più piccole, isolate e pronte a spegnersi quando non servono.

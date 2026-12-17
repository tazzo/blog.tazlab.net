+++
title = "Chi sono"
date = 2025-12-20T12:00:00Z
description = "Roberto Tazzoli: fisico, ex programmatore back-end, insegnante di Matematica e Fisica, oggi concentrato su platform engineering e agenti AI in produzione."
tags = ["biografia", "fisica", "informatica", "ia", "kubernetes"]
author = "Tazzo"
showAuthor = false
showDate = false
showReadingTime = false
showPagination = false
+++

Sono Roberto Tazzoli. Ho una laurea in Fisica e ho lavorato come programmatore back-end, come ricercatore in intelligenza artificiale per la diagnostica medica e, dal 2013, come insegnante di Matematica e Fisica a Mantova. Negli ultimi anni il mio tempo libero è tornato all'informatica con intensità da tempo pieno: infrastrutture cloud-native, agenti AI e i sistemi che servono per farli lavorare in modo affidabile.

In questo blog documento quel lavoro. Gli articoli raccontano problemi reali del mio laboratorio, le scelte che ho fatto e i risultati, in ordine cronologico da più di un anno.

## Formazione e primi lavori

Mi sono laureato in Fisica all'Università di Bologna con 110/110, indirizzo elettronico, cibernetico e intelligenza artificiale. La tesi riguardava le Support Vector Machines applicate alla diagnosi precoce di tumori in immagini radiografiche, con algoritmi scritti in C e C++ e interfaccia in Java.

Dopo la laurea ho lavorato come assegnista di ricerca a Bologna su sistemi di intelligenza artificiale per la diagnostica medica. Ho poi conseguito un Master in Tecnologia dell'Informazione al CEFRIEL del Politecnico di Milano.

Dal 2003 al 2007 ho lavorato a Milano come analista sviluppatore back-end in Objectway, per clienti come ING Bank e H3G. Dal 2007 al 2011 ho lavorato come libero professionista a Bologna, progettando e sviluppando portali web.

## Insegnamento

Dal settembre 2013 insegno Matematica e Fisica in un istituto secondario di Mantova. Oltre alla didattica, mi occupo dell'infrastruttura informatica della scuola e di percorsi formativi sull'uso dell'intelligenza artificiale per studenti e personale.

L'insegnamento mi ha dato una competenza che uso anche nel lavoro tecnico: spiegare sistemi complessi in modo chiaro, distinguendo ciò che è essenziale da ciò che è dettaglio.

## TazLab

TazLab è la piattaforma che ho costruito e che gestisco dal 2025. È nata come laboratorio domestico ed è diventata un'infrastruttura reale, con servizi pubblici, backup, monitoraggio e procedure di ripristino verificate.

Ho lavorato con Kubernetes su Talos Linux, GitOps con Flux CD, Terraform e Terragrunt, HashiCorp Vault, certificati mTLS, Tailscale e osservabilità con Prometheus e Grafana. L'infrastruttura è passata da hardware domestico a macchine cloud e, quando l'hardware si è rotto o le esigenze sono cambiate, ho migrato i servizi su nuove strutture. Costruisco infrastrutture dichiarative con infrastructure as code, pensate per essere ricostruite in fretta e in modo ripetibile: è così che gestisco il cloud, con procedure verificate di backup e ripristino. Ogni passaggio è documentato negli articoli di questo blog.

## Ada e gli agenti AI

Il progetto su cui lavoro oggi è Ada, un orchestratore di agenti AI sviluppato in TypeScript su Pi Durable, una libreria per agenti durevoli che conservano lo stato e riprendono il lavoro dopo un riavvio.

Il primo modello era una squadra permanente di agenti: consumava troppe risorse e si bloccava spesso. L'ho sostituito con un unico agente di coordinamento che delega a lavoratori temporanei con ambito definito e scadenza. Le regole di funzionamento sono nate dai problemi incontrati in produzione e sono descritte negli articoli dedicati ad Ada.

Lavoro abitualmente con agenti di coding, in modo critico, sia per il codice sia per la gestione dell'infrastruttura. Le decisioni restano mie: gli agenti eseguono, io definisco obiettivi, vincoli e criteri di verifica.

## Oggi

Il mio interesse principale è portare tecnologie AI dentro le aziende e costruire le strutture che permettono di usarle e farle crescere in modo affidabile: platform engineering, DevOps, MLOps e automazione agentica, nell'industria e nei servizi in generale, inclusi ambiti come la logistica e il settore medico.

Il [curriculum](/it/cv/) riassume esperienze e competenze. Gli articoli di questo blog ne sono la documentazione dettagliata.

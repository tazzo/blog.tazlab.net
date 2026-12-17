+++
title = "Ada, dalla squadra alla governante: perché un solo agente che delega"
date = 2026-12-14T10:40:00+01:00
description = "Il primo modello di Ada era una squadra permanente di agenti con nomi e ruoli. Consumava troppo e si bloccava spesso. Il passaggio a un unico agente di coordinamento che delega a lavoratori temporanei, e il confronto con il prototipo super agent di DeepSeek."
tags = ["agenti", "ada", "orchestrazione", "deepseek", "affidabilita"]
author = "Tazzo"
+++

Nel [primo articolo su Ada](/it/posts/ada-the-house-of-agents/) ho raccontato la notte della migrazione e le regole di funzionamento nate da quei problemi. Avevo chiuso con una domanda aperta: la squadra permanente di agenti consumava molte risorse e si bloccava spesso. In questo articolo spiego che cosa ho cambiato e perché.

## Il modello iniziale

Ada è nata su Pi Durable, una libreria per agenti durevoli: agenti che conservano lo stato e riprendono il lavoro dopo un riavvio. Il primo modello era quello dei sistemi multi-agente: più agenti permanenti, ognuno con un nome, un ruolo e un mandato scritto. Ada amministrava, Enrico faceva l'ingegnere, Renato ricercava, Orfeo organizzava, Debora progettava.

L'idea era ragionevole: dividere il lavoro per competenza, come in una piccola squadra. Nella pratica sono emersi tre problemi.

Il primo è il consumo. Ogni agente permanente mantiene il proprio contesto e lo rilegge a ogni turno. Con cinque o sei agenti attivi, gran parte delle risorse andava nel mantenere in vita le conversazioni, non nel lavoro.

Il secondo è il coordinamento. Gli agenti dovevano passarsi informazioni, e ogni passaggio era un punto in cui il contesto si perdeva o si duplicava. Il costo di coordinare la squadra cresceva più in fretta del lavoro svolto.

Il terzo sono i blocchi. Un agente in attesa di un altro, una coda che nessuno svuotava, un compito assegnato a chi non poteva svolgerlo: con più attori permanenti, stabilire chi fosse responsabile di un'attesa diventava difficile.

## Il nuovo modello

Ho cambiato struttura. Ora c'è un solo agente di coordinamento, Ada, volutamente snello: non svolge il lavoro in prima persona, può solo delegare. Il lavoro lo fanno lavoratori temporanei, creati per un compito specifico, con un ambito definito e una scadenza. Quando il compito finisce, il lavoratore viene rimosso.

Questo risolve i tre problemi in modo diretto. Il consumo cala, perché esiste un solo contesto permanente e i lavoratori portano solo le informazioni del loro compito. Il coordinamento si semplifica, perché ogni lavoratore risponde a un solo coordinatore e riceve un compito già delimitato. I blocchi si vedono, perché ogni attesa ha un responsabile unico: Ada.

Restano le regole del primo articolo: mandati scritti, esiti verificati e non dichiarati, limiti ai cicli ripetuti, rinunce registrate. Cambia chi le applica: non più una squadra che si controlla a vicenda, ma un coordinatore che assegna, verifica e chiude.

## Il confronto con il super agent di DeepSeek

Mentre facevo questo passaggio, DeepSeek ha pubblicato un prototipo di ricerca chiamato super agent. L'ho studiato e la somiglianza con la nuova Ada mi ha colpito: eventi che arrivano dall'esterno, regole che distinguono un'informazione da un permesso, mandati scritti, il lavoro accettato che diventa un compito con ambito chiaro, un lavoratore con una sessione propria che lo esegue, e l'operatore umano che interviene solo per le decisioni e i risultati.

Non ho copiato quel prototipo: Ada era già diventata praticamente la stessa cosa partendo dai problemi del laboratorio. Dal confronto ho preso spunto per un paio di dettagli, ma la direzione era già quella. Lo considero una conferma utile: quando due percorsi indipendenti arrivano alla stessa struttura, probabilmente quella struttura risponde a un problema reale, che in questo caso è il costo dell'attenzione di chi supervisiona gli agenti.

## Conclusione

La lezione è semplice. Più agenti permanenti non significa più capacità: significa più contesti da mantenere, più coordinamento e più attese senza responsabile. Un coordinatore snello che delega a lavoratori temporanei costa meno, si controlla meglio e rende chiaro chi risponde di ogni compito.

La casa di Ada resta. Sono cambiati gli abitanti: non più una squadra fissa, ma una governante e lavoratori che arrivano per un compito e poi se ne vanno.

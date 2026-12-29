+++
title = "Cambio Supervisore: da T3 Code ad Antigravity"
date = 2026-12-28T10:00:00+01:00
description = "T3 Code mi ha dato per mesi accesso web e mobile agli agenti via ACP. Ora Antigravity web/PWA e cloud tolgono uno strato intermedio: Supervisore diretto, Amministratore da svegliare, meno terminale e più interfaccia grafica."
tags = ["agenti", "antigravity", "t3-code", "laboratorio"]
author = "Tazzo"
+++

Di T3 Code non ho mai parlato in un articolo, ma è un paio di mesi che lo uso. È uno strumento ottimo e funziona molto bene. Lo usavo soprattutto perché mi permetteva di collegarmi all'agente interno al laboratorio, Antigravity, sia dal web sia da un'applicazione sul telefono. Era molto comodo.

Dietro le quinte T3 Code gestisce gli agenti con il protocollo ACP e può far partire anche Antigravity, che normalmente, per i termini di servizio dell'abbonamento, non può essere usato come API con un indirizzo, come invece faccio con altri servizi. Per questo l'ho sempre usato dietro T3 Code, che funziona molto bene come raccoglitore di agenti. Lo uso da quando ho smesso di usare Ambrogio, che faceva lo stesso lavoro: usava il protocollo ACP per orchestrare agenti dietro le quinte, senza violazione dei termini di servizio.

Il Supervisore del laboratorio, TazPod, per un po' ha quindi lavorato attraverso due strati: T3 Code davanti e, sotto, Antigravity. Funzionava, ma era un passaggio in più tra me, il canale degli agenti e l'agente vero.

Adesso Antigravity è uscito con gli agenti sia sul cloud sia comandabili da remoto. In Italia non è ancora uscito tutto, ma il server da montare perché giri dietro le quinte si può già fare, e posso già accedervi tramite l'interfaccia web che si installa come PWA su Android in maniera molto semplice. Funziona bene: così posso usare Antigravity come Supervisore gestito tramite web e anche da telefono.

Sto testando anche Antigravity in versione cloud, che gira sui computer di Google. È un agente esterno al laboratorio, perché gira su un'altra macchina, e anche quello funziona bene. L'unico peccato è che dopo cinque minuti che la chat non è attiva la macchina si spegne: non è sempre presente, va svegliato quando serve. Va bene così, perché sarà l'Amministratore, quello che interviene quando qualcosa non va sulla macchina principale. Siccome non è sulla stessa macchina, può intervenire quando serve: lo sveglio e lo faccio lavorare. Anche lui è stato messo sulla tailnet, è inserito nel gruppo come tutti gli altri e può parlare sulla chat condivisa. Solo che deve essere svegliato.

Il passaggio del Supervisore è avvenuto il 26 dicembre, dentro lo stesso container e sotto la supervisione del Custode, Pi Roam. Prima del cambio definitivo ho fatto le prove in parallelo, con un nome temporaneo, e un riavvio controllato: la chat unica è rimasta intatta e il nuovo Supervisore ha ripreso a rispondere. A quel punto il nome è tornato quello di sempre, TazPod.

T3 Code non è stato cancellato. Resta acceso in silenzio, senza rispondere, finché non decido io: se qualcosa va storto, la strada vecchia è ancora lì. È lo stesso criterio usato per gli altri strumenti del laboratorio: si cambia in fretta, ma il ritorno deve restare possibile finché il nuovo non ha dimostrato di reggere.

Il cambio ha però lasciato un vuoto concreto. Il terminale di Antigravity è scarno, soprattutto da telefono: mancano tasti come le frecce e Control, e sbloccare le chiavi del laboratorio da lì era macchinoso. Invece di tenere in vita il vecchio strumento per quella sola funzione, ho fatto costruire due interfacce dedicate per il Supervisore, una per lo sblocco delle chiavi e una terminale, con la barra dei tasti speciali sopra la tastiera del telefono. La sera stessa le ho provate e funzionavano.

C'è anche una ragione più generale. È un po' che ho smesso di usare tmux o Herdr, e adesso sta uscendo anche un nuovo multiplexer da terminale che si chiama Rex. Fanno tutti lo stesso lavoro e lo fanno bene, ma nell'epoca dell'intelligenza artificiale un'interfaccia da terminale comincia a essere un po' piccola e scomoda. Sono sempre stato un lavoratore da terminale, ci ho lavorato tantissimo tempo e mi sono sempre trovato bene. Adesso però, con i nuovi agenti AI, avere un'interfaccia grafica a volte è necessario: per vedere dei grafici, per passare delle immagini, per gestire la comunicazione con molti agenti in maniera migliore.

L'interfaccia grafica, come quella che uso su Pi Roam, è molto più gestibile e funziona meglio. Sono già un po' di mesi che non lavoro più da terminale se non quando è strettamente necessario: uso quasi sempre l'interfaccia web o quella di Android, e questo mi permette di lavorare a un altro livello pur avendo le stesse capacità di prima.

L'evoluzione verso l'interfaccia web di Pi Roam e di Antigravity, togliendo lo strato nel mezzo, è un passaggio che ci permette di lavorare più a stretto contatto: meno strati intermedi. Anche se T3 Code è stato un ottimo strumento, ha funzionato molto bene e, nelle situazioni corrette, è uno strumento che consiglio.

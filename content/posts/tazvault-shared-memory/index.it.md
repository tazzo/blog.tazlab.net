+++
title = "tazvault: la memoria condivisa dei miei agenti"
date = 2026-12-17T10:00:00+01:00
description = "Dopo Mnemosyne e Hindsight sono tornato alle cartelle: tazvault e tazlab-secrets, due repository Git che bastano per ripartire su qualunque macchina, con qualunque agente, in dieci minuti."
tags = ["agenti", "memoria", "tazvault", "gopass", "portabilita"]
author = "Tazzo"
+++

Prima di costruire sistemi di memoria per i miei agenti, avevo già un sistema a cartelle. Poi sono passato alle skill, ho costruito Mnemosyne, una memoria vettoriale, e ho provato Hindsight.

Questi sistemi funzionano, ma nel mio caso sono scomodi: servono modelli linguistici per riassunti e vettori, un server raggiungibile da agenti che lavorano su macchine diverse, una rete privata per collegarle. Ogni pezzo aggiunto richiede manutenzione.

Sono tornato alle cartelle, in modo più ordinato: tazvault, un repository Git di documenti di testo, diviso tra vita personale e lavoro tecnico, con regole scritte per chi vi accede. Ogni agente sincronizza prima di scrivere e firma con il proprio nome. Gli agenti sono ormai capaci di cercare da soli: basta indicare l'ingresso, leggono le regole e trovano quello che serve, senza conoscenza pre-indicizzata.

Il vantaggio più grande è la portabilità, nella stessa filosofia del resto del laboratorio: essere effimero, spostare tutto in modo agile, come quando si è rotto il computer di casa e cluster, container e backup automatizzati mi hanno permesso di ripartire altrove. Accanto a tazvault tengo tazlab-secrets: un repository con i segreti del laboratorio, cifrati con gopass, che li gestisce con Git e GPG e li rende disponibili solo a chi ha le chiavi. Le due cartelle bastano: le scarico su qualunque computer, faccio leggere a un agente le direttive, gli apro le chiavi, e in dieci minuti lavoro su una macchina nuova, con accesso alla VPN e al laboratorio.

È successo di recente con l'agente di Muse di Meta: ha letto le regole in tazvault e ci siamo organizzati subito, l'agente prepara e pubblica sul blog, le mie macchine installano, senza costruire quasi niente. Passo allo stesso modo tra Codex, Claude, Gemini e DeepSeek: ognuno trova quello che gli altri hanno scritto e continua da lì.

Server e database vettoriali in altre situazioni possono essere utili, ma per come lavoro io gli svantaggi non reggono il confronto con due cartelle. Smetterò di usare i vecchi tipi di memoria e continuerò con tazvault.

+++
title = "Blood vs Rust: come giudicare un linguaggio nell'era degli agenti"
date = 2026-12-29T10:00:00+01:00
description = "Stesso problema, stessi contratti, limiti controllati: Rust resta più veloce a eseguire e costruire, Blood è vicino sul caso grande e produce un binario più piccolo. La misura decisiva è il tempo per arrivare al primo codice corretto con un agente."
tags = ["agenti", "rust", "blood", "benchmark", "laboratorio"]
author = "Tazzo"
+++

Quando un agente scrive gran parte del codice, la domanda su un linguaggio cambia. Non basta chiedere quanto è veloce il programma finito, o quanto è comodo per me scrivere la prima versione. Devo anche chiedermi quanto costa a un agente arrivare a una versione corretta, quanto sono chiari gli errori quando sbaglia, e quanto è facile verificare che il risultato sia davvero quello voluto.

Per farmi un'idea concreta ho messo a confronto Rust e Blood sullo stesso problema: un grafo dinamico simmetrico con calcolo delle componenti connesse, in tre taglie, da mille a centomila nodi. Stesso algoritmo, stessi contratti, stesso generatore casuale, limiti di macchina dichiarati e controllati a ogni esecuzione: un core, memoria limitata, niente swap durante le misure, timeout e watchdog fuori dal processo misurato.

La prima cosa che ho voluto è che il confronto fosse verificabile. Le esecuzioni sono state 224 su 224, metà per linguaggio, con parità deterministica dei risultati in 15 casi su 15 e nessun errore di integrità degli output. Un audit indipendente ha controllato che i limiti di risorse fossero rispettati in tutte le prove. Senza questa base, i numeri di velocità non avrebbero detto molto.

Sul runtime Rust è rimasto davanti in tutte le taglie. Sul caso grande il distacco è piccolo: 9,83 secondi contro 10,19, cioè Blood più lento del 3,7%. Sul caso medio il distacco sale al 15,4% e sul piccolo al 32,1%. Blood ha usato anche un po' più di memoria, tra il 6,6% e l'11,4% in più a seconda della taglia, ma ha prodotto un binario molto più piccolo: 246 KiB contro 524 KiB.

Sulla costruzione il quadro si divide. La build pulita di Blood è stata circa quattro volte più lenta, quasi sette secondi contro meno di due. La build incrementale, quella che si ripete durante il lavoro quotidiano, è stata invece sostanzialmente alla pari, con un leggero vantaggio per Blood. Anche l'esecuzione dei test è stata più lenta in Blood, circa 1,5 secondi contro 0,9.

La misura che mi interessava di più era un'altra: il tempo per arrivare al primo codice funzionante e verificato, partendo dallo stesso contratto. In Rust ci sono voluti 41 secondi, senza iterazioni di correzione. In Blood 3 minuti e 19 secondi, quasi cinque volte tanto, con diversi passaggi di aggiustamento su dettagli del linguaggio e della diagnostica. Non è una misura dell'intelligenza dell'agente: è una misura di quanto il linguaggio, la sua documentazione e i suoi messaggi di errore aiutano chi scrive, umano o agente, a chiudere il ciclo tra scrivere, compilare e correggere.

In sintesi, i numeri principali sono questi:

| Misura | Rust | Blood |
|---|---|---|
| Runtime caso grande | 9,83 s | 10,19 s (+3,7%) |
| Runtime caso medio | — | +15,4% |
| Runtime caso piccolo | — | +32,1% |
| Memoria | riferimento | +6,6% / +11,4% |
| Dimensione binario | 524 KiB | 246 KiB |
| Build pulita | 1,74 s | 6,99 s |
| Build incrementale | pari | pari, leggero vantaggio |
| Esecuzione test | 0,93 s | 1,54 s |
| Primo codice funzionante | 41 s | 3 min 19 s |

Questo cambia il modo in cui leggo il risultato complessivo. Se guardassi solo il runtime sul caso grande, direi che Blood è vicino a Rust e che il binario piccolo è un punto a suo favore. Se guardo l'intero ciclo di lavoro, Rust resta il riferimento solido: più veloce a eseguire, più veloce a costruire da zero, e molto più rapido da portare a una prima versione corretta con un agente.

Blood non esce ridimensionato da questo confronto, ma con una domanda precisa a cui deve rispondere. Un linguaggio più rigido e meno diffuso chiede un prezzo: meno esempi in giro, diagnostica da imparare, tempi di avvio più lunghi. Quel prezzo ha senso solo se in cambio restituisce qualcosa di misurabile, per esempio meno errori in produzione, garanzie più forti o manutenzione più semplice nel tempo. In questa prova quel vantaggio non era l'oggetto della misura, quindi non posso dichiararlo né escluderlo.

Resta anche il limite della prova stessa: un solo problema, sintetico, a singolo thread, su una macchina condivisa. Non è una classifica generale dei linguaggi e non dice nulla su cosa succederebbe in un sistema reale con rete, disco e concorrenza. Dice però qualcosa di utile sul metodo: nell'era degli agenti un linguaggio si giudica su tutto il ciclo, dalla prima riga scritta dall'agente alla verifica indipendente del risultato, non solo sul tempo di esecuzione finale.

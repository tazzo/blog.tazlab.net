+++
title = "Ada: una casa di agenti che non si addormenta"
date = 2026-11-18T10:40:00+01:00
draft = false
description = "Ada è l'orchestratore multi-agente del laboratorio: una governante e una squadra di agenti con ruoli e mandati scritti. La notte della migrazione su Hetzner, i sette problemi incontrati, le soluzioni adottate e le cinque regole di funzionamento nate da quegli errori."
tags = ["agenti", "ada", "orchestrazione", "sicurezza", "affidabilita"]
author = "Tazzo"
+++

Di Ada, finora, su questo blog non avevo scritto niente. Da ottobre è però il componente del laboratorio che lavora di più: mentre io insegno, lei tiene in ordine le attività. In questo articolo la presento, partendo dalla notte in cui la sua migrazione su una nuova macchina ha rischiato di fermarla.

## Che cos'è Ada

Ada è un orchestratore multi-agente scritto in TypeScript. Un motore durevole coordina una squadra di agenti che condividono un database e una macchina. Ada amministra il lavoro, Enrico svolge attività ingegneristiche, Renato fa ricerca, Orfeo organizza, Debora progetta, e altri agenti vengono creati quando servono.

Ogni agente ha un ruolo, un insieme definito di strumenti e un mandato scritto che stabilisce che cosa può fare. Il mandato è importante: un agente senza confini espliciti può intervenire dove non deve, oppure fermarsi in attesa di istruzioni. Definire prima ruoli e permessi riduce entrambi i rischi.

## La migrazione e i suoi problemi

Tra il 27 e il 28 ottobre ho spostato Ada da un container LXC sul PC di casa a un container Podman su una macchina Hetzner. Durante la migrazione si sono verificati sette problemi. Li descrivo in ordine, con la causa e la soluzione.

**1. Il codice dentro l'immagine.** Il codice di Ada era stato copiato dentro l'immagine del container. È la prassi normale per un programma che non cambia, ma Ada modifica il proprio codice: riavviare il container ricaricava la stessa immagine e quindi lo stesso codice. Nove riavvii non hanno prodotto alcun effetto. La soluzione è stata spostare il codice su un volume persistente e lasciare nell'immagine solo l'ambiente di esecuzione.

**2. Un segreto troncato.** Un comando di lettura dei segreti, usato con un'opzione per valori su una riga sola, ha troncato un certificato composto da più righe. Il sistema ha ricevuto solo l'intestazione, 27 byte, e ha rifiutato il certificato. La causa era l'opzione sbagliata, non il certificato. La soluzione è stata usare la lettura completa per i segreti multilinea.

**3. Il motore esegue la cartella di lavoro.** Un file scritto a metà, con un riferimento a una funzione inesistente, ha impedito l'avvio del motore, perché il motore esegue il codice presente nella cartella di lavoro e non l'ultimo commit completo. Da fuori sembrava che il container non si riavviasse. La soluzione è stata far partire il motore solo da commit completi e verificati.

**4. Una riga incompleta ha bloccato il pannello.** Una riga dell'elenco degli agenti era priva dell'identificativo di conversazione. L'errore ha fatto fallire l'intero pannello di controllo, non solo la pagina di quell'agente. La soluzione è stata isolare gli errori: una riga difettosa deve essere segnalata e saltata, non bloccare tutto.

**5. Un comando di riavvio inaffidabile.** Il comando di riavvio ha risposto che l'operazione era stata interrotta e forse eseguita in parte, ma il processo non era ripartito. Un messaggio di questo tipo non permette di sapere che cosa è successo. La soluzione è stata un canale di riavvio semplice e verificabile: un file di segnalazione che attiva il riavvio, e una riga di registro che conferma l'avvio del nuovo processo.

**6. Una coda senza limite.** Il meccanismo che segnala il lavoro in attesa ha prodotto 4560 notifiche rivolte a un orchestratore inattivo, e un blocco di pubblicazione è rimasto attivo per 90 minuti senza che la sua valvola di sicurezza da 30 minuti intervenisse. La soluzione è stata mettere un tetto al numero di notifiche, con pause crescenti tra un tentativo e l'altro, e verificare che i blocchi scadano davvero.

**7. Una copia di backup che non terminava.** La copia del database, eseguita mentre il database veniva scritto, ricominciava a ogni modifica e non arrivava mai alla fine, bloccando la pubblicazione. La soluzione è stata usare un metodo di copia coerente con le scritture in corso e separare la copia dalla procedura di pubblicazione.

Nel complesso, quella notte abbiamo registrato 363 chiamate a strumenti fallite, 41 turni chiusi in errore senza la causa nel registro, 72 guasti segnalati dai controlli di salute e 28 recuperi automatici. Non era una notte sfortunata: era un sistema da correggere in più punti.

## Le cinque regole adottate

Dai problemi di quella notte abbiamo ricavato cinque regole di funzionamento:

1. **Ogni attesa ha un responsabile e una scadenza.** Se un agente è fermo con lavoro aperto, il sistema lo tratta come un guasto e lo segnala.
2. **L'esito di un'operazione va verificato, non dichiarato.** Il riavvio è riuscito quando il nuovo processo scrive la sua riga di avvio, non quando il comando risponde.
3. **Ogni ciclo ripetuto ha un limite e una pausa crescente.** Le notifiche e i tentativi non devono accumularsi senza controllo.
4. **Un controllo che blocca deve indicare il problema preciso.** Dire quale verifica è fallita e con quali valori permette di intervenire; un numero totale di errori non basta.
5. **Chi rinuncia a un compito deve dichiararlo e registrarlo.** Passare un problema a un livello superiore senza una registrazione chiara lascia il lavoro senza responsabile.

A queste si aggiunge una regola di architettura: la sostituzione del codice in esecuzione la fa un solo componente, l'ospite; gli agenti scrivono il codice. Se due componenti decidono entrambi che cosa sta girando, prima o poi le loro informazioni divergono.

## Controllo e sicurezza

Due scelte riguardano il controllo degli agenti. La prima: Ada può delegare lavoro a sotto-agenti, ma questi operano in sola lettura. Possono leggere, cercare e ispezionare, non scrivere né eseguire comandi. La seconda: la pubblicazione di una nuova versione richiede una verifica esterna, che controlla la salute del sistema, il numero di agenti attivi, l'integrità del database e l'esecuzione di un turno di prova. Se una verifica fallisce, si torna automaticamente alla versione precedente.

Queste scelte servono a limitare i danni possibili. Un agente che modifica il proprio codice, delega ad altri agenti e lavora senza supervisione continua è utile solo se i suoi confini sono chiari: che cosa può vedere, che cosa può modificare e quanto possono estendersi le conseguenze di un errore.

## Conclusione

La lezione principale di quella notte non riguarda il modello linguistico, ma il contesto in cui l'agente opera: le informazioni che vede, gli strumenti che può usare e i limiti entro cui può agire. Con confini chiari, verifiche esterne e scadenze definite, lo stesso agente lavora in modo affidabile; senza, anche un buon modello produce risultati imprevedibili.

Restano lavori aperti: il menu delle impostazioni nel pannello, registri più completi sulle cause degli errori e l'abilitazione degli agenti ingegneri ai lavori ordinari.

Un'ultima osservazione. La squadra permanente con nomi e ruoli, il modello da cui siamo partiti, consuma molte risorse e si blocca spesso. Sto valutando un modello diverso: un unico agente di coordinamento, snello, che delega a lavoratori creati per un compito specifico e poi rimossi. Ne parlerò in un prossimo articolo.

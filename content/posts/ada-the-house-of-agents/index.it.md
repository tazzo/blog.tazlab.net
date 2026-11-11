---
title: "Ada: dalla casa di agenti all'agente che lancia i suoi worker"
date: 2026-10-28
draft: true
description: "Come una casa di agenti specializzati è diventata un agente solo che lancia i suoi worker: cosa abbiamo preso dall'articolo sul Super-agent di DeepSeek, cosa abbiamo lasciato, e cosa Ada è oggi — misurato, non ricordato."
tags: ["agents", "ada", "podman", "systemd", "debugging", "observability"]
---

Questo articolo è nato come materiale di lavoro, in una notte di fine ottobre, con i numeri di
quella notte ancora caldi. L'ho ripreso adesso, con il motore in piedi da settimane, perché nel
frattempo Ada ha cambiato forma. Non è più la casa di agenti specializzati che descrivevo allora: è
**un agente solo, che lancia i suoi worker**. Quello che segue è il percorso — cosa abbiamo fatto, come,
e soprattutto perché — con una regola che vale per me come per chi scrive codice qui dentro: i numeri
sono misurati, le fonti sono citate, e quello che non ho verificato lo dico invece di arrotondarlo.

## Il punto di partenza: una casa di agenti specializzati

La prima Ada era una **casa**: un motore durevole (Node 24 + TypeScript, SQLite) e una squadra che
condivideva un database e una macchina. Non un chatbot: un'amministratrice (Ada), un ingegnere
(Enrico), un ricercatore (Renato), un organizzatore (Orfeo), una designer (Debora), più ingegneri
creati a runtime (Teo, Alice). Ognuno aveva un ruolo, un insieme di strumenti e un mandato scritto.
Ognuno aveva **la sua conversazione**, e quindi la sua idea di cosa stesse succedendo.

A posteriori, quel disegno somigliava molto a un prodotto che x.ai ha presentato l'11 agosto 2026 con
il titolo [«Introducing Grok Bot»](https://x.ai/news/introducing-grok-bot): *«una squadra di agenti
sempre accesi»*, ognuno con un computer proprio, e — nella descrizione che ne fanno loro — *«un chief of
staff che sta sopra, con uno specialista per ogni corsia: gestione della posta, spese, recruiting, bug
fix, operations»*. I loro bot si passano il lavoro, si assegnano la proprietà dei task e chiamano la
persona solo per le decisioni di giudizio. Noi non lo sapevamo ancora, o forse lo
sapevamo e ci sembrava la forma naturale: la specializzazione è la risposta istintiva di chi progetta
software. Un agente che fa tutto è sospetto; cinque agenti con un mestiere a testa sono ordinati, si
leggono bene in un diagramma, si spiegano bene in una recensione.

Il nome di quella forma l'ho trovato dopo. Il 3 settembre 2026 x.ai ha
pubblicato [«Designing Grok Bot for a world of persistent agents»](https://x.ai/news/designing-grok-bot),
e la loro premessa è la diagnosi del nostro disagio: *«volevamo progettare per un agente che persiste
al di là di ogni singola sessione e che può portarsi addosso una responsabilità da solo»*. Nella loro
grammatica un Bot è *«un agente persistente con identità, memoria, runtime e strumenti propri»*, e la
[documentazione](https://docs.x.ai/grok-bot/overview) aggiunge che più Bot *«lavorano insieme, come
una vera squadra»* sopra un computer condiviso nel cloud. Ruoli che durano, ognuno con il suo contesto,
invece di sessioni che si aprono e si chiudono: era la nostra casa.

E in effetti quella casa funzionava, per pezzi. Enrico scriveva codice in un albero suo, Renato
cercava, Orfeo teneva la memoria, Debora progettava. Il problema non era nessuno di loro: era **la
stanza**. Cinque attori, cinque conversazioni, un albero condiviso e un solo operatore — io — che
faceva da router umano. Ogni richiesta andava indirizzata all'agente giusto; ogni consegna andava
ricontrollata; ogni volta che sbagliavo destinatario, il lavoro aspettava in una coda che nessuno
guardava, oppure veniva fatto due volte. E quando qualcosa si rompeva, la domanda «che cosa sta
girando davvero?» aveva cinque risposte diverse, tutte scritte in un log diverso.

## Il conto che è arrivato dalla notte

La notte tra il 27 e il 28 ottobre 2026 è stato il conto. Non un guasto solo, sette — e tutti con la
stessa radice: il motore non aveva un modo onesto di dire che cosa avesse in mano.

1. **Il codice dentro l'immagine** (`COPY app/ /app/`): nove riavvii, effetto zero. Per un agente che
   modifica il proprio codice, «immutabile» è la ricetta per non aggiornarsi mai.
2. **`gopass show -o` che tronca i segreti su più righe**: la CA di Vault arrivata come header da 27
   byte, e un VSO che rispondeva *no valid certificates found*. La CA c'era; era sbagliato il flag.
3. **Il motore che esegue l'albero di lavoro, non il commit**: un `src/restart.ts` scritto a metà lo ha
   ucciso all'import. Da fuori: «il container non si riavvia».
4. **Una riga del roster senza id di conversazione** che ha ucciso `/agents`: il pannello ha perso
   tutti i canali e la pagina di Teo rispondeva 500.
5. **`request_restart` che mentiva**: *«interrupted and may have partially run»*, zero righe di boot.
6. **La pompa della coda senza tetto**: **4560** righe di `told an idle orchestrator it has work ready`,
   e il lock di deploy armato per **90 minuti** con la sua valvola da 30 che non è mai scattata.
7. **Il livelock del `.backup`**: su un database in scrittura la copia riparte a ogni commit e non
   finisce mai; il deploy si è impantanato dentro lo snapshot.

Attorno: **363 `tool failed`**, **41 turni `stop=error`** senza la causa nel log, **72** fallimenti di
salute registrati e **28** recuperi automatici. Nessuno di questi numeri è un aneddoto: sono righe
contate nel log di quella notte, e li tengo qui perché sono la ragione per cui il disegno è cambiato.

La lezione architetturale di quella notte è una sola, e l'ho scritta allora senza ancora sapere dove ci
avrebbe portato: **lo switch lo fa un solo attore**. Due supervisori con due idee di «che cosa sta
girando» non sono una ridondanza: sono il bug. Se il verdetto su un deploy lo dà il browser, l'host e
il motore insieme, il sistema non è più robusto — è solo più difficile da smentire. E la seconda
lezione, più scomoda: **il collo di bottiglia non era il modello, era la mia attenzione.** Con cinque
orchestratori, ogni mio messaggio era un atto di instradamento, e ogni instradamento sbagliato costava
un turno di lavoro. Un sistema che per funzionare ha bisogno che io ricordi chi sa cosa non è un
sistema: è un secondo lavoro.

## L'articolo che ci ha fatto cambiare idea

Il 31 ottobre 2026 il team **DeepSeek Harness** ha pubblicato un saggio —
[«Exploring Super-agent Design: Towards a More Autonomous Agent System»](https://x.com/DeepSeekHarness/status/2116857257245987236),
autore Yujia Qiao con il team, uscito in cinese e in traduzione inglese il 1° novembre — e insieme un
prototipo su GitHub, [`deepseek-ai/dsh-superagent-prototype`](https://github.com/deepseek-ai/dsh-superagent-prototype),
licenza MIT. Nel nostro materiale di progetto quel riferimento è registrato come **«the DeepSeek Harness
pattern»** (`docs/reports/task-superagent-migration.md:17`,
`data/knowledge/projects/ada-engine/architecture.md:12`); in casa lo chiamiamo l'articolo
**DeepSeek-SuperAgent**, ed è lo stesso documento.

La diagnosi dell'articolo è quella che mi ha fatto sedere. Il problema non è il modello: è che **la
sessione è l'unità sbagliata**. Un agente moderno sa usare strumenti e lavorare a lungo senza
supervisione, ma l'unità di lavoro è ancora la conversazione, e le conversazioni sono isole: chi ne
tiene aperte tre, quattro, cinque passa il tempo a ricordare quale sa cosa. Il team scrive che una
persona segue **tre-cinque sessioni attive** insieme; chiunque abbia aperto tre finestre di coding agent
sa che è vero, e sa anche che alla quarta si dimentica cosa stesse aspettando la seconda. Il limite non
è la capacità del modello, è **l'attenzione umana**.

La proposta è quindi una separazione di responsabilità, non un modello più grande: un **Router** che
resta vivo, parla con le persone e distribuisce il lavoro; dei **Worker** effimeri, ognuno con il suo
contesto, i suoi strumenti e la sua directory, che non parlano mai con le persone direttamente; dei
**trigger** che trasformano eventi esterni (una chat, una issue, una review, la CI) in lavoro;
uno **stato durevole**, perché la memoria non può vivere dentro un processo; e un **watchdog esterno**,
perché chi sorveglia non può essere la stessa cosa che viene sorvegliata. Il README del prototipo lo
dice in una riga che avrei potuto scrivere io dopo quella notte: *«prendere quanta meno attenzione
umana possibile, e dare quanto più valore possibile»*. Un agente che può agire per un intero team può
anche sprecare l'attenzione di un intero team, quindi agisce solo quando gli si chiede o quando una
regola scritta lo consente, e parla solo quando qualcuno deve fare qualcosa o può usare un risultato.

Quando l'ho letto, la sensazione è stata precisa: **noi avevamo già costruito tutte le parti tranne
una**. I Worker esistevano (erano i `subagent`), lo stato durevole esisteva (`agent.sqlite`), il
watchdog esisteva (reaper, hubd, la guardia sull'host), i trigger esistevano (la posta, i timer,
i promemoria). Quello che avevamo in cinque esemplari era il Router. E il Router è l'unica parte che,
duplicata, non si somma: si annulla.

## La semplificazione che abbiamo scelto

Non abbiamo copiato il prototipo: non abbiamo preso il loro codice — un progetto pensato per un solo
repository GitHub, con Feishu e un pannello — e non avevamo bisogno del loro scenario. Abbiamo preso il **disegno**
e ne abbiamo fatto una semplificazione che sta in piedi su una macchina sola, con un operatore solo e
una casella di posta sola.

**Cosa abbiamo tenuto.** Un solo agente radice — Ada — che parla con me e non esegue: nessun `bash`,
nessuna scrittura di file da parte sua, solo pianificazione, supervisione e risposta. Worker effimeri
con **profili** (`engineer`, `reviewer`, `researcher`, `curator`) e strumenti decisi dal profilo. Lo
stato durevole in SQLite, perché è ciò che rende un worker «riprendibile» invece che sacrificabile.
Un watchdog che quando va tutto bene **non parla**. E la regola del README: i worker non parlano con le
persone — nel nostro caso è meccanica, non una convenzione: `FORBIDDEN_IN_CHILD`
(`src/subagents/spawn.ts:65-95`) toglie a ogni figlio il diritto di delegare, riavviare il motore,
mandare mail, mettere in coda e armare promemoria.

**Cosa abbiamo lasciato fuori, e perché.** Non abbiamo un bus di eventi con quattro canali: i nostri
canali sono tre e li conosciamo (web, mail, peer), e ognuno ha già un modulo che lo legge. Non abbiamo
la separazione calcolo/stato distribuita: una macchina, un database, un volume — il giorno in cui
servirà, sarà un cambio di infrastruttura, non di architettura. Non abbiamo il pannello che mostra solo
ciò che richiede una persona: abbiamo il menu con cinque aree e il badge della coda, che è la stessa
idea in formato più piccolo. E non abbiamo l'ambizione del prototipo di essere «proattivo» su eventi
esterni: i nostri eventi sono la posta, i timer, la coda e il journal. Ada non apre pull request su un
repository che non ha chiesto nulla; Ada risponde a me e fa lavorare i suoi worker.

Perché questa semplificazione e non quella, esattamente? Perché il valore che cercavamo non era il
**throughput**, era la **fiducia**. Con un solo agente che riceve, decide e risponde, c'è un solo posto
dove guardare quando qualcosa non torna; con cinque, ogni indagine cominciava con «chi lo stava
facendo?». Il costo che abbiamo pagato è la specializzazione: Ada non è un ingegnere migliore di Enrico.
Il guadagno è che ora la specializzazione è **una scelta per task**, non un'identità permanente: un
worker `engineer` nasce con gli strumenti di scrittura, lavora in un worktree isolato, e quando ha
finito sparisce. Se domani serve un profilo nuovo, si aggiunge una riga a `WORKER_PROFILES`
(`src/subagents/spawn.ts:22`) e il suo insieme di strumenti; non si crea un agente con una biografia.

## Come l'abbiamo fatto

La migrazione è un commit: **`6acaf72`, 7 novembre 2026**, *«feat(superagent): implement Two-Tier
Super-Agent architecture, closed-loop review, report/production gates, watchdog, and OKF v0.2»*. Non è
stato un interruttore: è stato un cambio di contratto, e il boot lo applica da solo.

All'avvio, in modalità super-agent (`ADA_SUPERAGENT_MODE=1`, `src/engine/seeding.ts:183-184`), gira
`retireSecondaryOrchestratorsAndMigrateBacklog` (`src/engine/seeding.ts:42-113`) e fa quattro cose
insieme. **Ritira** gli orchestratori secondari — Enrico, Renato, Orfeo, Debora, Teo, Alice — marcandoli
`retired: true` nel roster, *senza cancellare le loro conversazioni*: la storia resta, l'identità non
lavora più. **Migra** gli item aperti del backlog su Ada, assegnando a ciascuno il profilo del worker
(`profile`), se serve un worktree (`requiresWorktree`) e quale gate di produzione ha
(`productionGate`). **Riassegna** i promemoria armati alla conversazione di Ada, perché un timer che
scade nel vuoto è la cosa più inutile che questa casa sappia produrre. E **porta i cap** di Ada a
`4 + 100` (`src/subagents/caps.ts:54-56`): quattro worker vivi insieme, cento in coda, con il tetto
globale che resta la somma.

Poi ci sono i tre gate senza i quali un item non si chiude (`data/knowledge/projects/ada-engine/lifecycle.md`
§3). Il **verdetto della review**: un worker `reviewer` legge il lavoro di un `engineer` e dice sì o no.
Il **report obbligatorio** (`src/backlog/report-gate.ts:13,23`): un file `docs/reports/task-<id>.md` di
almeno 200 caratteri con quattro sezioni fisse — obiettivo, implementazione e file toccati, problemi e
soluzioni, guida per chi verrà dopo. E il **gate di produzione**, che per il codice è `engine-deploy`:
il commit deve essere su `master` *e* il motore riavviato deve passare il suo controllo di salute. Se la
review trova un errore, non si ricomincia da zero: `resumeWorkerForFix` risveglia **lo stesso** worker,
con la sua memoria e il suo worktree intatto. È la differenza fra un cantiere e una catena di montaggio.

Il prezzo tecnico l'ho pagato sulle prove, e vale la pena dirlo perché è il tipo di errore che si
ripete. Per giorni la suite ha misurato **un mondo che il motore non abitava**: i test dei cap
giravano con la tabella dei cinque orchestratori, mentre in produzione la tabella ha una riga sola, e
lo stesso file dava 192 controlli verdi in un ambiente e 184 nell'altro. Non era un test rotto: era un
test che descriveva una casa che non esisteva più. La cura non è stata cancellare le asserzioni, è
stata **dichiarare il mondo** in cui ogni file gira e farlo vedere alla riga di comando. Un gate che
non sa in quale mondo sta correndo non è un gate: è un dado.

## Ada oggi, misurata

Il modo più onesto di dire che cosa è Ada adesso è leggerlo dal suo stesso `/health`, non dal ricordo:
`agents: ["ada"]`, `parked: 0`. Un agente. Non è una semplificazione grafica: è l'unico nome che il
motore può chiamare, e i worker non hanno un nome — hanno un profilo e un id di conversazione.

**La superficie.** Il menu che apro ha cinque aree — **Job**, **Wiki**, **Blog**, **Teaching**,
**Motore** (`ui/index.html:108-160`) — poi gli agenti (uno solo), poi le impostazioni. Le schede del
pannello impostazioni non sono scritte a mano: si ricavano dal menu, una per area
(`ui/app.js:1261-1284`), così un file aggiunto domani è una scheda senza che nessuno tocchi il codice.
Dietro le aree ci sono pagine che leggono i **nodi della knowledge base** invece di riscriverli: la
pagina `/engine` elenca i nodi dell'area motore con titolo e primo paragrafo presi dal nodo
(`src/engine-desk.ts:132-233`), e `/brief/<area>` è la scheda di lavoro che un worker legge con
`okf_read` prima di mettere mano al motore. La knowledge base oggi sono **13 nodi** in
`data/knowledge/`, con frontmatter, tag e `updated_at`, serviti su `/wiki`.

**Gli orologi.** Non c'è un solo ciclo: ce ne sono una decina, ognuno con un mestiere e un numero, e la
tabella completa sta in `how-it-works`, che è un nodo della knowledge base e non un file nel mio cassetto.
La pompa della coda ogni 2 secondi, l'autodiagnosi ogni 5 (tre fallimenti di fila e il processo esce
non-zero, perché systemd lo riavvii: meglio morto che zitto), il reaper ogni 30, la posta ogni 30, i due
orologi che si dichiarano vivi anche quando non hanno niente da dire — `queue watch` e
`integration watch`, ogni 5 minuti — e la scadenza degli allegati a 120 secondi.

**Il deploy, e la sua prova.** Il deploy ha quattro controlli (`src/deploy/checks.ts:173,201,344,415`;
nomi in `src/deploy/types.ts:83`): `typecheck`, `suite`, `tree` (`git status --porcelain` vuoto), `head`
(`HEAD` = `github/master`, con `git fetch` fatto adesso). Un checkout pulito che è solo **indietro** si
allinea da solo prima dei controlli — è la correzione del 4 novembre, quando il gate chiedeva
`HEAD == master` e l'unico attore autorizzato a spostare il checkout era il deploy stesso: ogni push
diventava un intervento manuale. Il deploy non riavvia: scrive un *ticket* (`ada-restart-<epoch>`) e
aspetta. **La prova è una sola**: una nuova riga `engine up commit=<sha>` nel log, cercata dopo il
riavvio (`src/restart.ts:281-314`). Se non arriva, il giro dei 30 secondi scrive `restart request stale`
o `restart unconfirmed`, e nessuno può dire «fatto» senza averla vista. Accanto, una unità
`ada-supervisor-<epoch>` verifica `/health` da fuori e scrive `deploy verified` con `source=supervisor`.
E se un worker è vivo, il deploy non viene rifiutato: viene **rimandato** con una riga che dice chi sta
lavorando (`deploy deferred conversation=… task=… head=…`), e parte da solo quando l'ultimo chiude.

**La guardia sui documenti.** L'11 novembre 2026 alle 00:07 un worker che rigenerava due PDF ha
trattato `data/documents/lavoro/didattica/` come una cartella di build: l'ha svuotata prima di
scrivere. Due PDF catalogati sono spariti, le loro righe sono uscite da `catalog.jsonl`, e io ho visto
sparire dalla pagina il documento che stavo leggendo. Sono tornati solo perché la fonte canonica stava
fuori da quella cartella. La difesa non è una promessa nel brief: è `src/documents-guard.ts`, agganciata
all'hook `prepare` dell'unico strumento `bash` che questa casa dà ad Ada e a ogni worker — `rm`, `mv`
con sorgente dentro, sovrascritture di file esistenti, `sh -c` e `node -e` ricorsivamente ispezionati.
Scrivere un file **nuovo** in quelle cartelle resta legittimo: è così che un documento ci arriva. E il
nodo dice anche cosa la guardia non copre (un payload offuscato), perché una difesa che si vanta di più
di quanto fa è peggio di nessuna difesa.

**Le dimensioni.** La suite del gate ha **110 passi**; la storia del motore è di **749 commit**; il
ledger delle consegne ha chiuso **13.289** sottomissioni. Sono i numeri che uso quando mi chiedo «sta
funzionando?»: non dicono che è bello, dicono che è **vivo e misurabile**.

## Quello che ancora non funziona

Sarebbe disonesto chiudere qui. Il motore sta funzionando abbastanza bene — lo dico e lo confermo — ma
«abbastanza bene» ha un elenco.

Il **rollback** è armato e non è mai stato eseguito in questa configurazione: `last-good` risale al
3 novembre, quindi tornare indietro riporterebbe anche il database a più di una settimana fa. È scritto nel
nodo come *da verificare*, non come «pronto». L'**immagine del container** non è nel checkout: come sia
costruita e con che tag, da qui non lo so. Il `WARN watchdog duplicate tick` è dichiarato nel codice e
non è mai comparso nel log: non sappiamo se il caso non si dà o se la condizione non può scattare. La
**consegna per singolo messaggio** non ha un campo che la renda osservabile: due messaggi uguali allo
stesso worker contano come una consegna sola.

E poi c'è il caso di oggi, che è il mio preferito perché è piccolo e istruttivo. Fino a oggi il badge
«NON CONSEGNATO» su una bolla lo decideva **il browser**: dopo 120 secondi di silenzio
(una costante del client, `ECHO_EXPIRE_AFTER_MS`, che oggi non esiste più) la bolla si dichiarava non
consegnata — mentre il server il
messaggio ce l'aveva e ci stava lavorando. Un'interfaccia che inventa un verdetto è la stessa malattia
dei cinque supervisori, in miniatura: adesso la bolla chiede al server `GET
/agents/:name/submissions/:id` e mostra «in lavorazione da 2m» oppure «stato non leggibile», e il
bottone «riprova» compare solo se il ledger dice davvero che non è arrivato
(`ui/app.js:1941`, `ui/app.js:2028`). È la regola numero due del mio mandato applicata a un pixel: **il
verdetto viene dal mondo**, mai da un timer del client.

Resta infine il debito che non si chiude con un commit: **la mia attenzione**. Ada adesso non mi chiede
di instradare, ma mi chiede di approvare, e le approvazioni sono ancora il punto in cui il sistema si
ferma. Il lavoro fatto è stato spostare il collo di bottiglia dal «chi lo fa» al «va bene farlo»: è un
progresso, non un traguardo.

## Cosa sblocca

La cosa che questo cambio di forma ha sbloccato non è la velocità: è la **componibilità**. Un worker
effimero con un profilo e un worktree isolato è una funzione pura rispetto al resto della casa: nasce,
lavora, lascia un report, sparisce. Posso averne quattro insieme e cento in coda senza che nessuno
degli altri debba sapere che esistono. La memoria non sta nel worker, sta nel motore — e questa
è la differenza fra un team che ricomincia ogni mattina e una casa che ricorda.

La seconda cosa che sblocca è la **leggibilità**. Quando qualcosa non torna, adesso c'è un solo posto
dove guardare: il journal, il backlog, il log di boot. Non devo più ricostruire la storia da cinque
conversazioni. Il prezzo è che Ada è un punto unico di guasto: se sbaglia lei, sbaglia tutto. È un
rischio che accetto consapevolmente, perché un punto unico di guasto **si può misurare** — e tutto
quello che questa casa ha imparato in poche settimane è che si può riparare solo ciò che si sa
nominare.

La terza è che i profili sono un'interfaccia. Oggi sono quattro; il giorno in cui serve un `teacher` o
un `deployer`, non si crea una personalità: si aggiunge una riga a `WORKER_PROFILES`. La
specializzazione, che nella prima Ada era un'identità permanente, adesso è **una scelta per task**. È la
semplificazione che l'articolo di DeepSeek ci ha suggerito e che noi abbiamo ridotto a misura di una
macchina sola, di un database e di una persona che la guarda.

La frase che tenevo nella bozza di ottobre era: *non era il modello, era il contesto — che cosa vede un
agente, che cosa può toccare, e quanto è ampio il suo raggio d'impatto*. La riscrivo oggi con una parola
in più, perché il percorso mi ha insegnato questa: **non era il modello, era il contesto — e il contesto
adesso ha una porta sola.**

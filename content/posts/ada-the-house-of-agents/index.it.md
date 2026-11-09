---
title: "Ada: una casa di agenti che non si addormenta"
date: 2026-10-28
draft: true
tags: ["agents", "ada", "podman", "systemd", "debugging", "observability"]
---

> Materiale di lavoro per l'articolo su Ada (finora non ne è stato scritto nulla). Fatti misurati
> nella notte tra il 27 e il 28 ottobre 2026, con i numeri che sono contati davvero.

## Che cos'è

Ada è una **casa**: un motore durevole (Node 24 + TypeScript, SQLite) e una squadra di agenti che
condividono un database e una macchina. Non "un chatbot": un'amministratrice (Ada), un ingegnere
(Enrico), un ricercatore (Renato), un organizzatore (Orfeo), una designer (Debora), più ingegneri
creati a runtime (Teo, Alice). Ognuno ha un ruolo, un insieme di strumenti e un mandato scritto.

La mossa della notte: da **LXC su Proxmox** a un **container Podman su una VM Hetzner**, senza
perdere né il database né il modo di governarlo.

## L'errore di installazione (la radice di tutto)

Il codice era stato copiato **dentro l'immagine** (`COPY app/ /app/`). In un mondo immutabile suona
giusto, ma per un agente che **modifica il proprio codice** è sbagliato: un riavvio ricarica la
stessa immagine, quindi lo stesso commit. Nove riavvii non hanno cambiato nulla, e sembrava che "il
container non si riavvii". Nell'LXC il codice viveva sul **volume**: `git checkout` + riavvio = codice
nuovo.

Da qui il disegno corretto, che Ada stessa aveva già scritto in un commit:

> **il codice in un volume, l'immagine solo per l'ambiente.**

## I sette guasti della notte (con i numeri)

1. **Il codice nell'immagine** → nessun deploy possibile (nove riavvii, effetto zero).
2. **`gopass show -o` tronca i segreti su più righe** → la CA di Vault è arrivata come header da 27
   byte; VSO: *no valid certificates found*. La CA c'era; era sbagliato il flag.
3. **Il motore esegue l'albero di lavoro, non il commit** → un `src/restart.ts` scritto a metà (un
   import di `liveRestartUnits` che non esisteva) lo ha ucciso all'import. Da fuori: "il container non
   si riavvia".
4. **Una riga del roster senza id di conversazione ha ucciso `/agents`**:
   *Document pi.live requires a conversation ID* → il pannello ha perso tutti i canali, e la pagina
   di Teo rispondeva 500 (ed è per questo che "non diceva niente").
5. **`request_restart` mentiva**: *"interrupted and may have partially run"*, zero righe di boot.
6. **Pompa della coda senza tetto**: **4560** righe di `told an idle orchestrator it has work ready`;
   e il lock di deploy armato per **90 minuti**, con la sua valvola da 30 minuti che non è mai
   scattata.
7. **Livelock del `.backup`**: su un database in scrittura la copia riparte a ogni commit e non
   finisce mai; il deploy si è impantanato nello snapshot (stessa radice del diluvio).

Attorno a loro: **363 `tool failed`**, **41 turni `stop=error`** senza la causa nel log, **72**
fallimenti di salute registrati e **28** recuperi automatici.

## Che cosa esiste adesso

- **La casa su un volume** (`/srv/ada/prod/home` → `/home/ada`); immagine `ada-env` con node, git,
  sqlite3, curl, poppler, **systemd**.
- **systemd dentro il container**: `ada.service` (motore) + `ada-hubd` (supervisore). Riavviare il
  proprio processo è un comando, non un intervento esterno: pid 198 → 266 → 851, container intatto.
- **Un canale di riavvio che non può mentire**: `touch /home/ada/data/.restart` → path unit →
  riavvio.
- **Deploy con verdetto esterno** (lato host): la salute nomina il commit, ≥5 agenti, `quick_check`,
  e **un turno vero con un marcatore**; se uno è rosso si torna al commit che stava girando, e il
  candidato resta su `wip/<sha>`. Rifiuta un albero sporco: `refused: dirty tree`.
- **Una guardia indipendente**: `ada-guard.timer` ogni 2 minuti.
- **Ada sa delegare**: `subagent` (cap 1+4) e i suoi figli sono **in sola lettura** — verificato:
  `read, recall, list_agents, agent_status, journal, skill_list, skill_read, catalog_document,
  find_document, documents_list, search_history`; **niente bash, niente write, niente edit**.
- **`inspect`: gli occhi grezzi di chi legge** — git, journalctl, una SELECT forzata in sola
  lettura, HTTP locale. Una lista di comandi chiusa, **niente shell**: guardare non può diventare
  toccare.
- **API delle impostazioni**: `GET/POST /agents/:name/settings` → mandato del ruolo, cap live/pending,
  limiti.

## Il contratto del "nessun silenzio" (il cuore dell'articolo)

Cinque invarianti nati dai guasti:

1. **Nessuna attesa senza un responsabile e una scadenza.** Un agente fermo con lavoro aperto è un
   guasto.
2. **Nessuno strumento può mentire.** Il verdetto viene dal mondo: una riga di boot, un file di
   risultato.
3. **Ogni ciclo ha un tetto e un backoff.** 4560 notifiche non sono un sistema che parla: è rumore.
4. **Un gate che fallisce nomina l'ostacolo** (`tests/deploy.ts: 13 vs 0`), non "48 errori".
5. **Chi rinuncia lo dice, con una ricevuta.** Un `escalated` inerte non è una decisione.

E la conseguenza architetturale: **lo switch lo fa un solo attore** (l'host); gli agenti scrivono il
codice. Due supervisori con due idee di "che cosa sta girando" sono il bug, non la cura.

## Ancora aperto (il prossimo episodio)

- Il **menu delle impostazioni** nel pannello (API pronta): mandato visibile e modificabile, cap a
  mano.
- **Disciplina dei log**: `stop=error` con una causa, `tool failed` con l'errore, `turn done` su una
  riga, `restart-announced` una volta per commit invece che a ogni boot.
- Gli ingegneri da **scongelare** per il lavoro dell'operatore (insegnamento, halloween).

## La frase da tenere

> Non era il modello. Era il contesto: che cosa vede un agente, che cosa può toccare, e quanto è
> ampio il suo raggio di impatto (*blast radius*). Un buon agente in una stanza con tre attori e un
> albero condiviso sembra stupido; lo stesso agente, isolato, con un verdetto esterno e una scadenza,
> sembra un collega.

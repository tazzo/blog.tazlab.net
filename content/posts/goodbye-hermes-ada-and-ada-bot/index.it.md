+++
title = "Via Hermes, Ada e ada-bot"
date = 2026-12-26T10:00:00+01:00
description = "Ho rimosso Hermes, Ada e ada-bot dal laboratorio: DSH e i suoi plugin hanno rifatto in pochi giorni la struttura di Ada, e in questi anni di cambiamenti veloci bisogna saper lasciare andare gli strumenti superati."
tags = ["agenti", "laboratorio", "dsh", "orchestrazione"]
author = "Tazzo"
+++

Il 25 dicembre ho rimosso Hermes, Ada e ada-bot dal laboratorio. Non li ho cancellati come progetto: repository e segreti sono preservati, quindi potrei reinstallarli. Ho tolto container, sidecar di rete, immagini e directory di lavoro, recuperando circa 21 GB. È una chiusura operativa, non una cancellazione della storia.

Hermes lo avevo installato due volte e chiuso entrambe. Era macchinoso rispetto ai terminali che uso ogni giorno: aggiungeva un livello, ma non mi dava abbastanza controllo in più da giustificarlo. Ada è stata diversa. L'avevo costruita come orchestratore multi-agente, con checkpoint e ripresa dopo crash o riavvii. Mi ha insegnato molto su delega, code, verifiche e confini di sicurezza. Però era lenta: controlli, pool e passaggi intermedi rendevano ogni lavoro più pesante. ada-bot era il suo canale operativo; quando Ada ha smesso di essere il centro, anche lui ha perso senso.

Il passaggio decisivo è stato DSH e i suoi plugin. Nel giro di pochi giorni avevo rifatto l'intera struttura di Ada, anche con aspetti migliori rispetto alla struttura di partenza. Ada aveva funzionato bene, ma DSH faceva già quel lavoro, lo faceva bene e con una struttura leggermente diversa che si è adattata facilmente al mio modo di lavorare. È uno strumento versatile, costruito bene, e me ne sono innamorato abbastanza velocemente proprio per questa capacità di adattarsi a workflow diversi.

La rimozione non significa che quei sistemi fossero sbagliati. Significa che il contesto è cambiato. All'inizio costruivo strutture precise per tenere instradati i modelli: task, code, progetti dettagliati, ricerche approfondite prima dell'implementazione. Serviva, perché i modelli erano meno capaci di organizzarsi da soli. Con Ambrogio prima, poi Ada e ada-bot, ho allentato progressivamente i paletti. Ora i modelli controllano, scrivono test, chiudono lavori e spesso pensano a casi che io non avevo previsto. Lasciarli più liberi, dentro confini chiari, è diventato più veloce e spesso produce lavoro migliore.

Il punto delicato non è più costringerli dentro una procedura rigida. È governarli: richieste chiare, separazione tra lavoro sensibile e non sensibile, memoria condivisa, verifiche indipendenti e possibilità di ricostruire cosa è stato fatto. Nel mio laboratorio le impostazioni di sicurezza esistenti aiutano anche qui: i nuovi agenti tendono a copiarle e ripeterle, mantenendo un livello coerente con il resto del sistema.

Per questo ho tenuto ciò che serve per ripartire, ma ho spento ciò che non uso. Un laboratorio di agenti deve restare leggero: ogni servizio acceso consuma disco, attenzione e manutenzione. In questi anni di velocità assoluta dei cambiamenti bisogna saper lasciare andare le cose e cavalcare l'onda, sapendo che si prendono anche direzioni sbagliate. Le cose cambiano molto in fretta: bisogna cambiare in fretta, provare nuove cose, vedere se vanno bene e usarle fino a quando non arriva il momento di lasciarle. Quando uno strumento viene superato, conservarlo in funzione per affetto diventa un costo. Hermes, Ada e ada-bot restano nel percorso che mi ha portato fin qui; non devono restare accesi per dimostrarlo.

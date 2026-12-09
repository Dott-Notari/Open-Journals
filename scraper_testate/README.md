# Scraper didattico delle testate giornalistiche (versione Siti_API)

Questa copia, in `Desktop/Siti_API/motore_testate`, estende il motore di `scraper_testate` (versione 1.13, ora in `Siti_API/archivio/scraper_testate_1.13`) con quanto emerso dalla mappatura con reverse-api-engineer (cartelle in `Siti_API/archivio/mappature_rae_2026-11/`). La copia originale non è stata modificata. Le estrazioni finiscono in `Desktop/Siti_API/estrazioni/<testata>/…`, con la stessa struttura di sempre. Le schede delle testate, con le modalità possibili per ciascuna e gli esiti delle prove, sono in `Desktop/Siti_API/schede_testate/`.

## Novità della versione 1.14

**Rassegna stampa.** Un solo comando interroga più testate e produce un corpus unico:

```
python scraper.py rassegna napoli,verita,corriere --dal 2026-11-01 --al 2026-11-07 --parole "de bruyne"
python scraper.py rassegna tutte --dal 2026-11-20 --al 2026-11-20 --cerca-in titolo --parole "migrant*"
```

Si indicano chiavi e gruppi (`italiane`, `estere`, `napoli`, `venezuela`, `videogiochi`, `tutte`) separati da virgola. Ogni testata usa il suo metodo migliore: la ricerca del sito quando ci sono parole chiave e la testata la consente, altrimenti l'archivio per data. Restano le regole di sempre (robots.txt, pause, nessun aggiramento di paywall). Il risultato finisce in `estrazioni/_rassegna/<data>_rassegna-…/` e ha la struttura di una normale estrazione:
- un file per articolo, `corpus_completo.docx`, `indice_articoli.xlsx`, `corpus.jsonl` e `corpus_tlab.txt`, con la testata nella colonna Testata e nella variabile T-LAB `*TESTATA`;
- `scheda_rassegna.txt`, con l'esito testata per testata;
- `testate/<chiave>/scheda_estrazione.txt`, con i dettagli di ciascuna testata.

Una testata che non si può interrogare viene saltata e segnalata, senza fermare le altre. Se la ricerca si interrompe, si rilancia lo stesso comando e riparte da dove si era fermata. `--max` vale per ciascuna testata.

**Testate napoletane (gruppo `napoli`).**

| Chiave | Testata | Ricerca per data | Ricerca del sito |
|---|---|---|---|
| `tuttonapoli` | TuttoNapoli | archivio completo, tramite gli identificativi progressivi degli articoli | no (il robots.txt esclude la paginazione) |
| `calcionapoli24` | CalcioNapoli24 | dal 2011, sitemap numerate in ordine cronologico | no (esclusa dal robots.txt) |
| `areanapoli` | AreaNapoli | sitemap a blocchi da 25.000 articoli | no |
| `calcionapoli1926` | CalcioNapoli1926 | dal 2016, API di WordPress | sì, API di WordPress |
| `spazionapoli` | SpazioNapoli | dal 2020, sitemap annuali (il robots.txt esclude gli articoli 2011-2019) | no (esclusa dal robots.txt) |
| `ilnapolista` | il Napolista | dal 2010, API di WordPress, tutto il sito | sì, API di WordPress |

Per la sola categoria Napoli del Napolista si usa `python scraper.py elenco https://www.ilnapolista.it/category/napoli/ --dal …`.

**Testate venezuelane (gruppo `venezuela`).** Sono 18 testate, in spagnolo salvo tre in inglese.

| Metodo per data | Testate | Ricerca del sito |
|---|---|---|
| API di WordPress con filtro per date | `ultimasnoticias`, `diariovea`, `runrunes`, `cronicauno`, `elestimulo`, `elcarabobeno`, `venezuelanalysis` (en), `caracaschronicles` (en) | sì |
| sitemap degli articoli in ordine cronologico, filtrate per data di modifica | `elnacional`, `eldiario`, `correodelorinoco`, `elpitazo` (dal dicembre 2025), `caraotadigital`, `informe21`, `avn` (dal 2024), `telesur` (en, luglio 2024 - novembre 2025), `primicia` | no |
| solo sitemap news (ultimi giorni) | `2001online` | no |

Con le sitemap si tengono gli articoli modificati nel periodo o nei sette giorni successivi, e la data di pubblicazione si verifica su ogni articolo. Un articolo corretto molto tempo dopo la pubblicazione può sfuggire. Su El Pitazo gli articoli anteriori al dicembre 2025 risultano modificati in blocco, quindi la ricerca per data è affidabile solo da quel mese; per il periodo precedente conviene `--fonte wayback`. Le sitemap di teleSUR English si fermano al 19 novembre 2025.

Non sono incluse:
- El Universal e Globovisión: il robots.txt vieta l'accesso automatico.
- TalCual ed El Periodiquito: hanno una protezione anti-bot.
- Efecto Cocuyo e La Patilla: negano gli articoli allo strumento.
- El Tiempo: il sito non risponde.
- Frontera Digital: il dominio è in vendita.
- Panorama: offline dal 2023.
- El Luchador: non ha né API né sitemap degli articoli.

I motivi sono anche in `schede_testate/README.md`.

## Novità della versione 1.13

**Rispetto del robots.txt.** Prima di ogni richiesta lo strumento legge il robots.txt della testata secondo lo standard RFC 9309, con i caratteri jolly che il modulo standard di Python ignora. Gli indirizzi esclusi non vengono scaricati e sono contati nella scheda, e il Crawl-delay dichiarato sostituisce la pausa quando è più lungo (Daily Mirror: 10 secondi). Come prima, lo strumento si presenta con un User-Agent che dichiara la finalità di ricerca e non aggira paywall né protezioni anti-bot.

**Testate di videogiochi e recensioni, gruppo `videogiochi` (19, dalla 1.15).** In `motore/testate/videogiochi.py`, scritte sulla ricognizione del 25 novembre 2026 senza reverse-api-engineer.

| Metodo | Testate |
|---|---|
| sitemap mensili, filtrate per data di modifica | `polygon`, `thegamer`, `gamerant` (circa dal 2023), `pcgamer`, `gamesradar`, `gamedeveloper`; `kotaku` verifica tutto il mese (date di modifica non affidabili) |
| sitemap annuali, filtrate per data di modifica | `ign`, `eurogamer`, `rockpapershotgun`, `gamesindustry` |
| sitemap numerate in ordine cronologico | `ignitalia`, `everyeye`, `spaziogames` (date affidabili dal giugno 2018), `gamesource`, `gameinformer` (più recensioni e anteprime) |
| ricerca binaria sulla data degli articoli | `vgc` (2-3 minuti prima di iniziare; Crawl-delay 5 s) |
| sitemap a file fissi | `multiplayer` (notizie brevi solo per gli ultimi tre mesi) |
| API di WordPress, anche per parole | `gamereactor` |

Escluse: GameSpot, Destructoid, GamesVillage (anti-bot), Eurogamer Italia (rimanda a eurogamer.net), OpenCritic e Metacritic (aggregatori di voti, da valutare con una modalità a parte).

**Testate francesi e spagnole, gruppi `francesi` (16) e `spagnole` (17), e altre 9 di videogiochi (dalla 1.16).** In `motore/testate/francia.py`, `spagna.py` e `videogiochi.py`, con le classi generiche di `motore/testate/generiche.py`; ricognizione del 25 novembre 2026, senza reverse-api-engineer.

| Metodo | Testate |
|---|---|
| sitemap per giorno, settimana o mese (scelte dal nome del file) | `lemonde`, `lefigaro`, `20minutesfr`, `franceinfo`, `bfmtv`, `france24`, `latribune`, `humanite`, `lacroix`, `lobs`, `lexpress`, `courrier`, `eldiarioes`, `ara`, `publico`, `europapress`, `3djuegos` |
| sitemap numerate in ordine cronologico | `lci`, `cnews` (Crawl-delay 10 s), `ignespana` |
| sitemap annuali | `eurogameres`, `pushsquare`, `purexbox`, `nintendolife` (Crawl-delay 5 s) |
| pagine d'archivio giornaliere (l'API ignora le date) | `okdiario` |
| API di WordPress | `efe`, `gamereactores` |
| sitemap fisse (alcuni mesi) | `mediapart`, `canard` (quasi tutto riservato agli abbonati) |
| sitemap mensili trovate con reverse-api-engineer | `larazon` (dal 2007) |
| solo uscite recenti (feed RSS delle sezioni) | `elconfidencial` (il robots.txt vieta l'archivio) |
| solo uscite recenti (sitemap news) | `abc`, `20minutoses`, `elespanol`, `libertaddigital`, `diariovasco`, `elcorreo`, `ideal`, `surinenglish`, `diariosur`, `vandal`, `hobbyconsolas` |

Escluse con motivo in `schede.ESCLUSE`: Libération, Le Parisien, Les Échos, Le Point, Marianne, AFP, Cadena SER, Nivel20 (anti-bot o 403), El Periódico (406), RTVE (robots.txt esclude i .xml), La Voz de Galicia (Crawl-delay 60 s), La Vanguardia (archivio per data dietro AWS WAF con CAPTCHA), MeriStation (articoli 403 allo User-Agent dichiarato), Zonared (sitemap senza date), DeVuego (catalogo), GameSpot España (non esiste), gamestorrents.com (pirateria).

**Sky TG24 e L'Indipendente (gruppo `italiane`, dalla 1.18).** In `motore/testate/quarta_ondata.py`, ricognizione del 9 dicembre 2026 senza reverse-api-engineer.

| Testata | Metodo |
|---|---|
| `skytg24` | circa 50 serie di sitemap per sezione, una per semestre (`sitemap.<sezione>.AAAA.p1.xml` gennaio-giugno, `p2` luglio-dicembre), dal 2017; la data è nell'indirizzo. Esclusi video, approfondimenti senza data e speciali. Data e ora di pubblicazione dal testo visibile di `time.c-hero__date` (il JSON-LD riporta date di migrazione). Ricerca del sito esclusa dal robots.txt |
| `lindipendente` | API REST di WordPress con filtro per date e ricerca, dal settembre 2020; gli approfondimenti riservati agli abbonati (MemberPress) danno solo l'attacco e sono segnalati |

**Ricerca per parole chiave con il motore della testata.** Con `data … --parole`, sulle testate che lo consentono le parole vengono cercate nel motore di ricerca del sito invece di scaricare tutto l'archivio del periodo. Su periodi lunghi è molto più veloce. Gli articoli proposti vengono poi scaricati e verificati, come sempre. Le testate interessate sono:

| Testata | Motore |
|---|---|
| Il Fatto Quotidiano | feed della ricerca di WordPress |
| Avvenire | API del sito, con filtro per date |
| La Verità | API REST di WordPress, con filtro per date |
| Il Post | API di ricerca (api.ilpost.org) |
| Corriere della Sera | API di ricerca (searchapiservice), edizioni locali comprese |
| Il Sole 24 Ore | ricerca di argomenti.ilsole24ore.com |
| The Guardian | API ufficiale Open Platform |

Non si usano le ricerche di la Repubblica, Il Mattino, Il Messaggero ed El Mundo, che il robots.txt esclude. Per Corriere, Il Post e Sole 24 Ore, che cercano solo parole intere, `migrant*` viene cercato come migrant, migranta, migrante, migranti e migranto. Con `--senza-ricerca` si torna allo scorrimento completo dell'archivio per data.

**Testate straniere.**

| Chiave | Testata | Ricerca per data |
|---|---|---|
| `independent` | The Independent | sitemap giornaliere, ultimi 90 giorni circa |
| `mirror` | Daily Mirror | sitemap mensili dal 1998, ma con 10 secondi tra le richieste: conviene `--cerca-in titolo` |
| `elmundo` | El Mundo | emeroteca giornaliera |
| `guardian` | The Guardian | API ufficiale, archivio dal 1999; serve una chiave gratuita |

Per il Guardian la chiave si richiede su https://open-platform.theguardian.com/access/. Poi si copia `.env.esempio` come `.env` e si inserisce la chiave; da terminale si può usare `export GUARDIAN_API_KEY=…`.

Le altre testate mappate non sono incluse:
- The Times vieta l'accesso automatico a tutto il sito.
- Financial Times ed El País mettono gli articoli dietro una verifica anti-bot (Cloudflare, DataDome).
- The Economist, The Telegraph, Daily Mail e The Sun bloccano le richieste automatiche.

La documentazione tecnica di ciascuna è nella sua cartella in `Siti_API`.

**Scelta della fonte degli indirizzi (`--fonte`).** Con il comando `data` si può scegliere da dove prendere gli indirizzi:

| Valore | Da dove prende gli indirizzi |
|---|---|
| `auto` (predefinito) | ricerca del sito se ci sono parole chiave e la testata la consente, altrimenti archivio |
| `archivio` | sitemap, archivi per giorno ed elenchi della testata |
| `ricerca` | solo il motore di ricerca della testata |
| `wayback` | indice dell'Internet Archive, per i periodi che la testata non espone più (ANSA, Il Mattino, Il Messaggero, Libero e Independent oltre i loro limiti, La Verità prima del 2019); lento |
| `gdelt` | indice internazionale GDELT, con parole in inglese in `--parole-gdelt`; sperimentale, perché il servizio limita molto le richieste |

In tutti i casi gli articoli vengono scaricati dal sito della testata e verificati; le copie archiviate non vengono usate. Quando la ricerca del sito non arriva al periodo richiesto, lo strumento passa da solo all'archivio. Il limite di tempo di una prova vale per lo scaricamento degli articoli e non per la raccolta degli indirizzi.

**Schede delle testate.** `python scraper.py schede` riscrive le schede in `Siti_API/schede_testate/`: un file Word e Markdown per testata, l'indice `README.md` e `riepilogo_testate.xlsx`, con gli esiti dell'ultima `prova`.

**Pacchetto per la piattaforma online.** `python scraper.py pacchetto` scrive la cartella `Siti_API/piattaforma`. Contiene le regole per testata (JSON e Markdown), l'interfaccia del motore, le istruzioni da dare a Claude (chat) per aggiornare la piattaforma, gli esiti delle prove, il codice del motore e le schede. Va rigenerata dopo ogni aggiornamento.

**Più testate con un comando.** Al posto della testata si possono indicare più chiavi separate da virgola, oppure `tutte`, `italiane` o `estere`. Ogni testata produce la sua cartella. Le testate che non si possono interrogare (per esempio il Guardian senza chiave) vengono saltate e il riepilogo finale lo dice.

**Mese in corso su Repubblica e La Stampa.** La sitemap del mese corrente elenca solo gli ultimi uno o due giorni. Per questo lo strumento aggiunge la sitemap news e, quando alcuni giorni del periodo non si raggiungono più, lo scrive tra gli avvisi della scheda. Quei giorni si recuperano a mese chiuso, oppure con il comando `elenco` dalle pagine di sezione.

**Modalità guidata e prove.** Con parole chiave su una testata che ha la ricerca, la modalità guidata chiede se usarla. `python scraper.py prova` comprende ora anche le testate straniere e i casi `<testata>_parole`, che provano la ricerca con `migrant*`.

## Installazione (questa copia)

L'ambiente `.venv`, con Python 3.12, è già pronto e VS Code lo usa in automatico. Per ricrearlo: `uv venv .venv --python 3.12 && uv pip install --python .venv/bin/python -r requirements.txt`.

```
python scraper.py data verita --dal 2026-01-01 --al 2026-06-30 --parole "migrant*,sbarc*"
python scraper.py data corriere --dal 2026-10-01 --al 2026-10-31 --parole "migrant*" --senza-ricerca
python scraper.py data guardian --dal 2026-11-01 --al 2026-11-07 --parole "migrants,asylum"
python scraper.py data independent --dal 2026-11-01 --al 2026-11-07 --parole "migrant*" --cerca-in titolo
python scraper.py data verita,corriere,ilpost --dal 2026-10-01 --al 2026-10-31 --parole "migrant*"
python scraper.py data estere --dal 2026-11-01 --al 2026-11-07 --parole "migrant*" --cerca-in titolo
python scraper.py data ansa --dal 2024-03-01 --al 2024-03-02 --fonte wayback
python scraper.py schede
python scraper.py testate
```

---


Strumento per il corso di Sociologia della comunicazione interculturale. Raccoglie articoli da il Giornale, Avvenire, Il Fatto Quotidiano e ANSA (e, in modalità generica, da qualsiasi altro sito) e li salva in una cartella di lavoro organizzata, nei formati Word, testo, HTML, Excel, JSONL e T-LAB, con una scheda che documenta come è stato costruito il corpus.

## Installazione

Apri la cartella del progetto in Visual Studio Code (File > Apri cartella), seleziona l'interprete di Miniconda con Cmd+Shift+P > «Python: Select Interpreter», poi nel terminale:

```
pip install -r requirements.txt
```

## Uso guidato

```
python scraper.py
```

Lo script chiede come partire (intervallo di date, pagina elenco o link), la testata, le date, le eventuali parole chiave e i formati.

## Uso da riga di comando

```
python scraper.py data avvenire --dal 2026-10-01 --al 2026-10-31 --parole "migrant*,sbarc*"
python scraper.py data fatto --dal 2026-11-01 --al 2026-11-07
python scraper.py data ilgiornale --dal 2026-09-01 --al 2026-09-30 --parole immigrazione --cerca-in titolo
python scraper.py data ansa --dal 2026-11-01
python scraper.py elenco https://www.avvenire.it/tag/migranti_4439 --dal 2026-01-01
python scraper.py elenco https://www.ilfattoquotidiano.it/cervelli-fuga/
python scraper.py link https://www.ilgiornale.it/news/... https://www.ansa.it/...
python scraper.py verifica ilgiornale
python scraper.py testate
```

Le parole chiave si separano con la virgola; l'asterisco vale per qualsiasi finale (`migrant*` trova migrante e migranti, ma non migrazione). Con `--tutte` devono comparire tutte, altrimenti ne basta una. Con `--cerca-in titolo` la ricerca riguarda solo titolo e sommario ed è molto più veloce, perché gli articoli che non corrispondono vengono scartati dall'indirizzo, senza scaricarli. Con `--escludi-riservati` vengono scartati gli articoli che la testata dichiara riservati agli abbonati; senza l'opzione sono inclusi e segnalati nell'indice e nella scheda. Altre opzioni: `--formati docx,xlsx` per scegliere i formati, `--max 200` per fermarsi a un certo numero di articoli, `--pausa 3` per rallentare, `--no-grezzi` per non conservare gli HTML originali.

## Dove finiscono i file

```
Desktop/Scraper_Testate/
  <testata>/<data>_<modalità e parametri>/
    scheda_estrazione.txt      come è stato costruito il corpus
    indice_articoli.xlsx       un articolo per riga, con metadati e controlli di qualità
    corpus_completo.docx       tutti gli articoli in un unico documento
    corpus.jsonl               tutti i dati, per analisi automatiche
    corpus_tlab.txt            corpus con le variabili per T-LAB
    docx/  txt/  html/         un file per articolo
    _lavoro/                   HTML originali, stato per la ripresa, articoli raccolti
  _ricognizione/               verifiche tecniche
```

Se un'estrazione si interrompe (Ctrl+C, rete, blocco del sito), basta rilanciare lo stesso comando: riparte da dove si era fermata nella stessa cartella.

## Come lavora su ciascuna testata

Avvenire: sitemap mensili dal 2000; ogni articolo viene aperto per leggerne la data esatta, quindi su un mese intero servono circa quaranta minuti, molti meno con `--cerca-in titolo`. Le pagine tag (ad esempio /tag/migranti_4439) danno corpora tematici già pronti.

il Giornale: le sitemap coprono solo gli ultimi giorni. Per i periodi precedenti lo script scorre le pagine tag corrispondenti alle parole chiave (ad esempio `--parole immigrazione` usa anche /tag/immigrazione/) e le macrosezioni, saltando con una ricerca binaria alle pagine del periodo richiesto. Ogni elenco del sito è consultabile solo per circa 10.000 articoli: le sezioni generali risalgono di pochi mesi, i tag tematici anche di anni. Quando un periodo non è raggiungibile la scheda lo segnala. Per i periodi lontani conviene partire da un tag con il comando `elenco`.

Il Fatto Quotidiano: archivi per giorno, scorsi pagina per pagina; le date si leggono dall'indirizzo, quindi gli articoli fuori intervallo non vengono scaricati.

ANSA: le sitemap contengono solo le uscite recenti; il testo viene letto dal contenitore dell'articolo nella pagina.

## Testate della seconda ondata

Il Post, Libero, Corriere della Sera, la Repubblica e La Stampa hanno sitemap per mese o per giorno e consentono la ricerca per data su archivi di anni (Il Post dal 2009, Libero dal 2006, Corriere dal maggio 2020, Repubblica e La Stampa sui mesi pubblicati nelle sitemap). La Verità e il manifesto hanno sitemap non ordinate per data, filtrate per data di modifica e poi verificate articolo per articolo. Il Mattino, Il Messaggero e Il Sole 24 Ore espongono soltanto le uscite recenti: per i periodi precedenti si parte dalle pagine di sezione con il comando `elenco`. Fanpage respinge qualsiasi richiesta automatica, compresa quella al robots.txt, e non è inclusa; i suoi video restano raggiungibili dal modulo YouTube.

Il comando `python scraper.py collaudo` esegue una breve estrazione reale per ciascuna nuova testata e prova i formati di paginazione delle pagine elenco, scrivendo un unico riepilogo in `_ricognizione/<data>/collaudo.txt`. Si può limitare ad alcune testate (`python scraper.py collaudo corriere ilpost`).

## Prova estesa

`python scraper.py prova` esegue per ogni testata un'estrazione reale (20 articoli al massimo) in un periodo scelto a caso entro la copertura verificata della testata, più due casi di scorrimento delle pagine elenco (un tag del Giornale e una sezione del Mattino). Le estrazioni restano nelle normali cartelle, così si possono aprire i file Word; il riepilogo complessivo è in `_ricognizione/<data>/prova_periodi_<seme>.txt`. Il seme indicato nel riepilogo permette di ripetere esattamente la stessa prova (`--seme`); si può limitare la prova ad alcune testate (`python scraper.py prova corriere ilpost`) e cambiare il numero di articoli (`--max 10`).

## Uso dalla piattaforma

Il motore non dipende dal disco: la piattaforma chiama `motore.esecuzione.esegui(parametri, ZipMemoria(), None)` e ottiene lo zip dell'estrazione, con la stessa struttura della cartella locale, senza `_lavoro`.

## YouTube

```
python scraper.py youtube "https://www.youtube.com/watch?v=423IsNrOPCc" --lingua it
python scraper.py youtube --file lista_link.txt --lingua it --modello medium
python scraper.py youtube "https://www.youtube.com/@canale" --dal 2026-01-01 --media nessuno
python scraper.py youtube --cerca "migranti lampedusa" --per-data --max 30 --media audio
```

I link vanno sempre tra virgolette (sul Mac il punto interrogativo degli indirizzi YouTube altrimenti viene interpretato dal terminale). Si possono indicare video singoli, playlist, canali (per i canali si leggono i video dal più recente e ci si ferma quando diventano più vecchi della data iniziale) oppure una ricerca su YouTube.

Per ogni video il testo viene preso dai sottotitoli caricati dal canale, in italiano e poi in inglese, poi da quelli automatici di YouTube (togliendo le righe ripetute dello scorrimento), e solo se mancano entrambi dalla trascrizione con faster-whisper, con filtro sulle pause e senza condizionamento sul testo precedente per ridurre le allucinazioni su audio scadente. La provenienza del testo è registrata ovunque. Con `--lingua it` Whisper non deve indovinare la lingua dai primi secondi, che su audio scadente è la causa più frequente di errori. `--modello medium` migliora la trascrizione al costo di circa il triplo del tempo.

Ogni estrazione ha una sottocartella video/ con una cartella per video (video.mp4, audio.mp3 ricavato dal video senza secondo download, trascrizione.txt, trascrizione_timecode.txt, trascrizione.docx, metadata.json, sottotitoli originali) e, nella cartella principale, indice_video.xlsx, corpus_completo.docx, corpus.jsonl, corpus_tlab.txt (variabili canale, anno, mese, provenienza del testo) e la scheda di estrazione. Con `--media nessuno` si salvano solo testi e metadati.

Se dopo l'installazione di Homebrew il comando brew non viene trovato, va aggiunto al percorso del terminale una volta per tutte con `echo 'eval "$(/opt/homebrew/bin/brew shellenv zsh)"' >> ~/.zprofile` seguito da `eval "$(/opt/homebrew/bin/brew shellenv zsh)"`. Requisiti di sistema: deno (`brew install deno`), senza il quale YouTube rifiuta molte richieste, e ffmpeg (`brew install ffmpeg`). Senza ffmpeg lo script funziona comunque, ma scarica il video in un file unico di qualità ridotta e lascia l'audio nel formato originale (m4a) invece che mp3. faster-whisper richiede Python 3.12 o inferiore: se l'interprete è più recente conviene un ambiente dedicato (`conda create -n scraper python=3.12`, poi `conda activate scraper`, `pip install -r requirements.txt faster-whisper` e selezione di quell'interprete in VS Code). Se YouTube chiede di confermare di non essere un bot, aggiungi `--cookies-from-browser chrome`. Se compaiono errori 403, aggiorna yt-dlp con `python -m pip install --upgrade "yt-dlp[default]"`.

-- =============================================================================
-- Aggiornamento 0012: motore 1.18. Due testate nuove nel gruppo italiane (Sky TG24, L'Indipendente).
-- Nessun gruppo nuovo. Si può rieseguire senza danni.
-- =============================================================================

-- testate nuove: nascono non disponibili, le accende il collaudo
insert into public.stato_testate (chiave, nome, tipo, domini, ordine, fonti, gruppo) values
  ('skytg24', 'Sky TG24', 'testata', '{tg24.sky.it}', 15, '{auto,archivio,wayback,gdelt}', 'italiane'),
  ('lindipendente', 'L''Indipendente', 'testata', '{lindipendente.online}', 16, '{auto,archivio,ricerca,wayback,gdelt}', 'italiane')
on conflict (chiave) do nothing;

-- le estere scalano di due posti, così le italiane restano tutte insieme nell'elenco del docente
update public.stato_testate set ordine = 15 where chiave = 'skytg24';
update public.stato_testate set ordine = 16 where chiave = 'lindipendente';
update public.stato_testate set ordine = 17 where chiave = 'guardian';
update public.stato_testate set ordine = 18 where chiave = 'independent';
update public.stato_testate set ordine = 19 where chiave = 'mirror';
update public.stato_testate set ordine = 20 where chiave = 'elmundo';

-- fonti degli indirizzi e gruppo di tutte le testate attive, dal JSON del motore 1.18
update public.stato_testate set fonti = '{auto,archivio,wayback,gdelt}', gruppo = 'italiane' where chiave = 'ilgiornale';
update public.stato_testate set fonti = '{auto,archivio,ricerca,wayback,gdelt}', gruppo = 'italiane' where chiave = 'avvenire';
update public.stato_testate set fonti = '{auto,archivio,ricerca,wayback,gdelt}', gruppo = 'italiane' where chiave = 'fatto';
update public.stato_testate set fonti = '{auto,archivio,wayback,gdelt}', gruppo = 'italiane' where chiave = 'ansa';
update public.stato_testate set fonti = '{auto,archivio,ricerca,wayback,gdelt}', gruppo = 'italiane' where chiave = 'ilpost';
update public.stato_testate set fonti = '{auto,archivio,wayback,gdelt}', gruppo = 'italiane' where chiave = 'libero';
update public.stato_testate set fonti = '{auto,archivio,wayback,gdelt}', gruppo = 'italiane' where chiave = 'manifesto';
update public.stato_testate set fonti = '{auto,archivio,wayback,gdelt}', gruppo = 'italiane' where chiave = 'mattino';
update public.stato_testate set fonti = '{auto,archivio,ricerca,wayback,gdelt}', gruppo = 'italiane' where chiave = 'corriere';
update public.stato_testate set fonti = '{auto,archivio,wayback,gdelt}', gruppo = 'italiane' where chiave = 'repubblica';
update public.stato_testate set fonti = '{auto,archivio,wayback,gdelt}', gruppo = 'italiane' where chiave = 'lastampa';
update public.stato_testate set fonti = '{auto,archivio,wayback,gdelt}', gruppo = 'italiane' where chiave = 'messaggero';
update public.stato_testate set fonti = '{auto,archivio,ricerca,wayback,gdelt}', gruppo = 'italiane' where chiave = 'verita';
update public.stato_testate set fonti = '{auto,archivio,ricerca,wayback,gdelt}', gruppo = 'italiane' where chiave = 'sole24ore';
update public.stato_testate set fonti = '{auto,archivio,wayback,gdelt}', gruppo = 'italiane' where chiave = 'skytg24';
update public.stato_testate set fonti = '{auto,archivio,ricerca,wayback,gdelt}', gruppo = 'italiane' where chiave = 'lindipendente';
update public.stato_testate set fonti = '{auto,archivio,wayback,gdelt}', gruppo = 'estere' where chiave = 'independent';
update public.stato_testate set fonti = '{auto,archivio,wayback,gdelt}', gruppo = 'estere' where chiave = 'mirror';
update public.stato_testate set fonti = '{auto,archivio,wayback,gdelt}', gruppo = 'estere' where chiave = 'elmundo';
update public.stato_testate set fonti = '{auto,archivio,wayback,gdelt}', gruppo = 'napoli' where chiave = 'tuttonapoli';
update public.stato_testate set fonti = '{auto,archivio,wayback,gdelt}', gruppo = 'napoli' where chiave = 'calcionapoli24';
update public.stato_testate set fonti = '{auto,archivio,wayback,gdelt}', gruppo = 'napoli' where chiave = 'areanapoli';
update public.stato_testate set fonti = '{auto,archivio,ricerca,wayback,gdelt}', gruppo = 'napoli' where chiave = 'calcionapoli1926';
update public.stato_testate set fonti = '{auto,archivio,wayback,gdelt}', gruppo = 'napoli' where chiave = 'spazionapoli';
update public.stato_testate set fonti = '{auto,archivio,ricerca,wayback,gdelt}', gruppo = 'napoli' where chiave = 'ilnapolista';
update public.stato_testate set fonti = '{auto,archivio,ricerca,wayback,gdelt}', gruppo = 'napoli' where chiave = 'napolipiu';
update public.stato_testate set fonti = '{auto,archivio,wayback,gdelt}', gruppo = 'venezuela' where chiave = 'elnacional';
update public.stato_testate set fonti = '{auto,archivio,ricerca,wayback,gdelt}', gruppo = 'venezuela' where chiave = 'ultimasnoticias';
update public.stato_testate set fonti = '{auto,archivio,wayback,gdelt}', gruppo = 'venezuela' where chiave = 'eldiario';
update public.stato_testate set fonti = '{auto,archivio,wayback,gdelt}', gruppo = 'venezuela' where chiave = '2001online';
update public.stato_testate set fonti = '{auto,archivio,wayback,gdelt}', gruppo = 'venezuela' where chiave = 'correodelorinoco';
update public.stato_testate set fonti = '{auto,archivio,ricerca,wayback,gdelt}', gruppo = 'venezuela' where chiave = 'diariovea';
update public.stato_testate set fonti = '{auto,archivio,wayback,gdelt}', gruppo = 'venezuela' where chiave = 'elpitazo';
update public.stato_testate set fonti = '{auto,archivio,ricerca,wayback,gdelt}', gruppo = 'venezuela' where chiave = 'runrunes';
update public.stato_testate set fonti = '{auto,archivio,ricerca,wayback,gdelt}', gruppo = 'venezuela' where chiave = 'cronicauno';
update public.stato_testate set fonti = '{auto,archivio,ricerca,wayback,gdelt}', gruppo = 'venezuela' where chiave = 'elestimulo';
update public.stato_testate set fonti = '{auto,archivio,wayback,gdelt}', gruppo = 'venezuela' where chiave = 'caraotadigital';
update public.stato_testate set fonti = '{auto,archivio,wayback,gdelt}', gruppo = 'venezuela' where chiave = 'informe21';
update public.stato_testate set fonti = '{auto,archivio,wayback,gdelt}', gruppo = 'venezuela' where chiave = 'avn';
update public.stato_testate set fonti = '{auto,archivio,wayback,gdelt}', gruppo = 'venezuela' where chiave = 'telesur';
update public.stato_testate set fonti = '{auto,archivio,ricerca,wayback,gdelt}', gruppo = 'venezuela' where chiave = 'venezuelanalysis';
update public.stato_testate set fonti = '{auto,archivio,ricerca,wayback,gdelt}', gruppo = 'venezuela' where chiave = 'caracaschronicles';
update public.stato_testate set fonti = '{auto,archivio,ricerca,wayback,gdelt}', gruppo = 'venezuela' where chiave = 'elcarabobeno';
update public.stato_testate set fonti = '{auto,archivio,wayback,gdelt}', gruppo = 'venezuela' where chiave = 'primicia';
update public.stato_testate set fonti = '{auto,archivio,wayback,gdelt}', gruppo = 'videogiochi' where chiave = 'ign';
update public.stato_testate set fonti = '{auto,archivio,wayback,gdelt}', gruppo = 'videogiochi' where chiave = 'ignitalia';
update public.stato_testate set fonti = '{auto,archivio,wayback,gdelt}', gruppo = 'videogiochi' where chiave = 'eurogamer';
update public.stato_testate set fonti = '{auto,archivio,wayback,gdelt}', gruppo = 'videogiochi' where chiave = 'polygon';
update public.stato_testate set fonti = '{auto,archivio,wayback,gdelt}', gruppo = 'videogiochi' where chiave = 'kotaku';
update public.stato_testate set fonti = '{auto,archivio,wayback,gdelt}', gruppo = 'videogiochi' where chiave = 'pcgamer';
update public.stato_testate set fonti = '{auto,archivio,wayback,gdelt}', gruppo = 'videogiochi' where chiave = 'rockpapershotgun';
update public.stato_testate set fonti = '{auto,archivio,wayback,gdelt}', gruppo = 'videogiochi' where chiave = 'gamesradar';
update public.stato_testate set fonti = '{auto,archivio,wayback,gdelt}', gruppo = 'videogiochi' where chiave = 'gameinformer';
update public.stato_testate set fonti = '{auto,archivio,wayback,gdelt}', gruppo = 'videogiochi' where chiave = 'vgc';
update public.stato_testate set fonti = '{auto,archivio,wayback,gdelt}', gruppo = 'videogiochi' where chiave = 'thegamer';
update public.stato_testate set fonti = '{auto,archivio,wayback,gdelt}', gruppo = 'videogiochi' where chiave = 'gamerant';
update public.stato_testate set fonti = '{auto,archivio,wayback,gdelt}', gruppo = 'videogiochi' where chiave = 'multiplayer';
update public.stato_testate set fonti = '{auto,archivio,wayback,gdelt}', gruppo = 'videogiochi' where chiave = 'everyeye';
update public.stato_testate set fonti = '{auto,archivio,wayback,gdelt}', gruppo = 'videogiochi' where chiave = 'spaziogames';
update public.stato_testate set fonti = '{auto,archivio,ricerca,wayback,gdelt}', gruppo = 'videogiochi' where chiave = 'gamereactor';
update public.stato_testate set fonti = '{auto,archivio,wayback,gdelt}', gruppo = 'videogiochi' where chiave = 'gamesource';
update public.stato_testate set fonti = '{auto,archivio,wayback,gdelt}', gruppo = 'videogiochi' where chiave = 'gamesindustry';
update public.stato_testate set fonti = '{auto,archivio,wayback,gdelt}', gruppo = 'videogiochi' where chiave = 'gamedeveloper';
update public.stato_testate set fonti = '{auto,archivio,wayback,gdelt}', gruppo = 'videogiochi' where chiave = 'eurogameres';
update public.stato_testate set fonti = '{auto,archivio,wayback,gdelt}', gruppo = 'videogiochi' where chiave = 'ignespana';
update public.stato_testate set fonti = '{auto,archivio,ricerca,wayback,gdelt}', gruppo = 'videogiochi' where chiave = 'gamereactores';
update public.stato_testate set fonti = '{auto,archivio,wayback,gdelt}', gruppo = 'videogiochi' where chiave = '3djuegos';
update public.stato_testate set fonti = '{auto,archivio,wayback,gdelt}', gruppo = 'videogiochi' where chiave = 'vandal';
update public.stato_testate set fonti = '{auto,archivio,wayback,gdelt}', gruppo = 'videogiochi' where chiave = 'hobbyconsolas';
update public.stato_testate set fonti = '{auto,archivio,wayback,gdelt}', gruppo = 'videogiochi' where chiave = 'pushsquare';
update public.stato_testate set fonti = '{auto,archivio,wayback,gdelt}', gruppo = 'videogiochi' where chiave = 'purexbox';
update public.stato_testate set fonti = '{auto,archivio,wayback,gdelt}', gruppo = 'videogiochi' where chiave = 'nintendolife';
update public.stato_testate set fonti = '{auto,archivio,wayback,gdelt}', gruppo = 'francesi' where chiave = 'lemonde';
update public.stato_testate set fonti = '{auto,archivio,wayback,gdelt}', gruppo = 'francesi' where chiave = 'lefigaro';
update public.stato_testate set fonti = '{auto,archivio,wayback,gdelt}', gruppo = 'francesi' where chiave = '20minutesfr';
update public.stato_testate set fonti = '{auto,archivio,wayback,gdelt}', gruppo = 'francesi' where chiave = 'franceinfo';
update public.stato_testate set fonti = '{auto,archivio,wayback,gdelt}', gruppo = 'francesi' where chiave = 'bfmtv';
update public.stato_testate set fonti = '{auto,archivio,wayback,gdelt}', gruppo = 'francesi' where chiave = 'lci';
update public.stato_testate set fonti = '{auto,archivio,wayback,gdelt}', gruppo = 'francesi' where chiave = 'cnews';
update public.stato_testate set fonti = '{auto,archivio,wayback,gdelt}', gruppo = 'francesi' where chiave = 'france24';
update public.stato_testate set fonti = '{auto,archivio,wayback,gdelt}', gruppo = 'francesi' where chiave = 'latribune';
update public.stato_testate set fonti = '{auto,archivio,wayback,gdelt}', gruppo = 'francesi' where chiave = 'humanite';
update public.stato_testate set fonti = '{auto,archivio,wayback,gdelt}', gruppo = 'francesi' where chiave = 'lacroix';
update public.stato_testate set fonti = '{auto,archivio,wayback,gdelt}', gruppo = 'francesi' where chiave = 'lobs';
update public.stato_testate set fonti = '{auto,archivio,wayback,gdelt}', gruppo = 'francesi' where chiave = 'lexpress';
update public.stato_testate set fonti = '{auto,archivio,wayback,gdelt}', gruppo = 'francesi' where chiave = 'mediapart';
update public.stato_testate set fonti = '{auto,archivio,wayback,gdelt}', gruppo = 'francesi' where chiave = 'canard';
update public.stato_testate set fonti = '{auto,archivio,wayback,gdelt}', gruppo = 'francesi' where chiave = 'courrier';
update public.stato_testate set fonti = '{auto,archivio,wayback,gdelt}', gruppo = 'spagnole' where chiave = 'abc';
update public.stato_testate set fonti = '{auto,archivio,wayback,gdelt}', gruppo = 'spagnole' where chiave = 'eldiarioes';
update public.stato_testate set fonti = '{auto,archivio,wayback,gdelt}', gruppo = 'spagnole' where chiave = '20minutoses';
update public.stato_testate set fonti = '{auto,archivio,wayback,gdelt}', gruppo = 'spagnole' where chiave = 'elespanol';
update public.stato_testate set fonti = '{auto,archivio,wayback,gdelt}', gruppo = 'spagnole' where chiave = 'publico';
update public.stato_testate set fonti = '{auto,archivio,wayback,gdelt}', gruppo = 'spagnole' where chiave = 'libertaddigital';
update public.stato_testate set fonti = '{auto,archivio,wayback,gdelt}', gruppo = 'spagnole' where chiave = 'okdiario';
update public.stato_testate set fonti = '{auto,archivio,ricerca,wayback,gdelt}', gruppo = 'spagnole' where chiave = 'efe';
update public.stato_testate set fonti = '{auto,archivio,wayback,gdelt}', gruppo = 'spagnole' where chiave = 'europapress';
update public.stato_testate set fonti = '{auto,archivio,wayback,gdelt}', gruppo = 'spagnole' where chiave = 'ara';
update public.stato_testate set fonti = '{auto,archivio,wayback,gdelt}', gruppo = 'spagnole' where chiave = 'elconfidencial';
update public.stato_testate set fonti = '{auto,archivio,wayback,gdelt}', gruppo = 'spagnole' where chiave = 'larazon';
update public.stato_testate set fonti = '{auto,archivio,wayback,gdelt}', gruppo = 'spagnole' where chiave = 'diariovasco';
update public.stato_testate set fonti = '{auto,archivio,wayback,gdelt}', gruppo = 'spagnole' where chiave = 'elcorreo';
update public.stato_testate set fonti = '{auto,archivio,wayback,gdelt}', gruppo = 'spagnole' where chiave = 'ideal';
update public.stato_testate set fonti = '{auto,archivio,wayback,gdelt}', gruppo = 'spagnole' where chiave = 'surinenglish';
update public.stato_testate set fonti = '{auto,archivio,wayback,gdelt}', gruppo = 'spagnole' where chiave = 'diariosur';

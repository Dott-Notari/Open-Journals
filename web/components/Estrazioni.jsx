'use client';
import { useCallback, useEffect, useRef, useState } from 'react';
import gsap from 'gsap';
import Link from 'next/link';
import { Clock, LoaderCircle, CheckCircle2, PauseCircle, AlertTriangle, XCircle, FileArchive, Film, Music, Newspaper, Trash2, Square, RotateCw, ArrowDownRight } from 'lucide-react';
import { supabase } from '@/lib/supabase';
import { trovaFonte, data, giorno, peso } from '@/lib/fonti';
import LogoFonte from './LogoFonte';
import { Cronometro, Spia } from './Tempo';
import { useEstrazioniInTempoReale } from '@/lib/tempoReale';

const STATI = {
  in_coda: ['In coda', Clock, 'var(--tenue)'], avviata: ['In avvio', LoaderCircle, 'var(--testo)'], in_corso: ['In corso', LoaderCircle, 'var(--testo)'],
  completata: ['Completata', CheckCircle2, 'var(--ok)'], interrotta: ['Interrotta', PauseCircle, 'var(--attenzione)'],
  errore: ['Errore', AlertTriangle, 'var(--errore)'], annullata: ['Annullata', XCircle, 'var(--tenue)'],
};
const ICONE_FILE = { zip: FileArchive, video: Film, audio: Music };
const CONCLUSE = ['completata', 'interrotta', 'errore', 'annullata'];

function sintesi(e) {
  const p = e.parametri || {};
  const pezzi = [];
  if (p.testate?.length) {
    const nomi = p.testate.map((k) => trovaFonte(k)?.nome ?? k);
    pezzi.push(`${nomi.length} testate: ${nomi.length > 4 ? `${nomi.slice(0, 4).join(', ')} e altre ${nomi.length - 4}` : nomi.join(', ')}`);
  }
  if (p.proxy) pezzi.push('connessione tramite proxy');
  if (p.dal) pezzi.push(`dal ${giorno.format(new Date(p.dal))} al ${giorno.format(new Date(p.al))}`);
  if (p.link) pezzi.push(`${p.link.length} link`);
  if (p.elenco) pezzi.push('da una pagina elenco');
  if (p.sorgenti) pezzi.push(`${p.sorgenti.length} link YouTube`);
  if (p.cerca) pezzi.push(`ricerca «${p.cerca}»`);
  if (p.fonte && p.fonte !== 'auto') pezzi.push(`indirizzi da ${{ archivio: 'archivio', ricerca: 'ricerca del sito', wayback: 'Wayback', gdelt: 'GDELT' }[p.fonte]}`);
  if (p.parole?.length) pezzi.push(`parole: ${p.parole.join(', ')}`);
  return pezzi.join('; ') || e.modalita;
}

export default function Estrazioni() {
  const [righe, setRighe] = useState(null);
  const [giorni, setGiorni] = useState(5);
  const [errore, setErrore] = useState('');
  const [utente, setUtente] = useState(null);
  const lista = useRef(null);
  const entrata = useRef(false);
  useEffect(() => {
    if (!righe?.length || entrata.current || matchMedia('(prefers-reduced-motion: reduce)').matches) return;
    entrata.current = true;
    gsap.from(lista.current.children, { autoAlpha: 0, y: 18, duration: 0.7, ease: 'expo.out', stagger: 0.05 });
  }, [righe]);

  const carica = useCallback(async () => {
    const sb = supabase();
    const { data: { user } } = await sb.auth.getUser();
    if (!user) return;
    setUtente(user.id);
    const { data: r, error } = await sb.from('estrazioni')
      .select('id,fonte,modalita,parametri,stato,richiesta,creata_il,avviata_il,iniziata_il,conclusa_il,battito,segnale,segnale_testo,avanzamento,parte,riprende_da,articoli,esaminati,errore,scheda,file_cancellati_il,estrazione_file(id,nome,tipo,dimensione,percorso)')
      .eq('utente', user.id).eq('nascosta', false).order('creata_il', { ascending: false }).limit(100);
    if (error) setErrore('Impossibile caricare le estrazioni: ricarica la pagina.');
    else setRighe(r);
  }, []);

  useEffect(() => {
    supabase().from('impostazioni').select('giorni_conservazione').single().then(({ data: i }) => i && setGiorni(i.giorni_conservazione));
    carica();
  }, [carica]);
  useEstrazioniInTempoReale(carica, { filtro: utente ? `utente=eq.${utente}` : undefined, ogni: 15000 });

  async function scarica(f) {
    const { data: s, error } = await supabase().storage.from('estrazioni').createSignedUrl(f.percorso, 120, { download: f.nome });
    if (error) setErrore('File non disponibile.');
    else location.assign(s.signedUrl);
  }
  async function svuota(id) {
    const domanda = id === 'tutte' ? 'Svuotare tutte le estrazioni concluse? I file verranno cancellati.' : 'Svuotare questa estrazione? I file verranno cancellati.';
    if (!confirm(domanda)) return;
    const r = await fetch('/api/svuota', { method: 'POST', headers: { 'Content-Type': 'application/json' }, body: JSON.stringify({ id }) });
    if (!r.ok) setErrore('Svuotamento non riuscito: riprova.');
    carica();
  }
  async function ferma(id) {
    const { error } = await supabase().rpc('ferma_estrazione', { p_id: id });
    if (error) setErrore(error.message);
    carica();
  }
  async function riprendi(id) {
    const { error } = await supabase().rpc('riprendi_estrazione', { p_id: id });
    if (error) { setErrore(error.message); return; }
    await fetch('/api/avvia', { method: 'POST' }).catch(() => {});
    carica();
  }
  async function annulla(id) {
    await supabase().rpc('annulla_estrazione', { p_id: id });
    carica();
  }

  if (righe === null) return <p className="tenue" aria-live="polite">Caricamento…</p>;
  if (!righe.length) {
    return (
      <div className="vetro" style={{ padding: 32, display: 'flex', flexDirection: 'column', gap: 16, alignItems: 'flex-start' }}>
        <h2 className="titolo-3">Nessuna estrazione</h2>
        <Link href="/" className="pulsante"><Newspaper size={20} aria-hidden="true" />Scegli una fonte</Link>
      </div>
    );
  }
  return (
    <>
      <div aria-live="polite">{errore && <p className="avviso errore">{errore}</p>}</div>
      {righe.some((e) => CONCLUSE.includes(e.stato)) && (
        <button type="button" className="pulsante compatto secondario" style={{ alignSelf: 'flex-end' }} onClick={() => svuota('tutte')}>
          <Trash2 size={17} aria-hidden="true" />Svuota le concluse
        </button>
      )}
      <ul ref={lista} style={{ listStyle: 'none', margin: 0, padding: 0, display: 'flex', flexDirection: 'column', gap: 12 }}>
        {righe.map((e) => {
          const proseguita = e.stato === 'interrotta' && righe.some((x) => x.riprende_da === e.id && x.parte > (e.parte || 1));
          const [etichetta, Icona, colore] = proseguita ? ['Prosegue nella parte successiva', ArrowDownRight, 'var(--testo)'] : STATI[e.stato];
          const scadenza = e.conclusa_il && new Date(new Date(e.conclusa_il).getTime() + giorni * 864e5);
          const inCorso = e.stato === 'in_corso' || e.stato === 'avviata';
          return (
            <li key={e.id} className="vetro" data-riga="" style={{ padding: '18px 20px', display: 'flex', flexDirection: 'column', gap: 14 }}>
              <div className="riga" style={{ alignItems: 'center', gap: 16 }}>
                <span style={{ width: 112, height: 56, borderRadius: 12, background: 'var(--carta-logo)', display: 'grid', placeItems: 'center', padding: 8, flexShrink: 0 }}>
                  {e.fonte === 'rassegna' ? <Newspaper size={28} strokeWidth={1.7} color="#111111" aria-hidden="true" />
                    : <LogoFonte chiave={e.fonte} nome={trovaFonte(e.fonte)?.nome ?? e.fonte} area={1500} massimo={36} />}
                </span>
                <div style={{ display: 'flex', flexDirection: 'column', gap: 4, minWidth: 0, flex: '1 1 340px' }}>
                  <span className="riga" style={{ gap: 8 }}>
                    <span style={{ fontSize: '1.12rem', fontWeight: 600 }} translate="no">{trovaFonte(e.fonte)?.nome ?? e.fonte}</span>
                    {e.parte > 1 && <span className="conta" style={{ marginLeft: 0 }}>parte {e.parte}</span>}
                  </span>
                  <span className="tenue" style={{ overflowWrap: 'anywhere' }}>{sintesi(e)}</span>
                  <span className="tenue piccolo numeri">
                    {data.format(new Date(e.creata_il))}
                    {scadenza && !e.file_cancellati_il && `, file fino al ${giorno.format(scadenza)}`}
                    {e.file_cancellati_il && ', file scaduti'}
                  </span>
                </div>
                <span className="riga" style={{ gap: 6, fontWeight: 600, color: colore, marginLeft: 'auto' }}>
                  <Icona size={20} aria-hidden="true" className={inCorso ? 'gira' : undefined} />{etichetta}
                </span>
              </div>
              {inCorso && (
                <div style={{ display: 'flex', flexDirection: 'column', gap: 8 }}>
                  <div className="barra" role="progressbar" aria-label="Estrazione in corso"><i /></div>
                  <div className="misure">
                    <Cronometro inizio={e.iniziata_il ?? e.avviata_il} />
                    <span className="tenue piccolo numeri">{e.articoli} raccolti su {e.esaminati} esaminati</span>
                    <Spia stato={e.stato} battito={e.battito} segnale={e.segnale} avviata={e.avviata_il} />
                  </div>
                  {e.fonte === 'rassegna' && e.avanzamento?.includes('testata ') && (
                    <p className="piccolo" style={{ margin: 0 }}>{e.avanzamento.split(' | ')[0].replace(/^estrazione, t/, 'T')}</p>
                  )}
                  {e.segnale_testo && e.segnale !== 'ok' && <p className="tenue piccolo">{e.segnale_testo}</p>}
                </div>
              )}
              {!inCorso && e.iniziata_il && e.conclusa_il && (
                <span className="tenue piccolo numeri">Durata <Cronometro inizio={e.iniziata_il} fine={e.conclusa_il} /></span>
              )}
              {e.errore && <p className={`avviso ${e.stato === 'errore' ? 'errore' : proseguita ? 'blu' : 'giallo'}`} style={{ margin: 0 }}>{e.errore}</p>}
              <div className="riga" style={{ gap: 8 }}>
                {!e.file_cancellati_il && e.estrazione_file.filter((f) => f.tipo !== 'ripresa').map((f) => {
                  const IconaFile = ICONE_FILE[f.tipo];
                  return (
                    <button key={f.id} type="button" className="pulsante compatto" onClick={() => scarica(f)} style={{ height: 'auto', padding: '8px 16px', textAlign: 'left', overflowWrap: 'anywhere', maxWidth: '100%' }}>
                      <IconaFile size={18} aria-hidden="true" />{f.tipo === 'zip' ? 'Archivio' : f.nome}
                      <span style={{ fontWeight: 400, opacity: 0.8 }} className="numeri">{peso(f.dimensione)}</span>
                    </button>
                  );
                })}
                {e.stato === 'in_coda' && <button type="button" className="pulsante compatto secondario" onClick={() => annulla(e.id)}>Annulla</button>}
                {inCorso && (e.richiesta === 'ferma'
                  ? <span className="tenue piccolo" aria-live="polite">Fermata in corso, tra poco trovi qui i file…</span>
                  : <button type="button" className="pulsante compatto secondario" onClick={() => ferma(e.id)}><Square size={15} aria-hidden="true" />Ferma e scarica</button>)}
                {e.stato === 'interrotta' && !e.file_cancellati_il && e.estrazione_file.some((f) => f.tipo === 'ripresa')
                  && !righe.some((x) => x.riprende_da === e.id && !['errore', 'annullata'].includes(x.stato)) && (
                  <button type="button" className="pulsante compatto" onClick={() => riprendi(e.id)}><RotateCw size={16} aria-hidden="true" />Riprendi</button>
                )}
                {CONCLUSE.includes(e.stato) && (
                  <button type="button" className="pulsante compatto secondario" onClick={() => svuota(e.id)} aria-label={`Svuota l'estrazione di ${trovaFonte(e.fonte)?.nome ?? e.fonte}`}>
                    <Trash2 size={17} aria-hidden="true" />Svuota
                  </button>
                )}
              </div>
              {e.scheda && (
                <details>
                  <summary style={{ cursor: 'pointer', minHeight: 32 }}>{e.fonte === 'rassegna' ? 'Scheda della rassegna, testata per testata' : 'Scheda'}</summary>
                  <pre style={{ whiteSpace: 'pre-wrap', fontSize: '0.8rem', margin: '10px 0 0', maxHeight: 360, overflow: 'auto' }}>{e.scheda}</pre>
                </details>
              )}
            </li>
          );
        })}
      </ul>
    </>
  );
}

import Info from './Info';

// Connessione dell'estrazione: la vede e la sceglie solo il docente (il database rifiuta la scelta a chi non lo è).
// Il motore rispetta comunque robots.txt, User-Agent dichiarato e pause minime.
export default function SceltaConnessione() {
  return (
    <fieldset>
      <legend>Connessione <Info etichetta="Connessione tramite proxy">
        Le richieste ai siti passano dal proxy configurato per la piattaforma invece che dai server di GitHub. Valgono le stesse regole: robots.txt, pause e identità dichiarata del programma. La scheda di estrazione riporta il tipo di connessione e i dati ricevuti.
      </Info><span className="conta">docente</span></legend>
      <label className="gettone" style={{ alignSelf: 'flex-start' }}>
        <input type="checkbox" name="proxy" />Connessione tramite proxy
      </label>
    </fieldset>
  );
}

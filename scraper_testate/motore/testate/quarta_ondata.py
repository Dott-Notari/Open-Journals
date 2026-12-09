"""Testate italiane aggiunte con la 1.18 (ricognizione del 9 dicembre 2026, solo sondaggio diretto, senza rae).

- Sky TG24 (tg24.sky.it): CMS proprio (Adobe AEM). Un indice elenca circa 50 serie di sitemap per sezione
  (cronaca, politica, mondo, economia, sport, le redazioni regionali…), una per semestre: «.AAAA.p1.xml» copre
  gennaio-giugno, «.AAAA.p2.xml» luglio-dicembre, dal 2017. Tutti gli indirizzi hanno la data. Si leggono solo i
  semestri del periodo e si scartano le serie dei video (sitemap.video.*), le pagine di approfondimento senza data
  e gli speciali. Nella pagina il JSON-LD e l'attributo datetime riportano date di migrazione o di modifica: la
  data di pubblicazione è il testo visibile di <time class="c-hero__date"> («01 giu 2023 - 07:00»), con il
  ripiego sulla data dell'indirizzo.
- L'Indipendente (lindipendente.online): WordPress con l'API REST aperta, filtro per date e ricerca verificati,
  archivio dal 1° settembre 2020. Alcuni articoli (soprattutto «Focus») sono riservati agli abbonati
  (MemberPress): la pagina mostra solo l'attacco, che si raccoglie segnalandolo."""
import re
from datetime import date, datetime

from .generiche import _ConDate
from .napoli import _WordPress
from .seconda_ondata import _avviso
from .. import comune as C
from .. import sitemap as SM
from ..modello import SorgenteURL

MESI_BREVI = {m: i for i, m in enumerate(("gen", "feb", "mar", "apr", "mag", "giu", "lug", "ago", "set", "ott",
                                          "nov", "dic"), 1)}


class SkyTG24(_ConDate):
    chiave, nome, dominio = "skytg24", "Sky TG24", "tg24.sky.it"
    INDICE = "https://tg24.sky.it/sitemap-index.xml"
    RE_FILE = re.compile(r"/sitemap\.(?P<serie>[a-z0-9.-]+)\.(?P<a>\d{4})\.p(?P<p>[12])\.xml$")
    INIZIO = date(2017, 1, 1)
    DATA_URL = r"/(?P<a>\d{4})/(?P<m>\d{2})/(?P<g>\d{2})/"
    # articoli: /<sezione>[/<sottosezione>]/AAAA/MM/GG/<slug>; i video (/<sezione>/video/…) restano fuori
    re_articolo = re.compile(r"^https://tg24\.sky\.it/(?!video/)(?:[a-z0-9-]+/){1,3}\d{4}/\d{2}/\d{2}/[^/?#]+$")
    selettori_corpo = (".c-article-section",)
    elenchi_prova = ("https://tg24.sky.it/politica",)
    note_ricerca_data = ("sitemap per sezione e per semestre dal 2017 (circa 50 serie, comprese le redazioni "
                         "regionali), con la data nell'indirizzo; video, approfondimenti senza data e speciali esclusi")

    def e_articolo(self, url):
        return super().e_articolo(url) and "/video/" not in url

    def _scegli(self, rete, dal, al):
        scelti = []
        for loc, _ in SM.leggi_indice(rete, self.INDICE):
            m = self.RE_FILE.search(loc)
            if not m or m["serie"].startswith("video"):
                continue
            a, p = int(m["a"]), int(m["p"])
            inizio, fine = (date(a, 1, 1), date(a, 6, 30)) if p == 1 else (date(a, 7, 1), date(a, 12, 31))
            if inizio <= al and fine >= dal:
                scelti.append((inizio, loc))
        return [loc for _, loc in sorted(scelti, reverse=True)]

    def piano_per_data(self, rete, dal, al, log, parole=None):
        files = self._scegli(rete, dal, al)
        urls, _ = self._filtra(rete, files, dal, al)
        log(f"  {self.nome}: {len(files)} sitemap semestrali di sezione, {len(urls)} articoli nel periodo")
        avvisi = [_avviso(self.nome, self.INIZIO, dal)]
        if not files:
            avvisi.append(f"{self.nome}: nessuna sitemap per il periodo richiesto")
        return [SorgenteURL(f"sitemap semestrali per sezione ({len(files)})", urls, "; ".join(a for a in avvisi if a))]

    def sezione_da_url(self, url):
        m = re.match(r"^https://tg24\.sky\.it/([a-z0-9-]+)/", url)
        return m.group(1) if m else ""

    def _data_visibile(self, soup):
        t = soup.select_one("time.c-hero__date")
        m = re.search(r"(\d{1,2})\s+([a-z]{3})[a-z]*\s+(\d{4})\s*-\s*(\d{1,2}):(\d{2})",
                      t.get_text(" ", strip=True).lower()) if t else None
        if not m or m.group(2) not in MESI_BREVI:
            return None
        try:
            return datetime(int(m.group(3)), MESI_BREVI[m.group(2)], int(m.group(1)),
                            int(m.group(4)), int(m.group(5)), tzinfo=C.ROMA)
        except ValueError:
            return None

    def estrai(self, html, url):
        art = super().estrai(html, url)
        soup = C.soup_di(html)
        # la meta description è una formula fissa («Leggi su Sky TG24 l'articolo …»): vale il sommario visibile
        if art.sommario.startswith("Leggi su Sky TG24") or not art.sommario:
            ab = soup.select_one(".c-article-abstract")
            art.sommario = C.testo_pulito(ab.get_text(" ", strip=True)) if ab else ""
            if C.sommario_ridondante(art.sommario, art.testo):
                art.sommario = ""
        d = self._data_visibile(soup)
        g = self.data_url(url)
        if d is None or (g and d.date() != g):
            d = datetime(g.year, g.month, g.day, tzinfo=C.ROMA) if g else None
        if d:
            mancava = not art.data
            art.data = d.isoformat()
            if mancava:
                art = self.valuta(art, soup)
        return art


class LIndipendente(_WordPress):
    chiave, nome, dominio = "lindipendente", "L'Indipendente", "lindipendente.online"
    API = "https://www.lindipendente.online/wp-json/wp/v2/posts"
    INIZIO = date(2020, 9, 1)
    re_articolo = re.compile(r"^https://www\.lindipendente\.online/\d{4}/\d{2}/\d{2}/[a-z0-9-]+/?$")
    date_nell_url = True
    # negli articoli riservati il testo visibile è solo l'attacco (.mepr-unauthorized-excerpt): il messaggio
    # di MemberPress che lo segue non va raccolto
    selettori_corpo = (".mepr-unauthorized-excerpt", ".elementor-widget-theme-post-content")
    elenchi_prova = ("https://www.lindipendente.online/category/attualita/",)
    note_ricerca_data = ("API REST di WordPress con filtro per date: archivio completo dal settembre 2020 "
                         "(circa 21.000 articoli, comprese le brevi «Flash»)")

    def estrai(self, html, url):
        art = super().estrai(html, url)
        # nelle brevi («Flash») il primo <h1> è il nome della rubrica: il titolo è nel widget del titolo
        if art.titolo.lower() in ("flash", "") or len(art.titolo) < 8:
            h = C.soup_di(html).select_one(".elementor-widget-theme-post-title")
            if h and h.get_text(strip=True):
                art.titolo = C.testo_pulito(h.get_text(" ", strip=True))
                art = self.valuta(art)
        # MemberPress: negli articoli riservati la pagina mostra solo l'attacco (mepr-unauthorized-excerpt)
        if "mepr-unauthorized-message" in html or "mepr-unauthorized-excerpt" in html:
            art.accesso_libero = False
            art = self.valuta(art)
        return art


QUARTA = (SkyTG24(), LIndipendente())


def _registra_motori():
    from .ricerca import MOTORI
    for t in QUARTA:
        if isinstance(t, _WordPress):
            MOTORI[t.chiave] = (t.motore_ricerca, "API REST di WordPress con ricerca e filtro per date", False)


_registra_motori()

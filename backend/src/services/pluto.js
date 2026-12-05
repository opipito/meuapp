const crypto = require('crypto');

const USER_AGENT =
  'Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/124.0.0.0 Safari/537.36';

const PLUTO_HEADERS = {
  'User-Agent': USER_AGENT,
  Origin: 'https://' + 'pluto.tv',
  Referer: 'https://' + 'pluto.tv',
  'X-Forwarded-For': '200.160.2.3'
};

let cacheSessaoPluto = null;
let expiraSessaoPluto = 0;

let cacheEpg = null;
let expiraEpg = 0;

async function fetchJson(url, headers = {}, timeoutMs = 5000) {
  try {
    const res = await fetch(url, {
      headers,
      signal: AbortSignal.timeout(timeoutMs)
    });
    if (!res.ok) return null;
    return await res.json();
  } catch {
    return null;
  }
}

/**
 * Gera e armazena em cache (12h) o token JWT da Pluto TV Brasil.
 */
async function obterSessaoPluto() {
  const agora = Date.now();
  if (cacheSessaoPluto && agora < expiraSessaoPluto) {
    return cacheSessaoPluto;
  }

  const deviceId = crypto.randomUUID();
  const sid = crypto.randomUUID();
  const clientTime = encodeURIComponent(new Date().toISOString());
  const bootUrl =
    'https://boot.' +
    'pluto.tv/v4/start?appName=web&appVersion=10.12.1129&deviceVersion=124.0.0&deviceModel=desktop&deviceMake=Chrome&deviceType=web' +
    `&clientID=${deviceId}&clientModelNumber=1.0.0&sid=${sid}&serverSideAds=false&clientTime=${clientTime}`;

  const json = await fetchJson(bootUrl, PLUTO_HEADERS, 6000);
  if (json && json.sessionToken) {
    cacheSessaoPluto = {
      jwt: json.sessionToken,
      stitcher: (json.servers && json.servers.stitcher) || 'https://ipv4.' + 'pluto.tv',
      sid,
      deviceId
    };
    expiraSessaoPluto = agora + 12 * 60 * 60 * 1000;
    return cacheSessaoPluto;
  }
  return null;
}

/**
 * Faz proxy e reescreve playlists .m3u8 da Pluto TV (Ao Vivo e VOD).
 */
async function proxyPlutoHls(caminhoLimpo, protocol, host) {
  const sessao = await obterSessaoPluto();
  if (!sessao || !caminhoLimpo) {
    return { status: 502, body: 'Erro ao iniciar sessao na Pluto TV' };
  }

  const isVod = caminhoLimpo.startsWith('vod/');
  const caminhoReal = isVod ? caminhoLimpo.replace('vod/', '') : caminhoLimpo;
  const endpointStitcher = isVod ? '/v2/stitch/hls/episode/' : '/v2/stitch/hls/channel/';
  const baseStitcher = sessao.stitcher.replace(/\/$/, '') + endpointStitcher;
  const queryParams = `sid=${sessao.sid}&deviceId=${sessao.deviceId}&appName=web&deviceMake=Chrome&jwt=${sessao.jwt}`;
  const meuDominio = `${protocol}://${host}${isVod ? '/pluto/vod/' : '/pluto/'}`;

  let targetUrl = '';
  let prefixoRelativo = '';

  if (caminhoReal.includes('/')) {
    targetUrl = `${baseStitcher}${caminhoReal}?${queryParams}`;
    const ultimaBarra = caminhoReal.lastIndexOf('/');
    prefixoRelativo = baseStitcher + caminhoReal.substring(0, ultimaBarra + 1);
  } else {
    const mediaId = caminhoReal.replace('.m3u8', '');
    targetUrl = `${baseStitcher}${mediaId}/master.m3u8?${queryParams}`;
    prefixoRelativo = `${meuDominio}${mediaId}/`;
  }

  try {
    const plutoRes = await fetch(targetUrl, {
      headers: {
        'User-Agent': USER_AGENT,
        Origin: 'https://' + 'pluto.tv',
        Referer: 'https://' + 'pluto.tv'
      },
      signal: AbortSignal.timeout(8000)
    });

    if (!plutoRes.ok) {
      cacheSessaoPluto = null;
      return { status: plutoRes.status || 502, body: `Erro Pluto status: ${plutoRes.status}` };
    }

    const m3u8Texto = await plutoRes.text();
    let m3u8Corrigido = m3u8Texto;

    if (!caminhoReal.includes('/')) {
      m3u8Corrigido = m3u8Corrigido.replace(/URI="([^"]+)"/g, (_, uri) => {
        const limpo = uri.split('?')[0];
        return `URI="${limpo.startsWith('http') ? limpo : prefixoRelativo + limpo}"`;
      });
      m3u8Corrigido = m3u8Corrigido.replace(/^(?!#)(.+)$/gm, (linha) => {
        const limpo = linha.trim().split('?')[0];
        if (!limpo) return linha;
        return limpo.startsWith('http') ? limpo : prefixoRelativo + limpo;
      });
    } else {
      m3u8Corrigido = m3u8Corrigido.replace(/URI="([^"]+)"/g, (match, uri) => {
        if (uri.startsWith('http')) return match;
        return `URI="${prefixoRelativo}${uri}${uri.includes('?') ? '&' : '?'}${queryParams}"`;
      });
      m3u8Corrigido = m3u8Corrigido.replace(/^(?!#)(.+)$/gm, (linha) => {
        const urlLinha = linha.trim();
        if (!urlLinha || urlLinha.startsWith('http')) return linha;
        return `${prefixoRelativo}${urlLinha}${urlLinha.includes('?') ? '&' : '?'}${queryParams}`;
      });
    }

    return { status: 200, body: m3u8Corrigido };
  } catch (err) {
    return { status: 502, body: `Falha de conexao: ${err.message}` };
  }
}

/**
 * Busca a grade EPG atual e próxima da Pluto TV Brasil (cache de 15 min).
 */
async function obterEpgPluto() {
  const agora = Date.now();
  if (cacheEpg && agora < expiraEpg) {
    return cacheEpg;
  }

  const start = new Date(agora - 30 * 60 * 1000).toISOString();
  const stop = new Date(agora + 4 * 60 * 60 * 1000).toISOString();
  const url = `https://api.pluto.tv/v2/channels?start=${encodeURIComponent(start)}&stop=${encodeURIComponent(stop)}`;

  const lista = await fetchJson(url, PLUTO_HEADERS, 6000);
  if (!Array.isArray(lista)) return cacheEpg || {};

  const mapa = {};
  for (const ch of lista) {
    if (!ch._id || !Array.isArray(ch.timelines)) continue;
    const nowItem = ch.timelines.find((t) => new Date(t.start).getTime() <= agora && new Date(t.stop).getTime() > agora);
    const nextItem = ch.timelines.find((t) => new Date(t.start).getTime() > agora);
    mapa[ch._id] = {
      now: nowItem
        ? {
            title: nowItem.title || nowItem.episode?.name || '',
            start: nowItem.start,
            stop: nowItem.stop
          }
        : null,
      next: nextItem
        ? {
            title: nextItem.title || nextItem.episode?.name || '',
            start: nextItem.start,
            stop: nextItem.stop
          }
        : null
    };
  }

  cacheEpg = mapa;
  expiraEpg = agora + 15 * 60 * 1000;
  return mapa;
}

function normalizarTexto(str) {
  return String(str || '')
    .toLowerCase()
    .normalize('NFD')
    .replace(/[\u0300-\u036f]/g, '')
    .replace(/&/g, ' ')
    .replace(/[^a-z0-9\s]/g, ' ')
    .replace(/\be\b/g, ' ')
    .replace(/\s+/g, ' ')
    .trim();
}

async function obterTitulosImdb(type, imdbId) {
  const tmdbKey = process.env.TMDB_API_KEY || '';
  const titulos = [];
  let nomeOriginal = '';
  let anoLancamento = '';

  if (tmdbKey) {
    const urlTmdb =
      'https://api.' +
      `themoviedb.org/3/find/${imdbId}?api_key=${tmdbKey}&external_source=imdb_id&language=pt-BR`;
    const resTmdb = await fetchJson(urlTmdb);
    if (resTmdb) {
      const lista = type === 'movie' ? resTmdb.movie_results : resTmdb.tv_results;
      const item = lista && lista[0];
      if (item) {
        const tituloBr = type === 'movie' ? item.title : item.name;
        nomeOriginal = type === 'movie' ? item.original_title : item.original_name;
        const dataLanc = type === 'movie' ? item.release_date : item.first_air_date;
        anoLancamento = String(dataLanc || '').slice(0, 4);

        if (tituloBr) titulos.push(tituloBr);
        if (nomeOriginal && !titulos.includes(nomeOriginal)) titulos.push(nomeOriginal);
        if (tituloBr && tituloBr.includes(':')) {
          const principal = tituloBr.split(':')[0].trim();
          if (principal.length >= 4 && !titulos.includes(principal)) titulos.push(principal);
        }
      }
    }
  }

  if (titulos.length === 0) {
    const urlCinemeta = 'https://v3-cinemeta.' + `strem.io/meta/${type}/${imdbId}.json`;
    const metaData = await fetchJson(urlCinemeta);
    if (metaData && metaData.meta && metaData.meta.name) {
      nomeOriginal = metaData.meta.name;
      titulos.push(nomeOriginal);
    }
  }

  return { titulos, nomeOriginal, anoLancamento };
}

async function buscarVodPluto(type, imdbId, temporada, episodio) {
  const info = await obterTitulosImdb(type, imdbId);
  if (!info || !info.titulos || info.titulos.length === 0) return null;

  const sessao = await obterSessaoPluto();
  if (!sessao) return null;

  const headersPluto = {
    Authorization: `Bearer ${sessao.jwt}`,
    ...PLUTO_HEADERS
  };

  const originalNorm = normalizarTexto(info.nomeOriginal);
  const termosBusca = [...info.titulos];
  const palavras = normalizarTexto(info.titulos[0])
    .split(' ')
    .filter((p) => p.length >= 4);
  if (palavras.length > 1) {
    const ultima = palavras[palavras.length - 1];
    if (!termosBusca.includes(ultima)) termosBusca.push(ultima);
  }

  for (const termo of termosBusca) {
    const apiSearch =
      'https://service-media-search.clusters.' +
      `pluto.tv/v1/search?q=${encodeURIComponent(termo)}&limit=100`;
    const resBusca = await fetchJson(apiSearch, headersPluto);
    if (!resBusca || !Array.isArray(resBusca.data)) continue;

    const titulosNorm = info.titulos.map((t) => normalizarTexto(t));

    if (type === 'movie') {
      const filmes = resBusca.data.filter((i) => i.type === 'movie' && i.name);
      const filmeExato =
        filmes.find(
          (i) =>
            titulosNorm.includes(normalizarTexto(i.name)) &&
            (!info.anoLancamento || (i.slug && i.slug.includes(info.anoLancamento)))
        ) ||
        filmes.find((i) => titulosNorm.includes(normalizarTexto(i.name))) ||
        filmes.find((i) => i.slug && originalNorm.length >= 4 && normalizarTexto(i.slug).includes(originalNorm));

      if (filmeExato) {
        return {
          plutoId: filmeExato.id,
          nome: filmeExato.name,
          duracaoMs: filmeExato.duration || null,
          infoImdb: info
        };
      }
    }

    if (type === 'series' && temporada && episodio) {
      const seriesCandidatas = resBusca.data.filter((i) => {
        if (i.type !== 'series' || !i.name) return false;
        const nomeCandNorm = normalizarTexto(i.name);
        if (titulosNorm.includes('naruto') && !titulosNorm.includes('naruto shippuden')) {
          if (nomeCandNorm.includes('shippuden') || nomeCandNorm.includes('boruto')) return false;
        }
        return (
          titulosNorm.some((tn) => tn.length >= 4 && nomeCandNorm.includes(tn)) ||
          (i.slug && originalNorm.length >= 4 && normalizarTexto(i.slug).includes(originalNorm))
        );
      });

      const sufixoSlugTemp = `-s${temporada}`;
      seriesCandidatas.sort((a, b) => {
        const aTemSlug = a.slug && a.slug.endsWith(sufixoSlugTemp) ? 0 : 1;
        const bTemSlug = b.slug && b.slug.endsWith(sufixoSlugTemp) ? 0 : 1;
        if (aTemSlug !== bTemSlug) return aTemSlug - bTemSlug;
        const aExato = titulosNorm.includes(normalizarTexto(a.name)) ? 0 : 1;
        const bExato = titulosNorm.includes(normalizarTexto(b.name)) ? 0 : 1;
        if (aExato !== bExato) return aExato - bExato;
        return a.name.length - b.name.length;
      });

      for (const serie of seriesCandidatas) {
        const seriesUrl =
          'https://service-vod.clusters.' +
          `pluto.tv/v4/vod/series/${serie.id}/seasons?offset=1000&page=1`;
        const resSerie = await fetchJson(seriesUrl, headersPluto);
        if (!resSerie || !Array.isArray(resSerie.seasons)) continue;

        const ehArcoDaTemporada = serie.slug && serie.slug.endsWith(sufixoSlugTemp);
        for (const tempObj of resSerie.seasons) {
          if (!Array.isArray(tempObj.episodes)) continue;
          let epObj = tempObj.episodes.find(
            (e) =>
              Number(e.season || tempObj.number || 1) === Number(temporada) &&
              Number(e.number) === Number(episodio)
          );
          if (!epObj && ehArcoDaTemporada) {
            epObj =
              tempObj.episodes.find((e) => Number(e.number) === Number(episodio)) ||
              tempObj.episodes[Number(episodio) - 1];
          }
          if (epObj) {
            return {
              plutoId: epObj._id || epObj.id,
              nome: `${serie.name} - T${temporada}E${episodio}${epObj.name ? ` (${epObj.name})` : ''}`,
              duracaoMs: epObj.duration || null,
              infoImdb: info
            };
          }
        }
      }
    }
  }

  return null;
}

async function inspecionarStreamPluto(plutoId) {
  try {
    const sessao = await obterSessaoPluto();
    if (!sessao) return { labelRes: 'HD (WEB-DL)', audios: ['pt'], legendas: [] };

    const urlMaster =
      sessao.stitcher.replace(/\/$/, '') +
      `/v2/stitch/hls/episode/${plutoId}/master.m3u8?sid=${sessao.sid}&deviceId=${sessao.deviceId}&appName=web&deviceMake=Chrome&jwt=${sessao.jwt}`;
    const res = await fetch(urlMaster, {
      headers: { 'User-Agent': USER_AGENT, Origin: 'https://' + 'pluto.tv', Referer: 'https://' + 'pluto.tv', 'X-Forwarded-For': '200.160.2.3' },
      signal: AbortSignal.timeout(3500)
    });
    if (!res.ok) return { labelRes: 'HD (WEB-DL)', audios: ['pt'], legendas: [] };

    const texto = await res.text();
    let maxAltura = 0;
    for (const m of texto.matchAll(/RESOLUTION=\d+x(\d+)/g)) {
      const alt = Number(m[1]);
      if (alt > maxAltura) maxAltura = alt;
    }

    let labelRes = 'HD (WEB-DL)';
    if (maxAltura >= 2160) labelRes = '4K (WEB-DL)';
    else if (maxAltura >= 1440) labelRes = '2K (WEB-DL)';
    else if (maxAltura >= 1080) labelRes = 'FULL HD (WEB-DL)';
    else if (maxAltura >= 720) labelRes = 'HD (WEB-DL)';
    else if (maxAltura >= 480) labelRes = 'SD (WEB-DL)';

    const audios = [];
    if (/TYPE=AUDIO[^\n]*LANGUAGE="pt"/i.test(texto)) audios.push('pt');
    if (/TYPE=AUDIO[^\n]*LANGUAGE="en"/i.test(texto)) audios.push('en');
    if (/TYPE=AUDIO[^\n]*LANGUAGE="es"/i.test(texto)) audios.push('es');
    if (audios.length === 0) audios.push('pt');

    const legendas = [];
    if (/TYPE=SUBTITLES[^\n]*LANGUAGE="pt"/i.test(texto)) legendas.push('pt');
    if (/TYPE=SUBTITLES[^\n]*LANGUAGE="en"/i.test(texto)) legendas.push('en');

    return { labelRes, audios, legendas };
  } catch {
    return { labelRes: 'HD (WEB-DL)', audios: ['pt'], legendas: [] };
  }
}

module.exports = {
  obterSessaoPluto,
  proxyPlutoHls,
  obterEpgPluto,
  buscarVodPluto,
  inspecionarStreamPluto
};

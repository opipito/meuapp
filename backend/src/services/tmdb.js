const {
  BLOCKED_TITLE_REGEX,
  BLOCKED_OVERVIEW_REGEX,
  BLOCKED_KEYWORDS,
  BLOCKED_MEDIA_IDS,
  BLOCKED_PEOPLE_IDS,
  BLOCKED_COMPANY_IDS,
  BLOCKED_COMPANY_REGEX,
  ALLOWED_COUNTRIES
} = require('../config/filters');

const BASE_URL = 'https://api.' + 'themoviedb.org/3';
const IMG_W500 = 'https://image.' + 'tmdb.org/t/p/w500';
const IMG_W780 = 'https://image.' + 'tmdb.org/t/p/w780';
const IMG_W1280 = 'https://image.' + 'tmdb.org/t/p/w1280';
const IMG_W185 = 'https://image.' + 'tmdb.org/t/p/w185';
const IMG_ORIGINAL = 'https://image.' + 'tmdb.org/t/p/original';

const GENRE_NAMES_PT = {
  28: 'Ação',
  12: 'Aventura',
  16: 'Animação',
  35: 'Comédia',
  80: 'Crime',
  99: 'Documentário',
  18: 'Drama',
  10751: 'Família',
  14: 'Fantasia',
  36: 'História',
  27: 'Terror',
  10402: 'Música',
  9648: 'Mistério',
  10749: 'Romance',
  878: 'Ficção Científica',
  10770: 'Cinema TV',
  53: 'Thriller',
  10752: 'Guerra',
  37: 'Faroeste',
  10759: 'Ação e Aventura',
  10762: 'Infantil',
  10763: 'Notícias',
  10764: 'Reality',
  10765: 'Sci-Fi & Fantasia',
  10766: 'Novela',
  10767: 'Talk Show',
  10768: 'Guerra e Política'
};

const cleanCache = new Map();
const MAX_CACHE_SIZE = 1500;

function setCache(key, value) {
  if (cleanCache.size >= MAX_CACHE_SIZE) {
    const oldestKey = cleanCache.keys().next().value;
    cleanCache.delete(oldestKey);
  }
  cleanCache.set(key, { value, expiresAt: Date.now() + 1000 * 60 * 60 * 6 });
}

function getCache(key) {
  const entry = cleanCache.get(key);
  if (!entry) return null;
  if (Date.now() > entry.expiresAt) {
    cleanCache.delete(key);
    return null;
  }
  return entry.value;
}

function normalizeBrCertification(raw) {
  if (!raw) return null;
  const val = String(raw).trim().toUpperCase();
  if (val === 'L' || val === 'LIVRE' || val === '0' || val === 'AL') return 'L';
  if (['10', '12', '14', '16', '18'].includes(val)) return val;
  if (val === 'PG' || val === 'G') return 'L';
  if (val === 'PG-13') return '12';
  if (val === 'R') return '16';
  if (val === 'NC-17') return '18';
  return null;
}

function extractBrCertification(details, normalizedType) {
  if (normalizedType === 'movie') {
    const results = details.release_dates?.results || [];
    const br = results.find(r => r.iso_3166_1 === 'BR');
    const brCert = br?.release_dates?.find(d => d.certification)?.certification;
    if (brCert) return normalizeBrCertification(brCert);
    const us = results.find(r => r.iso_3166_1 === 'US');
    const usCert = us?.release_dates?.find(d => d.certification)?.certification;
    return normalizeBrCertification(usCert);
  } else {
    const results = details.content_ratings?.results || [];
    const br = results.find(r => r.iso_3166_1 === 'BR');
    if (br?.rating) return normalizeBrCertification(br.rating);
    const us = results.find(r => r.iso_3166_1 === 'US');
    return normalizeBrCertification(us?.rating);
  }
}

async function tmdbFetch(path, params = {}) {
  const apiKey = (process.env.TMDB_API_KEY || '').trim();
  if (!apiKey || apiKey === 'cole_sua_chave_tmdb_aqui') {
    throw new Error('TMDB_API_KEY não configurada no arquivo .env');
  }

  const url = new URL(`${BASE_URL}${path}`);
  const headers = { Accept: 'application/json' };

  if (apiKey.startsWith('eyJ')) {
    headers.Authorization = `Bearer ${apiKey}`;
  } else {
    url.searchParams.set('api_key', apiKey);
  }

  for (const [k, v] of Object.entries(params)) {
    if (v !== undefined && v !== null && v !== '') {
      url.searchParams.set(k, String(v));
    }
  }

  const response = await fetch(url.toString(), { headers });
  if (!response.ok) {
    throw new Error(`Erro TMDB (${response.status}) em ${url.pathname}`);
  }
  return response.json();
}

async function isItemClean(item, mediaType, requireBrazilTitle = false) {
  if (!item || !item.id) return false;
  if (item.adult === true) return false;
  if (!item.poster_path) return false;
  if (BLOCKED_MEDIA_IDS.includes(Number(item.id))) return false;

  const title = item.title || item.name || '';
  const originalTitle = item.original_title || item.original_name || '';
  const overview = item.overview || '';

  if (BLOCKED_TITLE_REGEX.test(title) || BLOCKED_TITLE_REGEX.test(originalTitle)) {
    return false;
  }
  if (BLOCKED_OVERVIEW_REGEX.test(overview)) {
    return false;
  }

  const normalizedType = mediaType === 'movie' ? 'movie' : 'tv';
  const cacheKey = `${normalizedType}:${item.id}:br=${requireBrazilTitle}`;
  const cached = getCache(cacheKey);
  if (cached !== null) return cached;

  try {
    const extraAppend = requireBrazilTitle && normalizedType === 'movie'
      ? 'keywords,credits,translations,release_dates'
      : 'keywords,credits';

    const details = await tmdbFetch(`/${normalizedType}/${item.id}`, {
      append_to_response: extraAppend
    });

    if (details.adult === true) {
      setCache(cacheKey, false);
      return false;
    }

    if (BLOCKED_OVERVIEW_REGEX.test(details.overview || '')) {
      setCache(cacheKey, false);
      return false;
    }

    const originCountries = details.origin_country || [];
    const prodCountries = (details.production_countries || []).map(c => c.iso_3166_1);
    const allCountries = [...new Set([...originCountries, ...prodCountries])];

    if (allCountries.length > 0 && !allCountries.some(code => ALLOWED_COUNTRIES.includes(code))) {
      setCache(cacheKey, false);
      return false;
    }

    const companies = details.production_companies || [];
    const hasBlockedCompany = companies.some(
      c => BLOCKED_COMPANY_IDS.includes(c.id) || BLOCKED_COMPANY_REGEX.test(c.name || '')
    );
    if (hasBlockedCompany) {
      setCache(cacheKey, false);
      return false;
    }

    const kwList = details.keywords?.keywords || details.keywords?.results || [];
    if (kwList.some(k => BLOCKED_KEYWORDS.includes((k.name || '').toLowerCase()))) {
      setCache(cacheKey, false);
      return false;
    }

    const crew = details.credits?.crew || [];
    const cast = details.credits?.cast || [];
    if (crew.concat(cast).some(p => BLOCKED_PEOPLE_IDS.includes(p.id))) {
      setCache(cacheKey, false);
      return false;
    }

    if (requireBrazilTitle && normalizedType === 'movie') {
      const translations = details.translations?.translations || [];
      const hasBrTranslation = translations.some(t => t.iso_3166_1 === 'BR');
      const releaseCountries = details.release_dates?.results || [];
      const hasBrRelease = releaseCountries.some(r => r.iso_3166_1 === 'BR');
      if (!hasBrTranslation && !hasBrRelease) {
        setCache(cacheKey, false);
        return false;
      }
    }

    setCache(cacheKey, true);
    return true;
  } catch (err) {
    return false;
  }
}

function formatMeta(item, type, customId = null) {
  const dateStr = item.release_date || item.first_air_date || '';
  const year = dateStr ? dateStr.split('-')[0] : '';

  const genres = Array.isArray(item.genre_ids)
    ? item.genre_ids.map(id => GENRE_NAMES_PT[id]).filter(Boolean).slice(0, 2)
    : Array.isArray(item.genres)
      ? item.genres.map(g => g.name).filter(Boolean).slice(0, 2)
      : [];

  return {
    id: customId || `tmdb:${item.id}`,
    tmdbId: item.id,
    type,
    name: item.title || item.name,
    poster: item.poster_path ? `${IMG_W780}${item.poster_path}` : null,
    background: item.backdrop_path ? `${IMG_W1280}${item.backdrop_path}` : null,
    logo: item.logo_path ? `${IMG_W500}${item.logo_path}` : null,
    genres,
    certification: item.certification || null,
    description: item.overview || 'Sinopse indisponível em português.',
    releaseInfo: year,
    rating: item.vote_average ? Number(item.vote_average.toFixed(1)) : null
  };
}

module.exports = {
  IMG_W500,
  IMG_W780,
  IMG_W185,
  IMG_ORIGINAL,
  tmdbFetch,
  isItemClean,
  formatMeta,
  extractBrCertification
};

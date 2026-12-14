const express = require('express');
const router = express.Router();
const { BLOCKED_PEOPLE_IDS, BLOCKED_COMPANY_IDS, BLOCKED_COMPANY_REGEX } = require('../config/filters');
const { IMG_W500, IMG_W185, IMG_ORIGINAL, tmdbFetch, isItemClean, formatMeta } = require('../services/tmdb');
const {
  formatarDataPtBr,
  calcularIdadePtBr,
  traduzirPaisPtBr,
  formatarNascimentoPtBr,
  formatarContagemTitulosPtBr,
  traduzirDepartamentoPtBr
} = require('../utils/ptBr');

// =========================================================================
// 1. PÁGINA DE PESSOA (ATOR / DIRETOR) — Filmografia 100% filtrada
// =========================================================================
router.get('/person/:id', async (req, res) => {
  const personId = Number(req.params.id.replace('tmdb-person:', ''));

  if (BLOCKED_PEOPLE_IDS.includes(personId)) {
    return res.status(403).json({ error: 'Pessoa bloqueada pelos filtros.' });
  }

  try {
    const person = await tmdbFetch(`/person/${personId}`, {
      language: 'pt-BR',
      append_to_response: 'combined_credits'
    });

    const rawCredits = [
      ...(person.combined_credits?.cast || []),
      ...(person.combined_credits?.crew || [])
    ];

    // Chave composta (movie:123 vs tv:123) evita colisão de IDs entre filme e série
    const uniqueMap = new Map();
    for (const item of rawCredits) {
      const mType = item.media_type === 'tv' ? 'tv' : 'movie';
      const key = `${mType}:${item.id}`;
      if (!uniqueMap.has(key)) {
        uniqueMap.set(key, { ...item, _mType: mType });
      }
    }

    const uniqueCredits = Array.from(uniqueMap.values())
      .sort((a, b) => (b.popularity || 0) - (a.popularity || 0))
      .slice(0, 40);

    const checkedCredits = await Promise.all(
      uniqueCredits.map(async (m) => (await isItemClean(m, m._mType)) ? m : null)
    );

    const filmography = checkedCredits.filter(Boolean).map(m =>
      formatMeta(m, m._mType === 'tv' ? 'series' : 'movie')
    );

    const years = filmography
      .map(f => parseInt(String(f.releaseInfo || '').slice(0, 4), 10))
      .filter(y => !Number.isNaN(y) && y > 1880);
    const sinceYear = years.length > 0 ? Math.min(...years) : null;

    return res.json({
      person: {
        id: person.id,
        name: person.name,
        photo: person.profile_path ? `${IMG_W500}${person.profile_path}` : null,
        biography: person.biography || 'Biografia indisponível em português.',
        birthday: formatarDataPtBr(person.birthday) || null,
        age: calcularIdadePtBr(person.birthday, person.deathday) || null,
        placeOfBirth: traduzirPaisPtBr(person.place_of_birth) || null,
        birthSummary: formatarNascimentoPtBr(person.birthday, person.deathday, person.place_of_birth) || null,
        creditsSummary: formatarContagemTitulosPtBr(filmography.length, sinceYear),
        knownFor: traduzirDepartamentoPtBr(person.known_for_department) || null,
        filmography
      }
    });
  } catch (e) {
    return res.status(500).json({ error: 'Erro ao carregar página da pessoa.' });
  }
});

// =========================================================================
// 2. PÁGINA DE DETALHES DE FILME OU SÉRIE (Enriquecida + 100% Filtrada)
// =========================================================================
router.get('/:type/:id', async (req, res) => {
  const { type, id } = req.params;
  const mediaType = type === 'movie' ? 'movie' : 'tv';

  try {
    let tmdbId = id.replace('tmdb:', '');

    if (id.startsWith('tt')) {
      const findData = await tmdbFetch(`/find/${id}`, {
        external_source: 'imdb_id',
        language: 'pt-BR'
      });
      const match = mediaType === 'movie' ? findData.movie_results?.[0] : findData.tv_results?.[0];
      if (match) tmdbId = match.id;
    }

    const item = await tmdbFetch(`/${mediaType}/${tmdbId}`, {
      language: 'pt-BR',
      include_image_language: 'pt,en,null',
      include_video_language: 'pt,en',
      append_to_response: 'credits,external_ids,recommendations,similar,videos,images'
    });

    // Verifica se o próprio título passa no filtro rigoroso
    const clean = await isItemClean(item, mediaType);
    if (!clean) {
      return res.status(403).json({ error: 'Conteúdo bloqueado pelos filtros de segurança.' });
    }

    const meta = formatMeta(item, type, id.startsWith('tt') ? id : null);
    meta.imdbId = item.external_ids?.imdb_id || (id.startsWith('tt') ? id : null);
    if (meta.imdbId) meta.id = meta.imdbId;

    meta.genres = (item.genres || []).map(g => g.name);
    meta.runtime = item.runtime
      ? `${item.runtime} min`
      : (item.episode_run_time?.[0] ? `${item.episode_run_time[0]} min` : null);
    meta.country = (item.production_countries || [])
      .map(c => traduzirPaisPtBr(c.iso_3166_1 || c.name))
      .filter(Boolean)
      .join(', ');
    meta.status = item.status || null;

    // Logo oficial corrigida (PT prioritário, fallback EN)
    const logos = item.images?.logos || [];
    const ptLogo = logos.find(l => l.iso_639_1 === 'pt' && l.iso_3166_1 === 'BR')
      || logos.find(l => l.iso_639_1 === 'pt' && l.iso_3166_1 !== 'PT')
      || logos.find(l => l.iso_639_1 === 'pt')
      || logos.find(l => l.iso_639_1 === 'en')
      || logos[0];
    meta.logo = ptLogo ? `https://image.tmdb.org/t/p/w500${ptLogo.file_path}` : null;

    // Trailers do YouTube
    const ytTrailers = (item.videos?.results || []).filter(
      v => v.site === 'YouTube' && (v.type === 'Trailer' || v.type === 'Teaser')
    );
    meta.trailers = ytTrailers.map(t => ({
      title: t.name,
      ytId: t.key,
      type: t.type
    }));

    // Elenco com fotos (filtrado)
    meta.cast = (item.credits?.cast || [])
      .filter(c => !BLOCKED_PEOPLE_IDS.includes(c.id))
      .slice(0, 18)
      .map(c => ({
        id: c.id,
        name: c.name,
        character: c.character || '',
        photo: c.profile_path ? `${IMG_W185}${c.profile_path}` : null
      }));

    // Diretores com fotos (filtrados)
    meta.directors = (item.credits?.crew || [])
      .filter(c => c.job === 'Director' && !BLOCKED_PEOPLE_IDS.includes(c.id))
      .map(d => ({
        id: d.id,
        name: d.name,
        photo: d.profile_path ? `${IMG_W185}${d.profile_path}` : null
      }));

    // Produtoras e Emissoras (filtradas)
    meta.studios = (item.production_companies || [])
      .filter(s => !BLOCKED_COMPANY_IDS.includes(s.id) && !BLOCKED_COMPANY_REGEX.test(s.name || ''))
      .map(s => ({
        id: s.id,
        name: s.name,
        logo: s.logo_path ? `${IMG_W185}${s.logo_path}` : null
      }));

    meta.networks = (item.networks || []).map(n => ({
      id: n.id,
      name: n.name,
      logo: n.logo_path ? `${IMG_W185}${n.logo_path}` : null
    }));

    // Recomendações e Similares (100% filtrados e com pôster/nota)
    const rawRecs = [
      ...(item.recommendations?.results || []),
      ...(item.similar?.results || [])
    ];
    const uniqueRecs = Array.from(new Map(rawRecs.map(r => [r.id, r])).values()).slice(0, 18);

    const checkedRecs = await Promise.all(
      uniqueRecs.map(async (rec) => (await isItemClean(rec, mediaType)) ? rec : null)
    );
    meta.recommendations = checkedRecs
      .filter(Boolean)
      .slice(0, 12)
      .map(rec => formatMeta(rec, type));

    // Coleção / Franquia (100% filtrada e ordenada por data)
    meta.collection = null;
    if (item.belongs_to_collection?.id) {
      try {
        const colData = await tmdbFetch(`/collection/${item.belongs_to_collection.id}`, {
          language: 'pt-BR'
        });

        const checkedParts = await Promise.all(
          (colData.parts || []).map(async (part) => (await isItemClean(part, 'movie')) ? part : null)
        );

        const cleanParts = checkedParts
          .filter(Boolean)
          .sort((a, b) => (a.release_date || '9999').localeCompare(b.release_date || '9999'))
          .map(part => formatMeta(part, 'movie'));

        if (cleanParts.length > 0) {
          meta.collection = {
            id: colData.id,
            name: colData.name,
            parts: cleanParts
          };
        }
      } catch (e) {}
    }

    // Temporadas e Episódios (Séries)
    if (mediaType === 'tv' && Array.isArray(item.seasons)) {
      const validSeasons = item.seasons.filter(s => s.season_number > 0);
      const seasonRequests = await Promise.all(
        validSeasons.map(async (s) => {
          try {
            const sData = await tmdbFetch(`/tv/${tmdbId}/season/${s.season_number}`, {
              language: 'pt-BR'
            });
            return { seasonInfo: s, episodes: sData.episodes || [] };
          } catch (e) {
            return { seasonInfo: s, episodes: [] };
          }
        })
      );

      const baseId = meta.imdbId || `tmdb:${tmdbId}`;
      meta.seasons = seasonRequests.map(({ seasonInfo, episodes }) => {
        const seasonPoster = seasonInfo.poster_path ? `${IMG_W500}${seasonInfo.poster_path}` : meta.poster;
        return {
          seasonNumber: seasonInfo.season_number,
          name: seasonInfo.name,
          poster: seasonPoster,
                  episodes: episodes.map(ep => ({
          id: `${baseId}:${ep.season_number}:${ep.episode_number}`,
          season: ep.season_number,
          episode: ep.episode_number,
          title: ep.name || `Episódio ${ep.episode_number}`,
          overview: ep.overview || '',
          runtime: ep.runtime ? `${ep.runtime} min` : null,
          thumbnail: ep.still_path ? `${IMG_W500}${ep.still_path}` : seasonPoster,
          airDate: ep.air_date || null
        }))
        };
      });
    }

    return res.json({ meta });
    } catch (error) {
    console.error('[Meta Error]:', error.message);
    return res.status(500).json({ error: error.message });
  }
});

module.exports = router;

const express = require('express');
const router = express.Router();
const {
  ALLOWED_COUNTRIES,
  MOVIE_GENRES,
  SERIES_GENRES
} = require('../config/filters');
const { tmdbFetch, isItemClean, formatMeta } = require('../services/tmdb');
const { traduzirPaisPtBr } = require('../utils/ptBr');

const DECADES = [
  '2020s', '2010s', '2000s', '1990s', '1980s', '1970s',
  '1960s', '1950s', '1940s', '1930s', '1920s', '1910s'
];

function buildAllowedCountriesPtBr() {
  const map = new Map();
  for (const code of ALLOWED_COUNTRIES) {
    const normalizedCode = code === 'UK' ? 'GB' : code;
    const name = traduzirPaisPtBr(normalizedCode);
    if (name && !map.has(name)) {
      map.set(name, { code: normalizedCode, name });
    }
  }
  return Array.from(map.values()).sort((a, b) =>
    a.name.localeCompare(b.name, 'pt-BR')
  );
}

router.get('/discover/filters', (req, res) => {
  const movieGenres = Object.keys(MOVIE_GENRES).sort((a, b) =>
    a.localeCompare(b, 'pt-BR')
  );
  const seriesGenres = Object.keys(SERIES_GENRES).sort((a, b) =>
    a.localeCompare(b, 'pt-BR')
  );
  const countries = buildAllowedCountriesPtBr();

  res.json({
    movieGenres,
    seriesGenres,
    decades: DECADES,
    countries
  });
});

router.get('/discover', async (req, res) => {
  const type = req.query.type === 'series' ? 'series' : 'movie';
  const mediaType = type === 'series' ? 'tv' : 'movie';
  const genreName = String(req.query.genre || '');
  const decade = String(req.query.decade || '');
  const country = String(req.query.country || '');
  const order = String(req.query.order || 'Lançamento');
  const page = Math.max(1, parseInt(req.query.page || '1', 10));

  try {
    const params = {
      language: 'pt-BR',
      include_adult: false,
      page
    };

    const genreMap = type === 'series' ? SERIES_GENRES : MOVIE_GENRES;
    if (genreName && genreMap[genreName]) {
      params.with_genres = genreMap[genreName];
    }

    if (country) {
      params.with_origin_country = country;
    }

    if (decade && /^\d{4}s$/.test(decade)) {
      const startYear = parseInt(decade.slice(0, 4), 10);
      const endYear = startYear + 9;
      if (mediaType === 'movie') {
        params['primary_release_date.gte'] = `${startYear}-01-01`;
        params['primary_release_date.lte'] = `${endYear}-12-31`;
      } else {
        params['first_air_date.gte'] = `${startYear}-01-01`;
        params['first_air_date.lte'] = `${endYear}-12-31`;
      }
    }

    if (order === 'Avaliação') {
      params.sort_by = 'vote_average.desc';
      params['vote_count.gte'] = 300;
    } else if (order === 'Popularidade') {
      params.sort_by = 'vote_count.desc';
      params['vote_count.gte'] = 100;
    } else {
      const today = new Date().toISOString().split('T')[0];
      if (mediaType === 'movie') {
        params.sort_by = 'primary_release_date.desc';
        if (!decade) params['primary_release_date.lte'] = today;
        params['vote_count.gte'] = 10;
      } else {
        params.sort_by = 'first_air_date.desc';
        if (!decade) params['first_air_date.lte'] = today;
        params['vote_count.gte'] = 10;
      }
    }

    const data = await tmdbFetch(`/discover/${mediaType}`, params);
    let results = data.results || [];

    if (order === 'Popularidade') {
      results = [...results].sort((a, b) => {
        const scoreA =
          Math.log10((a.vote_count || 0) + 1) * (a.vote_average || 0) * 120 +
          (a.popularity || 0);
        const scoreB =
          Math.log10((b.vote_count || 0) + 1) * (b.vote_average || 0) * 120 +
          (b.popularity || 0);
        return scoreB - scoreA;
      });
    }

    const checked = await Promise.all(
      results.map(async (item) =>
        (await isItemClean(item, mediaType)) ? formatMeta(item, type) : null
      )
    );

    res.json({
      metas: checked.filter(Boolean),
      page,
      totalPages: data.total_pages || 1
    });
  } catch {
    res.json({ metas: [], page, totalPages: 1 });
  }
});

module.exports = router;

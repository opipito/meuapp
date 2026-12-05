const express = require('express');
const router = express.Router();
const { MOVIE_GENRES, SERIES_GENRES } = require('../config/filters');
const { tmdbFetch, isItemClean, formatMeta } = require('../services/tmdb');

function getDateFormatted(daysOffset = 0) {
  const date = new Date();
  date.setDate(date.getDate() + daysOffset);
  return date.toISOString().split('T')[0];
}

// Endpoint de gêneros para a tela Descobrir do app Flutter
router.get('/genres', (req, res) => {
  res.json({
    movie: MOVIE_GENRES,
    series: SERIES_GENRES
  });
});

// Rota unificada de Pesquisa Limpa (Filmes + Séries ordenados por relevância/popularidade)
router.get('/search', async (req, res) => {
  const query = (req.query.q || '').trim();
  const page = Math.max(1, parseInt(req.query.page || '1', 10));

  if (!query) return res.json({ metas: [] });

  try {
    const [moviesData, seriesData] = await Promise.all([
      tmdbFetch('/search/movie', {
        language: 'pt-BR',
        include_adult: false,
        query,
        page
      }),
      tmdbFetch('/search/tv', {
        language: 'pt-BR',
        include_adult: false,
        query,
        page
      })
    ]);

    const rawMovies = (moviesData.results || []).map(m => ({ ...m, _type: 'movie' }));
    const rawSeries = (seriesData.results || []).map(s => ({ ...s, _type: 'series' }));

    // Intercala e ordena por popularidade decrescente antes de filtrar
    const combined = [...rawMovies, ...rawSeries]
      .sort((a, b) => (b.popularity || 0) - (a.popularity || 0))
      .slice(0, 24);

    const checked = await Promise.all(
      combined.map(async (item) => {
        const mediaType = item._type === 'movie' ? 'movie' : 'tv';
        return (await isItemClean(item, mediaType)) ? formatMeta(item, item._type) : null;
      })
    );

    res.json({ metas: checked.filter(Boolean) });
  } catch (err) {
    res.status(500).json({ error: 'Erro ao realizar busca filtrada', metas: [] });
  }
});

// Rota de Descobrir com filtros (ordenado sempre do maior/melhor/mais recente para o oposto)
router.get('/discover/:type', async (req, res) => {
  const type = req.params.type === 'series' ? 'series' : 'movie';
  const mediaType = type === 'movie' ? 'movie' : 'tv';
  const page = Math.max(1, parseInt(req.query.page || '1', 10));
  const genre = req.query.genre || '';
  const year = req.query.year || '';
  const sortBy = req.query.sort || 'popularity.desc';

  const ALLOWED_SORTS = [
    'popularity.desc',
    'vote_average.desc',
    'primary_release_date.desc',
    'first_air_date.desc'
  ];
  const safeSort = ALLOWED_SORTS.includes(sortBy) ? sortBy : 'popularity.desc';

  const genreMap = type === 'movie' ? MOVIE_GENRES : SERIES_GENRES;
  const genreId = genre && genreMap[genre] ? genreMap[genre] : genre;

  const params = {
    language: 'pt-BR',
    include_adult: false,
    sort_by: safeSort,
    with_genres: genreId || undefined,
    page
  };

  if (safeSort === 'vote_average.desc') {
    params['vote_count.gte'] = type === 'movie' ? 1000 : 500;
  }

  if (year) {
    if (type === 'movie') params.primary_release_year = year;
    else params.first_air_date_year = year;
  } else if (safeSort.includes('release_date') || safeSort.includes('air_date')) {
    const today = getDateFormatted(0);
    if (type === 'movie') {
      params['primary_release_date.lte'] = today;
      params['vote_count.gte'] = 15;
    } else {
      params['first_air_date.lte'] = today;
      params['vote_count.gte'] = 15;
    }
  }

  try {
    const data = await tmdbFetch(`/discover/${mediaType}`, params);
    const requireBr = type === 'movie' && safeSort === 'primary_release_date.desc';

    const checked = await Promise.all(
      (data.results || []).map(async (item) =>
        (await isItemClean(item, mediaType, requireBr)) ? formatMeta(item, type) : null
      )
    );

    res.json({ metas: checked.filter(Boolean) });
  } catch (err) {
    res.status(500).json({ error: 'Erro no Descobrir', metas: [] });
  }
});

// Catálogos iniciais (Fileiras da Home estilo Netflix)
router.get('/catalog/:type/:id', async (req, res) => {
  const { type, id } = req.params;
  const page = Math.max(1, parseInt(req.query.page || '1', 10));
  const genreName = req.query.genre || '';

  const today = getDateFormatted(0);
  const oneYearAgo = getDateFormatted(-365);
  const threeMonthsAgo = getDateFormatted(-90);

  const genreMap = type === 'movie' ? MOVIE_GENRES : SERIES_GENRES;
  const genreId = genreName && genreMap[genreName] ? genreMap[genreName] : undefined;

  try {
    if (id === 'tmdb_lancamentos_filmes') {
      const data = await tmdbFetch('/discover/movie', {
        language: 'pt-BR',
        include_adult: false,
        sort_by: 'primary_release_date.desc',
        'primary_release_date.gte': oneYearAgo,
        'primary_release_date.lte': today,
        'vote_count.gte': 15,
        with_genres: genreId,
        page
      });

      const checked = await Promise.all(
        (data.results || []).map(async (item) =>
          (await isItemClean(item, 'movie', true)) ? formatMeta(item, 'movie') : null
        )
      );
      return res.json({ metas: checked.filter(Boolean) });
    }

    if (id === 'tmdb_populares_filmes') {
      const data = await tmdbFetch('/discover/movie', {
        language: 'pt-BR',
        include_adult: false,
        sort_by: 'popularity.desc',
        'primary_release_date.gte': threeMonthsAgo,
        'primary_release_date.lte': today,
        with_genres: genreId,
        page
      });

      const checked = await Promise.all(
        (data.results || []).map(async (item) =>
          (await isItemClean(item, 'movie')) ? formatMeta(item, 'movie') : null
        )
      );
      return res.json({ metas: checked.filter(Boolean) });
    }

    if (id === 'tmdb_avaliacoes_filmes') {
      const withoutAnimation = genreId === 16 ? '99,10755' : '16,99,10755';
      const data = await tmdbFetch('/discover/movie', {
        language: 'pt-BR',
        include_adult: false,
        sort_by: 'vote_average.desc',
        without_genres: withoutAnimation,
        'vote_count.gte': 2500,
        with_genres: genreId,
        page
      });

      const checked = await Promise.all(
        (data.results || []).map(async (item) =>
          (await isItemClean(item, 'movie')) ? formatMeta(item, 'movie') : null
        )
      );
      return res.json({ metas: checked.filter(Boolean) });
    }

    if (id === 'tmdb_avaliacoes_series') {
      const withoutAnimation = genreId === 16 ? '99,10763,10764,10767' : '16,99,10763,10764,10767';
      const data = await tmdbFetch('/discover/tv', {
        language: 'pt-BR',
        include_adult: false,
        sort_by: 'vote_average.desc',
        without_genres: withoutAnimation,
        'vote_count.gte': 1500,
        with_genres: genreId,
        page
      });

      const checked = await Promise.all(
        (data.results || []).map(async (item) =>
          (await isItemClean(item, 'series')) ? formatMeta(item, 'series') : null
        )
      );
      return res.json({ metas: checked.filter(Boolean) });
    }

    return res.json({ metas: [] });
    } catch (error) {
    console.error('[Catalog Error]:', error.message);
    return res.status(500).json({ error: error.message, metas: [] });
  }
});

module.exports = router;

const express = require('express');
const router = express.Router();
const {
  BLOCKED_PEOPLE_IDS,
  BLOCKED_COMPANY_IDS,
  BLOCKED_COMPANY_REGEX
} = require('../config/filters');
const { IMG_W500, IMG_W185, tmdbFetch, isItemClean, formatMeta } = require('../services/tmdb');
const { CHANNELS } = require('../data/channels');

function norm(str) {
  return String(str || '')
    .toLowerCase()
    .normalize('NFD')
    .replace(/[\u0300-\u036f]/g, '')
    .trim();
}

function scoreCatalogItem(item, queryNorm, mediaType) {
  const title = norm(item.title || item.name);
  const orig = norm(item.original_title || item.original_name);

  let exactBonus = 0;
  if (title === queryNorm || orig === queryNorm) exactBonus = 100000;
  else if (title.startsWith(queryNorm) || orig.startsWith(queryNorm)) exactBonus = 20000;

  const typeBonus = mediaType === 'movie' ? 5000 : 0;
  const votes = Number(item.vote_count || 0);
  const avg = Number(item.vote_average || 0);
  const pop = Number(item.popularity || 0);

  // Clássicos consagrados (muitos votos + boa nota) ficam à frente de itens obscuros
  const classicScore = Math.log10(votes + 1) * avg * 120 + pop * 2;
  return exactBonus + typeBonus + classicScore;
}

// 1. AUTOCOMPLETAR (Sugestões rápidas enquanto digita)
router.get('/search/suggest', async (req, res) => {
  const q = String(req.query.q || '').trim();
  if (q.length < 2) return res.json({ suggestions: [] });

  try {
    const data = await tmdbFetch('/search/multi', {
      language: 'pt-BR',
      include_adult: false,
      query: q,
      page: 1
    });

    const seen = new Set();
    const suggestions = [];
    for (const item of data.results || []) {
      const label = item.title || item.name;
      if (!label) continue;
      if (item.media_type === 'person' && BLOCKED_PEOPLE_IDS.includes(item.id)) continue;
      const key = norm(label);
      if (seen.has(key)) continue;
      seen.add(key);
      suggestions.push({
        text: label,
        type: item.media_type || 'movie'
      });
      if (suggestions.length >= 8) break;
    }

    // Adiciona canais de TV locais que combinem
    const qNorm = norm(q);
    for (const ch of CHANNELS) {
      if (norm(ch.name).includes(qNorm) && !seen.has(norm(ch.name))) {
        seen.add(norm(ch.name));
        suggestions.push({ text: ch.name, type: 'tv' });
        if (suggestions.length >= 10) break;
      }
    }

    res.json({ suggestions });
  } catch {
    res.json({ suggestions: [] });
  }
});

// 2. BUSCA NO YOUTUBE (Vídeos 16:9 ou Canais quando filter=Canais)
router.get('/search/youtube', async (req, res) => {
  const q = String(req.query.q || '').trim();
  const filter = String(req.query.filter || 'Todos');
  const page = Math.max(1, parseInt(req.query.page || '1', 10));
  if (!q) return res.json({ items: [] });

  try {
        const sp = filter === 'Canais' ? '&sp=EgIQAg%253D%253D' : '';
    const qPage = page > 1 ? `${q} ${page}` : q;
    const url = `https://www.youtube.com/results?search_query=${encodeURIComponent(qPage)}${sp}`;
    const response = await fetch(url, {
      headers: {
        'User-Agent':
          'Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/124.0.0.0 Safari/537.36',
        'Accept-Language': 'pt-BR,pt;q=0.9'
      },
      signal: AbortSignal.timeout(7000)
    });

    const html = await response.text();
    const match = html.match(/var ytInitialData = (\{.*?\});<\/script>/);
    if (!match) return res.json({ items: [] });

    const ytData = JSON.parse(match[1]);
    const contents =
      ytData?.contents?.twoColumnSearchResultsRenderer?.primaryContents
        ?.sectionListRenderer?.contents?.[0]?.itemSectionRenderer?.contents || [];

        const items = [];
    for (const entry of contents) {
      if (entry.channelRenderer && (filter === 'Todos' || filter === 'Canais')) {
        const ch = entry.channelRenderer;
        const thumb = ch.thumbnail?.thumbnails?.at(-1)?.url || '';
        items.push({
          kind: 'channel',
          id: ch.channelId,
          title: ch.title?.simpleText || '',
          thumbnail: thumb.startsWith('//') ? `https:${thumb}` : thumb
        });
      } else if (filter !== 'Canais' && entry.videoRenderer) {
        const v = entry.videoRenderer;
        const thumb = v.thumbnail?.thumbnails?.at(-1)?.url || '';
        items.push({
          kind: 'video',
          id: v.videoId,
          title: v.title?.runs?.map((r) => r.text).join('') || '',
          thumbnail: thumb.startsWith('//') ? `https:${thumb}` : thumb
        });
      }
    }
  
      res.json({ items });
  } catch {
    res.json({ items: [] });
  }
});

// 3. BUSCA UNIFICADA DO CATÁLOGO (Filmes, Séries, Canais, Atores, Produtoras)
router.get('/search', async (req, res) => {
  const q = String(req.query.q || '').trim();
  const filter = String(req.query.filter || 'Todos');
  const page = Math.max(1, parseInt(req.query.page || '1', 10));
  if (!q) return res.json({ results: [] });

  const qNorm = norm(q);
  const results = [];

  try {
    // Canais de TV locais
    if (filter === 'Todos' || filter === 'Canais') {
      const chMatches = CHANNELS.filter((c) => norm(c.name).includes(qNorm));
      for (const ch of chMatches) {
        results.push({
          kind: 'channel',
          id: ch.id,
          type: 'tv',
          name: ch.name,
          poster: ch.poster,
          streams: ch.streams
        });
      }
    }

    // Filmes e Séries (filtrados + ordenação inteligente)
    if (filter === 'Todos' || filter === 'Filmes' || filter === 'Séries') {
      const tasks = [];
      if (filter === 'Todos' || filter === 'Filmes') {
        tasks.push(
          tmdbFetch('/search/movie', {
            language: 'pt-BR',
            include_adult: false,
            query: q,
            page
          }).then((d) => ({ mediaType: 'movie', list: d.results || [] }))
        );
      }
      if (filter === 'Todos' || filter === 'Séries') {
        tasks.push(
          tmdbFetch('/search/tv', {
            language: 'pt-BR',
            include_adult: false,
            query: q,
            page
          }).then((d) => ({ mediaType: 'tv', list: d.results || [] }))
        );
      }

      const groups = await Promise.all(tasks);
      const candidates = [];
      for (const g of groups) {
        for (const item of g.list) {
          candidates.push({ item, mediaType: g.mediaType });
        }
      }

      candidates.sort(
        (a, b) =>
          scoreCatalogItem(b.item, qNorm, b.mediaType) -
          scoreCatalogItem(a.item, qNorm, a.mediaType)
      );

      const checked = await Promise.all(
        candidates.slice(0, 24).map(async ({ item, mediaType }) => {
          const clean = await isItemClean(item, mediaType);
          if (!clean) return null;
          return {
            kind: 'media',
            ...formatMeta(item, mediaType === 'tv' ? 'series' : 'movie')
          };
        })
      );
      results.push(...checked.filter(Boolean));
    }

    // Atores (somente se filtro = Atores ou correspondência direta na busca)
    if (filter === 'Todos' || filter === 'Atores') {
      const pData = await tmdbFetch('/search/person', {
        language: 'pt-BR',
        include_adult: false,
        query: q,
        page
      });
      for (const p of pData.results || []) {
        if (BLOCKED_PEOPLE_IDS.includes(p.id)) continue;
        const pNorm = norm(p.name);
        if (filter === 'Todos' && !pNorm.includes(qNorm) && !qNorm.includes(pNorm)) {
          continue;
        }
        results.push({
          kind: 'person',
          id: String(p.id),
          name: p.name,
          poster: p.profile_path ? `${IMG_W185}${p.profile_path}` : null
        });
        if (results.length >= 40) break;
      }
    }

    // Produtoras (somente se filtro = Produtoras ou correspondência direta)
    if (filter === 'Todos' || filter === 'Produtoras') {
      const cData = await tmdbFetch('/search/company', {
        query: q,
        page
      });
      for (const c of cData.results || []) {
        if (BLOCKED_COMPANY_IDS.includes(c.id)) continue;
        if (BLOCKED_COMPANY_REGEX.test(c.name || '')) continue;
        const cNorm = norm(c.name);
        if (filter === 'Todos' && !cNorm.includes(qNorm) && !qNorm.includes(cNorm)) {
          continue;
        }
        results.push({
          kind: 'company',
          id: String(c.id),
          name: c.name,
          poster: c.logo_path ? `${IMG_W500}${c.logo_path}` : null
        });
      }
    }

    res.json({ results });
  } catch {
    res.json({ results: [] });
  }
});

router.get('/search/youtube/initial', async (_req, res) => {
  try {
    const base = 'https://www.' + 'youtube.com';
    const chRes = await fetch(base + '/@looke', {
      headers: { 'User-Agent': 'Mozilla/5.0', 'Cookie': 'SOCS=CAI' },
      signal: AbortSignal.timeout(6000)
    });
    const chHtml = await chRes.text();
    const idMatch = chHtml.match(/"channelId":"(UC[a-zA-Z0-9_-]{22})"/);
    if (!idMatch) return res.json({ items: [] });

    const rssRes = await fetch(base + '/feeds/videos.xml?channel_id=' + idMatch[1], {
      signal: AbortSignal.timeout(6000)
    });
    const xml = await rssRes.text();
        const allEntries = [...xml.matchAll(/<entry>([\s\S]*?)<\/entry>/g)];
    const entries = allEntries
      .filter((m) => m[1].includes('/watch?v='))
      .slice(0, 5);
    const items = entries.map((m) => {
      const block = m[1];
      const id = block.match(/<yt:videoId>(.*?)<\/yt:videoId>/)?.[1] || '';
      const title = block.match(/<title>(.*?)<\/title>/)?.[1] || '';
      const mediaThumb = block.match(/<media:thumbnail url="([^"]+)"/)?.[1];
      return {
        kind: 'video',
        id,
        title: title.replace(/&amp;/g, '&').replace(/&quot;/g, '"'),
        thumbnail: mediaThumb || ('https://i.' + 'https://ytimg.com' + id + '/hqdefault.jpg')
      };
    });
    res.json({ items });
  } catch {
    res.json({ items: [] });
  }
});

module.exports = router;

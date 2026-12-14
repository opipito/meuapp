const express = require('express');
const pluto = require('../services/pluto');
const torbox = require('../services/torbox');
const { buscarStreamsAgregados } = require('../services/aio_aggregator');
const { formatAndSortStreams } = require('../utils/stream_formatter');

const router = express.Router();
const cacheStreams = new Map();
const CACHE_TTL_MS = 15 * 60 * 1000;

async function getPlutoList(baseUrl, type, imdbId, temp, ep) {
  try {
    const vod = await pluto.buscarVodPluto(type, imdbId, temp, ep);
    if (!vod || !vod.plutoId) return [];
    const info = await pluto.inspecionarStreamPluto(vod.plutoId);
    return [{
      source: 'pluto',
      addonName: 'Pluto TV',
      name: `Pluto TV • ${info.labelRes}`,
      title: vod.nome,
      audios: info.audios,
      legendas: info.legendas,
      duracaoMs: vod.duracaoMs,
      isOfficial: true,
      cached: true,
      url: `${baseUrl}/pluto/vod/${vod.plutoId}.m3u8`,
    }];
  } catch {
    return [];
  }
}
async function preResolverPrimeiraFonte(streams, season, episode, apiKey) {
  if (!streams.length || !apiKey) return streams;
  const primeira = streams[0];
  if (primeira.url || !primeira.needsResolve) return streams;

  const res = await torbox.resolveTorrentStream({
    hash: primeira.infoHash,
    magnet: primeira.magnet,
    season,
    episode,
    apiKey,
  });

  if (res.status === 'ready' && res.url) {
    streams[0] = {
      ...primeira,
      url: res.url,
      cached: true,
      needsResolve: false,
    };
  }
  return streams;
}

router.post('/resolve', async (req, res) => {
  const apiKey = process.env.TORBOX_API_KEY || '';
  const { hash, magnet, season, episode } = req.body || {};
  const result = await torbox.resolveTorrentStream({
    hash,
    magnet,
    season,
    episode,
    apiKey,
  });
  res.json(result);
});
router.get('/:type/:id', async (req, res) => {
  const { type, id } = req.params;
  if (type !== 'movie' && type !== 'series') return res.json({ streams: [] });
  const [imdbId, season, episode] = id.split(':');
  if (!imdbId || !imdbId.startsWith('tt')) return res.json({ streams: [] });

  const origLang = String(req.query.origLang || 'en').toLowerCase();
  const cacheKey = `${type}:${id}:${origLang}`;
  const hit = cacheStreams.get(cacheKey);
  if (hit && Date.now() - hit.ts < CACHE_TTL_MS) {
    return res.json({ streams: hit.streams });
  }
  const baseUrl = `${req.protocol}://${req.get('host')}`;
  const apiKey = process.env.TORBOX_API_KEY || '';
  const [plutoList, aggList] = await Promise.all([
    getPlutoList(baseUrl, type, imdbId, season, episode),
    buscarStreamsAgregados({ type, id, season, episode, apiKey }),
  ]);

  const ordenados = formatAndSortStreams([...plutoList, ...aggList], origLang);
  const prontos = await preResolverPrimeiraFonte(ordenados, season, episode, apiKey);
  if (prontos.length) cacheStreams.set(cacheKey, { ts: Date.now(), streams: prontos });
  res.json({ streams: prontos });
});

module.exports = router;

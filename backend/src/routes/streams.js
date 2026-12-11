// Parte 1/3 - backend/src/routes/streams.js
const express = require('express');
const pluto = require('../services/pluto');

const router = express.Router();

async function buscarPlutoStreams(baseUrl, type, imdbId, temp, ep) {
  try {
    const vod = await pluto.buscarVodPluto(type, imdbId, temp, ep);
    if (!vod || !vod.plutoId) return [];
    const info = await pluto.inspecionarStreamPluto(vod.plutoId);
    return [{
      source: 'pluto',
      name: `Pluto TV • ${info.labelRes}`,
      title: vod.nome,
      audios: info.audios,
      legendas: info.legendas,
      duracaoMs: vod.duracaoMs,
      url: `${baseUrl}/pluto/vod/${vod.plutoId}.m3u8`,
    }];
  } catch {
    return [];
  }
}
// Parte 2/3 - backend/src/routes/streams.js
async function buscarStreamsAddon(addonUrl, type, id) {
  if (!addonUrl) return [];
  const limpa = addonUrl
    .trim()
    .replace(/\/manifest\.json$/i, '')
    .replace(/\/+$/, '');
  const endpoint = `${limpa}/stream/${type}/${encodeURIComponent(id)}.json`;
  const controller = new AbortController();
  const timer = setTimeout(() => controller.abort(), 15000);
  try {
    const resp = await fetch(endpoint, { signal: controller.signal });
    if (!resp.ok) return [];
    const data = await resp.json();
    const lista = Array.isArray(data.streams) ? data.streams : [];
    return lista
      .filter((s) => s && typeof s.url === 'string' && s.url.startsWith('http'))
      .map((s) => ({
        source: 'addon',
        name: s.name || 'AIOStreams',
        title: s.title || s.description || 'Stream',
        url: s.url,
        headers: s.behaviorHints?.proxyHeaders?.request || null,
      }));
  } catch {
    return [];
  } finally {
    clearTimeout(timer);
  }
}
// Parte 3/3 - backend/src/routes/streams.js
router.get('/:type/:id', async (req, res) => {
  const { type, id } = req.params;
  if (type !== 'movie' && type !== 'series') {
    return res.json({ streams: [] });
  }
  const partes = id.split(':');
  const imdbId = partes[0];
  if (!imdbId || !imdbId.startsWith('tt')) {
    return res.json({ streams: [] });
  }
  const baseUrl = `${req.protocol}://${req.get('host')}`;
  const addonUrl = req.query.addonUrl || process.env.AIOSTREAMS_URL || '';
  const [plutoStreams, addonStreams] = await Promise.all([
    buscarPlutoStreams(baseUrl, type, imdbId, partes[1], partes[2]),
    buscarStreamsAddon(addonUrl, type, id),
  ]);
  res.json({ streams: [...plutoStreams, ...addonStreams] });
});

module.exports = router;


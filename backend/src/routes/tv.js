const express = require('express');
const { TV_CATALOGS, CHANNELS } = require('../data/channels');
const { obterEpgPluto } = require('../services/pluto');

const router = express.Router();

function extrairPlutoId(streams = []) {
  for (const s of streams) {
    const match = String(s.url || '').match(/\/pluto\/([a-f0-9]{24})\.m3u8/i);
    if (match) return match[1];
  }
  return null;
}

router.get('/catalogs', (req, res) => {
  res.json({ catalogs: TV_CATALOGS });
});

router.get('/channels', async (req, res) => {
  const { catalog, genre } = req.query;
  const baseUrl = `${req.protocol}://${req.get('host')}`;

  let filtrados = CHANNELS;
  if (catalog) {
    filtrados = filtrados.filter((c) => c.catalog === catalog);
  }
  if (genre) {
    filtrados = filtrados.filter((c) => Array.isArray(c.genres) && c.genres.includes(genre));
  }

  const epg = await obterEpgPluto();

  const channels = filtrados.map((c) => {
    const plutoId = extrairPlutoId(c.streams);
    const streams = (c.streams || []).map((s) => ({
      name: s.name || 'ASSISTA À TRANSMISSÃO',
      title: s.title || 'AO VIVO',
      url: s.url.startsWith('/pluto/') ? `${baseUrl}${s.url}` : s.url
    }));

    return {
      ...c,
      streams,
      epg: plutoId && epg[plutoId] ? epg[plutoId] : null
    };
  });

  res.json({ channels });
});

router.get('/epg', async (req, res) => {
  const epg = await obterEpgPluto();
  res.json({ epg });
});

module.exports = router;

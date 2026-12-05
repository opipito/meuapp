const express = require('express');
const { buscarVodPluto, inspecionarStreamPluto } = require('../services/pluto');

const router = express.Router();

router.get('/:type/:id', async (req, res) => {
  const { type, id } = req.params;
  if (type !== 'movie' && type !== 'series') {
    return res.json({ streams: [] });
  }

  const partes = id.split(':');
  const imdbId = partes[0];
  const temporada = partes[1];
  const episodio = partes[2];

  if (!imdbId || !imdbId.startsWith('tt')) {
    return res.json({ streams: [] });
  }

  const baseUrl = `${req.protocol}://${req.get('host')}`;
  const streams = [];

  try {
    const plutoVod = await buscarVodPluto(type, imdbId, temporada, episodio);
    if (plutoVod && plutoVod.plutoId) {
      const detalhes = await inspecionarStreamPluto(plutoVod.plutoId);
      streams.push({
        source: 'pluto',
        name: `Pluto TV • ${detalhes.labelRes}`,
        title: plutoVod.nome,
        audios: detalhes.audios,
        legendas: detalhes.legendas,
        duracaoMs: plutoVod.duracaoMs,
        url: `${baseUrl}/pluto/vod/${plutoVod.plutoId}.m3u8`
      });
    }
  } catch {
    // Mantém resposta limpa mesmo se a Pluto falhar
  }

  res.json({ streams });
});

module.exports = router;

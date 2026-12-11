const normalizarBaseUrl = (rawUrl) => {
  if (!rawUrl || typeof rawUrl !== 'string') return '';
  return rawUrl
    .trim()
    .replace(/\/manifest\.json\/?$/i, '')
    .replace(/\/+$/, '');
};

async function buscarStreamsAddon(addonUrl, type, id) {
  const base = normalizarBaseUrl(addonUrl);
  if (!base) return [];

  const controller = new AbortController();
  const timer = setTimeout(() => controller.abort(), 8500);
  try {
    const endpoint = `${base}/stream/${type}/${id}.json`;
    const resp = await fetch(endpoint, { signal: controller.signal });
    if (!resp.ok) return [];

    const data = await resp.json();
    const lista = Array.isArray(data?.streams) ? data.streams : [];

    return lista
      .filter((s) => typeof s?.url === 'string' && /^https?:\/\//i.test(s.url))
      .map((s) => ({
        source: 'aiostreams',
        name: (s.name || 'AIOStreams • TorBox').trim(),
        title: (s.description || s.title || 'Stream disponível').trim(),
        url: s.url,
        headers: s.behaviorHints?.proxyHeaders?.request || null,
      }));
  } catch {
    return [];
  } finally {
    clearTimeout(timer);
  }
}

module.exports = { buscarStreamsAddon };

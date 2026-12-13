const torbox = require('./torbox');

function parseAddonConfigs() {
  const raw = process.env.ADDON_URLS || '';
  if (!raw.trim()) return [];
  try {
    const parsed = JSON.parse(raw);
    if (Array.isArray(parsed)) {
      return parsed
        .map((item) => (typeof item === 'string' ? { url: item } : item))
        .filter((item) => item && item.url && item.enabled !== false);
    }
  } catch {
    return raw
      .split(/[\n,;]+/)
      .map((u) => u.trim())
      .filter(Boolean)
      .map((url) => ({ url }));
  }
  return [];
}

function cleanBaseUrl(rawUrl) {
  return String(rawUrl || '')
    .trim()
    .replace(/\/manifest\.json\/?$/i, '')
    .replace(/\/+$/, '');
}

function inferAddonName(baseUrl, customName) {
  if (customName) return customName;
  try {
    const host = new URL(baseUrl).hostname.replace(/^www\./, '');
    return host.split('.')[0];
  } catch {
    return 'Addon';
  }
}

function extractSeeds(text) {
  const m = String(text || '').match(/(?:👤|👥|seeds?:?|seeders?:?)\s*(\d+)/i);
  return m ? parseInt(m[1], 10) : 0;
}

function extractHash(stream) {
  if (stream.infoHash) return String(stream.infoHash).toLowerCase();
  const url = String(stream.url || '');
  const m = url.match(/btih:([a-f0-9]{32,40})/i) || url.match(/\b([a-f0-9]{40})\b/i);
  return m ? m[1].toLowerCase() : '';
}

function buildMagnet(stream, hash) {
  if (typeof stream.url === 'string' && stream.url.startsWith('magnet:')) {
    return stream.url;
  }
  if (!hash) return '';
  const trackers = Array.isArray(stream.sources)
    ? stream.sources
        .filter((s) => typeof s === 'string' && s.startsWith('tracker:'))
        .map((s) => `&tr=${encodeURIComponent(s.slice(8))}`)
        .join('')
    : '';
  return `magnet:?xt=urn:btih:${hash}${trackers}`;
}

async function fetchOneAddon(cfg, type, id) {
  const base = cleanBaseUrl(cfg.url);
  if (!base) return [];
  const addonName = inferAddonName(base, cfg.name);
  const controller = new AbortController();
  const timer = setTimeout(() => controller.abort(), 4500);
  try {
    const resp = await fetch(`${base}/stream/${type}/${encodeURIComponent(id)}.json`, {
      signal: controller.signal,
    });
    if (!resp.ok) return [];
    const data = await resp.json();
    const list = Array.isArray(data?.streams) ? data.streams : [];
    return list.map((s) => ({ raw: s, addonName }));
  } catch {
    return [];
  } finally {
    clearTimeout(timer);
  }
}

async function buscarStreamsAgregados({ type, id, season, episode, apiKey }) {
  const configs = parseAddonConfigs();
  const [addonSettled, libraryList] = await Promise.all([
    Promise.allSettled(configs.map((c) => fetchOneAddon(c, type, id))),
    torbox.getUserLibrary(apiKey),
  ]);

  const byHash = new Map();
  const httpStreams = [];

  for (const lib of libraryList) {
    if (!lib.hash) continue;
    byHash.set(lib.hash, {
      source: 'torbox_library',
      addonName: 'Library',
      name: lib.name,
      title: lib.name,
      infoHash: lib.hash,
      seeds: 9999,
      cached: true,
    });
  }

  for (const res of addonSettled) {
    if (res.status !== 'fulfilled') continue;
    for (const { raw, addonName } of res.value) {
      if (!raw) continue;
      const text = `${raw.name || ''} ${raw.title || ''} ${raw.description || ''}`;
      const hash = extractHash(raw);
      const isDirectHttp = !hash && typeof raw.url === 'string' && /^https?:\/\//i.test(raw.url);

      if (isDirectHttp) {
        httpStreams.push({
          source: 'addon_http',
          addonName,
          name: raw.name || addonName,
          title: raw.title || raw.description || addonName,
          url: raw.url,
          headers: raw.behaviorHints?.proxyHeaders?.request || null,
          isDirectHttp: true,
        });
        continue;
      }

      if (!hash) continue;
      const seeds = extractSeeds(text);
      const prev = byHash.get(hash);
      if (!prev || seeds > (prev.seeds || 0)) {
        byHash.set(hash, {
          source: 'torbox_torrent',
          addonName,
          name: raw.name || addonName,
          title: raw.title || raw.description || '',
          infoHash: hash,
          magnet: buildMagnet(raw, hash),
          seeds,
          season,
          episode,
        });
      }
    }
  }

  const hashes = [...byHash.keys()];
  const cachedSet = await torbox.checkCachedHashes(hashes, apiKey);

  const torrentStreams = [];
  for (const [hash, item] of byHash.entries()) {
    const isCached = Boolean(item.cached || cachedSet.has(hash));
    torrentStreams.push({
      ...item,
      cached: isCached,
      needsResolve: true,
    });
  }

  return [...httpStreams, ...torrentStreams];
}

module.exports = { buscarStreamsAgregados };


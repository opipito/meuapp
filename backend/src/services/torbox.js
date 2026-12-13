const TB_BASE = 'https://api.' + 'torbox.app/v1/api';

async function tbFetch(path, apiKey, opts = {}, timeoutMs = 4500) {
  if (!apiKey) return null;
  const controller = new AbortController();
  const timer = setTimeout(() => controller.abort(), timeoutMs);
  try {
    const resp = await fetch(`${TB_BASE}${path}`, {
      ...opts,
      headers: {
        Authorization: `Bearer ${apiKey}`,
        ...(opts.headers || {}),
      },
      signal: controller.signal,
    });
    if (!resp.ok) return null;
    return await resp.json();
  } catch {
    return null;
  } finally {
    clearTimeout(timer);
  }
}

async function checkCachedHashes(hashes, apiKey) {
  const clean = [...new Set(hashes.map((h) => String(h || '').toLowerCase()).filter(Boolean))];
  if (!clean.length || !apiKey) return new Set();
  const query = clean.join(',');
  const data = await tbFetch(`/torrents/checkcached?hash=${query}&format=list`, apiKey);
  const cached = new Set();
  const list = Array.isArray(data?.data) ? data.data : [];
  for (const item of list) {
    const h = (item?.hash || item?.info_hash || '').toLowerCase();
    if (h) cached.add(h);
  }
  return cached;
}

async function getUserLibrary(apiKey) {
  if (!apiKey) return [];
  const data = await tbFetch('/torrents/mylist?bypass_cache=false', apiKey, {}, 4000);
  const list = Array.isArray(data?.data) ? data.data : [];
  return list
    .filter((t) => t && t.cached && Array.isArray(t.files) && t.files.length > 0)
    .map((t) => ({
      torrentId: t.id,
      hash: (t.hash || '').toLowerCase(),
      name: t.name || 'TorBox Library',
      files: t.files,
    }));
}

function pickBestVideoFile(files, season, episode) {
  const vids = (files || []).filter((f) => /\.(mkv|mp4|avi|webm|mov)$/i.test(f.name || ''));
  const pool = vids.length ? vids : (files || []);
  if (!pool.length) return null;

  if (season && episode) {
    const s = String(season).padStart(2, '0');
    const e = String(episode).padStart(2, '0');
    const re = new RegExp(`(s0?${Number(season)}e0?${Number(episode)}\\b|${s}x${e}|\\b${Number(season)}x${e}\\b)`, 'i');
    const match = pool.find((f) => re.test(f.name || ''));
    if (match) return match;
  }
  return pool.sort((a, b) => (b.size || 0) - (a.size || 0))[0];
}

async function getDirectDownloadUrl(torrentId, fileId, apiKey) {
  const q = `token=${encodeURIComponent(apiKey)}&torrent_id=${torrentId}&file_id=${fileId}&zip_link=false`;
  const data = await tbFetch(`/torrents/requestdl?${q}`, apiKey, {}, 5000);
  return typeof data?.data === 'string' && data.data.startsWith('http') ? data.data : null;
}

async function resolveTorrentStream({ hash, magnet, season, episode, apiKey }) {
  if (!apiKey) return { status: 'error', message: 'TORBOX_API_KEY ausente' };

  const cleanHash = String(hash || '').toLowerCase();
  const mag = magnet || (cleanHash ? `magnet:?xt=urn:btih:${cleanHash}` : '');
  if (!mag) return { status: 'error', message: 'Magnet/Hash inválido' };

  const form = new URLSearchParams();
  form.set('magnet', mag);
  form.set('seed', '1');
  form.set('allow_zip', 'false');

  const created = await tbFetch('/torrents/createtorrent', apiKey, {
    method: 'POST',
    headers: { 'Content-Type': 'application/x-www-form-urlencoded' },
    body: form.toString(),
  }, 6000);

  const torrentId = created?.data?.torrent_id;
  if (!torrentId) return { status: 'error', message: 'Falha ao enviar ao TorBox' };

  const info = await tbFetch(`/torrents/mylist?id=${torrentId}&bypass_cache=true`, apiKey, {}, 5000);
  const item = Array.isArray(info?.data) ? info.data[0] : info?.data;

  if (!item || !item.cached || !Array.isArray(item.files) || !item.files.length) {
    return {
      status: 'downloading',
      torrentId,
      progress: item?.progress || 0,
      message: 'Torrent adicionado ao TorBox. Aguardando cache.',
    };
  }

  const file = pickBestVideoFile(item.files, season, episode);
  if (!file) return { status: 'error', message: 'Arquivo de vídeo não encontrado' };

  const url = await getDirectDownloadUrl(torrentId, file.id, apiKey);
  if (!url) return { status: 'error', message: 'Não foi possível gerar link direto' };

  return { status: 'ready', url, fileName: file.name || '' };
}

module.exports = {
  checkCachedHashes,
  getUserLibrary,
  pickBestVideoFile,
  getDirectDownloadUrl,
  resolveTorrentStream,
};


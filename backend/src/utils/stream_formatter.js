const RES_RANK = {
  '2160p': 6, '1440p': 5, '1080p': 4, '720p': 3,
  '576p': 2, '480p': 2, '360p': 1, '240p': 1, '144p': 1,
};

const QUAL_LIST = [
  ['Bluray REMUX', /\b(blu-?ray\s*remux|bdremux)\b/i, 12],
  ['Bluray', /\b(blu-?ray|bdrip|brrip)\b/i, 11],
  ['WEB-DL', /\bweb-?dl\b/i, 10],
  ['WEBRip', /\bweb-?rip\b/i, 9],
  ['HDRip', /\bhd-?rip\b/i, 8],
  ['HDTV', /\bhdtv\b/i, 7],
  ['DVD REMUX', /\bdvd\s*remux\b/i, 6],
  ['DVDRip', /\bdvd-?rip\b/i, 5],
  ['SCR', /\b(dvd)?scr(eener)?\b/i, 4],
  ['TC', /\b(tc|telecine)\b/i, 3],
  ['TS', /\b(ts|telesync|hdts)\b/i, 2],
  ['CAM', /\b(cam|camrip|hdcam)\b/i, 1],
];

const LANG_PATTERNS = [
  ['pt', /\b(pt-?br|portugu[eê]s|dublado|dual\s*[aá]udio|nacional)\b|🇧🇷|🇵🇹/i],
  ['it', /\b(ita|italian[oa]?)\b|🇮🇹/i],
  ['es', /\b(esp|espa[nñ]ol|latino|castellano)\b|🇪🇸|🇲🇽/i],
  ['en', /\b(eng|english|ingl[eê]s)\b|🇺🇸|🇬🇧/i],
  ['fr', /\b(fre|fra|french|franc[eê]s)\b|🇫🇷/i],
];

function detectResolution(text) {
  if (/\b(2160p|4k|uhd)\b/i.test(text)) return '2160p';
  if (/\b(1440p|2k|qhd)\b/i.test(text)) return '1440p';
  if (/\b(1080p|fhd|full\s*hd)\b/i.test(text)) return '1080p';
  if (/\b(720p|hd)\b/i.test(text)) return '720p';
  if (/\b576p\b/i.test(text)) return '576p';
  if (/\b(480p|sd)\b/i.test(text)) return '480p';
  if (/\b360p\b/i.test(text)) return '360p';
  return 'unknown';
}
function detectQuality(text) {
  for (const [label, regex, rank] of QUAL_LIST) {
    if (regex.test(text)) return { quality: label, rank };
  }
  return { quality: '', rank: 0 };
}

function detectLanguages(text, origLang) {
  const found = new Set();
  for (const [code, regex] of LANG_PATTERNS) {
    if (regex.test(text)) found.add(code);
  }
  if (/\bdual\b/i.test(text)) {
    found.add('pt');
    if (origLang) found.add(origLang);
  }
  return found;
}

function filterOrderedLangs(langSet, origLang) {
  const baseOrder = ['pt', origLang, 'it', 'es', 'en', 'fr'].filter(Boolean);
  const uniqueOrder = [...new Set(baseOrder)];
  return uniqueOrder.filter((code) => langSet.has(code));
}

function detectTags(text) {
  const visual = [];
  if (/\bdolby\s*vision|\bdv\b/i.test(text)) visual.push('DV');
  if (/\bhdr10\+/i.test(text)) visual.push('HDR10+');
  else if (/\bhdr\b/i.test(text)) visual.push('HDR');
  if (/\b(hevc|x265|h\.?265)\b/i.test(text)) visual.push('HEVC');

  const audio = [];
  if (/\batmos\b/i.test(text)) audio.push('Atmos');
  if (/\bdts-?hd|\btruehd\b/i.test(text)) audio.push('Lossless');
  else if (/\beac3|ddp|dd\+/i.test(text)) audio.push('EAC3');
  else if (/\bac3|dd5\.1\b/i.test(text)) audio.push('AC3');
  if (/\b7\.1\b/.test(text)) audio.push('7.1');
  else if (/\b5\.1\b/.test(text)) audio.push('5.1');
  return { visual, audio };
}
function formatBytes(bytes) {
  if (!bytes || bytes <= 0) return '';
  const gb = bytes / (1024 ** 3);
  if (gb >= 1) return `${gb.toFixed(2)} GB`;
  const mb = bytes / (1024 ** 2);
  return `${mb.toFixed(0)} MB`;
}

function parseSizeBytes(text, rawBytes) {
  if (rawBytes && rawBytes > 0) return rawBytes;
  const m = text.match(/(\d+(?:[.,]\d+)?)\s*(gb|gib|mb|mib)\b/i);
  if (!m) return 0;
  const val = parseFloat(m[1].replace(',', '.'));
  const unit = m[2].toLowerCase();
  return unit.startsWith('g') ? Math.round(val * 1024 ** 3) : Math.round(val * 1024 ** 2);
}

function normalizeStream(raw, origLang = 'en') {
  const fullText = `${raw.name || ''} ${raw.title || ''} ${raw.description || ''}`;
  const resolution = raw.resolution || detectResolution(fullText);
  const { quality, rank: qualRank } = detectQuality(fullText);
  const sizeBytes = parseSizeBytes(fullText, raw.sizeBytes);
  const { visual, audio } = detectTags(fullText);

  const audioSet = new Set(raw.audios || detectLanguages(fullText, origLang));
  const subSet = new Set(raw.legendas || []);
  if (/\blegendado|leg\b|sub(s|title)?\b/i.test(fullText)) subSet.add('pt');
  if (/\bsub\s*ita\b/i.test(fullText)) subSet.add('it');

  const audioLangs = filterOrderedLangs(audioSet, origLang);
  const subtitleLangs = filterOrderedLangs(subSet, origLang);

  // Tier: 3 = Oficial/Cache TorBox | 2 = HTTP Direto | 1 = Precisa Baixar (TorBox)
  let tier = 1;
  if (raw.isOfficial || raw.cached) tier = 3;
  else if (raw.isDirectHttp) tier = 2;

  return {
    ...raw,
    resolution,
    quality,
    sizeBytes,
    sizeLabel: formatBytes(sizeBytes),
    audioLangs,
    subtitleLangs,
    visualTags: visual,
    audioTags: audio,
    cached: Boolean(raw.isOfficial || raw.cached),
    _tier: tier,
    _resRank: RES_RANK[resolution] || 0,
    _qualRank: qualRank,
  };
}
function compareStreams(a, b) {
  if (b._tier !== a._tier) return b._tier - a._tier;
  if (b._resRank !== a._resRank) return b._resRank - a._resRank;
  if (b._qualRank !== a._qualRank) return b._qualRank - a._qualRank;
  if (b._tier === 1 && (b.seeds || 0) !== (a.seeds || 0)) {
    return (b.seeds || 0) - (a.seeds || 0);
  }
  return (b.sizeBytes || 0) - (a.sizeBytes || 0);
}

function formatAndSortStreams(rawList, origLang = 'en') {
  const items = rawList.map((r) => normalizeStream(r, origLang));

  const ptDub = items
    .filter((s) => s.audioLangs.includes('pt'))
    .sort(compareStreams);

  const ptSub = items
    .filter((s) => !s.audioLangs.includes('pt') && s.subtitleLangs.includes('pt'))
    .sort(compareStreams)
    .slice(0, 3);

  const itOnly = items
    .filter((s) => !s.audioLangs.includes('pt') && !s.subtitleLangs.includes('pt')
      && (s.audioLangs.includes('it') || s.subtitleLangs.includes('it')))
    .sort((a, b) => {
      const aItAudio = a.audioLangs.includes('it') ? 1 : 0;
      const bItAudio = b.audioLangs.includes('it') ? 1 : 0;
      if (bItAudio !== aItAudio) return bItAudio - aItAudio;
      return compareStreams(a, b);
    })
    .slice(0, 3);

  return [...ptDub, ...ptSub, ...itOnly].map((s) => {
    const clean = { ...s };
    delete clean._tier;
    delete clean._resRank;
    delete clean._qualRank;
    return clean;
  });
}

module.exports = { formatAndSortStreams, filterOrderedLangs };

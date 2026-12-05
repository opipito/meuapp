const BLOCKED_TITLE_REGEX = /\b(porn[oô]?|porno|anal|gay|porra|strip|sexploitation|sexo|sexy|sexx|sexxx|sexxxx|sexxy|sexxxy|sexxers|softcore|ninfoman[ií]aca|peitos|peito|teta|bunda|bundas|goza|gozada|gostosa|gostosas|sensual|pornoxploração|erotic|erótic[oa]|busty|pervertido|pervertidos|xxx|foda|arrombada|mijar|necrophilia|boob|boobs|levottomat|vivid|caligola|caligula)\b/i;

// Expressões comuns em sinopses de compilações de nudez ou filmes pornográficos/eróticos
const BLOCKED_OVERVIEW_REGEX = /\b(nude scenes|naked scenes|compilation of nude|sex scenes|explicit sex|pornographic|softcore|hardcore|erotic anthology|cenas de nudez|cenas de sexo explícito|compilação de nudez)\b/i;

const BLOCKED_KEYWORDS = [
  'porn', 'porno', 'pornô', 'pornography', 'pornochanchada', 'erotic', 'strip',
  'erotic movie', 'eroticism', 'erotic thriller', 'erotic comedy', 'erotic drama',
  'sexploitation', 'pink film', 'softcore', 'hardcore', 'unsimulated sex',
  'anal sex', 'oral sex', 'double blowjob', 'sex', 'sexual', 'sexual fantasy',
  'sexual promiscuity', 'promiscuous woman', 'orgy', 'threesome', 'group sex',
  'swingers', 'cuckold', 'incest', 'bestiality', 'necrophilia', 'bdsm',
  'fetish', 'bondage', 'dominatrix', 'voyeur', 'voyeurism', 'exhibitionism',
  'strip club', 'peep show', 'brothel', 'camgirl', 'adult film', 'porn star',
  'caligula', 'torture porn', 'female full frontal nudity', 'male full frontal nudity'
];

// IDs de filmes/séries específicos bloqueados
const BLOCKED_MEDIA_IDS =[];

// IDs de diretores ou atores bloqueados
const BLOCKED_PEOPLE_IDS = [];

// IDs ou nomes de produtoras adultas / de compilações bloqueadas
const BLOCKED_COMPANY_IDS = [];
const BLOCKED_COMPANY_REGEX = /\b(vivid|brazzers|playboy|penthouse|hustler|private media|dorcel|naughty america|reality kings|wicked pictures|digital playground|evil angel)\b/i;

const ALLOWED_COUNTRIES = [
  // Américas
  'US', 'CA', 'MX', 'BR', 'AR', 'CL', 'CO',
  // Europa
  'GB', 'UK', 'FR', 'DE', 'IT', 'ES', 'PT', 'NL', 'BE', 'CH', 'AT', 'IE',
  'SE', 'NO', 'DK', 'FI', 'IS', 'PL', 'CZ',
  // Ásia e Oceania
  'JP', 'KR', 'CN', 'AU', 'NZ'
];

const MOVIE_GENRES = {
  'Ação': 28, 'Aventura': 12, 'Animação': 16, 'Comédia': 35, 'Crime': 80,
  'Documentário': 99, 'Drama': 18, 'Família': 10751, 'Fantasia': 14,
  'História': 36, 'Terror': 27, 'Música': 10402, 'Mistério': 9648,
  'Romance': 10749, 'Ficção científica': 878, 'Suspense': 53, 'Guerra': 10752, 'Faroeste': 37
};

const SERIES_GENRES = {
  'Ação e Aventura': 10759, 'Animação': 16, 'Comédia': 35, 'Crime': 80,
  'Documentário': 99, 'Drama': 18, 'Família': 10751, 'Kids': 10762,
  'Mistério': 9648, 'Sci-Fi & Fantasy': 10765, 'Faroeste': 37
};

module.exports = {
  BLOCKED_TITLE_REGEX,
  BLOCKED_OVERVIEW_REGEX,
  BLOCKED_KEYWORDS,
  BLOCKED_MEDIA_IDS,
  BLOCKED_PEOPLE_IDS,
  BLOCKED_COMPANY_IDS,
  BLOCKED_COMPANY_REGEX,
  ALLOWED_COUNTRIES,
  MOVIE_GENRES,
  SERIES_GENRES
};

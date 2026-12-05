const TV_CATALOGS = [
  {
    id: 'canais_natalinos',
    name: 'Canais de Filmes Natalinos',
    genres: ['Filmes', 'Natal', 'Romance', 'Comédia', 'Drama', 'Família']
  },
  {
    id: 'canais_filmes_series',
    name: 'Canais de Filmes e Séries',
    genres: ['Filmes', 'Séries', 'Ação', 'Romance', 'Comédia', 'Drama', 'Aventura', 'Crime', 'Policial', 'Clássicos', 'Fantasia', 'Família', 'Terror', 'Nacional', 'Ficção Científica', 'Animação']
  },
  {
    id: 'canais_programas',
    name: 'Canais de Programas',
    genres: ['Séries', 'Cultura', 'Entretenimento', 'Game Show', 'Reality', 'Documentários', 'Negócios', 'Mistério', 'Investigação', 'História', 'Automobilismo', 'Notícias', 'Esportes', 'Música']
  },
  {
    id: 'canais_br_it',
    name: 'Canais Brasileiros e Italianos',
    genres: ['Cultura', 'Entretenimento', 'Religioso', 'Notícias', 'Esportes', 'Infantil']
  },
  {
    id: 'canais_infantis',
    name: 'Canais Infantis',
    genres: ['Infantil', 'Cultura', 'Entretenimento', 'Animes', 'Animação', 'Aventura', 'Comédia', 'Juvenil']
  }
];

const pluto = (id, name, catalog, genres, desc, logoFile) => ({
  id: `tv_${id}`,
  name,
  type: 'tv',
  catalog,
  genres,
  description: desc,
  poster: `https://raw.githubusercontent.com/opipito/arquivos/main/${logoFile}`,
  background: `https://images.pluto.tv/channels/${id}/featuredImage.jpg`,
  logo: `https://images.pluto.tv/channels/${id}/colorLogoPNG.png`,
  streams: [{ name: 'ASSISTA À TRANSMISSÃO DA PLUTO TV', title: 'AO VIVO', url: `/pluto/${id}.m3u8` }]
});

const CHANNELS = [
  // Canais Brasileiros e Italianos
  {
    id: 'tv_cultura',
    name: 'TV Cultura',
    type: 'tv',
    catalog: 'canais_br_it',
    genres: ['Cultura', 'Notícias', 'Infantil'],
    description: 'Programação educativa, jornalismo de credibilidade, música, debates e atrações culturais.',
    poster: 'https://raw.githubusercontent.com/opipito/arquivos/main/tvculturalogo.png',
    background: 'https://yt3.googleusercontent.com/6jKbZn3j6c6K0Znd5BEm0jmfmrhdkuFsNXwvqQoxG3I7gqOBvYoqUZMO_j7TobpFZ0S1_DgGFzI=s0',
    logo: 'https://raw.githubusercontent.com/opipito/arquivos/main/tvculturalogo.png',
    streams: [
      { name: 'TV CULTURA', title: 'AO VIVO', url: 'https://player-tvcultura.stream.uol.com.br/live/tvcultura.m3u8' },
      { name: 'PLUTO TV', title: 'AO VIVO', url: '/pluto/62e010e6cd663f0007e57dc8.m3u8' }
    ]
  },
  {
    id: 'tv_brasil',
    name: 'TV Brasil',
    type: 'tv',
    catalog: 'canais_br_it',
    genres: ['Cultura', 'Notícias', 'Infantil', 'Esportes'],
    description: 'Sinal oficial da TV Brasil (EBC).',
    poster: 'https://raw.githubusercontent.com/opipito/arquivos/main/tvbrasillogo.png',
    background: 'https://raw.githubusercontent.com/opipito/arquivos/main/tvbrasilbackground.jpg',
    logo: 'https://raw.githubusercontent.com/opipito/arquivos/main/tvbrasillogo.png',
    streams: [{ name: 'TV BRASIL', title: 'AO VIVO', url: 'https://tvbrasil-stream.ebc.com.br/index.m3u8' }]
  },
  {
    id: 'tv_sbt',
    name: 'SBT',
    type: 'tv',
    catalog: 'canais_br_it',
    genres: ['Entretenimento', 'Notícias', 'Infantil', 'Esportes'],
    description: 'SBT - A TV mais querida do Brasil.',
    poster: 'https://raw.githubusercontent.com/opipito/arquivos/main/sbtlogo.png',
    background: 'https://raw.githubusercontent.com/opipito/arquivos/main/sbtbackground.jpg',
    logo: 'https://raw.githubusercontent.com/opipito/arquivos/main/sbtlogo.png',
    streams: [
      { name: 'SCC SBT', title: 'AO VIVO', url: 'https://customer-nqp6akcgygwktc9u.cloudflarestream.com/57d1abf5426d345be0feddef6afc6dd3/manifest/video.m3u8' },
      { name: '+SBT MOBILE', title: 'AO VIVO', url: 'https://aovivo.maissbt.com/indexMobile.m3u8' }
    ]
  },
  {
    id: 'tv_record_news',
    name: 'Record News',
    type: 'tv',
    catalog: 'canais_br_it',
    genres: ['Notícias'],
    description: 'A Record News leva as principais informações que você precisa para o seu dia a dia.',
    poster: 'https://raw.githubusercontent.com/opipito/arquivos/main/recordnewslogo.png',
    background: 'https://raw.githubusercontent.com/opipito/arquivos/main/recordnewsbackground.jpg',
    logo: 'https://raw.githubusercontent.com/opipito/arquivos/main/recordnewslogo.png',
    streams: [
      { name: 'RECORD NEWS', title: 'AO VIVO', url: 'https://rnw-rn.otteravision.com/rnw/rn/rnw_rn_720p_high.m3u8' },
      { name: 'PLUTO TV', title: 'AO VIVO', url: '/pluto/6102e04e9ab1db0007a980a1.m3u8' }
    ]
  },
  {
    id: 'tv_globo',
    name: 'TV Globo',
    type: 'tv',
    catalog: 'canais_br_it',
    genres: ['Entretenimento', 'Notícias', 'Esportes'],
    description: 'A gente se liga em você.',
    poster: 'https://raw.githubusercontent.com/opipito/arquivos/main/globologo.png',
    background: 'https://raw.githubusercontent.com/opipito/arquivos/main/globobackground.jpg',
    logo: 'https://raw.githubusercontent.com/opipito/arquivos/main/globologo.png',
    streams: [
      { name: 'NSC TV', title: 'AO VIVO', url: 'https://cdn-sp2.satlabscloud.com.br/NSCTV_HD/index.m3u8' },
      { name: 'RBS TV', title: 'AO VIVO', url: 'https://cdn-sp2.satlabscloud.com.br/RBS_HD/index.m3u8' }
    ]
  },
  {
    id: 'tv_band',
    name: 'Band',
    type: 'tv',
    catalog: 'canais_br_it',
    genres: ['Entretenimento', 'Notícias', 'Infantil', 'Esportes'],
    description: 'Nossa Band. Nova logo. Um novo olhar.',
    poster: 'https://raw.githubusercontent.com/opipito/arquivos/main/bandlogo.png',
    background: 'https://raw.githubusercontent.com/opipito/arquivos/main/bandlogo.png',
    logo: 'https://raw.githubusercontent.com/opipito/arquivos/main/bandlogo.png',
    streams: [{ name: 'BAND PARÁ', title: 'AO VIVO', url: 'https://cdn.live.br1.jmvstream.com/w/LVW-15748/LVW15748_Yed7yzLuRC/chunklist.m3u8' }]
  },
  {
    id: 'tv_record',
    name: 'Record',
    type: 'tv',
    catalog: 'canais_br_it',
    genres: ['Entretenimento', 'Notícias', 'Infantil', 'Esportes'],
    description: 'Tem a sua cara!',
    poster: 'https://raw.githubusercontent.com/opipito/arquivos/main/recordlogo.png',
    background: 'https://yt3.googleusercontent.com/BSK8WlYf53zmfW441jLyyGF4bpFjwRWH2AY5mcUUtQmSV4C00JOfQqz062-rb_LkRknjc03EmQ=s0',
    logo: 'https://raw.githubusercontent.com/opipito/arquivos/main/recordlogo.png',
    streams: [{ name: 'TV VILA REAL', title: 'AO VIVO', url: 'https://cdn.live.br1.jmvstream.com/w/LVW-10841/LVW10841_mT77z9o2cP/playlist.m3u8' }]
  },
  {
    id: 'tv_gideoes',
    name: 'TV Gideões',
    type: 'tv',
    catalog: 'canais_br_it',
    genres: ['Religioso'],
    description: 'A sua TV missionária.',
    poster: 'https://raw.githubusercontent.com/opipito/arquivos/main/tvgideoeslogo.png',
    background: 'https://raw.githubusercontent.com/opipito/arquivos/main/gospelmoviestvlogobackground.jpg',
    logo: 'https://raw.githubusercontent.com/opipito/arquivos/main/tvgideoes.png',
    streams: [{ name: 'TV GIDEÕES', title: 'AO VIVO', url: 'https://tv01.zas.media:1936/gideoes/gideoes/chunklist.m3u8' }]
  },

  // Pluto TV — Filmes e Séries
  pluto('5f120e94a5714d00074576a1', 'Cine Sucessos', 'canais_filmes_series', ['Filmes'], 'Os grandes sucessos do cinema e filmes aclamados pelo público.', 'cinesucessoslogo.png'),
  pluto('5f120f41b7d403000783a6d6', 'Filmes Ação', 'canais_filmes_series', ['Filmes', 'Ação'], 'Adrenalina pura com muita ação, perseguições e aventura sem parar.', 'filmesacaologo.png'),
  pluto('5f12101f0b12f00007844c7c', 'Cine Comédia', 'canais_filmes_series', ['Filmes', 'Comédia'], 'Diversão garantida com os filmes mais engraçados.', 'cinecomedialogo.png'),
  pluto('5f1210d14ae1f80007bafb1d', 'Cine Drama', 'canais_filmes_series', ['Filmes', 'Drama'], 'Histórias profundas, emocionantes e atuações marcantes.', 'cinedramalogo.png'),
  pluto('5f171d3442a0500007362f22', 'Filmes Suspense', 'canais_filmes_series', ['Filmes', 'Suspense'], 'Tramas envolventes, mistérios e tensão do começo ao fim.', 'filmessuspenselogo.png'),
  pluto('5f5a545d0dbf7f0007c09408', 'Filmes Nacionais', 'canais_filmes_series', ['Filmes', 'Nacional'], 'O melhor do cinema brasileiro.', 'filmesnacionaislogo.png'),
  pluto('63eb9c5351f5d000085e8d7e', 'CSI: Miami', 'canais_filmes_series', ['Séries', 'Crime', 'Ação'], 'Horatio Caine e sua equipe de peritos forenses em Miami.', 'csimiamilogo.png'),
  pluto('63eb9fdda995710008991c54', 'NCIS', 'canais_filmes_series', ['Séries', 'Policial', 'Ação'], 'Serviço Naval de Investigação Criminal.', 'ncislogo.png'),
  pluto('5f99ac4fded33000078f29ab', 'Star Trek', 'canais_filmes_series', ['Séries', 'Ficção Científica', 'Aventura'], 'Aventuras intergalácticas do universo Star Trek.', 'startreklogo.png'),

  // Pluto TV — Programas
  pluto('6077045b6031bd00078de127', 'MasterChef', 'canais_programas', ['Reality', 'Entretenimento'], 'A competição gastronômica mais famosa do mundo.', 'mastercheflogo.png'),
  pluto('5f1ef1a8cec6be00072a7ac9', 'História', 'canais_programas', ['Documentários', 'História'], 'Civilizações antigas, grandes batalhas e biografias.', 'historialogo.png'),
  pluto('5f1213ba0ecebc00070e170f', 'Natureza', 'canais_programas', ['Documentários'], 'Ecossistemas fascinantes e vida selvagem.', 'naturezalogo.png'),

  // Pluto TV — Infantis
  pluto('5f997e44949bc70007a6941e', 'Turma da Mônica', 'canais_infantis', ['Infantil', 'Animação', 'Comédia'], 'Mônica, Cebolinha, Cascão e Magali.', 'turmadamonicalogo.png'),
  pluto('62545c0b002f4b0007688b61', 'Bob Esponja', 'canais_infantis', ['Infantil', 'Animação', 'Comédia'], 'Aventuras na Fenda do Biquíni.', 'bobesponjalogo.png'),
  pluto('5f6df5a173d7340007c559f7', 'Naruto', 'canais_infantis', ['Animes', 'Ação', 'Aventura'], 'Naruto Uzumaki em busca de se tornar Hokage.', 'narutologo.png'),

  // Pluto TV — Natalinos
  pluto('6a7cb5b545b3c0d1f72dcca8', 'Romance de Natal', 'canais_natalinos', ['Filmes', 'Romance', 'Família', 'Natal'], 'Romances natalinos encantadores.', 'romancedenatallogo.png')
];

module.exports = { TV_CATALOGS, CHANNELS };

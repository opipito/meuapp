# Plano Técnico — play

## 1. Arquitetura Atual
- **App (`app/` — Flutter)**: Código único para Windows (`.exe` com `media_kit`/Skia) e Android/TV (`.apk` com `video_player`/Media3 + FFmpeg áudio).
- **Backend (`backend/` — Node.js/Express)**: Catálogos/busca/detalhes/descobrir TMDB com filtro rigoroso (`isItemClean` + cache RAM), agregador AIO próprio (`ADDON_URLS` + API TorBox + Pluto VOD) e Pluto TV Ao Vivo/EPG/M3U.
- **Nuvem (Próxima etapa)**: Supabase para perfis, Continue Assistindo, Favoritos e configurações.


## 2. O Que Já Está Concluído
- **Backend**: Filtragem segura (`filters.js` + `tmdb.js`), rotas `catalog`, `discover`, `search`, `meta`, `tv` (Pluto + EPG) e `streams` (AIO próprio + TorBox + Pluto VOD).
- **App Base & Navegação**: Identidade visual `play`, splash inicial, escala proporcional (`AppScale` em `app_theme.dart`), alternância nativa D-Pad/Mouse (`input_nav.dart`) e `SidebarNav` em 2 estados.
- **Telas & Player**: `HomeScreen`, `SearchDiscoverScreen` (YouTube + catálogo), `CatalogScreen`, `MetaDetailsScreen` (seletor inline de fontes), `PersonScreen` e `PlayerScreen` (OSD completo, faixas, timeline e splash).


## 3. Próximos Passos (Backlog)
- **Polimento Visual & Widgets**: Remover `.floorToDouble()` de `AppSizes.posterW` (simetria das bordas), ativar "Ver mais / Ver menos" na biografia (`person_screen.dart`), unificar `CircleAvatarCard`, botões/chips proporcionais e auditar arquivos órfãos (`aiostreams.js`, `_tmp.html`, etc.).
- **Aba Ao Vivo (`live_tv_screen.dart`)**: Conectar grade de canais M3U/Pluto, EPG em tempo real, lives 24h YouTube e mini reprodutor.
- **Favoritos & Nuvem**: Persistência local + Supabase para Favoritos, Continue Assistindo e Perfis.
- **Testes Multi-Dispositivo**: Validar D-Pad/mouse no notebook (1366p) e controle na TV (720p).

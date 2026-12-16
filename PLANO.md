# Plano Técnico e Ponto de Retomada — MeuApp

Este arquivo registra todas as decisões já tomadas, a análise dos 3 addons existentes e o ponto exato de onde continuar quando o usuário retornar.

---

## 1. Arquitetura Definida
- **Aplicativo (`app/`)**: **Flutter** (código único gerando executável `.exe` para Windows e `.apk` para Android Mobile e Android TV / Google TV).
  - **Players de vídeo**:
    - **Windows**: `mpv` (`libmpv`) — extrema leveza e aceleração por hardware (i5-7200U + GeForce 920MX).
    - **Android / Android TV**: **ExoPlayer (AndroidX Media3)** com extensão de codecs (ou `libmpv`), testando leveza no Samsung A03s e TV Boxes.
  - **Desenvolvimento leve no PC**: testar o app diretamente como aplicativo **Windows** (evitando abrir emuladores pesados do Android nos 8 GB de RAM); gerar `.apk` apenas para testar nos celulares e TV Boxes.
- **Servidor unificado (`backend/`)**: **Node.js na Vercel**, unindo em um único projeto a lógica dos 3 addons existentes (Catálogos/Filtros + Enriquecimento Filtrado + Pluto TV Ao Vivo/VOD/EPG + canais M3U).
- **Memória na nuvem**: banco gratuito e leve (ex.: **Supabase**) para perfis, "Continue Assistindo", canais favoritos (incluindo lives 24h do YouTube), bloqueios personalizados e chaves/configurações privadas do usuário.

---

## 2. Regras Críticas de Filtragem (Definidas e Implementadas)
- **Foco exclusivo em pornografia, erotismo e compilações de nudez**: NÃO bloquear filmes +18 por violência, guerra ou terror (sem trava por classificação indicativa `NC-17`/`X` e sem palavras como `canibal`/`cannibal`). Manter `'torture porn'` e qualquer variação de `porn` bloqueadas.
- **Falha segura + Cache leve**: `isItemClean()` retorna `false` em caso de erro de rede (nunca deixa passar conteúdo não verificado) e usa cache em memória (máx. 1.500 itens / 6h) para velocidade e baixo consumo de RAM.
- **Proteção de links no código**: URLs do TMDB divididas por concatenação (`'https://api.' + 'themoviedb.org/3'`) para evitar alteração automática por extensões/navegador.

---

## 3. Análise dos 3 Addons Existentes
- **Addon 1 — TV ao Vivo (`meuaddon.tv`)**: 5 catálogos M3U + proxy `.m3u8` Pluto TV BR (`/pluto/...` com `boot.pluto.tv`). *Melhorias*: adicionar EPG, canais italianos e resolver lives 24h do YouTube diretamente no app (IP residencial, sem bloqueio de datacenter da Vercel).
- **Addon 2 — Pluto TV VOD (`meuaddon.vod`)**: busca VOD da Pluto TV BR via `imdbId` e inspeciona `master.m3u8` (resolução, áudio, legendas). *Melhorias*: unificar sessão `boot.pluto.tv` com o Addon 1.
- **Addon 3 — Catálogos e Filtros (`meucatalogo.tmdb`)**: **[CONCLUÍDO E INTEGRADO NO `backend/`]**.

---

## 4. Decisão sobre Debrid (TorBox)
1. **Curto prazo**: suportar consulta via AIOStreams usando URL privada nas configurações do usuário.
2. **Definitivo**: consultas diretas do `backend/` às fontes + verificação de cache direto na **API oficial do TorBox**.

---

## 5. Estado Atual & O Que Já Foi Feito
- **Ambiente**: Samsung Expert X23 (i5-7200U, 8 GB RAM, GeForce 920MX, Windows 10) com Git, Node.js v26 e Flutter v3.50.
- **`backend/` (testado em `http://localhost:3000`)**:
  - Motor de filtragem rigorosa (`isItemClean` com falha segura e cache em RAM) + integração TMDB (v3/v4).
  - Rotas de catálogo, busca, descobrir (`/api/discover`, `/api/discover/filters`), detalhes/pessoas (`/api/meta/:type/:id`, `/api/meta/person/:id`).
  - Pluto TV unificada (sessão `boot.pluto.tv`, proxy `.m3u8`, EPG em tempo real com cache de 15 min, VOD e canais M3U).
- **`app/` (Flutter — `flutter test` aprovado)**:
  - Design system app moderno (`AppColors`, `AppSizes`, `AppSpacing`, `AppTypography`) com tema de foco interno limpo (sem caixas retangulares padrão).
  - Navegação principal com `SidebarNav` (Desktop/TV) e `NavigationBar` (Mobile): `Pesquisar`, `Início` (padrão), `Catálogo`, `Ao Vivo` e `Favoritos`, além de `Perfis` e `Configurações`.
  - `HomeScreen`, `MetaDetailsScreen`, `PersonScreen` e `CatalogScreen` conectados ao `backend/` com `PosterCard` (`126x189`, foco `1.02`, `cacheWidth`).
  - Navegação TV (D-Pad / Teclado): foco interno respeitando `BorderRadius` em pills/botões/cards, travessia horizontal contínua (`←`/`→`) na linha de filtros+ordenação do `CatalogScreen` e hierarquia global de `ESC`/`Voltar` (volta tela interna -> volta para `Início` -> diálogo de confirmação de saída no `Início`).

---

## 6. Próximos Passos (O Que Ainda Vamos Fazer)
1. **Conectar a aba `Pesquisar`** (`search_discover_screen.dart`): busca no catálogo filtrado (fileira superior) + resultados do YouTube (fileira inferior).
2. **Players de vídeo e Fontes (Etapa 6)**: `mpv` (`libmpv`) no Windows e `ExoPlayer/Media3` no Android/TV (Pluto TV VOD, TorBox, Plex, trailers).
3. **Aba `Ao Vivo` + Nuvem/Perfis (Etapa 7)**: grade de canais + EPG + lives 24h YouTube + mini player no canto + sincronização na nuvem (Supabase).

---

## 7. Mapa Completo do Projeto
### `backend/`
- `backend/index.js`: servidor Express principal (`/health`, `/pluto`, `/api/...`).
- `backend/package.json`: configuração CommonJS e dependências (`express`, `cors`, `dotenv`).
- `backend/.env`: variáveis de ambiente (`PORT`, `TMDB_API_KEY`).
- `backend/src/config/filters.js`: listas de bloqueio (pornografia/erotismo, produtoras, países e gêneros).
- `backend/src/services/tmdb.js`: cliente TMDB v3/v4, cache em RAM e `isItemClean` com falha segura.
- `backend/src/services/pluto.js`: sessão única `boot.pluto.tv`, proxy `.m3u8`, EPG e busca VOD.
- `backend/src/data/channels.js`: catálogos M3U, canais abertos BR e Pluto TV.
- `backend/src/utils/ptBr.js`: utilitários de localização/normalização em pt-BR.
- `backend/src/routes/catalog.js`: rotas de gêneros e catálogos filtrados.
- `backend/src/routes/discover.js`: rotas `/api/discover` e `/api/discover/filters`.
- `backend/src/routes/search.js`: rota de busca `/api/search`.
- `backend/src/routes/meta.js`: rotas de detalhes (`/api/meta/:type/:id`) e pessoas (`/api/meta/person/:id`).
- `backend/src/routes/tv.js`: rotas de TV ao vivo (`/api/tv/catalogs`, `/api/tv/channels`, `/api/tv/epg`).
- `backend/src/routes/streams.js`: rota de streams (`/api/streams/:type/:id`).

### `app/lib/`
- `app/lib/main.dart`: entrada do app (`MeuApp`), `AppShell` responsivo e hierarquia global de `ESC`/`Voltar`.
- `app/lib/theme/app_theme.dart`: paleta, tamanhos, espaçamentos, tipografia e tema de foco interno limpo.
- `app/lib/services/api_service.dart`: cliente HTTP para o `backend/` e modelos (`MediaItem`, etc.).
- `app/lib/widgets/sidebar_nav.dart`: barra lateral retrátil com foco D-Pad e acesso a Perfis.
- `app/lib/widgets/poster_card.dart`: card de pôster `126x189` com foco animado e borda interna.
- `app/lib/screens/home_screen.dart`: aba Início com Hero e fileiras de catálogos filtrados.
- `app/lib/screens/catalog_screen.dart`: aba Catálogo (Descobrir) com filtros em linha única, travessia horizontal contínua e rolagem infinita.
- `app/lib/screens/search_discover_screen.dart`: aba Pesquisar (casca base a conectar com catálogo + YouTube).
- `app/lib/screens/live_tv_screen.dart`: aba Ao Vivo (casca base para grade de canais, EPG e mini player).
- `app/lib/screens/library_screen.dart`: aba Favoritos (casca base da biblioteca do usuário).
- `app/lib/screens/meta_details_screen.dart`: tela interna de detalhes do filme/série, episódios, elenco e semelhantes.
- `app/lib/screens/person_screen.dart`: tela interna de pessoa/produtora com grade única de créditos.
- `app/lib/screens/profiles_screen.dart`: tela interna de seleção e gerenciamento de perfis.
- `app/lib/screens/settings_screen.dart`: tela interna de configurações do aplicativo.

---

## 8. Ponto Exato de Retomada
- **Data/Hora**: 03/12/2026 - 14:55
- **Últimos arquivos editados**: `app/lib/theme/app_theme.dart`, `app/lib/screens/catalog_screen.dart`, `app/lib/main.dart`, `OBJETIVO.md`, `PLANO.md`.
- **Estado dos testes**: `flutter test` aprovado (`+1: All tests passed!`).
- **Próxima ação imediata**: conectar a aba `Pesquisar` (`app/lib/screens/search_discover_screen.dart`) ao `/api/search` (fileira superior) e YouTube (fileira inferior), mantendo foco D-Pad interno.


---

## Log de Progresso — 05/12/2026

### Concluído Hoje
1. **Repositório GitHub e Automação (`sync`):**
   * Repositório público criado em `'https://github.com' + '/opipito/meuapp'` com `.gitignore` na raiz protegendo `backend/.env` e pastas de build.
   * Criado comando `sync` no perfil do PowerShell que regenera automaticamente o `URLS_PROJETO.md` (com as 81 URLs do projeto) e envia as alterações ao GitHub.
2. **Refatoração Modular da `HomeScreen`:**
   * A tela inicial foi dividida em arquivos curtos e especializados:
     * `app/lib/controllers/home_controller.dart` (estado, debounce do Hero, cache de metadados e cálculos de scroll horizontal/vertical).
     * `app/lib/widgets/home_hero_banner.dart` (Split Hero fixo no topo, arte encostada no topo direito sem emendas subpixel, gênero principal único, duração formatada em `Xh Ym` e separador `•` entre classificação BR e selo IMDb).
     * `app/lib/widgets/home_carousel_row.dart` e `app/lib/widgets/home_content_body.dart` (fileiras horizontais e lista vertical).
     * `app/lib/screens/home_screen.dart` (cálculo responsivo proporcional para **7,5 cards** visíveis fechados e **1 expandido + 5 fechados**, além de foco D-Pad isolado via `_homeFocusNode`).
   * Ajustado `app/lib/widgets/poster_card.dart` para cancelar timers no `deactivate()`/`didUpdateWidget()` e impedir que cards não focados permaneçam expandidos.

### Próximos Passos / Ajustes Pendentes
1. **Ajustes finos restantes na `HomeScreen`:** Revisar os detalhes visuais/comportamentais que ficaram pendentes na comparação final com a TV antes de encerrar a tela inicial.
2. **Aba Pesquisar (`search_discover_screen.dart`):** Conectar busca unificada `/api/search` + resultados do YouTube.
3. **Players (`libmpv` / ExoPlayer) e Aba Ao Vivo (`live_tv_screen.dart`):** Integrar reprodução de streams (Pluto TV VOD, TorBox, Plex) e grade de TV ao vivo com EPG.

## 8. Ponto Exato de Retomada

- **Data/Hora**: 06/12/2026 - 15:02
- **Últimos arquivos criados/editados**:
  - `app/lib/services/api_service.dart` (adicionados `fetchSearchSuggestions`, `searchCatalogUnified` e `searchYoutube`)
  - `app/lib/controllers/search_controller.dart` (criado controller com debounce de sugestões, filtros e busca paralela)
  - `app/lib/widgets/search_cards.dart` (criados `SearchCircleEntityCard` e `SearchYoutubeVideoCard` com foco D-Pad)
  - `app/lib/widgets/search_bar_section.dart` (criada barra de pesquisa com `FocusTraversalGroup`, `PopupMenuButton` e sugestões)
  - `app/lib/screens/search_discover_screen.dart` (refatorada para 207 linhas usando `PosterCard` e `MetaDetailsScreen`)
  - `GEMINI.md` (documentado limite duplo do painel lateral: máximo 50 linhas e 1.000 caracteres por bloco de código)
- **Estado atual**: A aba **Pesquisar** já compila e roda no Windows (`flutter run -d windows`), mas precisa de ajustes visuais/comportamentais na próxima sessão.
- **Próxima ação imediata**: O usuário vai descrever o que não ficou como queria na aba **Pesquisar** para ajustarmos layout/comportamento e, em seguida, revisar `CatalogScreen` e `MetaDetailsScreen` para D-Pad.
- **Pendências anotadas**:
  1. Ajustar pontos visuais/funcionais da aba **Pesquisar** conforme feedback do usuário.
  2. Investigar pico de memória virtual (`pagefile.sys`) ao abrir `meuapp.exe` compilado em `--release` no Windows.

- [x] **Tela Pesquisar & Descobrir (v1 estável)**:
  - [x] Foco automático na barra de pesquisa ao entrar na aba.
  - [x] Seção superior **"Resultados do YouTube"** em carrossel horizontal infinito com cards `1,5x` (16:9) e carregamento inicial dos 5 vídeos recentes do `@looke` (sem Shorts).
  - [x] Seção inferior **"Resultados do Catálogo"** em grade vertical infinita (7 colunas) alinhada à proporção da Home.
  - [x] Cards circulares proporcionais com foto/logo e nome centralizado abaixo para canais do YouTube (`diameter = ytH`) e pessoas/produtoras do catálogo (`diameter = cardW`).
  - [x] Navegação D-Pad 2D (`↑ ↓ ← →` + `Enter`) entre barra, carrossel e grade.
- [ ] **Próximo Passo (Pesquisa v2 - Modo TV)**:
  - [ ] Avaliar e implementar teclado virtual fixo navegável por D-Pad (estilo YouTube TV) exclusivo quando `isTvMode == true`.

## Etapa Concluída — Reestruturação da Tela de Detalhes

- [x] **Modularização da Tela de Detalhes**: Divisão da interface em 4 arquivos especializados (`meta_details_screen.dart`, `details_hero_stage.dart`, `details_stages_view.dart` e `details_extra_cards.dart`) mantendo todos os arquivos enxutos e fáceis de manter.
- [x] **Layout em 3 Posições Fixas**:
  - [x] Posição 1: Hero Stage com logo PNG, metadados completos (ano, temporadas, duração, classificação indicativa colorida, IMDb), sinopse inteira, gêneros e botões principais na base com foco inicial em **Reproduzir**.
  - [x] Posição 2: Temporadas/Episódios (para séries), Emissoras/Produtoras, Elenco/Direção e Coleção (para filmes) com escurecimento de fundo.
  - [x] Posição 3: Carrossel de **Títulos Semelhantes** fixo na base da tela usando o mesmo padrão visual e expansão do `PosterCard` da Home.
- [x] **Compilação e Teste Inicial no Windows**: Build validado e rodando com navegação D-Pad entre os estágios.

### Próximos Passos (Backlog)
- [ ] **Ajustes finos da Tela de Detalhes**: Refinar transições de foco D-Pad nas bordas entre os carrosséis da Posição 2 e as Posições 1 e 3, além de ajustes visuais de espaçamento.
- [ ] **Integração das Ações da Tela de Detalhes**: Conectar o botão **Reproduzir** ao player/seleção de streams, persistir **Minha Lista** e **Já Visto**, e habilitar clique nos episódios.

## Etapa Concluída — Player Unificado (Media3 + libmpv) e Conexão VOD
- **Dependências & Nativo:** `video_player` + `media3-ffmpeg-decoder` (Android), `media_kit` + `media_kit_libs_windows_video` (Windows) e Skia (`--no-enable-impeller`) fixado em `app/windows/runner/main.cpp`.
- **Arquivos Criados/Atualizados:** `app/lib/controllers/player_controller.dart`, `app/lib/widgets/player_osd_overlay.dart`, `app/lib/screens/player_screen.dart`, `app/lib/widgets/stream_picker_dialog.dart`, `app/lib/services/api_service.dart` (`getStreams`) e `app/lib/screens/meta_details_screen.dart` (`onPlay`).
- **Próximo Ponto de Retomada:**
  1. Remover o item de teste HLS em `stream_picker_dialog.dart` (exibir estado vazio limpo quando não houver stream) e ligar o clique nos episódios do Estágio 1 ao `StreamPickerDialog`.
  2. Integrar **Debrid e Addons externos** no backend (`backend/src/routes/streams.js`) e adicionar seleção de faixas de **Áudio e Legendas** no OSD do player.

## Etapa Concluída — Integração AIOStreams / TorBox & Preferências (11/12/2026)

- **Arquivos Criados/Atualizados**:
  - `app/lib/services/app_prefs.dart` (novo): persistência local leve em JSON (`aioStreamsUrl`).
  - `backend/src/routes/streams.js`: consulta paralela Pluto TV VOD + addon externo (`addonUrl` ou `AIOSTREAMS_URL` do `.env`) com timeout de 15s.
  - `app/lib/services/api_service.dart`, `app/lib/screens/settings_screen.dart` e `app/lib/main.dart`: carga inicial, diálogo de configuração em Configurações, `warmUpAddon()` e envio de `addonUrl` para `getStreams` (timeout 18s).
- **Próximo Ponto de Retomada**:
  1. Remover o stream de teste HLS (`Big Buck Bunny`) de `app/lib/widgets/stream_picker_dialog.dart` e exibir estado vazio limpo quando não houver fontes.
  2. Conectar o clique nos episódios do Estágio 1 (`details_stages_view.dart`) ao `StreamPickerDialog`.
  3. Adicionar seleção de faixas de **Áudio e Legendas** no OSD do player (`player_osd_overlay.dart`).

## Etapa Concluída — Refinamento do Player OSD e Faixas (12/12/2026)

- **Arquivos Criados/Atualizados no Player**:
  - `app/lib/utils/player_time_format.dart`: formatação de tempo (`HH:MM:SS`).
  - `app/lib/widgets/player_timeline_row.dart`: barra de progresso com foco D-Pad e preview de salto.
  - `app/lib/widgets/player_track_dialog.dart`: diálogo navegável por D-Pad para seleção de **Idiomas** e **Legendas**.
  - `app/lib/controllers/player_controller.dart`, `player_screen.dart` e `player_osd_overlay.dart`: integração de faixas de áudio/legendas, velocidade (`1.0x`–`2.0x`), `BoxFit` e navegação D-Pad no OSD.
  - `app/lib/widgets/stream_picker_dialog.dart`: removido stream de teste HLS; exibe estado vazio limpo quando não há fontes.

## Atualização — Episódios e Subtítulo Limpo no Player (12/12/2026)

- **Concluído**:
  - Removido subtítulo de fonte em filmes (`meta_details_screen.dart` passa `subtitle: null` para filmes e `T{s}:E{e} • {título}` para séries).
  - Conectado clique nos cards de episódios (`details_stages_view.dart` -> `meta_details_screen.dart`) usando `ep['episode']` para carregar fontes do episódio selecionado.
- **Ponto Exato de Retomada**:
  1. Ajustar o botão central **Play/Pause** em `app/lib/widgets/player_osd_overlay.dart` (aumentar o tamanho do círculo/botão em relação aos demais, usar `padding: EdgeInsets.zero` e centralizar o ícone para eliminar o deslocamento visual ao focar).
  2. Iniciar a construção da aba **Ao Vivo (TV)** (`app/lib/screens/live_tv_screen.dart`).

## Atualização — Refinamento Visual do Player OSD e Caixas de Seleção (12/12/2026)

- **Concluído**:
  - `app/lib/widgets/player_osd_overlay.dart`:
    - Botão central **Play/Pause** ampliado (`size: 56`) e centralizado (`padding: EdgeInsets.zero`).
    - Botões da direita deslocados (`Transform.translate(offset: Offset(10, 0))`) para alinhar o ícone **Ajustar** com o timer superior direito mantendo o espaçamento entre ícones.
    - Ícones atualizados: Idiomas (`Icons.volume_up_outlined`) e Ajustes (`Icons.aspect_ratio_rounded`).
  - `app/lib/widgets/player_track_dialog.dart`:
    - Caixa compacta `180x135` (proporção 4:3) posicionada no canto inferior direito (`right: 32, bottom: 134`), com título sublinhado, foco D-Pad visível (`_TrackRow`) e ícone de check à esquerda.
  - `app/lib/screens/player_screen.dart` e `app/lib/controllers/player_controller.dart`:
    - Nomes completos de idiomas (sem siglas ou variações entre parênteses) e legendas forçadas identificadas com ` (F)`.
    - Fallback de seleção inicial no diálogo de Idiomas para exibir o check desde o início.
    - Caixas de seleção de **Velocidades** (`1x`–`2x`) e **Ajustes** (`Conter`, `Preencher`, `Esticar`) usando `setSpeed` e `setFit`.
- **Ponto Exato de Retomada**:
  1. Validar visualmente as novas caixas (Idiomas, Legendas, Velocidades e Ajustes) no Windows.
  2. Iniciar a construção da aba **Ao Vivo (TV)** (`app/lib/screens/live_tv_screen.dart`).

  ## Atualização — Navegação D-Pad, Timeline e Caixas do Player (13/12/2026)

- **Concluído**:
  - `app/lib/controllers/player_controller.dart`:
    - Adicionado `buffered` (stream de buffer do `libmpv`) e parâmetro `showOsd` em `seekTo()`.
    - Adicionado `hideControls()` e ajustado `resetHideTimer()` para ocultar o OSD após 4s de inatividade mesmo quando pausado.
    - Adicionados `setSpeed()` e `setFit()`.
  - `app/lib/widgets/player_timeline_row.dart`:
    - Barra de progresso em camadas (cinza não carregado, azul claro de buffer e azul padrão de reprodução) com bolinha na cor `accent`.
  - `app/lib/screens/player_screen.dart` e `app/lib/widgets/player_osd_overlay.dart`:
    - `Enter`, `Espaço` e `Select` funcionam desde o início da reprodução; setas mantêm o OSD ativo durante a navegação.
    - Navegação em grade (`_lastBottomFocus` + `_rootFocus`), barreira à esquerda do botão retroceder (`_replayFocus`), e ocultamento imediato com `↑` na timeline ou `↓` nos botões.
    - Modo somente-timeline (`_timelineOnly`) na mesma altura ao pressionar `←`/`→` com OSD oculto, sem piscar o OSD ao confirmar salto.
    - Cursor do mouse ocultado automaticamente (`SystemMouseCursors.none`) quando o OSD está inativo.
    - Atalhos `+` e `-` no teclado e lista de velocidades `0.25x`–`2.0x` (passo `0.25x`, padrão `1x`).
  - `app/lib/widgets/player_track_dialog.dart`:
    - Seleção inicial em `Legendas` com fallback `'no'` (**Desligada**).
    - Caixas de seleção sincronizadas com o timer do OSD (mantêm ativo ao navegar e fecham juntas com `addPostFrameCallback` + `isCurrent` sem derrubar o player).
    - Lista explícita de `FocusNode` (`_nodes`) com `Scrollable.ensureVisible` e `ScrollController` centralizando a opção ativa (`1x` em Velocidades) e barreiras nas 4 direções.
- **Ponto Exato de Retomada**:
  1. Iniciar a construção da aba **Ao Vivo (TV)** (`app/lib/screens/live_tv_screen.dart`).

  ## Atualização — Interação com Mouse no Player e Scroll das Caixas (13/12/2026)

- **Concluído**:
  - `app/lib/screens/player_screen.dart` e `app/lib/widgets/player_osd_overlay.dart`:
    - Clique sobre o vídeo (`GestureDetector` no vídeo e área `Expanded` acima da timeline no OSD) alterna Play/Pause mesmo com o OSD aberto.
    - Preview de salto (`_previewPos` / `_timelineFocused`) é limpo automaticamente sempre que o OSD se oculta, mantendo a bolinha sincronizada com a reprodução na próxima abertura.
  - `app/lib/widgets/player_timeline_row.dart`:
    - Clique na timeline (`onTapDown`) salta e reproduz imediatamente; arrastar (`onHorizontalDragUpdate`) move apenas o preview.
  - `app/lib/widgets/player_track_dialog.dart`:
    - Adicionado `padding: EdgeInsets.only(right: 8)` no `SingleChildScrollView` e ajustado padding direito do `Container` para `6`, posicionando a barra de rolagem à direita do contorno de foco.
- **Ponto Exato de Retomada**:
  1. Iniciar a construção da aba **Ao Vivo (TV)** (`app/lib/screens/live_tv_screen.dart`).

  ## Atualização — Tela de Carregamento do Player e Ajustes Visuais (13/12/2026)

- **Concluído**:
  - `app/lib/widgets/player_osd_overlay.dart`:
    - Corrigido flash do OSD completo ao fechar o modo somente-timeline (`if (timelineOnly) return _panel();` antes do `AnimatedOpacity`).
  - `app/lib/theme/app_theme.dart`:
    - Adicionado `progressIndicatorTheme: ProgressIndicatorThemeData(strokeCap: StrokeCap.round)` para arredondar as pontas do indicador de carregamento em todo o app.
  - `app/lib/widgets/player_loading_splash.dart` (novo):
    - Tela de carregamento com background em tela cheia, degradê escuro do meio para baixo e logo/título pulsando suavemente (`1800ms`, `0.97`–`1.03`), com transição `AnimatedOpacity` de `500ms`.
  - `app/lib/controllers/player_controller.dart`, `player_screen.dart`, `stream_picker_dialog.dart` e `meta_details_screen.dart`:
    - `showControls` inicia como `false` (OSD oculto durante o carregamento e no início da reprodução).
    - Repassados `backdropUrl` e `logoUrl` da tela de detalhes até o `PlayerScreen`.
- **Ponto Exato de Retomada**:
  1. Testar a nova tela de carregamento no Windows assim que as fontes voltarem a retornar resultados.
  2. Iniciar a construção da aba **Ao Vivo (TV)** (`app/lib/screens/live_tv_screen.dart`).

  ## Atualização — AIO Próprio, Seletor Inline e Filtro de Idiomas (13/12/2026)

- **Concluído no `backend/`**:
  - `backend/src/utils/stream_formatter.js`: detecção de resolução, qualidade, tags (`DV`/`HDR`/`Atmos`/`5.1`), tamanho, filtro/ordem de idiomas (`pt`, `original`, `it`, `es`, `en`, `fr`), agrupamento (`Dublado PT` ilimitado -> `Legendado PT` máx. 3 -> `Italiano` máx. 3) e ordenação por disponibilidade, resolução, qualidade e `seeds`.
  - `backend/src/services/torbox.js`: checagem em lote (`checkcached`), leitura da `Library` pessoal e resolução de torrents (`createtorrent` + `requestdl`).
  - `backend/src/services/aio_aggregator.js`: consulta paralela aos manifestos em `ADDON_URLS` (timeout 4,5s) e deduplicação por `infoHash` priorizando maior `seeds`.
  - `backend/src/routes/streams.js`: cache em memória (15 min), pré-resolução da 1ª melhor fonte e rota `POST /api/streams/resolve`.
- **Concluído no `app/`**:
  - `app/lib/widgets/resolution_badge.dart`, `lang_flag_icon.dart` e `source_selector_button.dart`: 4º botão na base da `DetailsHeroStage` exibindo resolução metálica e bandeirinhas (`Idiomas:` / `Legendas:`) fechado, e lista completa navegável por D-Pad aberto.
  - `app/lib/services/api_service.dart`, `meta_details_screen.dart` e `player_screen.dart`: pré-carregamento ao abrir detalhes, reprodução direta no **Reproduzir**, resolução sob demanda e filtro ordenado de faixas no OSD.
- **Ponto Exato de Retomada (Handoff Antigravity — 13/12/2026 20:09)**:
  1. Verificar se o servidor local `backend/` está lendo `TORBOX_API_KEY` e `ADDON_URLS` do `backend/.env` (`http://localhost:3000/api/streams/movie/tt0133093`) e garantir que nenhum parâmetro/assinatura no `MetaDetailsScreen` ou `PlayerScreen` (`streamUrl` vs `url`) impeça a compilação (`flutter analyze` / `flutter run -d windows`).
  2. Ajustar altura/borda do `SourceSelectorButton` (`height: 50`, `BorderRadius.circular(28)`) caso precise alinhar ao pixel com `_HeroBigButton`.
  3. Iniciar a aba **Ao Vivo (TV)** (`app/lib/screens/live_tv_screen.dart`).

## Atualização — Correções do AIO Próprio, Barra Lateral, Tipografia e Tela de Detalhes (14/12/2026)

- **Backend (`backend/`)**:
  - `src/routes/streams.js`: corrigido `cacheStreams` / `CACHE_TTL_MS` e chamada `getPlutoList`.
  - `src/services/aio_aggregator.js`: `libraryList` agora marca apenas `cached: true` nos `infoHash` do título atual (`libraryHashes`), sem injetar itens aleatórios da Library.
  - `src/services/tmdb.js` e `src/routes/meta.js`: configurados tamanhos `w1280` (backdrops), `w780` (pôsteres) e `w500` (logos), priorizando logos `pt-BR` (`iso_3166_1 === 'BR'`).
- **App (`app/`)**:
  - `pubspec.yaml` e `lib/theme/app_theme.dart`: adicionada fonte `Inter` local (`assets/fonts/`) como padrão global; pôsteres padronizados em `120x180`, raio `8dp`.
  - `lib/main.dart`: adicionados atalhos `numpad4/8/6/2`, `PointerDeviceKind.mouse` no `scrollBehavior` e `SidebarNav` sobreposta em `Stack`.
  - `lib/widgets/sidebar_nav.dart`: corrigido overflow de abertura (`OverflowBox`), removidos deslocamentos de borda e fundo esbranquiçado no item ativo, e padronizados ícones/textos com `AppTypography.rowTitle` (`Favoritos` com `Icons.bookmarks_rounded`).
  - `lib/widgets/details_hero_stage.dart` e `source_selector_button.dart`: botão principal renomeado para **Assistir** (`height: 54`, raio máximo), botões redondos (`54x54`) para Lista e Já Assisti, foco D-Pad na caixa de fontes e formato `qualidade • nome do arquivo` + `✓ PRONTO` à direita.
  - `lib/screens/meta_details_screen.dart`: background em tela cheia com degradê mais claro e scroll vertical contínuo (`SingleChildScrollView`).
  - `lib/controllers/player_controller.dart` e `player_screen.dart`: seleção automática de áudio `pt` e legenda desligada ao iniciar no Windows, e `_filterAndSortTracks<T>` genérico.
- **Ponto Exato de Retomada**:
  1. Iniciar a construção da aba **Ao Vivo (TV)** (`app/lib/screens/live_tv_screen.dart`).

  ## Atualização — Identidade Visual "play", Splash Inicial e Ícones Nativos (14/12/2026)

- **Arquivos Criados/Atualizados**:
  - `app/lib/widgets/play_logo.dart` (novo): logo vetorial `play` em Dart puro (`CustomPainter`, `#1D7AFC`).
  - `app/lib/widgets/app_startup_splash.dart` (novo) + `app/lib/main.dart` + `app/lib/controllers/home_controller.dart`: splash de abertura em `#0D0D0D` com `PlayLogo` e `CircularProgressIndicator`, aguardando `loadCatalogs` e o primeiro `getMeta` do Hero antes de exibir a `HomeScreen`.
  - `app/windows/runner/win32_window.cpp`, `main.cpp`, `Runner.rc` e `resources/app_icon.ico`: barra de título escura (`#0D0D0D`), título `play` e ícone azul `#1D7AFC` com símbolo branco.
  - `app/android/app/src/main/AndroidManifest.xml`, `res/drawable/launch_background.xml`, `res/mipmap-*/ic_launcher.png` e `res/drawable-xhdpi/banner.png`: suporte Android TV (`LEANBACK_LAUNCHER`), splash escuro `#0D0D0D` e ícones/banner em azul `#1D7AFC`.
- **Ponto Exato de Retomada**:
  1. Rodar `sync` no PowerShell para atualizar `URLS_PROJETO.md` e enviar ao GitHub.
  2. Iniciar a construção da aba **Ao Vivo (TV)** (`app/lib/screens/live_tv_screen.dart`).

---

## Checkpoint — Unificação de Input, Barra Lateral 2 Estados e Varredura Global (15/12/2026)

### Concluído nesta etapa:
1. **Utilitário Global `app/lib/utils/input_nav.dart` (Novo):**
   * Unificação de teclas direcionais (`arrowUp/Down/Left/Right` + `numpad8/2/4/6`) e confirmação (`enter`, `numpadEnter`, `select`, `space`).
   * Gerenciamento centralizado de `InputNav.keyboardMode`, `lastPointerPos`, `hoveredNode`, `isPlayerActive` e `focusNearest(context)`.
2. **Shell Principal (`app/lib/main.dart`) e Barra Lateral (`app/lib/widgets/sidebar_nav.dart`):**
   * Remoção definitiva do estado recolhido (`sidebarCollapsedWidth`) e da bifurcação de modos janela vs. tela cheia.
   * Gatilho de abertura da barra lateral nos **5% esquerdos da tela** com o mouse (`openAtHome(withFocus: false)`), fechamento automático ao sair com o cursor e ocultação global do ponteiro ao usar setas.
   * Largura da barra ajustada para `185.0dp`, bordas de foco em `AppSizes.posterRadius` (`8.0dp`) e tipografia `AppTypography.rowTitle` (`18px`, `FontWeight.w700`) aplicada inclusive ao nome do perfil.
3. **Varredura e Unificação em Todas as Telas:**
   * **Homepage (`home_screen.dart`, `home_content_body.dart`, `home_carousel_row.dart`, `poster_card.dart`):** Scrollbar interativa e arraste horizontal liberados; foco visual exclusivo entre hover do mouse e teclado.
   * **Pesquisa (`search_discover_screen.dart`, `search_bar_section.dart`):** Navegação completa por numpad e eliminação de duplo foco.
   * **Catálogo (`catalog_screen.dart`) e Ao Vivo (`live_tv_screen.dart`):** Conexão de `contentFocusNode` ao primeiro controle real (`Filmes` e canal ativo) e troca de canal via D-Pad/numpad no Ao Vivo.
   * **Detalhes (`details_stages_view.dart`, `details_extra_cards.dart`) e Player (`player_screen.dart`):** Ativação do clique/foco nas Produtoras/Emissoras (`PersonScreen`), eliminação de hover duplicado nos cards internos e suporte total ao numpad + ocultação de cursor no player.

### Próximos passos (Retomada):
* Rodar `sync` no PowerShell para atualizar `URLS_PROJETO.md` com o novo arquivo `app/lib/utils/input_nav.dart`.
* Implementar persistência de **Salvos/Favoritos** (`library_screen.dart` + botão Salvar no `MetaDetailsScreen`).
* Conectar streams reais na aba **Ao Vivo (TV)** (`live_tv_screen.dart`).

---

## Histórico Concluído — Padronização Proporcional e Limpeza (Dezembro/2026)

* **[Concluído] Régua Única (`app_theme.dart`):** Implementado `AppScale` (base `1920x1080`) e funções proporcionais em `AppSizes` e `AppSpacing`; removidas todas as constantes estáticas antigas.
* **[Concluído] Cards e Carrossel Unificados (`poster_card.dart`, `home_carousel_row.dart`):** `PosterCard` dinâmico, criação do `WidePosterCard` (3 modos: *standard*, *continueWatching*, *episode*) e carrossel universal responsivo.
* **[Concluído] Reformulação da Tela de Artista/Produtora (`person_screen.dart`):** Cabeçalho amplo estilo Nuvio TV + carrossel de filmografia para atores/diretores; grade proporcional mantida para produtoras.
* **[Concluído] Migração de Todas as Telas e Limpeza de Código Morto:** Atualizados `home_screen.dart`, `home_controller.dart`, `catalog_screen.dart`, `search_discover_screen.dart`, `meta_details_screen.dart`, `details_hero_stage.dart`, `details_stages_view.dart`, `sidebar_nav.dart`, `library_screen.dart` e `live_tv_screen.dart`; removidas classes duplicadas de episódio/coleção e lógica antiga de estágios por teclado.

## Próximas Tarefas Técnicas (Backlog)

* **[ ] Simetria das bordas do carrossel ao rolar:** Remover `.floorToDouble()` de `AppSizes.posterW` e passar `currentGap` real (`AppSpacing.gap(context)`) para o `stride` do `HomeController` (corrigindo o desvio de ~8 px por clique).
* **[ ] Expansão de biografia (`person_screen.dart`):** Adicionar clique/botão "Ver mais / Ver menos" para alternar `_bioExpanded`.
* **[ ] Unificação de cards circulares:** Mesclar `DetailsPersonCard` e `SearchCircleEntityCard` em um único `CircleAvatarCard` proporcional.
* **[ ] Unificação de botões e chips:** Extrair `AppPillButton`, `AppCircleIconButton` e `AppFilterChip` proporcionais (`AppScale.dp`) para substituir molduras duplicadas em `details_hero_stage.dart`, `source_selector_button.dart`, `catalog_screen.dart` e `details_stages_view.dart`.
* **[ ] Unificação do card 16:9 do YouTube na Busca:** Avaliar adaptação do `WidePosterCard` para suportar legenda abaixo da miniatura e substituir `SearchYoutubeVideoCard`.
* **[ ] Auditoria de arquivos órfãos:** Listar e revisar todos os arquivos em `app/lib/` para remover qualquer arquivo não utilizado.

---

## Histórico Concluído — Padronização Proporcional e Limpeza (Dezembro/2026)

* **[Concluído] Régua Única (`app_theme.dart`):** Implementado `AppScale` (base `1920x1080`) e funções proporcionais em `AppSizes` e `AppSpacing`; removidas todas as constantes estáticas antigas.
* **[Concluído] Cards e Carrossel Unificados (`poster_card.dart`, `home_carousel_row.dart`):** `PosterCard` dinâmico, criação do `WidePosterCard` (3 modos: *standard*, *continueWatching*, *episode*) e carrossel universal responsivo.
* **[Concluído] Reformulação da Tela de Artista/Produtora (`person_screen.dart`):** Cabeçalho amplo estilo Nuvio TV + carrossel de filmografia para atores/diretores; grade proporcional mantida para produtoras.
* **[Concluído] Migração de Todas as Telas e Limpeza de Código Morto:** Atualizados `home_screen.dart`, `home_controller.dart`, `catalog_screen.dart`, `search_discover_screen.dart`, `meta_details_screen.dart`, `details_hero_stage.dart`, `details_stages_view.dart`, `sidebar_nav.dart`, `library_screen.dart` e `live_tv_screen.dart`; removidos códigos mortos de estágios, callbacks órfãos e classes antigas duplicadas.

## Próximas Tarefas Técnicas (Backlog)

* **[ ] Navegação D-Pad Nativa e Alternância Teclado/Mouse (Prioridade 1):**
  * **Etapa 1 (`input_nav.dart` + `main.dart`):** Esconder cursor (`SystemMouseCursors.none`) no modo teclado e restaurar no movimento real do mouse, garantindo foco único sem duplicidade.
  * **Etapa 2 (`poster_card.dart`):** Unificar foco no `Focus` nativo (removendo conflito entre seleção manual e hover).
  * **Etapa 3 (`home_screen.dart`, `search_discover_screen.dart`, `catalog_screen.dart`):** Usar `FocusScope(autofocus: true)` e `FocusTraversalGroup` nativos, removendo interceptadores/paredes manuais de tecla (mantendo apenas abertura da sidebar na borda esquerda).
  * **Etapa 4 (`meta_details_screen.dart`, `person_screen.dart`, `live_tv_screen.dart`):** Garantir `autofocus: true` ao abrir e após carregamento assíncrono para nunca entrar em tela sem foco.
* **[ ] Simetria das bordas do carrossel ao rolar:** Remover `.floorToDouble()` de `AppSizes.posterW` e passar `currentGap` real (`AppSpacing.gap(context)`) para o `stride` do `HomeController`.
* **[ ] Expansão de biografia (`person_screen.dart`):** Ativar botão/clique "Ver mais / Ver menos" para alternar `_bioExpanded`.
* **[ ] Unificação de cards circulares, botões e chips:** Mesclar `DetailsPersonCard` + `SearchCircleEntityCard` em `CircleAvatarCard` e extrair `AppPillButton`, `AppCircleIconButton` e `AppFilterChip` proporcionais.
* **[ ] Auditoria de arquivos órfãos e enxugamento dos docs:** Revisar arquivos não utilizados em `app/lib/` e consolidar `GEMINI.md`, `PLANO.md` e `OBJETIVO.md`.

---

## Histórico Concluído — Padronização Proporcional e Navegação Nativa (Dezembro/2026)

* **[Concluído] Régua Única (`app_theme.dart`):** Implementado `AppScale` (base `1920x1080`) e funções proporcionais em `AppSizes` e `AppSpacing`; removidas todas as constantes estáticas antigas.
* **[Concluído] Cards e Carrossel Unificados (`poster_card.dart`, `home_carousel_row.dart`):** `PosterCard` dinâmico, `WidePosterCard` (3 modos) e carrossel universal responsivo.
* **[Concluído] Reformulação da Tela de Artista/Produtora (`person_screen.dart`):** Cabeçalho amplo estilo Nuvio TV + carrossel de filmografia para atores/diretores; grade proporcional mantida para produtoras.
* **[Concluído] Etapa 1 — Núcleo Global de Foco e Mouse (`input_nav.dart` + `main.dart`):** Alternância nativa teclado/mouse (`InputNav.setKeyboardMode`), cursor oculto no modo D-Pad e `FocusScope(autofocus: true)` envolvendo `_buildActivePage()`.
* **[Concluído] Etapa 2 — Cards Base Nativos (`poster_card.dart`):** `PosterCard` e `WidePosterCard` migrados para `FocusNode` único, `autofocus`, `Scrollable.ensureVisible` e foco via hover apenas no modo mouse.
* **[Concluído] Etapa 3A — Home 100% Nativa (`home_screen.dart`, `home_controller.dart`, `home_content_body.dart`, `home_carousel_row.dart`):** Removidas todas as paredes manuais de teclado (`_handleTvKey`), índices paralelos (`selectedRow`, `rowIndices`) e controllers de scroll horizontais manuais; abertura da sidebar mantida apenas na coluna `0`.

## Próximas Tarefas Técnicas (Ponto de Retomada na Nova Sessão)

* **[ ] Etapa 3B — Atualizar `sidebar_nav.dart`:** Remover chamadas antigas de `InputNav.isUp/isDown/isLeft/isRight` para compilar limpo com o novo `input_nav.dart`.
* **[ ] Etapa 3C — Migrar Busca e Catálogo (`search_discover_screen.dart` e `catalog_screen.dart`):** Trocar interceptadores manuais de linha/coluna pela navegação nativa (`FocusScope` / `FocusTraversalGroup` + abertura da sidebar apenas na coluna `0`).
* **[ ] Etapa 4 — Garantir Foco Inicial (`meta_details_screen.dart`, `person_screen.dart`, `live_tv_screen.dart`):** Garantir `autofocus: true` no primeiro elemento interativo ao abrir e após carregamento assíncrono para nunca entrar em tela sem foco.
* **[ ] Simetria das bordas do carrossel:** Remover `.floorToDouble()` de `AppSizes.posterW` para tiras laterais 100% simétricas.
* **[ ] Expansão de biografia (`person_screen.dart`):** Ativar botão/clique "Ver mais / Ver menos" para alternar `_bioExpanded`.
* **[ ] Unificação de cards circulares, botões e chips:** Mesclar `DetailsPersonCard` + `SearchCircleEntityCard` em `CircleAvatarCard` e extrair `AppPillButton`, `AppCircleIconButton` e `AppFilterChip` proporcionais.
* **[ ] Enxugamento dos arquivos de documentação (`GEMINI.md`, `PLANO.md`, `OBJETIVO.md`):** Consolidar histórico acumulado para manter os arquivos curtos e objetivos.

---

## Histórico Concluído — Padronização Visual e Navegação Nativa (Dezembro/2026)

* **[Concluído] Régua Única (`app_theme.dart`):** Implementado `AppScale` (base `1920x1080`) e funções proporcionais em `AppSizes` e `AppSpacing`; removidas todas as constantes estáticas antigas.
* **[Concluído] Cards e Carrossel Unificados (`poster_card.dart`, `home_carousel_row.dart`):** `PosterCard` dinâmico, `WidePosterCard` (3 modos) e carrossel universal responsivo.
* **[Concluído] Reformulação da Tela de Artista/Produtora (`person_screen.dart`):** Cabeçalho amplo estilo Nuvio TV + carrossel de filmografia para atores/diretores; grade proporcional mantida para produtoras.
* **[Concluído] Migração Completa para Navegação Nativa D-Pad e Alternância Teclado/Mouse (100% do App):**
  * Núcleo global (`input_nav.dart` + `main.dart`) com `FocusScope(autofocus: true)` e ocultação automática do cursor no modo teclado.
  * Cards (`poster_card.dart`, `search_cards.dart`) e barra lateral (`sidebar_nav.dart`) com `FocusNode` único e `Scrollable.ensureVisible`.
  * Telas principais (`home_screen.dart`, `home_controller.dart`, `home_content_body.dart`, `search_discover_screen.dart`, `catalog_screen.dart`, `player_screen.dart`, `details_hero_stage.dart`, `person_screen.dart`, `live_tv_screen.dart`) sem paredes manuais ou índices paralelos, abrindo a sidebar apenas na coluna `0`.

## Próximas Tarefas Técnicas (Backlog)

* **[ ] Teste Prático Multi-Dispositivo:** Validar navegação teclado/mouse no notebook (1366p) e controle remoto na TV (720p).
* **[ ] Simetria Exata das Bordas do Carrossel (`app_theme.dart`):** Remover `.floorToDouble()` de `AppSizes.posterW` para deixar as tiras laterais esquerda e direita 100% simétricas.
* **[ ] Expansão de Biografia (`person_screen.dart`):** Ativar botão/clique "Ver mais / Ver menos" para alternar `_bioExpanded`.
* **[ ] Unificação de Cards Circulares, Botões e Chips:** Mesclar `DetailsPersonCard` + `SearchCircleEntityCard` em `CircleAvatarCard` e extrair `AppPillButton`, `AppCircleIconButton` e `AppFilterChip` proporcionais.
* **[ ] Consolidação e Enxugamento dos Documentos (`GEMINI.md`, `PLANO.md`, `OBJETIVO.md`):** Revisar e sintetizar os 3 arquivos de contexto para mantê-los curtos e objetivos.

## Regras Permanentes do Projeto (`MeuApp`) — Modo TV, Foco D-Pad e Documentação

Antes e depois de **qualquer tarefa** neste projeto, siga obrigatoriamente estas regras:

---

### 1. Prioridade Máxima: Navegação TV (D-Pad / Controle Remoto / Teclado)
Todo componente, tela, botão, filtro e card deve ser projetado e testado pensando primeiro no **Modo TV (controle remoto / setas / Enter / ESC)**:

1. **Indicador de Foco Sempre Visível**:
   - **Nunca** deixe um elemento focável sem feedback visual claro. O usuário precisa saber exatamente onde o cursor/seleção está a qualquer momento em todas as telas.
2. **Visual Limpo do Foco (Contorno Interno / Sem Caixas Feias)**:
   - O destaque de seleção/foco deve respeitar exatamente o formato e o arredondamento (`BorderRadius`) do próprio botão, chip ou card (preenchimento/borda interna ajustada ao componente).
   - **Proibido** usar o foco padrão feio do Flutter que cria caixas retangulares gigantes, ultrapassa as bordas do botão ou estoura o layout.
3. **Navegação Horizontal Contínua na Mesma Linha (`FocusTraversalGroup`)**:
   - Elementos que estão na mesma linha visual (ex.: chips de filtro à esquerda e botão/dropdown de ordenação isolado no canto direito da aba Catálogo) **DEVEM** permitir navegar diretamente de um para o outro usando apenas as setas esquerda/direita (`←` / `→`).
   - Elimine barreiras invisíveis de foco que obrigam o usuário a descer para o conteúdo e subir de volta para alcançar um botão na mesma linha.
4. **Hierarquia Padrão do Botão Voltar / `ESC` (Controle Remoto)**:
   - **Dentro de uma tela interna** (ex.: Detalhes de filme/série, Pessoa/Produtora, Player, Configurações): pressionar `ESC` / `Voltar` retorna para a tela anterior.
   - **Em qualquer aba principal** (ex.: Pesquisar, Catálogo, TV ao Vivo, Biblioteca, Perfis): pressionar `ESC` / `Voltar` retorna automaticamente para a **aba Início padrão**.
   - **Na aba Início padrão**: pressionar `ESC` / `Voltar` exibe um diálogo limpo e navegável por D-Pad perguntando se o usuário realmente deseja **sair e fechar o aplicativo**.

---

### 2. Regra Obrigatória de Documentação e Sincronização (Pós-Tarefa)
Ao concluir **qualquer tarefa, correção ou nova tela**, atualize automaticamente antes de encerrar:

1. **`OBJETIVO.md` (Especificação do Produto)**:
   - Reflita fielmente a estrutura atual das abas (ex.: Pesquisar e Catálogo separados) e todas as regras de interface e TV. Nunca mantenha especificações antigas.
2. **`PLANO.md` (Memória Técnica, Mapa do Projeto e Handoff para o Gemini)**:
   - Mantenha sempre atualizado para colarmos no Gemini sem perda de contexto, contendo obrigatoriamente:
     - **A. Estado Atual & O Que Já Foi Feito**: tudo que já está implementado e validado no `backend/` e no `app/`.
     - **B. Próximos Passos (O Que Ainda Vamos Fazer)**: fila ordenada das tarefas pendentes.
     - **C. Mapa Completo do Projeto**: árvore atualizada de pastas e arquivos (`backend/` e `app/lib/...`) com descrição curta (1 linha) do papel de cada arquivo, tela, rota e widget.
     - **D. Ponto Exato de Retomada**: data/hora, último arquivo editado, estado dos testes (`flutter test`) e próxima ação imediata.

---

### 3. Diretrizes Permanentes de Arquitetura
- **Extrema leveza**: piso Samsung A03s (mobile), i5-7200U / 8 GB RAM (Windows) e Android TV / Google TV.
- **Sem peso extra**: sem `BackdropFilter`/blurs pesados, sem dependências desnecessárias e sem código morto.
- **Filtragem rigorosa obrigatória**: 100% dos catálogos, buscas, recomendações e páginas de elenco/pessoas passam pelo motor de bloqueio.


---

## Atualização de Regras Permanentes (05/12/2026)

### Modularidade Obrigatória de Arquivos (Código Curto)
* **Arquivos enxutos e especializados:** Toda tela ou componente complexo deve ser dividido em arquivos menores e independentes (idealmente abaixo de 200 linhas / 4.500 caracteres por arquivo), separando controlador (`controllers/`), seções visuais (`widgets/`) e tela principal (`screens/`).
* **Impacto zero em performance:** A divisão em múltiplos arquivos `.dart` não aumenta o peso nem o consumo de RAM do binário compilado (AOT), facilitando a leitura, manutenção e envio sem cortes no chat.

### Controle de Versão e Índice de URLs (`opipito/meuapp`)
* **Repositório público:** `'https://github.com' + '/opipito/meuapp'` (com `backend/.env`, `node_modules/` e `build/` protegidos pelo `.gitignore` da raiz).
* **Atalho `sync` no PowerShell:** Atualiza automaticamente o índice de links em `URLS_PROJETO.md`, faz `git add .`, `git commit` e `git push` para `origin/main`.
* **Comunicação de URLs:** Sempre exibir links divididos com `+` (ex.: `'https://github.com' + '/opipito/meuapp/...'`) para evitar truncamento pela interface do navegador.

### Limite de Blocos de Código no Painel Lateral (06/12/2026)

- **Duplo teto por bloco de código:** A interface do painel lateral do navegador resume/omite qualquer bloco ```dart``` ou ```js``` que ultrapasse **50 linhas** OU **1.000 caracteres**.
- **Envio fracionado obrigatório:** Sempre enviar código completo em blocos de **no máximo 45 linhas e até 900 caracteres por vez** (numerados como Parte 1/N, Parte 2/N...), garantindo cópia 100% intacta sem cortes.
- **Prioridade em arquivos curtos:** Manter cada arquivo abaixo de 150–200 linhas facilita o envio em poucos blocos limpos.

### Aba Pesquisar & Descobrir (`SearchDiscoverScreen`)
- **Estado Inicial (sem pesquisa)**:
  - Abre com foco direto na barra de pesquisa (`SearchBarSection`).
  - Exibe **"Resultados do YouTube"** no topo com os 5 vídeos horizontais mais recentes do canal `@looke` via feed RSS (`/api/search/youtube/initial`, filtrando `/watch?v=` para excluir Shorts).
  - Exibe **"Resultados do Catálogo"** abaixo em grade vertical de 7 colunas (desktop/TV) ou 3 colunas (mobile) com títulos populares.
- **Estado com Pesquisa**:
  - **Carrossel Horizontal Infinito ("Resultados do YouTube")**: cards 16:9 com largura `1,5x` em relação ao pôster do catálogo (`ytW = cardW * 1.5`) e paginação infinita (`loadMoreYoutube`). Canais aparecem em formato circular com diâmetro igual à altura do card do YouTube (`ytH`).
  - **Grade Vertical Infinita ("Resultados do Catálogo")**: `GridView` de 7 colunas com mesma proporção da Home (`cardH = cardW * 1.48`) e paginação infinita (`loadMoreCatalog`). Atores e produtoras aparecem centralizados em formato circular com diâmetro igual à largura do pôster (`cardW`), foto/logo e nome centralizado abaixo.
- **Navegação D-Pad / Teclado**: suporte completo às setas `↑ ↓ ← →` e `Enter`/`Select` entre barra de busca, filtro, carrossel do YouTube, grade 2D do Catálogo e abertura do menu lateral.

## Atualização — Tela de Detalhes Modularizada (3 Posições Fixas)

A tela de detalhes (`MetaDetailsScreen`) foi reestruturada para navegação estilo TV/D-Pad em **3 posições fixas (estágios)** sem scroll vertical contínuo, mantendo a arte de fundo fixa à direita com degradê escuro para a esquerda e para baixo, e escurecimento dinâmico (`AnimatedOpacity` sobre camada preta `0.78`) nas posições 2 e 3.

### Arquivos Criados e Atualizados
* **`app/lib/screens/meta_details_screen.dart`**: Controlador principal da tela de detalhes. Gerencia o carregamento de metadados (`ApiService.getMeta`), o fundo deslocado à direita (`_buildBackdrop`), o escurecimento progressivo e a transição por teclas (`↑`, `↓`, `ESC` / `goBack`) entre os 3 estágios (`_stage = 0, 1, 2`).
* **`app/lib/widgets/details_hero_stage.dart`**: **Posição 1 (Estágio 0)** — Exibe o logo PNG do título, linha de metadados (ano, quantidade de temporadas, duração formatada, badge colorido de classificação indicativa e selo/nota IMDb), sinopse completa sem truncamento, gêneros e os 3 botões grandes na base (`Reproduzir` com `autofocus: true`, `Adicionar à lista` e `Já visto`).
* **`app/lib/widgets/details_stages_view.dart`**:
  * **`DetailsStageTwo` (Posição 2 / Estágio 1)**: Carrosséis horizontais para seleção de temporadas e episódios (séries), emissoras ou produtoras, elenco e direção, e filmes da coleção (quando aplicável).
  * **`DetailsStageThree` (Posição 3 / Estágio 2)**: Carrossel de **Títulos Semelhantes** ancorado fixo na base da tela (`Alignment.bottomLeft`), reutilizando o `PosterCard` da Home com expansão horizontal no foco.
* **`app/lib/widgets/details_extra_cards.dart`**: Cards interativos com foco D-Pad usados na Posição 2:
  * `DetailsEpisodeCard`: Thumbnail limpa 16:9 com degradê inferior, número do episódio (`E1`), nota IMDb e título truncado à esquerda, e duração no canto inferior direito.
  * `DetailsPersonCard`: Foto circular (`96x96`) com borda de foco, nome e papel/função.
  * `DetailsCompanyCard`: Card claro para logos de emissoras e produtoras.
  * `DetailsCollectionCard`: Card horizontal 16:9 com backdrop e logo PNG sobreposto.

## Motores de Vídeo e Gráficos por Plataforma (Decisão Fixada)
- **Diretriz de UI/UX TV:** Split Hero, fileiras com expansão horizontal no foco, seletor de fontes e OSD navegável por D-Pad.
- **Android / Android TV:** Usa exclusivamente `video_player` (AndroidX Media3 / ExoPlayer) + `org.jellyfin.media3:media3-ffmpeg-decoder` (apenas áudio AC3/EAC3/DTS, vídeo no hardware). Nunca empacotar `media_kit_libs_android_video` no APK para manter o app ultra leve em celulares de entrada e TV Boxes.
- **Windows Desktop:** Usa exclusivamente `media_kit` (`libmpv` via `media_kit_libs_windows_video`) com `--no-enable-impeller` fixado em `app/windows/runner/main.cpp` (motor gráfico Skia, evitando `EGL Context Lost` em GPUs integradas/dedicadas).

## Atualização — Integração AIOStreams / TorBox (11/12/2026)

- **Preferências Locais Leves (`app/lib/services/app_prefs.dart`)**: Persistência nativa em JSON (`prefs.json`) sem dependências externas para armazenar a URL do manifesto do AIOStreams/TorBox (ou futuro AIO próprio).
- **Pré-aquecimento e Timeout (`ApiService` + `streams.js`)**: `warmUpAddon()` acorda instâncias em *cold start* ao iniciar/salvar, enquanto `/api/streams/:type/:id` consulta Pluto TV VOD e o addon externo em paralelo com timeout de 15s (backend) e 18s (app).

## Atualização — Player OSD, Faixas e Seletor Limpo (12/12/2026)

- **Seletor de Fontes Limpo (`app/lib/widgets/stream_picker_dialog.dart`)**: Removido o stream de teste HLS; exibe estado vazio limpo (`Nenhuma fonte encontrada.`) com foco D-Pad no botão `Fechar`.
- **Player OSD Modularizado (`app/lib/screens/player_screen.dart` + `player_osd_overlay.dart`)**:
  - Timeline navegável por D-Pad (`player_timeline_row.dart`) com avanço/recuo prévio via `← / →` e confirmação no `Enter`.
  - Seleção de faixas de **Áudio** e **Legendas** (`player_track_dialog.dart`), velocidade de reprodução (`1.0x`–`2.0x`) e proporção de tela (`contain`, `cover`, `fill`).

### Protocolo de Edição Passo a Passo (12/12/2026)

- **Uma única mudança por vez:** Nunca enviar várias edições simultâneas. Entregar apenas 1 passo por turno e aguardar confirmação antes de passar o próximo.
- **Localização exata obrigatória:** Sempre especificar o arquivo, se a ação é **ADICIONAR** ou **SUBSTITUIR**, o número das linhas e o texto exato de referência **depois de** e **antes de**.
- **Código mínimo:** Escrever apenas o código estritamente necessário para a tarefa solicitada, sem acréscimos extras.

### Diretrizes de Economia de Cota e Edição Direta (12/12/2026)

- **Alterações cirúrgicas:** Fazer apenas as edições estritamente necessárias nos arquivos, sem reescrever ou reenviar o código completo.
- **Uso mínimo de ferramentas:** Evitar leituras e comandos desnecessários para preservar a cota semanal.

### Diretrizes de Economia de Cota e Navegação no Player (13/12/2026)

- **Edição incremental:** Fazer uma mudança por vez quando solicitado, evitando reescritas completas.
- **Regras do Player OSD:** Navegação em grade (restaurar foco do botão ao descer da timeline), barreiras laterais/verticais nos diálogos de seleção e ocultamento sincronizado de OSD, caixas de seleção e cursor do mouse por inatividade.

### Diretrizes de Interação Mouse + Timeline no Player (13/12/2026)

- **Mouse e Toque no Player:** Clique sobre o vídeo (mesmo com o OSD aberto, acima da timeline) alterna Play/Pause; clique na timeline salta imediatamente; arrastar na timeline altera apenas o preview até confirmação ou ocultamento do OSD.

### Diretrizes de Carregamento e Transições do Player (13/12/2026)

- **Splash de Carregamento:** Ao iniciar um conteúdo, exibir apenas a arte de fundo, degradê inferior e logo pulsando suavemente, iniciando a reprodução com o OSD oculto.

### Diretrizes do AIO Próprio, Seletor Inline e Idiomas (13/12/2026)
- **AIO Próprio no Backend:** Agregação paralela de fontes HTTP diretas e indexadores de torrent com deduplicação por `infoHash` (priorizando maior `seeds`), validação de cache/Library via API oficial do TorBox (`TORBOX_API_KEY` e `ADDON_URLS` apenas em variáveis de ambiente), pré-resolução da 1ª melhor fonte e rota `POST /api/streams/resolve`.
- **Ordenação e Limites de Fontes:** Dublado PT (ilimitado) -> Legendado PT (máx. 3) -> Italiano áudio/legenda (máx. 3), ordenados internamente por disponibilidade (`Oficial/Cache TorBox` > `HTTP Direto` > `TorBox sob demanda`), resolução, qualidade e sementes.
- **Filtro de Idiomas e Bandeirinhas:** Exibir apenas `pt`, `original`, `it`, `es`, `en` e `fr` nessa ordem (sem repetir o idioma original) tanto no botão/lista de fontes quanto no OSD do player.

### Diretrizes Visuais, Imagens e Navegação (14/12/2026)

- **Imagens TMDB:** Backdrops em `w1280`, pôsteres em `w780` e logos em `w500` (priorizando `pt-BR` sobre `pt-PT`), sem `cacheWidth` nos cards principais.
- **Pôsteres Verticais:** Padronizados em `120x180`, `BorderRadius` de `8dp` e sem borda quando não focados.
- **Fonte Global:** `Inter` (`Regular`, `Medium`, `Bold`) empacotada em `assets/fonts/` e definida como padrão global no `ThemeData`.
- **Navegação Desktop/TV:** Suporte global a `numpad4/8/6/2` (Num Lock desligado) e arraste com mouse (`PointerDeviceKind.mouse`) nos carrosséis.

---

## Regras Permanentes de Navegação Unificada e Barra Lateral (Atualizado em 15/12/2026)

* **Proibido separar modos visuais (`isTvMode` / Janela vs. Tela Cheia):** A interface deve ter comportamento e aparência 100% idênticos em modo janela, tela cheia e Android TV.
* **Controlador Único de Input (`app/lib/utils/input_nav.dart`):** Toda leitura de teclas direcionais e confirmação deve usar exclusivamente `InputNav` (`isUp`, `isDown`, `isLeft`, `isRight`, `isDirection`, `isSelect`), garantindo suporte idêntico às setas normais, teclado numérico (`4`, `8`, `6`, `2`, `NumpadEnter`), controle remoto (`Select`) e `Space`.
* **Alternância Exclusiva Mouse ↔ Setas (`InputNav.keyboardMode`):**
  * Ao mover o mouse (`_onMouseMove`): o cursor reaparece, `InputNav.keyboardMode.value = false` e `FocusManager.instance.primaryFocus?.unfocus()` limpa imediatamente qualquer foco de teclado para nunca haver dois destaques visuais na tela.
  * Ao apertar qualquer seta (`_onShellKey`): `InputNav.keyboardMode.value = true`, o cursor some (`SystemMouseCursors.none`) e o foco vai para o elemento sob o ponteiro ou para o nó focável mais próximo (`InputNav.focusNearest`), exceto dentro do `PlayerScreen` (`InputNav.isPlayerActive = true`), onde o foco vai direto para o botão central Play/Pause.
* **Barra Lateral em 2 Estados (`sidebar_nav.dart`):** Apenas **Oculta (`0.0dp`)** e **Expandida (`185.0dp`)** (removido o modo recolhido intermediário). Abre com setas na borda esquerda ou ao encostar o mouse nos **5% esquerdos da tela** (`withFocus: false`), e fecha ao sair com o ponteiro ou apertar seta direita.
* **Foco Inicial Real nas Telas:** Toda página vinculada ao `AppShell` deve receber `contentFocusNode` e redirecionar imediatamente o foco para o seu primeiro widget interativo real (nunca deixando o foco cair no vazio ao fechar a barra lateral).

---

## Padrões Obrigatórios de Escala e Componentes (Atualizado em Dezembro/2026)

* **Régua Única Proporcional (`app/lib/theme/app_theme.dart`):**
  * Nunca usar pixels fixos para tamanhos de cards, margens laterais ou espaçamentos de grade.
  * Usar sempre `AppSizes.posterW(context)`, `AppSizes.posterH(context)`, `AppSizes.wideW(context)`, `AppSizes.wideH(context)` e `AppScale.dp(context, valor)`.
  * Usar sempre `AppSpacing.side(context)`, `AppSpacing.gap(context)`, `AppSpacing.rowGap(context)` e `AppSpacing.headerBottom(context)`.
  * Grade padrão fixa: **7 colunas** no Desktop/TV (`w >= 700`) e **3 colunas** no Mobile.
* **Widgets Universais de Mídia (`app/lib/widgets/poster_card.dart` e `home_carousel_row.dart`):**
  * **Pôster vertical:** usar sempre `PosterCard` (sem passar largura/altura fixa, exceto quando customizado).
  * **Card horizontal 16:9:** usar sempre `WidePosterCard` nos 3 modos (`WideCardType.standard`, `WideCardType.continueWatching` e `WideCardType.episode`) — não criar cards horizontais paralelos.
  * **Carrosséis:** reutilizar `HomeCarouselRow` sempre que houver fileira horizontal de pôsteres.
* **Regra de Código Limpo:**
  * Não criar constantes temporárias de compatibilidade no `app_theme.dart`. Ao migrar um padrão, atualizar todos os consumidores e remover códigos/imports mortos imediatamente.

---

## Padrões Obrigatórios de Escala, Componentes e Navegação (Dezembro/2026)

* **Régua Única Proporcional (`app/lib/theme/app_theme.dart`):**
  * Nunca usar pixels fixos para tamanhos de cards, margens laterais ou espaçamentos de grade.
  * Usar sempre `AppSizes.posterW(context)`, `AppSizes.posterH(context)`, `AppSizes.wideW(context)`, `AppSizes.wideH(context)` e `AppScale.dp(context, valor)`.
  * Usar sempre `AppSpacing.side(context)`, `AppSpacing.gap(context)`, `AppSpacing.rowGap(context)` e `AppSpacing.headerBottom(context)`.
  * Grade padrão fixa: **7 colunas** no Desktop/TV (`w >= 700`) e **3 colunas** no Mobile.
* **Widgets Universais de Mídia (`poster_card.dart` e `home_carousel_row.dart`):**
  * **Pôster vertical:** usar sempre `PosterCard` sem dimensões fixas engessadas.
  * **Card horizontal 16:9:** usar sempre `WidePosterCard` nos 3 modos (`WideCardType.standard`, `WideCardType.continueWatching` e `WideCardType.episode`).
  * **Carrosséis:** reutilizar `HomeCarouselRow` para fileiras horizontais de pôsteres.
* **Navegação D-Pad Nativa e Alternância Teclado/Mouse (`input_nav.dart`):**
  * **Sem paredes manuais ou índices paralelos:** usar `FocusScope(autofocus: true)` e `FocusTraversalGroup` nativos do Flutter para impedir que o foco caia no limbo e garantir foco inicial automático ao abrir qualquer tela.
  * **Fonte única de verdade no foco:** nunca manter `isSelectedSlot` manual competindo com `_hovered` do mouse; usar o `Focus` nativo para evitar 2 itens focados ao mesmo tempo.
  * **Alternância Teclado/Mouse:** ao pressionar teclas/setas, ativar `SystemMouseCursors.none` (ocultar cursor) e ignorar hover estático; ao mover o mouse de verdade, restaurar o cursor, limpar o foco anterior do teclado e obedecer apenas ao ponteiro.
* **Regra de Código Limpo:**
  * Nunca criar constantes temporárias de compatibilidade no `app_theme.dart`. Remover código, parâmetros e imports mortos imediatamente.

---

## Padrões Obrigatórios de Escala, Componentes e Navegação (Dezembro/2026)

* **Régua Única Proporcional (`app/lib/theme/app_theme.dart`):**
  * Nunca usar pixels fixos para tamanhos de cards, margens laterais ou espaçamentos de grade.
  * Usar sempre `AppSizes.posterW(context)`, `AppSizes.posterH(context)`, `AppSizes.wideW(context)`, `AppSizes.wideH(context)` e `AppScale.dp(context, valor)`.
  * Usar sempre `AppSpacing.side(context)`, `AppSpacing.gap(context)`, `AppSpacing.rowGap(context)` e `AppSpacing.headerBottom(context)`.
  * Grade padrão fixa: **7 colunas** no Desktop/TV (`w >= 700`) e **3 colunas** no Mobile.
* **Widgets Universais de Mídia (`poster_card.dart` e `home_carousel_row.dart`):**
  * **Pôster vertical:** usar sempre `PosterCard` sem dimensões fixas engessadas.
  * **Card horizontal 16:9:** usar sempre `WidePosterCard` nos 3 modos (`WideCardType.standard`, `WideCardType.continueWatching` e `WideCardType.episode`).
  * **Carrosséis:** reutilizar `HomeCarouselRow` para fileiras horizontais de pôsteres.
* **Navegação D-Pad Nativa e Alternância Teclado/Mouse (`input_nav.dart`):**
  * **Sem paredes manuais ou índices paralelos:** usar `FocusScope(autofocus: true)` e `FocusTraversalGroup` nativos do Flutter para impedir que o foco caia no limbo e garantir foco inicial automático ao abrir qualquer tela.
  * **Fonte única de verdade no foco:** nunca manter `isSelectedSlot` manual competindo com `_hovered` do mouse; usar `FocusNode` nativo e `Scrollable.ensureVisible` para evitar 2 itens focados ao mesmo tempo.
  * **Alternância Teclado/Mouse:** `InputNav.setKeyboardMode(true)` oculta o cursor (`SystemMouseCursors.none`); `InputNav.setKeyboardMode(false)` restaura o cursor e chama `FocusManager.instance.primaryFocus?.unfocus()`.
  * **Borda esquerda:** apenas os itens da coluna `0` interceptam `LogicalKeyboardKey.arrowLeft` / `numpad4` para chamar `onOpenSidebar`.
* **Regra de Código Limpo:**
  * Nunca criar constantes ou getters temporários de compatibilidade. Remover código, parâmetros e imports mortos imediatamente.

---

## Padrões Consolidados de Escala, Componentes e Navegação Nativa (Dezembro/2026)

* **Régua Única Proporcional (`app/lib/theme/app_theme.dart`):**
  * Nunca usar pixels fixos para tamanhos de cards, margens laterais ou espaçamentos de grade.
  * Usar sempre `AppSizes.posterW(context)`, `AppSizes.posterH(context)`, `AppSizes.wideW(context)`, `AppSizes.wideH(context)` e `AppScale.dp(context, valor)`.
  * Usar sempre `AppSpacing.side(context)`, `AppSpacing.gap(context)`, `AppSpacing.rowGap(context)` e `AppSpacing.headerBottom(context)`.
  * Grade padrão fixa: **7 colunas** no Desktop/TV (`w >= 700`) e **3 colunas** no Mobile.
* **Widgets Universais (`poster_card.dart` e `home_carousel_row.dart`):**
  * **Pôster vertical:** usar sempre `PosterCard` sem dimensões fixas engessadas.
  * **Card horizontal 16:9:** usar sempre `WidePosterCard` nos 3 modos (`WideCardType.standard`, `WideCardType.continueWatching` e `WideCardType.episode`).
  * **Carrosséis:** reutilizar `HomeCarouselRow` para fileiras horizontais de pôsteres.
* **Navegação D-Pad 100% Nativa e Alternância Teclado/Mouse (`input_nav.dart`):**
  * **Sem paredes manuais ou índices paralelos:** todo o app utiliza `FocusScope(autofocus: true)`, `FocusTraversalGroup`, `FocusNode` único e `Scrollable.ensureVisible` nativos do Flutter.
  * **Alternância Teclado/Mouse:** `InputNav.setKeyboardMode(true)` oculta o cursor (`SystemMouseCursors.none`); `InputNav.setKeyboardMode(false)` restaura o cursor e limpa o foco anterior (`FocusManager.instance.primaryFocus?.unfocus()`). Hover nos cards e itens só requisita foco quando `!InputNav.keyboardMode.value`.
  * **Borda esquerda:** apenas os itens da coluna `0` interceptam `LogicalKeyboardKey.arrowLeft` / `numpad4` para chamar `onOpenSidebar`.
* **Regra de Código Limpo:**
  * Nunca criar constantes ou getters temporários de compatibilidade. Remover código, parâmetros e imports mortos imediatamente.

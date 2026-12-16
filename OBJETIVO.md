# Objetivo do Projeto — MeuApp

## 1. Visão Geral e Motivação
Construir um aplicativo de streaming próprio, **extremamente leve, rápido e enxuto** (sem funções inativas ou código sobrando), com visual moderno.

O motivo central da criação de um app próprio é **resolver a limitação de filtragem de outros apps**: quando o enriquecimento de dados é ativado, módulos como **páginas de elenco/pessoas, filmografias e recomendações** são gerados diretamente pelo app sem aplicar os filtros do addon, permitindo o vazamento de conteúdo adulto, compilações indevidas (ex.: compilações de nudez cadastradas no TMDB) e recomendações indesejadas.

No **MeuApp**, o enriquecimento visual completo (pôsteres, backgrounds, sinopses, elenco com fotos, produtoras, trailers e recomendações) será mantido, porém **todas as consultas e exibições passarão pelo nosso próprio motor de filtragem rigorosa** (bloqueio de conteúdo adulto, palavras-chave, compilações/títulos indesejados, regiões, produtoras, diretores, etc.), inclusive dentro de:
- Catálogos iniciais;
- Resultados de busca e Descobrir;
- Páginas de detalhes (meta) e recomendações/relacionados;
- Páginas de pessoas (atores, diretores e elenco).

---

## 2. Dispositivos-Alvo e Requisitos de Hardware
O aplicativo precisa ser leve o suficiente para rodar com fluidez em dispositivos modestos e se adaptar a três formatos de interação:

1. **TV Box (controle remoto / D-Pad / interface TV)**:
   - Elsys ETRI02 (Android TV)
   - Xiaomi TV Box S 3ª geração (Google TV 14)
2. **Celulares Android (tela touch / foco em baixo consumo de memória)**:
   - Samsung Galaxy A03s (dispositivo de entrada — referência de leveza)
   - Motorola Moto G35
   - Samsung Galaxy M35
3. **Notebooks Windows (teclado e mouse)**:
   - Samsung Expert X23 (Intel Core i5-7200U, 8 GB RAM, GeForce 920MX, Windows 10) — *máquina principal de desenvolvimento*
   - Samsung Book 2 (Windows 11)

---

## 3. Reprodução de Vídeo (Players)
- **Android / Android TV**: **ExoPlayer (AndroidX Media3)** com extensão de codecs (ex.: FFmpeg / Media3 extensions) para reproduzir qualquer formato mantendo leveza superior ao VLC/Kodi. *(Alternativa a avaliar na arquitetura: `libmpv`.)*
- **Windows**: **mpv (`libmpv`)**, player extremamente leve e potente com suporte a aceleração por hardware e ampla compatibilidade de formatos e streams.

---

## 4. Funcionalidades e Estrutura da Interface

### Barra Lateral (Sidebar) e Abas Principais
- **Pesquisar**: busca direta dividida em duas fileiras (filmes/séries do catálogo filtrados em cima + resultados do YouTube embaixo).
- **Início** *(aba padrão)*: fileiras estilo Netflix, catálogos filtrados e **Continue Assistindo**.
- **Catálogo** *(aba dedicada ao Descobrir)*: filtros em linha única (Filmes/Séries, Gênero, Década, País à esquerda e Ordenação decrescente à direita: Lançamento, Avaliação, Popularidade), com rolagem infinita e grade de pôsteres filtrados.
- **Ao Vivo (TV)**:
  - Grade/lista de canais com **EPG** (guia de programação);
  - **Mini reprodutor ao vivo no canto** para pré-visualizar o canal em execução enquanto o usuário navega pela lista/EPG;
  - Canais via listas **M3U** (Pluto TV, canais abertos brasileiros, canais italianos a adicionar);
  - **Canais ao vivo 24h do YouTube**, escolhidos/curados pelo próprio usuário, integrados na mesma aba de TV.
- **Favoritos** *(Biblioteca)*: itens salvos e progresso do usuário.
- **Perfis e Configurações**: seleção/gerenciamento de perfis e configurações do app na barra lateral (e cabeçalho no mobile).

### Regras de Navegação TV (D-Pad / Controle Remoto / Teclado)
- **Indicador de foco interno e visível**: todo botão, chip, filtro e card exibe borda/destaque interno respeitando seu `BorderRadius`, sem caixas retangulares padrão estourando o layout.
- **Travessia horizontal contínua**: elementos na mesma linha visual (como filtros e ordenação no Catálogo) permitem navegação direta com `←` / `→`.
- **Hierarquia do botão `ESC` / `Voltar`**:
  1. Em telas internas (Detalhes, Pessoa, Perfis, Configurações): volta para a tela anterior.
  2. Em outras abas principais (Pesquisar, Catálogo, Ao Vivo, Favoritos): volta para a aba **Início** padrão.
  3. Na aba **Início** padrão: abre diálogo de confirmação de saída do aplicativo.

### Perfis, Progresso e Nuvem
- **Perfis** separados (preferências, histórico e regras por perfil, se desejado).
- **Continue Assistindo** sincronizado entre dispositivos.
- **Configurações, favoritos, listas de canais e integrações salvas na nuvem** (permitindo trocar de dispositivo sem reconfigurar tudo).

---

## 5. Integrações Planejadas
- **TMDB** (com API key própria + camada rígida de filtragem em catálogos, metas, créditos/pessoas e recomendações).
- **Addons já desenvolvidos em Node.js (GitHub + Vercel)** — aproveitar ou absorver na arquitetura:
  1. Addon de catálogo com filtros (conteúdo adulto, palavras, regiões, diretores, etc.);
  2. Addon com integração VOD da Pluto TV (link direto de reprodução na página do conteúdo);
  3. Addon de canais com listas M3U (Pluto TV, canais abertos BR e canais italianos).
- **Serviço de Debrid**: **TorBox** (com suporte a consulta via **AIOStreams** e/ou integração direta com a API do TorBox e fontes como Torrentio).
- **Pluto TV** (VOD + TV ao vivo).
- **Plex** (mídia/servidor pessoal).
- **YouTube** (trailers, fileira inferior na busca e lives 24h na aba TV).


---

## Marco de Evolução — 05/12/2026

* **Fidelidade Visual ao Modelo Moderno:** Implementada a base proporcional da Tela Inicial inspirada no outro app (grade calculada dinamicamente pela largura da viewport para exibir 7,5 pôsteres por fileira, expansão horizontal do card ativo, Hero dividido com arte alinhada ao topo direito e metadados padronizados em PT-BR).
* **Arquitetura Modular e Versionada:** Projeto estruturado no GitHub (`opipito/meuapp`) com separação clara entre controladores, widgets reutilizáveis e telas, garantindo leveza na execução (Windows, TV Box e Android) e agilidade nas próximas etapas.

## Status Atual da Aba Pesquisar
- **Concluído**: Layout unificado e estável para TV, Desktop e Mobile com títulos fixos **"Resultados do YouTube"** (carrossel horizontal infinito `1,5x` no topo) e **"Resultados do Catálogo"** (grade vertical infinita de 7 colunas abaixo), suporte a entidades circulares com foto e navegação completa via controle remoto (D-Pad).
- **Em Avaliação**: Teclado virtual fixo navegável por D-Pad para o modo Smart TV (`isTvMode`).

## Atualização de Experiência (UX) — Tela de Detalhes

A Tela de Detalhes foi evoluída para oferecer uma experiência cinematográfica otimizada para controle remoto (TV/D-Pad) e desktop, eliminando a rolagem vertical tradicional em favor de **3 estágios fixos na tela**:

1. **Imersão Visual no Topo (Posição 1)**: A arte de fundo permanece limpa e deslocada à direita enquanto as informações essenciais (logo oficial, metadados, classificação indicativa, nota IMDb, sinopse completa e ações principais) ficam organizadas à esquerda e na base, com foco imediato no botão **Reproduzir**.
2. **Exploração Organizada (Posição 2)**: Com um toque para baixo, o fundo escurece suavemente para destacar temporadas e episódios, emissoras/produtoras, elenco com fotos circulares e coleção.
3. **Descoberta Contínua (Posição 3)**: Ao avançar para o último nível, a fileira de **Títulos Semelhantes** aparece ancorada na base da tela mantendo a mesma identidade visual e fluidez dos carrosséis da tela inicial.

## Atualização de Marcos — Player Híbrido Leve & VOD
- **Player Unificado (`UnifiedPlayerController` + `PlayerScreen` + `PlayerOsdOverlay`):** Implementado e validado com reprodução real de VOD no Windows (`libmpv`) e arquitetura pronta para ExoPlayer/Media3 no Android TV.
- **Fluxo de Reprodução:** Tela de Detalhes conectada ao seletor de fontes (`StreamPickerDialog`) e ao player nativo com controles de teclado/D-Pad.

## Atualização de Marcos — Integração TorBox / AIOStreams (11/12/2026)

- **Configuração Dinâmica na Interface (`SettingsScreen`)**: Adicionada opção na tela de Configurações para inserir, editar ou remover a URL de manifesto do **AIOStreams (TorBox)**, preparando o app para migrar facilmente para o futuro **AIO próprio** sem alterar a UI.
- **Reprodução Real via TorBox Validada**: Fluxo completo testado no Windows — o seletor de fontes (`StreamPickerDialog`) une resultados da Pluto TV VOD e do AIOStreams/TorBox, abrindo direto no player nativo (`libmpv`).

## Atualização de Marcos — Controles Avançados do Player (12/12/2026)

- **Controles Completos de Reprodução (OSD TV/Desktop)**: Implementada barra de progresso interativa via controle remoto (com pré-visualização de tempo antes de saltar), além de troca de faixas de **Áudio** e **Legendas**, velocidade (`1.0x` a `2.0x`) e ajuste de tela (`contain`, `cover`, `fill`).
- **Seletor de Fontes em Produção (`StreamPickerDialog`)**: Removido o vídeo de demonstração; agora exibe apenas fontes reais vindas da Pluto TV VOD e do AIOStreams/TorBox.

## Atualização — Detalhes e Metadados no OSD do Player (12/12/2026)

- **Exibição Limpa no Player (`PlayerOsdOverlay`)**:
  - **Filmes**: exibe apenas o título do filme alinhado à esquerda (sem subtítulo da fonte).
  - **Séries/Desenhos e Canais**: exibe o título da série/emissora em cima e `T1:E1 • Nome do Episódio` (ou nome do programa) em tamanho menor abaixo.
- **Episódios Conectados (`MetaDetailsScreen` + `DetailsStageTwo`)**: Clique em qualquer episódio da temporada abre o `StreamPickerDialog` com temporada, número (`ep['episode']`) e título corretos.

## Atualização — Player OSD e Caixas de Seleção Compactas (12/12/2026)

- **Botões e Alinhamento do OSD**: Play/Pause central destacado e alinhado, e grupo de ações à direita alinhado ao timer da timeline.
- **Caixas de Seleção Compactas (4:3)**: Diálogos de **Idiomas**, **Legendas**, **Velocidades** e **Ajustes** posicionados no canto inferior direito acima da timeline, com navegação D-Pad visível, check à esquerda da opção ativa, nomes completos de idiomas e marcação ` (F)` para legendas forçadas.

## Atualização — Experiência Completa do Player (13/12/2026)

- **Navegação TV/Desktop no OSD**: Suporte a `Enter`/`Espaço` desde o início, navegação em grade entre timeline e botões, atalhos `+`/`-` para velocidade (`0.25x` a `2.0x`), modo somente-timeline com `←`/`→` quando o OSD está oculto e ocultamento automático do cursor do mouse por inatividade.
- **Timeline com Buffer**: Exibição simultânea do progresso de reprodução, avanço de buffer em azul claro e marcador circular na posição atual.
- **Caixas de Seleção Sincronizadas**: Diálogos de Idiomas, Legendas, Velocidades e Ajustes integrados ao timer do OSD, com foco D-Pad livre em toda a lista e centralização automática na opção ativa.

## Atualização — Controles de Mouse no Player (13/12/2026)

- **Mouse no Player**: Clique na área do vídeo (com OSD aberto ou fechado) alterna Play/Pause; clique na timeline salta direto para o ponto; arrastar a bolinha pré-visualiza o tempo e retorna à reprodução atual caso o OSD oculte sem confirmação.
- **Caixas de Seleção**: Barra de rolagem posicionada à direita do contorno de foco para manter o visual limpo.

## Atualização — Tela de Carregamento Cinematográfica do Player (13/12/2026)

- **Splash de Carregamento**: Antes do início da reprodução, exibe o background do título em tela cheia com degradê inferior e o logo oficial pulsando suavemente no centro, fazendo transição suave direto para o vídeo sem OSD aberto.
- **Indicador de Carregamento**: `CircularProgressIndicator` global atualizado com pontas arredondadas (`StrokeCap.round`).

## Atualização — AIO Próprio, Seletor Inline de Fontes e Idiomas (13/12/2026)

- **Agregador Próprio Integrado (`backend/`):** Substituída a dependência do AIOStreams externo por agregação direta no backend (`aio_aggregator.js` + `torbox.js` + `stream_formatter.js`), unindo Pluto TV VOD, streams HTTP diretos, TorBox Library e torrents com deduplicação por `infoHash` e checagem de cache oficial.
- **Reprodução Instantânea e Seletor Inline (`DetailsHeroStage` + `SourceSelectorButton`):** Pré-carregamento imediato das fontes ao abrir a página de detalhes com a 1ª melhor opção pré-selecionada para abrir direto no **Reproduzir**, acompanhada do botão/caixa compacto com `ResolutionBadge` metálico e bandeirinhas vetoriais (`Idiomas:` / `Legendas:`).
- **Padronização de Idiomas:** Lista filtrada e ordenada em `pt`, `original`, `it`, `es`, `en` e `fr` (sem duplicar o idioma original) tanto nas fontes quanto nas caixas de Áudio e Legendas do player.

## Atualização — Refinamento Visual Global, Fonte Inter e Detalhes Contínuos (14/12/2026)

- **Identidade Visual Padronizada**: Fonte **Inter** empacotada como padrão global do app, pôsteres verticais `120x180` (`8dp`, sem borda inativa) e barra lateral sobreposta sem empurrar o layout.
- **Tela de Detalhes**: Background em tela cheia com degradê suave, scroll vertical contínuo entre sinopse, episódios/elenco e semelhantes, botão **Assistir** em pílula e ações circulares para Lista e Já Assisti.
- **Mouse e Teclado**: Arraste com mouse habilitado em todos os carrosséis e suporte às setas do teclado numérico (`4, 8, 6, 2`).

## Atualização — Identidade Visual "play", Splash Inicial e Ícones Nativos (14/12/2026)

- **Identidade Visual ("play")**: Aplicativo renomeado para **play** com logo vetorial própria (`PlayLogo` em Dart `CustomPainter` no azul padrão `#1D7AFC`) e splash inicial (`AppStartupSplash`) exibindo logo + `CircularProgressIndicator` sobre o fundo `#0D0D0D`, liberando a tela inicial somente após o carregamento completo dos catálogos e do Hero.
- **Ícones e Janela Nativa**: Barra superior escura no Windows (`#0D0D0D`), splash nativo escuro no Android/TV e ícones/banner (`app_icon.ico`, `ic_launcher.png` e `banner.png` Leanback) gerados em azul `#1D7AFC` com símbolo branco.

---

## Refinos de UX, Tipografia e Navegação Unificada (15/12/2026)

* **Barra Lateral Minimalista (2 Estados):** A barra lateral deixou de ter estado recolhido fixo, permanecendo 100% oculta durante a navegação para maximizar a área útil da tela e expandindo suavemente (`185dp`) tanto pelo D-Pad/teclado quanto ao aproximar o mouse dos **5% esquerdos da tela**.
* **Consistência Visual e Tipográfica:**
  * Padronização de todos os títulos de seção, itens do menu lateral e nome do perfil ativo com `AppTypography.rowTitle` (**18px Bold**, utilizando diretamente a fonte empacotada `Inter_24pt-Bold.ttf`).
  * Arredondamento do foco dos botões da barra lateral alinhado aos pôsteres (`AppSizes.posterRadius = 8.0dp`).
* **Experiência Híbrida Fluida (Controle Remoto, Teclado Numérico e Mouse):**
  * Suporte nativo completo às teclas numéricas (`4`, `8`, `6`, `2` e `NumpadEnter`) em todas as telas e no player.
  * Transição automática entre mouse e setas: o cursor desaparece ao navegar por teclas e o foco inteligente seleciona o card mais próximo da última posição do ponteiro (ou o botão Play/Pause no player).
  * Liberação completa de rolagem/arraste com mouse na Homepage, foco automático direto no primeiro item útil nas abas Catálogo e Ao Vivo, e navegação habilitada para páginas de Produtoras/Emissoras na tela de detalhes.

---

## Evolução de Design e Experiência do Usuário (Dezembro/2026)

* **Consistência Visual Multi-Tela (TV 720p, Notebook 1366p, Desktop 1080p e 4K):**
  * Todo o catálogo agora mantém a mesma proporção visual em qualquer tela (7 pôsteres por linha no Desktop/TV e 3 no Mobile), escalando fontes, margens, espaçamentos e cards em harmonia.
* **Identidade Unificada de Cards 16:9:**
  * Episódios, coleções de filmes e itens de "Continuar Assistindo" compartilham a mesma linguagem visual (bordas arredondadas, foco azul unificado para controle remoto/teclado e mouse, e logos PNG sobrepostas).
* **Experiência Editorial na Página de Artistas:**
  * Atores e diretores ganharam destaque visual inspirado no Nuvio TV, com retrato vertical amplo, biografia legível no topo e filmografia navegável em carrossel horizontal, enquanto produtoras mantêm visualização rápida em grade para grandes catálogos.
* **Próximos Passos de UX:**
  * Alinhamento simétrico perfeito nas duas extremidades dos carrosséis durante a rolagem, leitura completa de biografias longas e padronização visual de todos os botões de ação e filtros do aplicativo.

---

## Evolução de Design e Experiência do Usuário (Dezembro/2026)

* **Consistência Visual Multi-Tela (TV 720p, Notebook 1366p, Desktop 1080p e 4K):**
  * Todo o catálogo mantém a mesma proporção visual em qualquer tela (7 pôsteres por linha no Desktop/TV e 3 no Mobile), escalando fontes, margens, espaçamentos e cards em harmonia.
* **Identidade Unificada de Cards 16:9 e Página de Artistas:**
  * Episódios, coleções e "Continuar Assistindo" compartilham a mesma linguagem visual (`WidePosterCard`), enquanto artistas possuem destaque editorial estilo Nuvio TV com retrato vertical amplo, biografia e filmografia em carrossel.
* **Transição Fluida entre Controle Remoto/Teclado e Mouse (Meta de UX):**
  * **Modo Teclado/TV:** foco instantâneo (`< 16 ms`) sem paredes artificiais ou perda de foco nas bordas/trocas de tela, com cursor do mouse oculto automaticamente.
  * **Modo Mouse (Desktop/Notebook):** ao mover o mouse, o cursor reaparece, o foco antigo do teclado some imediatamente e o app responde exclusivamente ao ponteiro, sem nunca exibir dois itens destacados ao mesmo tempo.

---

## Evolução de Design e Experiência do Usuário (Dezembro/2026)

* **Consistência Visual Multi-Tela (TV 720p, Notebook 1366p, Desktop 1080p e 4K):**
  * Todo o catálogo mantém a mesma proporção visual em qualquer tela (7 pôsteres por linha no Desktop/TV e 3 no Mobile), escalando fontes, margens, espaçamentos e cards em harmonia.
* **Identidade Unificada de Cards 16:9 e Página de Artistas:**
  * Episódios, coleções e "Continuar Assistindo" compartilham a mesma linguagem visual (`WidePosterCard`), enquanto artistas possuem destaque editorial estilo Nuvio TV com retrato vertical amplo, biografia e filmografia em carrossel.
* **Transição Fluida entre Controle Remoto/Teclado e Mouse (Meta de UX):**
  * **Modo Teclado/TV:** foco instantâneo (`< 16 ms`) sem paredes artificiais ou perda de foco nas bordas/trocas de tela, com cursor do mouse oculto automaticamente.
  * **Modo Mouse (Desktop/Notebook):** ao mover o mouse, o cursor reaparece, o foco antigo do teclado some imediatamente e o app responde exclusivamente ao ponteiro, sem nunca exibir dois itens destacados ao mesmo tempo.

---

## Evolução de Design e Experiência do Usuário (Dezembro/2026)

* **Consistência Visual Multi-Tela (TV 720p, Notebook 1366p, Desktop 1080p e 4K):**
  * Todo o catálogo mantém a mesma proporção visual em qualquer tela (7 pôsteres por linha no Desktop/TV e 3 no Mobile), escalando fontes, margens, espaçamentos e cards em harmonia.
* **Identidade Unificada de Cards 16:9 e Página de Artistas:**
  * Episódios, coleções e "Continuar Assistindo" compartilham a mesma linguagem visual (`WidePosterCard`), enquanto artistas possuem destaque editorial estilo Nuvio TV com retrato vertical amplo, biografia e filmografia em carrossel.
* **Navegação Nativa Instantânea e Alternância Fluida Teclado/Mouse (Concluído):**
  * **Modo Teclado/TV:** navegação nativa em `< 16 ms`, sem paredes artificiais ou perda de foco nas bordas/trocas de tela, com cursor do mouse oculto automaticamente durante o uso das setas (inclusive no player).
  * **Modo Mouse (Desktop/Notebook):** ao mover o mouse, o cursor reaparece, o foco antigo do teclado some imediatamente e o app responde exclusivamente ao ponteiro, sem nunca exibir dois itens destacados ao mesmo tempo.

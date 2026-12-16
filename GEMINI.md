Regras Permanentes do Projeto — play

## 1. Prioridade Máxima: Navegação TV (D-Pad) e Híbrida (Teclado/Mouse)
- **Foco Nativo e Visível**: Usar exclusivamente FocusScope, FocusTraversalGroup, FocusNode e Scrollable.ensureVisible nativos do Flutter. Nunca criar índices paralelos de seleção ou paredes manuais de tecla.
- **Visual do Foco**: Contorno interno respeitando exatamente o BorderRadius do componente, sem caixas retangulares estourando o layout.
- **Alternância Teclado ↔ Mouse (InputNav)**:
	• Ao pressionar setas/teclado numérico (4/8/6/2) ou controle remoto: ativar modo teclado e ocultar o cursor (SystemMouseCursors.none).
	• Ao mover o mouse: restaurar o cursor e limpar o foco anterior (FocusManager.instance.primaryFocus?.unfocus()), evitando dois destaques simultâneos.
- **Barra Lateral (sidebar_nav.dart)**: Apenas 2 estados (Oculta 0dp e Expandida 185dp). Abre via seta esquerda na coluna 0 ou aproximando o mouse nos 5% esquerdos da tela.
- **Hierarquia ESC / Voltar**: Telas internas voltam para a anterior -> Abas principais voltam para Início -> Na aba Início, abre diálogo de confirmação de saída.

## 2. Escala, Widgets e Estilo
- **Régua única (`app_theme.dart`)**: nunca usar pixels fixos; usar `AppSizes`, `AppSpacing` e `AppScale.dp(context, v)`. Grade fixa: **7 colunas** (Desktop/TV `w >= 700`) e **3** (Mobile).
- **Widgets universais**: usar sempre `PosterCard`, `WidePosterCard` (`standard`, `continueWatching`, `episode`) e `HomeCarouselRow`.
- **Visual**: fonte global `Inter`, pôsteres com `BorderRadius` de `8dp` (sem borda inativa) e imagens TMDB em `w1280` (backdrop), `w780` (pôster) e `w500` (logo `pt-BR`).
- **Leveza e limpeza**: sem `BackdropFilter`/blurs pesados, sem código morto e sem getters/constantes temporárias de compatibilidade.

## 3. Vídeo, Backend e Segurança
- **Players**: `video_player` (Media3/ExoPlayer + extensão FFmpeg apenas para áudio) no Android/TV; `media_kit` (`libmpv`) com `--no-enable-impeller` (Skia) no Windows.
- **Filtragem obrigatória**: 100% dos catálogos, buscas, recomendações e pessoas passam pelo motor de bloqueio com falha segura.
- **AIO & Idiomas**: agregação própria no `backend/` (Pluto VOD, HTTP, TorBox Library/torrents) ordenada por Dublado PT -> Legendado PT (máx. 3) -> Italiano (máx. 3). Idiomas exibidos apenas em `pt`, `original`, `it`, `es`, `en`, `fr`.
- **Segredos e URLs**: chaves apenas em `.env`; exibir URLs no chat divididas com `+` para evitar cortes.

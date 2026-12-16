# Objetivo do Produto — play

## 1. Visão Geral e Filtragem Rigorosa
Criar um aplicativo de streaming leve, rápido e enxuto com interface moderna e identidade visual própria (**play**). Diferente de apps externos onde páginas de elenco e sugestões vazam material indesejado da integração com o TMDb, todas as telas do **play** (início, busca, catálogo, detalhes, semelhantes e artistas) passam por um filtro próprio que bloqueia pornografia, erotismo, nudez e itens indesejados com falha segura.

## 2. Dispositivos-Alvo e Motores de Vídeo
- **TV Box (D-Pad / Controle Remoto)**: Elsys ETRI02 (Android TV) e Xiaomi TV Box S 3ª Geração (Google TV 14).
- **Celulares Android (Touch / Baixa RAM)**: Samsung Galaxy A03s (piso de leveza), Moto G35 e Galaxy M35.
- **Notebooks Windows (Teclado e Mouse)**: Samsung Expert X23 (i5-7200U, 8 GB RAM, GeForce 920MX, Win 10) e Samsung Book 2 (Win 11).
- **Players**: ExoPlayer/Media3 com extensão FFmpeg apenas para áudio no Android/TV; `libmpv` com aceleração de hardware e Skia no Windows.

## 3. Estrutura de Navegação e Abas
- **Barra Lateral (2 estados)**: Oculta (0dp) por padrão; expande (185dp) via seta esquerda na borda ou ao aproximar o mouse nos 5% esquerdos da tela.
- **Início (padrão)**: Split Hero no topo, **Continue Assistindo** e fileiras horizontais proporcionais (7 colunas no Desktop/TV e 3 no Mobile).
- **Pesquisar**: Busca unificada dividida em carrossel horizontal do YouTube (1,5x no topo, iniciando com vídeos recentes do @looke) e grade vertical infinita do catálogo abaixo (incluindo cards circulares para canais e artistas).
- **Catálogo (Descobrir)**: Filtros em linha única (Tipo, Gênero, Década, País e Ordenação à direita) com rolagem infinita.
- **Ao Vivo (TV)**: Grade de canais com EPG, mini reprodutor no canto, listas M3U (Pluto TV, abertos BR e canais italianos) e lives 24h do YouTube.
- **Favoritos & Perfis/Configurações**: Biblioteca salva do usuário, seleção de perfis e sincronização na nuvem.

## 4. Experiência de Uso (TV D-Pad, Teclado e Mouse)
- **Alternância Híbrida Nativa**: Usar setas, teclado numérico (4/8/6/2) ou controle remoto oculta o cursor automaticamente; mover o mouse restaura o cursor e limpa o foco do teclado para nunca haver dois destaques simultâneos.
- **Hierarquia ESC / Voltar**: Telas internas voltam para a anterior -> Abas principais voltam para **Início** -> Na aba **Início**, abre diálogo de confirmação de saída.
- **Telas Internas**:
  - **Detalhes**: Fundo em tela cheia com degradê, scroll contínuo, botão **Assistir** em pílula com reprodução instantânea da melhor fonte, ações circulares (Lista / Já Assisti) e seletor inline de fontes com bandeirinhas.
  - **Artistas e Produtoras**: Destaque editorial para artistas (retrato vertical, biografia e filmografia em carrossel) e grade rápida para produtoras.

## 5. Comportamento do Player e Integrações
- **Carregamento e OSD**: Splash com fundo e logo pulsando suavemente (OSD oculto ao iniciar). Navegação em grade por D-Pad, timeline com barra de buffer e modo somente-timeline com ←/→.
- **Mouse no Player**: Clique no vídeo alterna Play/Pause; clique na timeline salta imediatamente; arrastar faz pré-visualização até confirmar ou ocultar o OSD.
- **Caixas Compactas**: Seleção de Áudio, Legendas (com marcação `(F)` para forçadas), Velocidade (`0.25x` a `2.0x`) e Ajuste de Tela (`Conter`, `Preencher`, `Esticar`).
- **Fontes e Integrações**: TMDB (filtrado), agregador próprio no backend (Pluto TV VOD, HTTP direto e TorBox Library/torrents), listas M3U/EPG, YouTube e sincronização na nuvem.

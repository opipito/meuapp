import 'dart:async';
import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:http/http.dart' as http;
import '../services/api_service.dart';
import '../theme/app_theme.dart';
import '../widgets/nuvio_poster_card.dart';
import 'meta_details_screen.dart';
import 'person_screen.dart';

class SearchDiscoverScreen extends StatefulWidget {
  const SearchDiscoverScreen({super.key});

  @override
  State<SearchDiscoverScreen> createState() => _SearchDiscoverScreenState();
}

class _SearchDiscoverScreenState extends State<SearchDiscoverScreen> {
  final TextEditingController _controller = TextEditingController();
  Timer? _debounce;

  String _selectedFilter = 'Todos';
  final List<String> _filters = const [
    'Todos',
    'Filmes',
    'Séries',
    'Canais',
    'Atores',
    'Produtoras',
  ];

  List<MediaItem> _popularFallback = [];
  List<Map<String, dynamic>> _suggestions = [];
  int _highlightedSuggestion = -1;
  bool _showSuggestions = false;

  bool _searching = false;
  List<Map<String, dynamic>> _youtubeResults = [];
  List<Map<String, dynamic>> _catalogResults = [];

  static const List<String> _fixedYoutubeHandles = [
    '@ieadicara',
    '@coisasqueeusei_',
    '@carolfiorentinooficial',
  ];

  @override
  void initState() {
    super.initState();
    _loadPopularInitial();
  }

  @override
  void dispose() {
    _debounce?.cancel();
    _controller.dispose();
    super.dispose();
  }

  Future<void> _loadPopularInitial() async {
    final list = await ApiService.getCatalog('movie', 'tmdb_populares_filmes');
    if (!mounted) return;
    setState(() => _popularFallback = list);
  }

  void _onQueryChanged(String value) {
    _debounce?.cancel();
    final trimmed = value.trim();
    if (trimmed.isEmpty) {
      setState(() {
        _suggestions = [];
        _showSuggestions = false;
        _youtubeResults = [];
        _catalogResults = [];
      });
      return;
    }

    _debounce = Timer(const Duration(milliseconds: 250), () {
      _fetchSuggestions(trimmed);
    });
  }

  Future<void> _fetchSuggestions(String q) async {
    try {
      final uri = Uri.parse(
        '${ApiService.baseUrl}/api/search/suggest?q=${Uri.encodeQueryComponent(q)}',
      );
      final res = await http.get(uri).timeout(const Duration(seconds: 5));
      if (!mounted || res.statusCode != 200) return;
      final data = jsonDecode(res.body) as Map<String, dynamic>;
      final list = (data['suggestions'] as List<dynamic>? ?? [])
          .cast<Map<String, dynamic>>();
      setState(() {
        _suggestions = list;
        _highlightedSuggestion = -1;
        _showSuggestions = list.isNotEmpty;
      });
    } catch (_) {}
  }

  Future<void> _executeSearch(String query) async {
    final q = query.trim();
    if (q.isEmpty) return;

    setState(() {
      _searching = true;
      _showSuggestions = false;
    });

    try {
      final ytUri = Uri.parse(
        '${ApiService.baseUrl}/api/search/youtube?q=${Uri.encodeQueryComponent(q)}&filter=${Uri.encodeQueryComponent(_selectedFilter)}',
      );
      final catUri = Uri.parse(
        '${ApiService.baseUrl}/api/search?q=${Uri.encodeQueryComponent(q)}&filter=${Uri.encodeQueryComponent(_selectedFilter)}',
      );

      final responses = await Future.wait([
        http.get(ytUri).timeout(const Duration(seconds: 8)),
        http.get(catUri).timeout(const Duration(seconds: 12)),
      ]);

      if (!mounted) return;

      final ytList = responses[0].statusCode == 200
          ? ((jsonDecode(responses[0].body) as Map<String, dynamic>)['items']
                  as List<dynamic>? ??
              [])
              .cast<Map<String, dynamic>>()
          : <Map<String, dynamic>>[];

      final catList = responses[1].statusCode == 200
          ? ((jsonDecode(responses[1].body)
                      as Map<String, dynamic>)['results'] as List<dynamic>? ??
                  [])
              .cast<Map<String, dynamic>>()
          : <Map<String, dynamic>>[];

      setState(() {
        _youtubeResults = ytList;
        _catalogResults = catList;
        _searching = false;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() => _searching = false);
    }
  }

  KeyEventResult _handleSearchKey(FocusNode node, KeyEvent event) {
    if (event is! KeyDownEvent || !_showSuggestions || _suggestions.isEmpty) {
      return KeyEventResult.ignored;
    }
    if (event.logicalKey == LogicalKeyboardKey.arrowDown) {
      setState(() {
        _highlightedSuggestion =
            (_highlightedSuggestion + 1) % _suggestions.length;
      });
      return KeyEventResult.handled;
    }
    if (event.logicalKey == LogicalKeyboardKey.arrowUp) {
      setState(() {
        _highlightedSuggestion = _highlightedSuggestion <= 0
            ? _suggestions.length - 1
            : _highlightedSuggestion - 1;
      });
      return KeyEventResult.handled;
    }
    if (event.logicalKey == LogicalKeyboardKey.enter &&
        _highlightedSuggestion >= 0) {
      final chosen = _suggestions[_highlightedSuggestion]['text'].toString();
      _controller.text = chosen;
      _executeSearch(chosen);
      return KeyEventResult.handled;
    }
    return KeyEventResult.ignored;
  }

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;
    final isCompact = screenWidth < 680;
    final horizontalPad = isCompact
        ? AppSpacing.screenHorizontalCompact
        : AppSpacing.screenHorizontal;

    final hasQuery = _controller.text.trim().isNotEmpty;

    return ListView(
      padding: EdgeInsets.fromLTRB(horizontalPad, 24, horizontalPad, 32),
      children: [
        const Text('Pesquisar', style: AppTypography.heroTitle),
        const SizedBox(height: 16),

        // Barra de pesquisa + Seletor de filtro alinhado à direita
        Row(
          children: [
            Expanded(
              child: Focus(
                onKeyEvent: _handleSearchKey,
                child: TextField(
                  controller: _controller,
                  onChanged: _onQueryChanged,
                  onSubmitted: _executeSearch,
                  style: const TextStyle(
                    fontFamily: AppTypography.fontFamily,
                    color: AppColors.textPrimary,
                  ),
                  decoration: InputDecoration(
                    hintText: 'Pesquisar filmes, séries, canais, atores...',
                    hintStyle: const TextStyle(color: AppColors.textSecondary),
                    prefixIcon: const Icon(
                      Icons.search_rounded,
                      color: AppColors.textSecondary,
                    ),
                    suffixIcon: hasQuery
                        ? IconButton(
                            icon: const Icon(
                              Icons.close_rounded,
                              color: AppColors.textSecondary,
                            ),
                            onPressed: () {
                              _controller.clear();
                              _onQueryChanged('');
                            },
                          )
                        : null,
                    filled: true,
                    fillColor: AppColors.surface,
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: const BorderSide(color: AppColors.border),
                    ),
                    enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: const BorderSide(color: AppColors.border),
                    ),
                  ),
                ),
              ),
            ),
            const SizedBox(width: 12),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12),
              decoration: BoxDecoration(
                color: AppColors.surface,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: AppColors.border),
              ),
              child: DropdownButtonHideUnderline(
                child: DropdownButton<String>(
                  value: _selectedFilter,
                  dropdownColor: AppColors.backgroundElevated,
                  style: AppTypography.cardTitle.copyWith(fontSize: 14),
                  icon: const Icon(
                    Icons.keyboard_arrow_down_rounded,
                    color: AppColors.textSecondary,
                  ),
                  items: _filters
                      .map((f) => DropdownMenuItem(value: f, child: Text(f)))
                      .toList(),
                  onChanged: (val) {
                    if (val == null) return;
                    setState(() => _selectedFilter = val);
                    if (hasQuery) _executeSearch(_controller.text);
                  },
                ),
              ),
            ),
          ],
        ),

        // Lista de Autocompletar estilo YouTube
        if (_showSuggestions && _suggestions.isNotEmpty)
          Container(
            margin: const EdgeInsets.only(top: 6),
            decoration: BoxDecoration(
              color: AppColors.backgroundElevated,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: AppColors.border),
            ),
            child: Column(
              children: List.generate(_suggestions.length, (i) {
                final s = _suggestions[i];
                final highlighted = i == _highlightedSuggestion;
                return InkWell(
                  onTap: () {
                    final text = s['text'].toString();
                    _controller.text = text;
                    _executeSearch(text);
                  },
                  child: Container(
                    width: double.infinity,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 11,
                    ),
                    color: highlighted
                        ? AppColors.focusBackground
                        : Colors.transparent,
                    child: Row(
                      children: [
                        const Icon(
                          Icons.search_rounded,
                          size: 18,
                          color: AppColors.textSecondary,
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Text(
                            s['text'].toString(),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: AppTypography.synopsis,
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              }),
            ),
          ),

        const SizedBox(height: AppSpacing.rowGap),

        if (!hasQuery) ...[
          // ESTADO INICIAL — Bloco 1: 3 canais fixos circulares do YouTube
          const Text(
            'Canais em Destaque',
            style: TextStyle(
              fontFamily: AppTypography.fontFamily,
              fontSize: 16,
              fontWeight: FontWeight.w600,
              color: AppColors.textPrimary,
            ),
          ),
          const SizedBox(height: 14),
          Wrap(
            spacing: 20,
            runSpacing: 16,
            children: _fixedYoutubeHandles.map((handle) {
              return _CircleEntityCard(
                name: handle,
                imageUrl: null,
                onTap: () {
                  _controller.text = handle;
                  _executeSearch(handle);
                },
              );
            }).toList(),
          ),
          const SizedBox(height: AppSpacing.rowGap),

          // ESTADO INICIAL — Bloco 2: 1ª fileira de Populares (exatamente o que couber na largura)
          const Text(
            'Populares',
            style: TextStyle(
              fontFamily: AppTypography.fontFamily,
              fontSize: 16,
              fontWeight: FontWeight.w600,
              color: AppColors.textPrimary,
            ),
          ),
          const SizedBox(height: 14),
          LayoutBuilder(
            builder: (context, constraints) {
              final count = ((constraints.maxWidth + AppSpacing.itemGap) /
                      (AppSizes.posterWidth + AppSpacing.itemGap))
                  .floor()
                  .clamp(1, 20);
              final visibleItems = _popularFallback.take(count).toList();
              return Row(
                children: List.generate(visibleItems.length, (i) {
                  final item = visibleItems[i];
                  return Padding(
                    padding: EdgeInsets.only(
                      right: i < visibleItems.length - 1
                          ? AppSpacing.itemGap
                          : 0,
                    ),
                    child: NuvioPosterCard(
                      imageUrl: item.poster,
                      onTap: () {
                        Navigator.of(context).push(
                          MaterialPageRoute(
                            builder: (_) => MetaDetailsScreen(
                              type: item.type,
                              id: item.id,
                            ),
                          ),
                        );
                      },
                    ),
                  );
                }),
              );
            },
          ),
        ] else if (_searching) ...[
          const Padding(
            padding: EdgeInsets.symmetric(vertical: 48),
            child: Center(
              child: CircularProgressIndicator(color: AppColors.secondary),
            ),
          ),
        ] else ...[
          // RESULTADOS — Bloco 1: Resultados do YouTube
          const Text(
            'Resultados do YouTube',
            style: TextStyle(
              fontFamily: AppTypography.fontFamily,
              fontSize: 16,
              fontWeight: FontWeight.w600,
              color: AppColors.textPrimary,
            ),
          ),
          const SizedBox(height: 12),
          if (_youtubeResults.isEmpty)
            const Text(
              'Nenhum resultado no YouTube.',
              style: AppTypography.metadata,
            )
          else if (_selectedFilter == 'Canais')
            SizedBox(
              height: 140,
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                itemCount: _youtubeResults.length,
                separatorBuilder: (_, _) =>
                    const SizedBox(width: AppSpacing.itemGap),
                itemBuilder: (_, i) {
                  final ch = _youtubeResults[i];
                  return _CircleEntityCard(
                    name: (ch['title'] ?? '').toString(),
                    imageUrl: ch['thumbnail'] as String?,
                    onTap: () {},
                  );
                },
              ),
            )
          else
            SizedBox(
              height: 168,
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                itemCount: _youtubeResults.length,
                separatorBuilder: (_, _) =>
                    const SizedBox(width: AppSpacing.itemGap),
                itemBuilder: (_, i) {
                  final v = _youtubeResults[i];
                  return SizedBox(
                    width: 240.0,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Container(
                          width: 240.0,
                          height: 135.0,
                          clipBehavior: Clip.antiAlias,
                          decoration: BoxDecoration(
                            color: AppColors.backgroundCard,
                            borderRadius: BorderRadius.circular(12.0),
                            border: Border.all(color: AppColors.border),
                          ),
                          child: (v['thumbnail'] as String?) != null
                              ? Image.network(
                                  v['thumbnail'] as String,
                                  fit: BoxFit.cover,
                                  cacheWidth: 320,
                                )
                              : const Icon(
                                  Icons.ondemand_video_rounded,
                                  color: AppColors.textDisabled,
                                ),
                        ),
                        const SizedBox(height: 6),
                        Text(
                          (v['title'] ?? '').toString(),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            fontFamily: AppTypography.fontFamily,
                            fontSize: 13,
                            color: AppColors.textPrimary,
                          ),
                        ),
                      ],
                    ),
                  );
                },
              ),
            ),

          const SizedBox(height: AppSpacing.rowGap),

          // RESULTADOS — Bloco 2: Resultados do Catálogo
          const Text(
            'Resultados do Catálogo',
            style: TextStyle(
              fontFamily: AppTypography.fontFamily,
              fontSize: 16,
              fontWeight: FontWeight.w600,
              color: AppColors.textPrimary,
            ),
          ),
          const SizedBox(height: 14),
          if (_catalogResults.isEmpty)
            const Text(
              'Nenhum resultado encontrado no catálogo.',
              style: AppTypography.metadata,
            )
          else
            Wrap(
              spacing: 12.0,
              runSpacing: 16.0,
              children: _catalogResults.map((item) {
                final kind = (item['kind'] ?? 'media').toString();
                if (kind == 'media') {
                  return NuvioPosterCard(
                    imageUrl: item['poster'] as String?,
                    onTap: () {
                      Navigator.of(context).push(
                        MaterialPageRoute(
                          builder: (_) => MetaDetailsScreen(
                            type: (item['type'] ?? 'movie').toString(),
                            id: (item['id'] ?? '').toString(),
                          ),
                        ),
                      );
                    },
                  );
                }

                return _CircleEntityCard(
                  name: (item['name'] ?? '').toString(),
                  imageUrl: item['poster'] as String?,
                  onTap: () {
                    if (kind == 'person' || kind == 'company') {
                      Navigator.of(context).push(
                        MaterialPageRoute(
                          builder: (_) => PersonScreen(
                            personId: (item['id'] ?? '').toString(),
                            personName: (item['name'] ?? '').toString(),
                            isCompany: kind == 'company',
                          ),
                        ),
                      );
                    }
                  },
                );
              }).toList(),
            ),
        ],
      ],
    );
  }
}

class _CircleEntityCard extends StatelessWidget {
  final String name;
  final String? imageUrl;
  final VoidCallback onTap;

  const _CircleEntityCard({
    required this.name,
    required this.imageUrl,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final initial = name.isNotEmpty ? name[0].toUpperCase() : '?';
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: SizedBox(
        width: 112,
        child: Column(
          children: [
            Container(
              width: 100.0,
              height: 100.0,
              clipBehavior: Clip.antiAlias,
              decoration: BoxDecoration(
                color: AppColors.surfaceVariant,
                shape: BoxShape.circle,
                border: Border.all(color: AppColors.border),
              ),
              child: imageUrl != null && imageUrl!.isNotEmpty
                  ? Image.network(
                      imageUrl!,
                      fit: BoxFit.cover,
                      cacheWidth: 200,
                      errorBuilder: (_, _, _) => Center(
                        child: Text(initial, style: AppTypography.rowTitle),
                      ),
                    )
                  : Center(
                      child: Text(initial, style: AppTypography.rowTitle),
                    ),
            ),
            const SizedBox(height: 8),
            Text(
              name,
              textAlign: TextAlign.center,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: AppTypography.metadata.copyWith(
                color: AppColors.textPrimary,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

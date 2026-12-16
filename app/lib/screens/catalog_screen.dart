import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:http/http.dart' as http;
import '../services/api_service.dart';
import '../theme/app_theme.dart';
import '../utils/input_nav.dart';
import '../widgets/poster_card.dart';
import 'meta_details_screen.dart';

class CatalogScreen extends StatefulWidget {
  final FocusNode? contentFocusNode;
  final VoidCallback? onOpenSidebar;
  const CatalogScreen({super.key, this.contentFocusNode, this.onOpenSidebar});

  @override
  State<CatalogScreen> createState() => _CatalogScreenState();
}

class _CatalogScreenState extends State<CatalogScreen> {
  final ScrollController _scrollController = ScrollController();
  final FocusNode _firstFocusNode = FocusNode();

  String _type = 'movie'; // 'movie' | 'series'
  String? _selectedGenre;
  String? _selectedDecade;
  String? _selectedCountryCode;
  String? _selectedCountryName;
  String _order = 'Lançamento';

  List<String> _movieGenres = [];
  List<String> _seriesGenres = [];
  List<String> _decades = [
    '2020s', '2010s', '2000s', '1990s', '1980s', '1970s',
    '1960s', '1950s', '1940s', '1930s', '1920s', '1910s',
  ];
  List<Map<String, String>> _countries = [];

  List<MediaItem> _items = [];
  int _page = 1;
  bool _loading = true;
  bool _loadingMore = false;
  bool _hasMore = true;

  @override
  void initState() {
    widget.contentFocusNode?.addListener(_onParentFocus);
    _focusFirst();
    super.initState();
    _scrollController.addListener(_onScroll);
    _loadFilters();
    _loadItems(reset: true);
  }

  @override
  void dispose() {
    widget.contentFocusNode?.removeListener(_onParentFocus);
    _firstFocusNode.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  void _onParentFocus() {
  if (widget.contentFocusNode?.hasPrimaryFocus == true) _focusFirst();
}

  void _focusFirst() {
  WidgetsBinding.instance.addPostFrameCallback((_) {
    if (mounted && _firstFocusNode.canRequestFocus) {
      _firstFocusNode.requestFocus();
    }
  });
}

  Widget _wrapLeftEdge(bool isLeftEdge, Widget child) {
    if (!isLeftEdge || widget.onOpenSidebar == null) return child;
    return Focus(
      onKeyEvent: (_, e) {
        if (e is KeyDownEvent &&
            (e.logicalKey == LogicalKeyboardKey.arrowLeft || e.logicalKey == LogicalKeyboardKey.numpad4)) {
          widget.onOpenSidebar!();
          return KeyEventResult.handled;
        }
        return KeyEventResult.ignored;
      },
      child: child,
    );
  }

  void _onScroll() {
    if (_scrollController.position.pixels >=
            _scrollController.position.maxScrollExtent - 300 &&
        !_loadingMore &&
        !_loading &&
        _hasMore) {
      _loadItems(reset: false);
    }
  }

  Future<void> _loadFilters() async {
    try {
      final uri = Uri.parse('${ApiService.baseUrl}/api/discover/filters');
      final res = await http.get(uri).timeout(const Duration(seconds: 8));
      if (!mounted || res.statusCode != 200) return;
      final data = jsonDecode(res.body) as Map<String, dynamic>;
      setState(() {
        _movieGenres =
            (data['movieGenres'] as List<dynamic>? ?? []).cast<String>();
        _seriesGenres =
            (data['seriesGenres'] as List<dynamic>? ?? []).cast<String>();
        _decades = (data['decades'] as List<dynamic>? ?? _decades)
            .cast<String>();
        _countries = (data['countries'] as List<dynamic>? ?? [])
            .map((e) => {
                  'code': (e['code'] ?? '').toString(),
                  'name': (e['name'] ?? '').toString(),
                })
            .toList();
      });
    } catch (_) {}
  }

  Future<void> _loadItems({required bool reset}) async {
    if (reset) {
      setState(() {
        _loading = true;
        _page = 1;
        _hasMore = true;
      });
    } else {
      setState(() => _loadingMore = true);
    }

    try {
      final params = <String, String>{
        'type': _type,
        'order': _order,
        'page': _page.toString(),
      };
      if (_selectedGenre != null) params['genre'] = _selectedGenre!;
      if (_selectedDecade != null) params['decade'] = _selectedDecade!;
      if (_selectedCountryCode != null) {
        params['country'] = _selectedCountryCode!;
      }

      final uri = Uri.parse('${ApiService.baseUrl}/api/discover')
          .replace(queryParameters: params);
      final res = await http.get(uri).timeout(const Duration(seconds: 12));
      if (!mounted) return;

      if (res.statusCode == 200) {
        final data = jsonDecode(res.body) as Map<String, dynamic>;
        final metas = (data['metas'] as List<dynamic>? ?? [])
            .map((e) => MediaItem.fromJson(e as Map<String, dynamic>))
            .toList();
        final totalPages = (data['totalPages'] as num?)?.toInt() ?? 1;

        setState(() {
          if (reset) {
            _items = metas;
          } else {
            _items.addAll(metas);
          }
          _hasMore = _page < totalPages && metas.isNotEmpty;
          _page += 1;
          _loading = false;
          _loadingMore = false;
        });
        return;
      }
    } catch (_) {}

    if (!mounted) return;
    setState(() {
      _loading = false;
      _loadingMore = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    final horizontalPad = AppSpacing.side(context);
    final genres = _type == 'series' ? _seriesGenres : _movieGenres;

    return ListView(
      controller: _scrollController,
      padding: EdgeInsets.fromLTRB(
        horizontalPad,
        AppScale.dp(context, 24),
        horizontalPad,
        AppScale.dp(context, 32),
      ),

      children: [
        const Text('Catálogo', style: AppTypography.heroTitle),
        const SizedBox(height: 16),

        // Linha única de filtros (Tipo, Gênero, Década, País à esquerda; Ordem à direita)
        FocusTraversalGroup(
          policy: ReadingOrderTraversalPolicy(),
          child: Row(
          children: [
            Expanded(
              child: SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: Row(
                  children: [
                    _wrapLeftEdge(
                      true,
                    _TypePill(
                      label: 'Filmes',
                      active: _type == 'movie',
                      focusNode: _firstFocusNode,
                      onTap: () {
                        if (_type != 'movie') {
                          setState(() {
                            _type = 'movie';
                            _selectedGenre = null;
                          });
                          _loadItems(reset: true);
                        }
                      },
                    ),
                  ),
                    const SizedBox(width: 8),
                    _TypePill(
                      label: 'Séries',
                      active: _type == 'series',
                      onTap: () {
                        if (_type != 'series') {
                          setState(() {
                            _type = 'series';
                            _selectedGenre = null;
                          });
                          _loadItems(reset: true);
                        }
                      },
                    ),
                    const SizedBox(width: 10),
                    _DropdownPill(
                      label: _selectedGenre ?? 'Gênero',
                      active: _selectedGenre != null,
                      items: ['Todos', ...genres],
                      onSelected: (val) {
                        setState(() {
                          _selectedGenre = val == 'Todos' ? null : val;
                        });
                        _loadItems(reset: true);
                      },
                    ),
                    const SizedBox(width: 8),
                    _DropdownPill(
                      label: _selectedDecade ?? 'Década',
                      active: _selectedDecade != null,
                      items: ['Todas', ..._decades],
                      onSelected: (val) {
                        setState(() {
                          _selectedDecade = val == 'Todas' ? null : val;
                        });
                        _loadItems(reset: true);
                      },
                    ),
                    const SizedBox(width: 8),
                    _DropdownPill(
                      label: _selectedCountryName ?? 'País',
                      active: _selectedCountryCode != null,
                      items: [
                        'Todos',
                        ..._countries.map((c) => c['name'] ?? ''),
                      ],
                      onSelected: (val) {
                        if (val == 'Todos') {
                          setState(() {
                            _selectedCountryCode = null;
                            _selectedCountryName = null;
                          });
                        } else {
                          final match = _countries.firstWhere(
                            (c) => c['name'] == val,
                            orElse: () => {'code': '', 'name': ''},
                          );
                          setState(() {
                            _selectedCountryCode =
                                match['code']!.isEmpty ? null : match['code'];
                            _selectedCountryName =
                                match['name']!.isEmpty ? null : match['name'];
                          });
                        }
                        _loadItems(reset: true);
                      },
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(width: 12),
            const Text('Ordem:', style: AppTypography.metadata),
            const SizedBox(width: 8),
            _DropdownPill(
              label: _order,
              active: true,
              items: const ['Lançamento', 'Avaliação', 'Popularidade'],
              onSelected: (val) {
                setState(() => _order = val);
                _loadItems(reset: true);
              },
            ),
          ],
        ),
        ),
        SizedBox(height: AppSpacing.rowGap(context)),

        if (_loading)
          const Padding(
            padding: EdgeInsets.symmetric(vertical: 60),
            child: Center(
              child: CircularProgressIndicator(color: AppColors.secondary),
            ),
          )
        else if (_items.isEmpty)
          const Padding(
            padding: EdgeInsets.symmetric(vertical: 40),
            child: Text(
              'Nenhum título encontrado com os filtros selecionados.',
              style: AppTypography.metadata,
            ),
          )
        else
          GridView.builder(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                itemCount: _items.length,
                gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: AppScale.gridColumns(context),
                  mainAxisSpacing: AppSpacing.gap(context),
                  crossAxisSpacing: AppSpacing.gap(context),
                  mainAxisExtent: AppSizes.posterH(context),
                ),
                itemBuilder: (ctx, i) {
                  final item = _items[i];
                  final cols = AppScale.gridColumns(ctx);
                  return _wrapLeftEdge(
                    i % cols == 0,
                    PosterCard(
                      imageUrl: item.poster,
                      backdropUrl: item.background,
                      logoUrl: item.logo,
                      title: item.name,
                      width: AppSizes.posterW(ctx),
                      height: AppSizes.posterH(ctx),
                      expandedWidth: AppSizes.wideW(ctx),
                      onTap: () => Navigator.of(context).push(
                        MaterialPageRoute(builder: (_) => MetaDetailsScreen(type: item.type, id: item.id)),
                      ),
                    ),
                  );
                },
              ),

        if (_loadingMore)
          const Padding(
            padding: EdgeInsets.symmetric(vertical: 20),
            child: Center(
              child: CircularProgressIndicator(color: AppColors.secondary),
            ),
          ),
      ],
    );
  }
}

class _TypePill extends StatefulWidget {
  final String label;
  final bool active;
  final VoidCallback onTap;
  final FocusNode? focusNode;

  const _TypePill({
    required this.label,
    required this.active,
    required this.onTap,
    this.focusNode,
  });

  @override
  State<_TypePill> createState() => _TypePillState();
}

class _TypePillState extends State<_TypePill> {
  bool _focused = false;
  final FocusNode _ownNode = FocusNode();
  FocusNode get _node => widget.focusNode ?? _ownNode;

  @override
  void dispose() {
    _ownNode.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: widget.onTap,
      onFocusChange: (f) => setState(() => _focused = f),
      focusNode: _node,
      onHover: (h) {
        if (!InputNav.keyboardMode.value && h && !_node.hasFocus) _node.requestFocus();
      },
      borderRadius: BorderRadius.circular(20),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        decoration: BoxDecoration(
          color: widget.active ? AppColors.secondary : (_focused ? AppColors.focusBackground : AppColors.backgroundElevated),
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: _focused ? AppColors.focusBorder : (widget.active ? AppColors.secondary : AppColors.border),
            width: _focused ? AppSizes.focusBorderWidth : 1.0,
          ),
        ),
                child: Text(
          widget.label,
          style: TextStyle(
            fontFamily: AppTypography.fontFamily,
            fontSize: 13,
            fontWeight: FontWeight.w600,
            color: widget.active ? AppColors.onSecondary : (_focused ? AppColors.textPrimary : AppColors.textTertiary),
          ),
        ),
      ),
    );
  }
}

class _DropdownPill extends StatefulWidget {
  final String label;
  final bool active;
  final List<String> items;
  final ValueChanged<String> onSelected;

  const _DropdownPill({
    required this.label,
    required this.active,
    required this.items,
    required this.onSelected,
  });

  @override
  State<_DropdownPill> createState() => _DropdownPillState();
}

class _DropdownPillState extends State<_DropdownPill> {
  bool _focused = false;
  final FocusNode _node = FocusNode();

  @override
  void dispose() {
    _node.dispose();
    super.dispose();
  }

  Future<void> _openMenu() async {
    final box = context.findRenderObject() as RenderBox?;
    if (box == null) return;
    final overlay =
        Overlay.of(context).context.findRenderObject() as RenderBox?;
    if (overlay == null) return;

    final position = RelativeRect.fromRect(
      Rect.fromPoints(
        box.localToGlobal(Offset(0, box.size.height + 4), ancestor: overlay),
        box.localToGlobal(
          box.size.bottomRight(const Offset(0, 4)),
          ancestor: overlay,
        ),
      ),
      Offset.zero & overlay.size,
    );

    final selected = await showMenu<String>(
      context: context,
      position: position,
      color: AppColors.backgroundElevated,
      items: widget.items
          .map(
            (i) => PopupMenuItem<String>(
              value: i,
              child: Text(
                i,
                style: const TextStyle(color: AppColors.textPrimary),
              ),
            ),
          )
          .toList(),
    );

    if (selected != null) {
      widget.onSelected(selected);
    }
  }

  @override
  Widget build(BuildContext context) {
        return InkWell(
      focusNode: _node,
      onTap: _openMenu,
      onFocusChange: (f) => setState(() => _focused = f),
      onHover: (h) {
        if (!InputNav.keyboardMode.value && h && !_node.hasFocus) _node.requestFocus();
      },
      borderRadius: BorderRadius.circular(20),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
        decoration: BoxDecoration(
          color: widget.active
              ? AppColors.secondary
              : (_focused ? AppColors.focusBackground : AppColors.backgroundElevated),
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: _focused
                ? AppColors.focusBorder
                : (widget.active ? AppColors.secondary : AppColors.border),
            width: _focused ? AppSizes.focusBorderWidth : 1.0,
          ),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              widget.label,
              style: TextStyle(
                fontFamily: AppTypography.fontFamily,
                fontSize: 13,
                fontWeight: FontWeight.w600,
                color: widget.active
                    ? AppColors.onSecondary
                    : (_focused ? AppColors.textPrimary : AppColors.textTertiary),
              ),
            ),
            const SizedBox(width: 4),
            Icon(
              Icons.keyboard_arrow_down_rounded,
              size: 16,
              color: widget.active
                  ? AppColors.onSecondary
                  : (_focused ? AppColors.textPrimary : AppColors.textTertiary),
            ),
          ],
        ),
      ),
    );
  }
}

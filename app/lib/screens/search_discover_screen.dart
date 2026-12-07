import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../controllers/search_controller.dart';
import '../services/api_service.dart';
import '../theme/app_theme.dart';
import '../widgets/poster_card.dart';
import '../widgets/search_bar_section.dart';
import '../widgets/search_cards.dart';
import 'meta_details_screen.dart';
import 'person_screen.dart';
class SearchDiscoverScreen extends StatefulWidget {
  final bool isTvMode;
  final VoidCallback? onOpenSidebar;
  final FocusNode? contentFocusNode;

  const SearchDiscoverScreen({
    super.key,
    this.isTvMode = false,
    this.onOpenSidebar,
    this.contentFocusNode,
  });

  @override
  State<SearchDiscoverScreen> createState() => _SearchDiscoverScreenState();
}
class _SearchDiscoverScreenState extends State<SearchDiscoverScreen> {
  final SearchDiscoverController _ctrl = SearchDiscoverController();
  final FocusNode _searchFocusNode = FocusNode();
  final FocusNode _filterFocusNode = FocusNode();
  final FocusNode _gridFocusNode = FocusNode();
  final ScrollController _row0Scroll = ScrollController();
  final ScrollController _row1Scroll = ScrollController();
  int _selectedRow = 0;
  final List<int> _rowIndices = [0, 0];
  double _cardW = 140;
  double _cardH = 207;
  double _expW = 294;
  @override
  void initState() {
    super.initState();
    _ctrl.addListener(_onChanged);
    widget.contentFocusNode?.addListener(_onParentFocus);
    _ctrl.loadPopularInitial();
    _focusSearch();
  }

  void _onParentFocus() {
    if (widget.contentFocusNode?.hasPrimaryFocus == true) _focusSearch();
  }

  void _focusSearch() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted && _searchFocusNode.canRequestFocus) {
        _searchFocusNode.requestFocus();
      }
    });
  }
  void _onChanged() {
    if (mounted) {
      if (_ctrl.searching) {
        _selectedRow = 0;
        _rowIndices[0] = 0;
        _rowIndices[1] = 0;
      }
      setState(() {});
    }
  }

  @override
  void dispose() {
    widget.contentFocusNode?.removeListener(_onParentFocus);
    _searchFocusNode.dispose();
    _filterFocusNode.dispose();
    _gridFocusNode.dispose();
    _row0Scroll.dispose();
    _row1Scroll.dispose();
    _ctrl.removeListener(_onChanged);
    _ctrl.dispose();
    super.dispose();
  }
  int _rowCount(int row) {
    if (!_ctrl.hasQuery) {
      return row == 0
          ? SearchDiscoverController.fixedYoutubeHandles.length
          : _ctrl.popularFallback.length;
    }
    return row == 0 ? _ctrl.catalogResults.length : _ctrl.youtubeResults.length;
  }

  void _scrollRow(int row, int index) {
    final sc = row == 0 ? _row0Scroll : _row1Scroll;
    if (!sc.hasClients) return;
    final step = (_cardW + AppSpacing.itemGap);
    final target = (index * step).clamp(0.0, sc.position.maxScrollExtent);
    sc.animateTo(
      target,
      duration: const Duration(milliseconds: 220),
      curve: Curves.easeOutCubic,
    );
  }
  void _enterGrid() {
    if (_rowCount(0) > 0) {
      setState(() => _selectedRow = 0);
      _gridFocusNode.requestFocus();
    } else if (_rowCount(1) > 0) {
      setState(() => _selectedRow = 1);
      _gridFocusNode.requestFocus();
    }
  }

  void _openDetail(MediaItem item) {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => MetaDetailsScreen(type: item.type, id: item.id),
      ),
    );
  }
  KeyEventResult _handleGridKey(FocusNode node, KeyEvent event) {
    if (event is! KeyDownEvent) return KeyEventResult.ignored;
    final key = event.logicalKey;
    final count = _rowCount(_selectedRow);
    final idx = _rowIndices[_selectedRow];

    if (key == LogicalKeyboardKey.arrowUp) {
      if (_selectedRow == 1 && _rowCount(0) > 0) {
        setState(() => _selectedRow = 0);
      } else {
        _focusSearch();
      }
      return KeyEventResult.handled;
    }
    if (key == LogicalKeyboardKey.arrowDown) {
      if (_selectedRow == 0 && _rowCount(1) > 0) {
        setState(() => _selectedRow = 1);
      }
      return KeyEventResult.handled;
    }
    if (key == LogicalKeyboardKey.arrowRight && idx + 1 < count) {
      setState(() => _rowIndices[_selectedRow] = idx + 1);
      _scrollRow(_selectedRow, idx + 1);
      return KeyEventResult.handled;
    }
    if (key == LogicalKeyboardKey.arrowLeft) {
      if (idx > 0) {
        setState(() => _rowIndices[_selectedRow] = idx - 1);
        _scrollRow(_selectedRow, idx - 1);
      } else {
        widget.onOpenSidebar?.call();
      }
      return KeyEventResult.handled;
    }
    if (key == LogicalKeyboardKey.enter ||
        key == LogicalKeyboardKey.select ||
        key == LogicalKeyboardKey.space) {
      _activateCurrent();
      return KeyEventResult.handled;
    }
    return KeyEventResult.ignored;
  }
  void _activateCurrent() {
    final idx = _rowIndices[_selectedRow];
    if (!_ctrl.hasQuery) {
      if (_selectedRow == 0) {
        final handle = SearchDiscoverController.fixedYoutubeHandles[idx];
        _ctrl.textController.text = handle;
        _ctrl.executeSearch(handle);
      } else if (idx < _ctrl.popularFallback.length) {
        _openDetail(_ctrl.popularFallback[idx]);
      }
      return;
    }
    if (_selectedRow == 0 && idx < _ctrl.catalogResults.length) {
      _openCatalogEntry(_ctrl.catalogResults[idx]);
    } else if (_selectedRow == 1 && idx < _ctrl.youtubeResults.length) {
      _openYoutubeEntry(_ctrl.youtubeResults[idx]);
    }
  }
  void _openCatalogEntry(Map<String, dynamic> raw) {
    final kind = (raw['kind'] ?? 'media').toString();
    if (kind != 'media') {
      final pid = int.tryParse('${raw['id'] ?? ''}');
      if (pid != null && kind == 'person') {
        Navigator.of(context).push(
          MaterialPageRoute(
            builder: (_) => PersonScreen(
              personId: pid,
              personName: (raw['name'] ?? '').toString(),
              profilePath: raw['image']?.toString(),
            ),
          ),
        );
        return;
      }
      final q = (raw['name'] ?? '').toString();
      _ctrl.textController.text = q;
      _ctrl.executeSearch(q);
      return;
    }
    _openDetail(MediaItem.fromJson(raw));
  }
  void _openYoutubeEntry(Map<String, dynamic> yt) {
    _openDetail(MediaItem(
      id: (yt['videoId'] ?? yt['id'] ?? '').toString(),
      type: 'youtube',
      name: (yt['title'] ?? '').toString(),
      poster: yt['thumbnail']?.toString(),
    ));
  }
  Widget _buildTitle(String title) {
    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.headerBottom),
      child: Text(title, style: AppTypography.rowTitle),
    );
  }

  Widget _buildPoster(MediaItem item, int row, int i) {
    final active = _gridFocusNode.hasFocus &&
        _selectedRow == row &&
        _rowIndices[row] == i;
    return PosterCard(
      imageUrl: item.poster,
      backdropUrl: item.background,
      logoUrl: item.logo,
      title: item.name,
      width: _cardW,
      height: _cardH,
      expandedWidth: _expW,
      isSelectedSlot: active,
      allowMouseHover: !widget.isTvMode,
      onTap: () => _openDetail(item),
    );
  }
  Widget _buildCircle(String label, String? img, int row, int i, VoidCallback tap) {
    final active = _gridFocusNode.hasFocus &&
        _selectedRow == row &&
        _rowIndices[row] == i;
    return SearchCircleEntityCard(
      name: label,
      imageUrl: img,
      isSelected: active,
      onTap: tap,
    );
  }
  Widget _buildInitialDiscovery() {
    final handles = SearchDiscoverController.fixedYoutubeHandles;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildTitle('Canais em Destaque'),
        _buildHandlesRow(handles),
        const SizedBox(height: AppSpacing.rowGap),
        if (_ctrl.popularFallback.isNotEmpty) ...[
          _buildTitle('Em Alta no Catálogo'),
          _buildPopularRow(),
        ],
      ],
    );
  }
  Widget _buildHandlesRow(List<String> handles) {
    return SizedBox(
      height: 132,
      child: ListView.separated(
        controller: _row0Scroll,
        scrollDirection: Axis.horizontal,
        itemCount: handles.length,
        separatorBuilder: (_, _) => const SizedBox(width: AppSpacing.itemGap),
        itemBuilder: (_, i) => _buildCircle(handles[i], null, 0, i, () {
          _ctrl.textController.text = handles[i];
          _ctrl.executeSearch(handles[i]);
        }),
      ),
    );
  }
  Widget _buildPopularRow() {
    return SizedBox(
      height: _cardH + 6,
      child: ListView.separated(
        controller: _row1Scroll,
        scrollDirection: Axis.horizontal,
        itemCount: _ctrl.popularFallback.length,
        separatorBuilder: (_, _) => const SizedBox(width: AppSpacing.itemGap),
        itemBuilder: (_, i) => _buildPoster(_ctrl.popularFallback[i], 1, i),
      ),
    );
  }
    Widget _buildCatalogSection() {
    if (_ctrl.catalogResults.isEmpty) return const SizedBox.shrink();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [_buildTitle('Resultados no Catálogo'), _buildCatalogList(), const SizedBox(height: 24)],
    );
  }
  Widget _buildCatalogList() {
    return SizedBox(
      height: _cardH + 6,
      child: ListView.separated(
        controller: _row0Scroll,
        scrollDirection: Axis.horizontal,
        itemCount: _ctrl.catalogResults.length,
        separatorBuilder: (_, _) => const SizedBox(width: AppSpacing.itemGap),
        itemBuilder: (_, i) {
          final raw = _ctrl.catalogResults[i];
          if ((raw['kind'] ?? 'media') != 'media') {
            return _buildCircle('${raw['name']}', raw['image']?.toString(), 0, i, () => _openCatalogEntry(raw));
          }
          return _buildPoster(MediaItem.fromJson(raw), 0, i);
        },
      ),
    );
  }
  Widget _buildYoutubeSection() {
    if (_ctrl.youtubeResults.isEmpty) return const SizedBox.shrink();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [_buildTitle('Vídeos e Canais no YouTube'), _buildYoutubeList(), const SizedBox(height: 24)],
    );
  }
  Widget _buildYoutubeList() {
    return SizedBox(
      height: 175,
      child: ListView.separated(
        controller: _row1Scroll,
        scrollDirection: Axis.horizontal,
        itemCount: _ctrl.youtubeResults.length,
        separatorBuilder: (_, _) => const SizedBox(width: AppSpacing.itemGap),
        itemBuilder: (_, i) {
          final yt = _ctrl.youtubeResults[i];
          final active = _gridFocusNode.hasFocus && _selectedRow == 1 && _rowIndices[1] == i;
          return SearchYoutubeVideoCard(title: '${yt['title']}', thumbnail: yt['thumbnail']?.toString(), isSelected: active, onTap: () => _openYoutubeEntry(yt));
        },
      ),
    );
  }
  void _calcMetrics(double w) {
    final compact = w < 680;
    final pad = compact ? AppSpacing.screenHorizontalCompact : AppSpacing.screenHorizontal;
    final usable = (w - pad).clamp(320.0, 2600.0);
    final slots = compact ? 2.6 : 7.5;
    final gaps = compact ? 2 : 7;
    _cardW = ((usable - (gaps * AppSpacing.itemGap)) / slots).floorToDouble();
    _cardH = (_cardW * 1.48).roundToDouble();
    _expW = (_cardW * 2) + AppSpacing.itemGap;
  }
  Widget _buildBody() {
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      SearchBarSection(controller: _ctrl, searchFocusNode: _searchFocusNode, filterFocusNode: _filterFocusNode, onMoveDown: _enterGrid, onMoveLeftFromStart: widget.onOpenSidebar),
      const SizedBox(height: 24),
      Focus(focusNode: _gridFocusNode, onKeyEvent: _handleGridKey, child: _buildResultsArea()),
    ]);
  }
  Widget _buildResultsArea() {
    if (_ctrl.searching) return const Center(child: CircularProgressIndicator());
    if (!_ctrl.hasQuery) return _buildInitialDiscovery();
    if (_ctrl.catalogResults.isEmpty && _ctrl.youtubeResults.isEmpty) {
      return const Text('Nenhum resultado encontrado.', style: AppTypography.synopsis);
    }
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [_buildCatalogSection(), _buildYoutubeSection()]);
  }

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(builder: (ctx, box) {
      _calcMetrics(box.maxWidth);
      return SingleChildScrollView(padding: const EdgeInsets.all(24), child: _buildBody());
    });
  }
}

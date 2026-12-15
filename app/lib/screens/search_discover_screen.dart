import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../controllers/search_controller.dart';
import '../services/api_service.dart';
import '../theme/app_theme.dart';
import '../utils/input_nav.dart';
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
  final ScrollController _pageScroll = ScrollController();
  final ScrollController _ytScroll = ScrollController();
  int _zone = 0; // 0 = YouTube (topo), 1 = Catálogo (grade)
  int _ytIdx = 0;
  int _catIdx = 0;
  int _cols = 7;
  double _cardW = 140;
  double _cardH = 207;
  double _expW = 294;
  @override
  void initState() {
    super.initState();
    _ctrl.addListener(_onChanged);
    widget.contentFocusNode?.addListener(_onParentFocus);
    _ytScroll.addListener(_onYtScroll);
    _pageScroll.addListener(_onPageScroll);
    _ctrl.loadPopularInitial();
    _focusSearch();
  }

  void _onYtScroll() {
    if (!_ytScroll.hasClients) return;
    if (_ytScroll.position.pixels >= _ytScroll.position.maxScrollExtent - 320) {
      _ctrl.loadMoreYoutube();
    }
  }

  void _onPageScroll() {
    if (!_pageScroll.hasClients) return;
    if (_pageScroll.position.pixels >= _pageScroll.position.maxScrollExtent - 420) {
      _ctrl.loadMoreCatalog();
    }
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
    if (!mounted) return;
    if (_ctrl.searching) {
      _zone = 0;
      _ytIdx = 0;
      _catIdx = 0;
    }
    setState(() {});
  }

  @override
  void dispose() {
    widget.contentFocusNode?.removeListener(_onParentFocus);
    _searchFocusNode.dispose();
    _filterFocusNode.dispose();
    _gridFocusNode.dispose();
    _pageScroll.dispose();
    _ytScroll.dispose();
    _ctrl.removeListener(_onChanged);
    _ctrl.dispose();
    super.dispose();
  }
  double get _ytW => _cardW * 1.5;
  double get _ytH => (_ytW * 9 / 16).roundToDouble();
    List<Map<String, dynamic>> get _ytList =>
      _ctrl.hasQuery ? _ctrl.youtubeResults : _ctrl.youtubeInitial;
  int get _catLen =>
      _ctrl.hasQuery ? _ctrl.catalogResults.length : _ctrl.popularFallback.length;
  bool get _hasYt => _ytList.isNotEmpty;

  void _enterGrid() {
    if (_hasYt) {
      setState(() => _zone = 0);
      _gridFocusNode.requestFocus();
    } else if (_catLen > 0) {
      setState(() => _zone = 1);
      _gridFocusNode.requestFocus();
    }
  }

  void _scrollYt(int i) {
    if (!_ytScroll.hasClients) return;
    final target = (i * (_ytW + AppSpacing.itemGap)).clamp(0.0, _ytScroll.position.maxScrollExtent);
    _ytScroll.animateTo(target, duration: const Duration(milliseconds: 200), curve: Curves.easeOut);
    if (i >= _ytList.length - 3) _ctrl.loadMoreYoutube();
  }
  void _scrollCat(int i) {
    if (!_pageScroll.hasClients) return;
    final row = i ~/ _cols;
    final base = _hasYt ? (_ytH + 100.0) : 0.0;
    final target = (base + row * (_cardH + AppSpacing.itemGap)).clamp(0.0, _pageScroll.position.maxScrollExtent);
    _pageScroll.animateTo(target, duration: const Duration(milliseconds: 220), curve: Curves.easeOut);
    if (i >= _catLen - (_cols * 2)) _ctrl.loadMoreCatalog();
  }

  KeyEventResult _handleGridKey(FocusNode node, KeyEvent event) {
    if (event is! KeyDownEvent) return KeyEventResult.ignored;
    final k = event.logicalKey;
    if (InputNav.isSelect(k)) {
      _activateCurrent();
      return KeyEventResult.handled;
    }
    if (_zone == 0) return _handleYtKey(k);
    return _handleCatKey(k);
  }
  KeyEventResult _handleYtKey(LogicalKeyboardKey k) {
    if (InputNav.isUp(k)) {
      _focusSearch();
      return KeyEventResult.handled;
    }
    if (InputNav.isDown(k) && _catLen > 0) {
      setState(() => _zone = 1);
      _scrollCat(_catIdx);
      return KeyEventResult.handled;
    }
    if (InputNav.isRight(k) && _ytIdx + 1 < _ytList.length) {
      setState(() => _ytIdx++);
      _scrollYt(_ytIdx);
      return KeyEventResult.handled;
    }
    if (InputNav.isLeft(k)) {
      if (_ytIdx > 0) {
        setState(() => _ytIdx--);
        _scrollYt(_ytIdx);
      } else {
        widget.onOpenSidebar?.call();
      }
      return KeyEventResult.handled;
    }
    return KeyEventResult.ignored;
  }
  KeyEventResult _handleCatKey(LogicalKeyboardKey k) {
    if (InputNav.isUp(k)) {
      if (_catIdx >= _cols) {
        setState(() => _catIdx -= _cols);
        _scrollCat(_catIdx);
      } else if (_hasYt) {
        setState(() => _zone = 0);
      } else {
        _focusSearch();
      }
      return KeyEventResult.handled;
    }
    if (InputNav.isDown(k) && _catIdx + _cols < _catLen) {
      setState(() => _catIdx += _cols);
      _scrollCat(_catIdx);
      return KeyEventResult.handled;
    }
    return _handleCatHorizontal(k);
  }
  KeyEventResult _handleCatHorizontal(LogicalKeyboardKey k) {
    if (InputNav.isRight(k) && _catIdx + 1 < _catLen) {
      setState(() => _catIdx++);
      _scrollCat(_catIdx);
      return KeyEventResult.handled;
    }
    if (InputNav.isLeft(k)) {
      if (_catIdx % _cols == 0) {
        widget.onOpenSidebar?.call();
      } else {
        setState(() => _catIdx--);
        _scrollCat(_catIdx);
      }
      return KeyEventResult.handled;
    }
    return KeyEventResult.ignored;
  }

  void _openDetail(MediaItem item) {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => MetaDetailsScreen(type: item.type, id: item.id),
      ),
    );
  }

  void _activateCurrent() {
    if (_zone == 0 && _hasYt && _ytIdx < _ytList.length) {
      _openYoutubeEntry(_ytList[_ytIdx]);
    } else if (_zone == 1) {
      if (!_ctrl.hasQuery && _catIdx < _ctrl.popularFallback.length) {
        _openDetail(_ctrl.popularFallback[_catIdx]);
      } else if (_ctrl.hasQuery && _catIdx < _ctrl.catalogResults.length) {
        _openCatalogEntry(_ctrl.catalogResults[_catIdx]);
      }
    }
  }

  void _openCatalogEntry(Map<String, dynamic> raw) {
    final kind = (raw['kind'] ?? 'media').toString();
    if (kind != 'media') {
      final pid = (raw['id'] ?? '').toString();
      if (pid.isNotEmpty && kind == 'person') {
        Navigator.of(context).push(
          MaterialPageRoute(
            builder: (_) => PersonScreen(personId: pid, personName: '${raw['name']}'),
          ),
        );
        return;
      }
      final q = '${raw['name']}';
      _ctrl.textController.text = q;
      _ctrl.executeSearch(q);
      return;
    }
    _openDetail(MediaItem.fromJson(raw));
  }

  void _openYoutubeEntry(Map<String, dynamic> yt) {
    _openDetail(MediaItem(
      id: '${yt['videoId'] ?? yt['id'] ?? ''}',
      type: 'youtube',
      name: '${yt['title'] ?? ''}',
      poster: yt['thumbnail']?.toString(),
    ));
  }
  Widget _buildTitle(String title) {
    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.headerBottom),
      child: Text(title, style: AppTypography.rowTitle),
    );
  }

  Widget _buildPoster(MediaItem item, int i) {
    final active = InputNav.keyboardMode.value && _gridFocusNode.hasFocus && _zone == 1 && _catIdx == i;
    return PosterCard(
      imageUrl: item.poster,
      backdropUrl: item.background,
      logoUrl: item.logo,
      title: item.name,
      width: _cardW,
      height: _cardH,
      expandedWidth: _expW,
      isSelectedSlot: active,
      allowMouseHover: true,
      onTap: () => _openDetail(item),
    );
  }

  Widget _buildYoutubeSection() {
    if (_ytList.isEmpty) return const SizedBox.shrink();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildTitle('Resultados do YouTube'),
        SizedBox(
          height: _ytH + 34,
          child: ListView.separated(
            controller: _ytScroll,
            scrollDirection: Axis.horizontal,
            itemCount: _ytList.length,
            separatorBuilder: (_, _) => const SizedBox(width: AppSpacing.itemGap),
            itemBuilder: (_, i) => _buildYtItem(_ytList[i], i),
          ),
        ),
        const SizedBox(height: 24),
      ],
    );
  }
  Widget _buildYtItem(Map<String, dynamic> yt, int i) {
    final active = InputNav.keyboardMode.value && _gridFocusNode.hasFocus && _zone == 0 && _ytIdx == i;
    if ((yt['kind'] ?? 'video') == 'channel') {
      return SearchCircleEntityCard(
        name: '${yt['title'] ?? ''}',
        imageUrl: yt['thumbnail']?.toString(),
        diameter: _ytH,
        isSelected: active,
        onTap: () => _openYoutubeEntry(yt),
      );
    }
    return SearchYoutubeVideoCard(
      title: '${yt['title'] ?? ''}',
      thumbnail: yt['thumbnail']?.toString(),
      width: _ytW,
      height: _ytH,
      isSelected: active,
      onTap: () => _openYoutubeEntry(yt),
    );
  }
  Widget _buildCatalogGrid(String title, int count, Widget Function(int) builder) {
    if (count == 0) return const SizedBox.shrink();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildTitle(title),
        GridView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          itemCount: count,
          gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: _cols,
            mainAxisSpacing: AppSpacing.itemGap,
            crossAxisSpacing: AppSpacing.itemGap,
            mainAxisExtent: _cardH,
          ),
          itemBuilder: (_, i) => builder(i),
        ),
      ],
    );
  }
  Widget _buildCatalogItem(int i) {
    final raw = _ctrl.catalogResults[i];
    final kind = (raw['kind'] ?? 'media').toString();
    if (kind != 'media') {
      final active = InputNav.keyboardMode.value && _gridFocusNode.hasFocus && _zone == 1 && _catIdx == i;
      final img = (raw['poster'] ?? raw['image'])?.toString();
      return Center(
        child: SearchCircleEntityCard(
          name: '${raw['name'] ?? ''}',
          imageUrl: img,
          diameter: _cardW,
          isSelected: active,
          onTap: () => _openCatalogEntry(raw),
        ),
      );
    }
    return _buildPoster(MediaItem.fromJson(raw), i);
  }
    Widget _buildResultsArea() {
    if (_ctrl.searching) return const Center(child: CircularProgressIndicator());
    if (_ctrl.hasQuery && _ytList.isEmpty && _ctrl.catalogResults.isEmpty) {
      return const Text('Nenhum resultado encontrado.', style: AppTypography.synopsis);
    }
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      _buildYoutubeSection(),
      _ctrl.hasQuery
          ? _buildCatalogGrid('Resultados do Catálogo', _ctrl.catalogResults.length, _buildCatalogItem)
          : _buildCatalogGrid('Resultados do Catálogo', _ctrl.popularFallback.length,
              (i) => _buildPoster(_ctrl.popularFallback[i], i)),
    ]);
  }
  void _calcMetrics(double w) {
    final compact = w < 680;
    final pad = compact ? AppSpacing.screenHorizontalCompact : AppSpacing.screenHorizontal;
    final usable = (w - (pad * 2)).clamp(320.0, 2600.0);
    _cols = compact ? 3 : 7;
    _cardW = ((usable - ((_cols - 1) * AppSpacing.itemGap)) / _cols).floorToDouble();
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

    @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (ctx, box) {
        _calcMetrics(box.maxWidth);
        return ValueListenableBuilder<bool>(
          valueListenable: InputNav.keyboardMode,
          builder: (context, _, _) {
            return SingleChildScrollView(
              controller: _pageScroll,
              padding: const EdgeInsets.all(24),
              child: _buildBody(),
            );
          },
        );
      },
    );
  }
}

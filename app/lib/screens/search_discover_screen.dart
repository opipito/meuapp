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
  final ScrollController _pageScroll = ScrollController();
  final ScrollController _ytScroll = ScrollController();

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
      if (mounted && _searchFocusNode.canRequestFocus) _searchFocusNode.requestFocus();
    });
  }

  void _onChanged() {
    if (mounted) setState(() {});
  }

  @override
  void dispose() {
    widget.contentFocusNode?.removeListener(_onParentFocus);
    _searchFocusNode.dispose();
    _filterFocusNode.dispose();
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

  void _openDetail(MediaItem item) {
    Navigator.of(context).push(
      MaterialPageRoute(builder: (_) => MetaDetailsScreen(type: item.type, id: item.id)),
    );
  }

  Widget _buildPoster(MediaItem item, int i) {
    return _wrapLeftEdge(
      i % _cols == 0,
      PosterCard(
        imageUrl: item.poster,
        backdropUrl: item.background,
        logoUrl: item.logo,
        title: item.name,
        width: _cardW,
        height: _cardH,
        expandedWidth: _expW,
        onTap: () => _openDetail(item),
      ),
    );
  }
  Widget _buildYtItem(Map<String, dynamic> yt, int i) {
    final card = (yt['kind'] ?? 'video') == 'channel'
        ? SearchCircleEntityCard(
            name: '${yt['title'] ?? ''}',
            imageUrl: yt['thumbnail']?.toString(),
            diameter: _ytH,
            onTap: () => _openYoutubeEntry(yt),
          )
        : SearchYoutubeVideoCard(
            title: '${yt['title'] ?? ''}',
            thumbnail: yt['thumbnail']?.toString(),
            width: _ytW,
            height: _ytH,
            onTap: () => _openYoutubeEntry(yt),
          );
    return _wrapLeftEdge(i == 0, card);
  }

  Widget _buildCatalogItem(int i) {
    final raw = _ctrl.catalogResults[i];
    final kind = (raw['kind'] ?? 'media').toString();
    if (kind != 'media') {
      final img = (raw['poster'] ?? raw['image'])?.toString();
      return _wrapLeftEdge(
        i % _cols == 0,
        Center(
          child: SearchCircleEntityCard(
            name: '${raw['name'] ?? ''}',
            imageUrl: img,
            diameter: _cardW,
            onTap: () => _openCatalogEntry(raw),
          ),
        ),
      );
    }
    return _buildPoster(MediaItem.fromJson(raw), i);
  }

  Widget _buildBody() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SearchBarSection(
          controller: _ctrl,
          searchFocusNode: _searchFocusNode,
          filterFocusNode: _filterFocusNode,
          onMoveLeftFromStart: widget.onOpenSidebar,
        ),
        SizedBox(height: AppSpacing.rowGap(context)),
        _buildResultsArea(),
      ],
    );
  }

    void _syncMetrics(BuildContext ctx) {
    _cols = AppScale.gridColumns(ctx);
    _cardW = AppSizes.posterW(ctx);
    _cardH = AppSizes.posterH(ctx);
    _expW = AppSizes.wideW(ctx);
  }

  @override
  Widget build(BuildContext context) {
    _syncMetrics(context);
    final pad = AppSpacing.side(context);
    return SingleChildScrollView(
      controller: _pageScroll,
      padding: EdgeInsets.symmetric(horizontal: pad, vertical: 24),
      child: _buildBody(),
    );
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
      padding: EdgeInsets.only(bottom: AppSpacing.headerBottom(context)),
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
            separatorBuilder: (_, _) => SizedBox(width: AppSpacing.gap(context)),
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
            mainAxisSpacing: AppSpacing.gap(context),
            crossAxisSpacing: AppSpacing.gap(context),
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

  Widget _buildBody() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SearchBarSection(
          controller: _ctrl,
          searchFocusNode: _searchFocusNode,
          filterFocusNode: _filterFocusNode,
          onMoveDown: _enterGrid,
        ),
        SizedBox(height: AppSpacing.rowGap(context)),
        Focus(
          focusNode: _gridFocusNode,
          onKeyEvent: _handleGridKey,
          child: _buildResultsArea(),
        ),
      ],
    );
  }

    void _syncMetrics(BuildContext ctx) {
    _cols = AppScale.gridColumns(ctx);
    _cardW = AppSizes.posterW(ctx);
    _cardH = AppSizes.posterH(ctx);
    _expW = AppSizes.wideW(ctx);
  }

  @override
  Widget build(BuildContext context) {
    _syncMetrics(context);
    final pad = AppSpacing.side(context);
    return ValueListenableBuilder<bool>(
      valueListenable: InputNav.keyboardMode,
      builder: (_, __, ___) => SingleChildScrollView(
        controller: _pageScroll,
        padding: EdgeInsets.symmetric(horizontal: pad, vertical: 24),
        child: _buildBody(),
      ),
    );
  }
}

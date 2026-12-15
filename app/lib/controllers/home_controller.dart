import 'dart:async';
import 'package:flutter/material.dart';
import '../services/api_service.dart';
import '../theme/app_theme.dart';
import '../widgets/app_startup_splash.dart';

class CatalogRowData {
  final String title;
  final List<MediaItem> items;

  const CatalogRowData(this.title, this.items);
}

class HomeController extends ChangeNotifier {
  bool loading = true;
  List<CatalogRowData> rows = [];

  int selectedRow = 0;
  final List<int> rowIndices = [];
  final List<ScrollController> rowScrollControllers = [];
  final ScrollController verticalScrollController = ScrollController();

  MediaItem? activeHero;
  Timer? _heroDebounce;
  final Map<String, Map<String, dynamic>> metaCache = {};

  double currentCardWidth = AppSizes.posterWidth;
  double currentExpandedWidth = AppSizes.posterExpandedWidth;
  double currentRowExtent = AppSizes.posterHeight + 64.0;

  MediaItem? get currentTvItem {
    if (rows.isEmpty || selectedRow >= rows.length) return null;
    final items = rows[selectedRow].items;
    if (items.isEmpty) return null;
    final idx = rowIndices[selectedRow].clamp(0, items.length - 1);
    return items[idx];
  }

  void setHeroItem(MediaItem item) {
    _heroDebounce?.cancel();
    _heroDebounce = Timer(const Duration(milliseconds: 80), () async {
      final cached = metaCache[item.id];
      if (cached != null) {
        activeHero = item.copyWith(
          certification: cached['certification']?.toString(),
          logo: cached['logo']?.toString(),
          runtime: cached['runtime']?.toString(),
        );
        notifyListeners();
        return;
      }

      activeHero = item;
      notifyListeners();

      final meta = await ApiService.getMeta(item.type, item.id);
      if (meta == null) return;
      metaCache[item.id] = meta;

      if (activeHero?.id == item.id) {
        activeHero = item.copyWith(
          certification: meta['certification']?.toString(),
          logo: meta['logo']?.toString(),
          runtime: meta['runtime']?.toString(),
        );
        notifyListeners();
      }
    });
  }

  Future<void> loadCatalogs({VoidCallback? onReady}) async {
    loading = true;
    notifyListeners();

    final results = await Future.wait([
      ApiService.getCatalog('movie', 'tmdb_lancamentos_filmes'),
      ApiService.getCatalog('movie', 'tmdb_populares_filmes'),
      ApiService.getCatalog('movie', 'tmdb_avaliacoes_filmes'),
      ApiService.getCatalog('series', 'tmdb_avaliacoes_series'),
    ]);

    final loadedRows = <CatalogRowData>[
      if (results[0].isNotEmpty)
        CatalogRowData('Filmes Lançamentos', results[0]),
      if (results[1].isNotEmpty)
        CatalogRowData('Filmes Populares', results[1]),
      if (results[2].isNotEmpty)
        CatalogRowData('Filmes Com Melhores Avaliações', results[2]),
      if (results[3].isNotEmpty)
        CatalogRowData('Séries Com Melhores Avaliações', results[3]),
    ];

    for (final c in rowScrollControllers) {
      c.dispose();
    }
    rowScrollControllers.clear();
    rowIndices.clear();

    for (int i = 0; i < loadedRows.length; i++) {
      rowScrollControllers.add(ScrollController());
      rowIndices.add(0);
    }

    rows = loadedRows;
    selectedRow = 0;
    loading = false;
    notifyListeners();

        if (loadedRows.isNotEmpty && loadedRows.first.items.isNotEmpty) {
      final firstItem = loadedRows.first.items.first;
      setHeroItem(firstItem);
      await ApiService.getMeta(firstItem.type, firstItem.id);
    }
    AppStartupSplash.notifyReady();
    onReady?.call();
  }

  void scrollHorizontalRow(
    int rowIndex,
    int itemIndex, {
    bool isExpanded = false,
    bool instant = false,
  }) {
    if (rowIndex >= rowScrollControllers.length) return;
    final controller = rowScrollControllers[rowIndex];
    if (!controller.hasClients) return;

    final stride = currentCardWidth + AppSpacing.itemGap;
    final extraWidth =
        isExpanded ? (currentExpandedWidth - currentCardWidth) : 0.0;
    final maxExtent = controller.position.maxScrollExtent;

    double targetOffset = itemIndex * stride;
    if (targetOffset + extraWidth > maxExtent) {
      targetOffset = maxExtent + extraWidth;
    }
    final clamped = targetOffset.clamp(0.0, controller.position.maxScrollExtent);

    if (instant) {
      controller.jumpTo(clamped);
    } else {
      controller.animateTo(
        clamped,
        duration: const Duration(milliseconds: 190),
        curve: Curves.easeOutCubic,
      );
    }
  }

  void scrollVerticalToRow(int rowIndex, {bool instant = false}) {
    if (!verticalScrollController.hasClients) return;
    final maxExtent = verticalScrollController.position.maxScrollExtent;
    final target = (rowIndex * currentRowExtent).clamp(0.0, maxExtent);

    if (instant) {
      verticalScrollController.jumpTo(target);
    } else {
      verticalScrollController.animateTo(
        target,
        duration: const Duration(milliseconds: 210),
        curve: Curves.easeOutCubic,
      );
    }
  }

  void selectPosition(int row, int index) {
    selectedRow = row;
    rowIndices[row] = index;
    notifyListeners();
  }

  @override
  void dispose() {
    _heroDebounce?.cancel();
    verticalScrollController.dispose();
    for (final c in rowScrollControllers) {
      c.dispose();
    }
    super.dispose();
  }
}

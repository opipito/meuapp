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

  final ScrollController verticalScrollController = ScrollController();

  MediaItem? activeHero;
  Timer? _heroDebounce;
  final Map<String, Map<String, dynamic>> metaCache = {};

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

    for (int i = 0; i < loadedRows.length; i++) {
      rowScrollControllers.add(ScrollController());
      rowIndices.add(0);
    }

    rows = loadedRows;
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

  @override
  void dispose() {
    _heroDebounce?.cancel();
    verticalScrollController.dispose();
    super.dispose();
  }
}

import 'dart:async';
import 'package:flutter/material.dart';
import '../services/api_service.dart';

class SearchDiscoverController extends ChangeNotifier {
  final TextEditingController textController = TextEditingController();
  Timer? _debounce;
  String selectedFilter = 'Todos';

  static const List<String> filters = [
    'Todos',
    'Filmes',
    'Séries',
    'Canais',
    'Atores',
    'Produtoras',
  ];

    List<MediaItem> popularFallback = [];
  List<Map<String, dynamic>> suggestions = [];
  int highlightedSuggestion = -1;
  bool showSuggestions = false;
  bool searching = false;

  List<Map<String, dynamic>> youtubeResults = [];
  List<Map<String, dynamic>> catalogResults = [];
  int _ytPage = 1;
  int _catPage = 1;
  bool loadingMoreYt = false;
  bool loadingMoreCat = false;
  bool hasMoreYt = true;
  bool hasMoreCat = true;

    catalogResults = results[0];
    youtubeResults = results[1];
    searching = false;
    notifyListeners();
  }

  void moveSuggestion(int delta) {
    if (!showSuggestions || suggestions.isEmpty) return;
    final len = suggestions.length;
    highlightedSuggestion = (highlightedSuggestion + delta) % len;
    if (highlightedSuggestion < 0) highlightedSuggestion += len;
    notifyListeners();
  }

  void applyHighlightedSuggestion() {
    if (highlightedSuggestion < 0 || highlightedSuggestion >= suggestions.length) return;
    final chosen = suggestions[highlightedSuggestion]['text'].toString();
    textController.text = chosen;
      Future<void> executeSearch(String query) async {
    final q = query.trim();
    if (q.isEmpty) return;
    searching = true;
    showSuggestions = false;
    _ytPage = 1;
    _catPage = 1;
    hasMoreYt = true;
    hasMoreCat = true;
    notifyListeners();
    final res = await Future.wait([
      ApiService.searchCatalogUnified(q, filter: selectedFilter, page: 1),
      ApiService.searchYoutube(q, filter: selectedFilter, page: 1),
    ]);
    catalogResults = res[0];
    youtubeResults = res[1];
    hasMoreCat = res[0].isNotEmpty;
    hasMoreYt = res[1].isNotEmpty;
    searching = false;
    notifyListeners();
  }
  Future<void> loadMoreYoutube() async {
    if (loadingMoreYt || !hasMoreYt || !hasQuery) return;
    loadingMoreYt = true;
    notifyListeners();
    final next = await ApiService.searchYoutube(
      textController.text.trim(),
      filter: selectedFilter,
      page: _ytPage + 1,
    );
    if (next.isEmpty) {
      hasMoreYt = false;
    } else {
      _ytPage++;
      youtubeResults = [...youtubeResults, ...next];
    }
    loadingMoreYt = false;
    notifyListeners();
  }
  Future<void> loadMoreCatalog() async {
    if (loadingMoreCat || !hasMoreCat || !hasQuery) return;
    loadingMoreCat = true;
    notifyListeners();
    final next = await ApiService.searchCatalogUnified(
      textController.text.trim(),
      filter: selectedFilter,
      page: _catPage + 1,
    );
    if (next.isEmpty) {
      hasMoreCat = false;
    } else {
      _catPage++;
      catalogResults = [...catalogResults, ...next];
    }
    loadingMoreCat = false;
    notifyListeners();
  }

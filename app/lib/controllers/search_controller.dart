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

  static const List<String> fixedYoutubeHandles = [
    '@ieadicara',
    '@coisasqueeusei_',
    '@carolfiorentinooficial',
  ];
  List<MediaItem> popularFallback = [];
  List<Map<String, dynamic>> suggestions = [];
  int highlightedSuggestion = -1;
  bool showSuggestions = false;
  bool searching = false;
  List<Map<String, dynamic>> youtubeResults = [];
  List<Map<String, dynamic>> catalogResults = [];

  bool get hasQuery => textController.text.trim().isNotEmpty;

  Future<void> loadPopularInitial() async {
    popularFallback = await ApiService.getCatalog('movie', 'tmdb_populares_filmes');
    notifyListeners();
  }

  void setFilter(String value) {
    selectedFilter = value;
    notifyListeners();
    if (hasQuery) executeSearch(textController.text);
  }

  void onQueryChanged(String value) {
    _debounce?.cancel();
    final trimmed = value.trim();
    if (trimmed.isEmpty) {
      suggestions = [];
      showSuggestions = false;
      youtubeResults = [];
      catalogResults = [];
      notifyListeners();
      return;
    }
    _debounce = Timer(const Duration(milliseconds: 250), () => _fetchSuggestions(trimmed));
  }
  Future<void> _fetchSuggestions(String q) async {
    final list = await ApiService.fetchSearchSuggestions(q);
    suggestions = list;
    highlightedSuggestion = -1;
    showSuggestions = list.isNotEmpty;
    notifyListeners();
  }

  Future<void> executeSearch(String query) async {
    final q = query.trim();
    if (q.isEmpty) return;
    searching = true;
    showSuggestions = false;
    notifyListeners();
    final results = await Future.wait([
      ApiService.searchCatalogUnified(q, filter: selectedFilter),
      ApiService.searchYoutube(q, filter: selectedFilter),
    ]);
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
    executeSearch(chosen);
  }

  @override
  void dispose() {
    _debounce?.cancel();
    textController.dispose();
    super.dispose();
  }
}

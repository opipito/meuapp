import 'dart:convert';
import 'package:http/http.dart' as http;
import 'app_prefs.dart';

class MediaItem {
  final String id;
  final String type;
  final String name;
  final String? poster;
  final String? background;
  final String? logo;
  final List<String> genres;
  final String? certification;
  final String? originalLanguage;
  final String? runtime;
  final String? description;
  final String? releaseInfo;
  final String? rating;

  const MediaItem({
    required this.id,
    required this.type,
    required this.name,
    this.poster,
    this.background,
    this.logo,
    this.genres = const [],
    this.certification,
    this.originalLanguage,
    this.runtime,
    this.description,
    this.releaseInfo,
    this.rating,
  });

  MediaItem copyWith({
    String? logo,
    String? certification,
    String? runtime,
    List<String>? genres,
  }) {
    return MediaItem(
      id: id,
      type: type,
      name: name,
      poster: poster,
      background: background,
      logo: logo ?? this.logo,
      genres: genres ?? this.genres,
      certification: certification ?? this.certification,
      originalLanguage: originalLanguage,
      runtime: runtime ?? this.runtime,
      description: description,
      releaseInfo: releaseInfo,
      rating: rating,
    );
  }

  factory MediaItem.fromJson(Map<String, dynamic> json) {
    final rawRating = json['rating'] ?? json['imdbRating'];
    final rawGenres = json['genres'];
    return MediaItem(
      id: (json['id'] ?? '').toString(),
      type: (json['type'] ?? 'movie').toString(),
      name: (json['name'] ?? json['title'] ?? '').toString(),
      poster: json['poster'] as String?,
      background: json['background'] as String?,
      logo: json['logo'] as String?,
      genres: rawGenres is List
          ? rawGenres.map((e) => e.toString()).toList()
          : const [],
      certification: json['certification']?.toString(),
      originalLanguage: json['originalLanguage']?.toString(),
      runtime: json['runtime']?.toString(),
      description: json['description'] as String?,
      releaseInfo: json['releaseInfo']?.toString(),
      rating: rawRating?.toString(),
    );
  }
}

class ApiService {
  static String baseUrl = 'http://localhost:3000';

  static Future<List<MediaItem>> getCatalog(String type, String id) async {
    try {
      final res = await http.get(Uri.parse('$baseUrl/api/catalog/$type/$id')).timeout(const Duration(seconds: 10));
      if (res.statusCode != 200) return [];
      final metas = (jsonDecode(res.body)['metas'] as List<dynamic>? ?? []);
      return metas.map((e) => MediaItem.fromJson(e)).toList();
    } catch (_) { return []; }
  }

  static Future<List<Map<String, dynamic>>> fetchSearchSuggestions(String query) async {
    if (query.trim().length < 2) return [];
    try {
      final q = Uri.encodeQueryComponent(query.trim());
      final uri = Uri.parse('$baseUrl/api/search/suggest?q=$q');
      final res = await http.get(uri).timeout(const Duration(seconds: 5));
      if (res.statusCode != 200) return [];
      final data = jsonDecode(res.body) as Map<String, dynamic>;
      return (data['suggestions'] as List<dynamic>? ?? [])
          .cast<Map<String, dynamic>>();
    } catch (_) {
      return [];
    }
  }

    static Future<List<Map<String, dynamic>>> searchCatalogUnified(
    String query, {
    String filter = 'Todos',
    int page = 1,
  }) async {
    if (query.trim().isEmpty) return [];
    try {
      final q = Uri.encodeQueryComponent(query.trim());
      final f = Uri.encodeQueryComponent(filter);
      final uri = Uri.parse('$baseUrl/api/search?q=$q&filter=$f&page=$page');
      final res = await http.get(uri).timeout(const Duration(seconds: 12));
      if (res.statusCode != 200) return [];
      final data = jsonDecode(res.body) as Map<String, dynamic>;
      return (data['results'] as List<dynamic>? ?? []).cast<Map<String, dynamic>>();
    } catch (_) {
      return [];
    }
  }
    static Future<List<Map<String, dynamic>>> searchYoutube(
    String query, {
    String filter = 'Todos',
    int page = 1,
  }) async {
    if (query.trim().isEmpty) return [];
    try {
      final q = Uri.encodeQueryComponent(query.trim());
      final f = Uri.encodeQueryComponent(filter);
      final uri = Uri.parse('$baseUrl/api/search/youtube?q=$q&filter=$f&page=$page');
      final res = await http.get(uri).timeout(const Duration(seconds: 8));
      if (res.statusCode != 200) return [];
      final data = jsonDecode(res.body) as Map<String, dynamic>;
      return (data['items'] as List<dynamic>? ?? []).cast<Map<String, dynamic>>();
    } catch (_) {
      return [];
    }
  }
    static Future<List<Map<String, dynamic>>> getInitialYoutube() async {
    try {
      final uri = Uri.parse('$baseUrl/api/search/youtube/initial');
      final res = await http.get(uri).timeout(const Duration(seconds: 8));
      if (res.statusCode != 200) return [];
      final data = jsonDecode(res.body) as Map<String, dynamic>;
      return (data['items'] as List<dynamic>? ?? []).cast<Map<String, dynamic>>();
    } catch (_) {
      return [];
    }
  }
  static Future<Map<String, dynamic>?> getMeta(String type, String id) async {
    try {
      final res = await http
          .get(Uri.parse('$baseUrl/api/meta/$type/$id'))
          .timeout(const Duration(seconds: 10));
      if (res.statusCode != 200) return null;
      return (jsonDecode(res.body)['meta'] as Map<String, dynamic>?);
    } catch (_) {
      return null;
    }
  }
  static void warmUpAddon() {
    final url = AppPrefs.aioStreamsUrl.trim();
    if (url.isEmpty) return;
    final clean = url.replaceAll(RegExp(r'/manifest\.json$', caseSensitive: false), '');
    http.get(Uri.parse('$clean/manifest.json')).timeout(const Duration(seconds: 12)).catchError((_) => http.Response('', 200));
  }

    static Future<List<Map<String, dynamic>>> getStreams(
    String type,
    String streamId, {
    String origLang = 'en',
  }) async {
    try {
      final lang = Uri.encodeQueryComponent(origLang);
      final uri = Uri.parse('$baseUrl/api/streams/$type/$streamId?origLang=$lang');
      final res = await http.get(uri).timeout(const Duration(seconds: 18));
      if (res.statusCode != 200) return [];
      final list = (jsonDecode(res.body)['streams'] as List<dynamic>? ?? []);
      return list.cast<Map<String, dynamic>>();
    } catch (_) {
      return [];
    }
  }
  static Future<Map<String, dynamic>> resolveStream({
    String? hash,
    String? magnet,
    int? season,
    int? episode,
  }) async {
    try {
      final uri = Uri.parse('$baseUrl/api/streams/resolve');
      final res = await http
          .post(
            uri,
            headers: {'Content-Type': 'application/json'},
            body: jsonEncode({
              'hash': hash,
              'magnet': magnet,
              'season': season,
              'episode': episode,
            }),
          )
          .timeout(const Duration(seconds: 15));
      if (res.statusCode != 200) return {'status': 'error'};
      return jsonDecode(res.body) as Map<String, dynamic>;
    } catch (_) {
      return {'status': 'error'};
    }
  }
    static Future<List<Map<String, dynamic>>> getTvCatalogs() async {
    try {
      final res = await http
          .get(Uri.parse('$baseUrl/api/tv/catalogs'))
          .timeout(const Duration(seconds: 8));
      if (res.statusCode != 200) return [];
      final list = jsonDecode(res.body)['catalogs'] as List<dynamic>? ?? [];
      return list.cast<Map<String, dynamic>>();
    } catch (_) {
      return [];
    }
  }

  static Future<List<Map<String, dynamic>>> getTvChannels({
    String? catalog,
    String? genre,
  }) async {
    try {
      final params = <String, String>{};
      if (catalog != null && catalog.isNotEmpty) params['catalog'] = catalog;
      if (genre != null && genre.isNotEmpty) params['genre'] = genre;
      final uri = Uri.parse('$baseUrl/api/tv/channels').replace(
        queryParameters: params.isEmpty ? null : params,
      );
      final res = await http.get(uri).timeout(const Duration(seconds: 12));
      if (res.statusCode != 200) return [];
      final list = jsonDecode(res.body)['channels'] as List<dynamic>? ?? [];
      return list.cast<Map<String, dynamic>>();
    } catch (_) {
      return [];
    }
  }
}
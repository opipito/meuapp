import 'dart:convert';
import 'package:http/http.dart' as http;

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
      final res = await http.get(Uri.parse('$baseUrl/api/search/suggest?q=${Uri.encodeQueryComponent(query.trim())}')).timeout(const Duration(seconds: 5));
      if (res.statusCode != 200) return [];
      return (jsonDecode(res.body)['suggestions'] as List<dynamic>? ?? []).cast<Map<String, dynamic>>();
    } catch (_) { return []; }
  }
  static Future<List<Map<String, dynamic>>> fetchSearchSuggestions(
    String query,
  ) async {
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
  }) async {
    if (query.trim().isEmpty) return [];
    try {
      final q = Uri.encodeQueryComponent(query.trim());
      final f = Uri.encodeQueryComponent(filter);
      final uri = Uri.parse('$baseUrl/api/search?q=$q&filter=$f');
      final res = await http.get(uri).timeout(const Duration(seconds: 12));
      if (res.statusCode != 200) return [];
      final data = jsonDecode(res.body) as Map<String, dynamic>;
      return (data['results'] as List<dynamic>? ?? [])
          .cast<Map<String, dynamic>>();
    } catch (_) {
      return [];
    }
  }
  static Future<List<Map<String, dynamic>>> searchYoutube(
    String query, {
    String filter = 'Todos',
  }) async {
    if (query.trim().isEmpty) return [];
    try {
      final q = Uri.encodeQueryComponent(query.trim());
      final f = Uri.encodeQueryComponent(filter);
      final uri = Uri.parse('$baseUrl/api/search/youtube?q=$q&filter=$f');
      final res = await http.get(uri).timeout(const Duration(seconds: 8));
      if (res.statusCode != 200) return [];
      final data = jsonDecode(res.body) as Map<String, dynamic>;
      return (data['items'] as List<dynamic>? ?? [])
          .cast<Map<String, dynamic>>();
    } catch (_) {
      return [];
    }
  }
  static Future<Map<String, dynamic>?> getMeta(String type, String id) async {
    try {
      final uri = Uri.parse('$baseUrl/api/meta/$type/$id');
      final res = await http.get(uri).timeout(const Duration(seconds: 12));
      if (res.statusCode != 200) return null;
      final data = jsonDecode(res.body) as Map<String, dynamic>;
      return data['meta'] as Map<String, dynamic>?;
    } catch (_) {
      return null;
    }
  }
}

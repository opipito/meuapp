import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import '../services/api_service.dart';
import '../theme/app_theme.dart';
import '../widgets/nuvio_poster_card.dart';
import 'meta_details_screen.dart';

class PersonScreen extends StatefulWidget {
  final String personId;
  final String personName;
  final bool isCompany;

  const PersonScreen({
    super.key,
    required this.personId,
    required this.personName,
    this.isCompany = false,
  });

  @override
  State<PersonScreen> createState() => _PersonScreenState();
}

class _PersonScreenState extends State<PersonScreen> {
  bool _loading = true;
  bool _bioExpanded = false;
  Map<String, dynamic>? _person;

  @override
  void initState() {
    super.initState();
    _loadPerson();
  }

  Future<void> _loadPerson() async {
    setState(() => _loading = true);
    try {
      final cleanId = widget.personId.replaceFirst('tmdb-person:', '');
      final uri = Uri.parse('${ApiService.baseUrl}/api/meta/person/$cleanId');
      final res = await http.get(uri).timeout(const Duration(seconds: 12));
      if (!mounted) return;
      if (res.statusCode == 200) {
        final data = jsonDecode(res.body) as Map<String, dynamic>;
        setState(() {
          _person = data['person'] as Map<String, dynamic>?;
          _loading = false;
        });
        return;
      }
    } catch (_) {}
    if (!mounted) return;
    setState(() => _loading = false);
  }

  @override
  Widget build(BuildContext context) {
    final isCompact = MediaQuery.of(context).size.width < 680;
    final horizontalPad = isCompact
        ? AppSpacing.screenHorizontalCompact
        : AppSpacing.screenHorizontal;

    if (_loading) {
      return const Scaffold(
        body: Center(
          child: CircularProgressIndicator(color: AppColors.secondary),
        ),
      );
    }

    final person = _person;
    final name = (person?['name'] ?? widget.personName).toString();
    final photo = person?['photo'] as String?;
    final subtitleParts = <String>[
      if (person?['knownFor'] != null) person!['knownFor'].toString(),
      if (person?['birthSummary'] != null) person!['birthSummary'].toString(),
      if (person?['creditsSummary'] != null)
        person!['creditsSummary'].toString(),
    ];
    final subtitle = subtitleParts.join(' • ');
    final bio =
        (person?['biography'] ?? 'Biografia indisponível em português.')
            .toString();

    // Grade única sem duplicação
    final rawFilmography = (person?['filmography'] as List<dynamic>? ?? []);
    final seenIds = <String>{};
    final filmography = <Map<String, dynamic>>[];
    for (final raw in rawFilmography) {
      final item = raw as Map<String, dynamic>;
      final key = '${item['type'] ?? 'movie'}:${item['id'] ?? ''}';
      if (seenIds.add(key)) {
        filmography.add(item);
      }
    }

    return Scaffold(
      body: SafeArea(
        child: ListView(
          padding: EdgeInsets.fromLTRB(horizontalPad, 20, horizontalPad, 36),
          children: [
            Align(
              alignment: Alignment.centerLeft,
              child: IconButton(
                icon: const Icon(
                  Icons.arrow_back_rounded,
                  color: AppColors.textPrimary,
                ),
                onPressed: () => Navigator.of(context).pop(),
              ),
            ),
            const SizedBox(height: 12),

            // Cabeçalho amplo no topo
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (widget.isCompany)
                  Container(
                    width: 120.0,
                    height: 120.0,
                    padding: const EdgeInsets.all(16.0),
                    decoration: BoxDecoration(
                      color: AppColors.backgroundElevated,
                      borderRadius: BorderRadius.circular(16.0),
                      border: Border.all(color: AppColors.border),
                    ),
                    child: photo != null && photo.isNotEmpty
                        ? Image.network(
                            photo,
                            fit: BoxFit.contain,
                            cacheWidth: 240,
                          )
                        : const Icon(
                            Icons.business_rounded,
                            color: AppColors.textSecondary,
                            size: 40,
                          ),
                  )
                else
                  Container(
                    width: 120.0,
                    height: 120.0,
                    clipBehavior: Clip.antiAlias,
                    decoration: BoxDecoration(
                      color: AppColors.surfaceVariant,
                      shape: BoxShape.circle,
                      border: Border.all(color: AppColors.border),
                    ),
                    child: photo != null && photo.isNotEmpty
                        ? Image.network(
                            photo,
                            fit: BoxFit.cover,
                            cacheWidth: 240,
                            errorBuilder: (_, _, _) => Center(
                              child: Text(
                                name.isNotEmpty ? name[0].toUpperCase() : '?',
                                style: AppTypography.heroTitle,
                              ),
                            ),
                          )
                        : Center(
                            child: Text(
                              name.isNotEmpty ? name[0].toUpperCase() : '?',
                              style: AppTypography.heroTitle,
                            ),
                          ),
                  ),
                const SizedBox(width: 24),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(name, style: AppTypography.heroTitle),
                      if (subtitle.isNotEmpty) ...[
                        const SizedBox(height: 6),
                        Text(
                          subtitle,
                          style: AppTypography.synopsis.copyWith(
                            color: AppColors.textSecondary,
                          ),
                        ),
                      ],
                      const SizedBox(height: 12),
                      Text(
                        bio,
                        maxLines: _bioExpanded ? null : 5,
                        overflow: _bioExpanded
                            ? TextOverflow.visible
                            : TextOverflow.ellipsis,
                        style: AppTypography.synopsis.copyWith(
                          color: AppColors.textSecondary,
                        ),
                      ),
                      if (bio.length > 260) ...[
                        const SizedBox(height: 4),
                        InkWell(
                          onTap: () =>
                              setState(() => _bioExpanded = !_bioExpanded),
                          child: Text(
                            _bioExpanded ? 'Mostrar menos' : 'Ler mais',
                            style: AppTypography.metadata.copyWith(
                              color: AppColors.textPrimary,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
              ],
            ),

            const SizedBox(height: AppSpacing.rowGap),
            const Text('Produções', style: AppTypography.rowTitle),
            const SizedBox(height: AppSpacing.headerBottom),

            if (filmography.isEmpty)
              const Text(
                'Nenhum título encontrado após aplicação dos filtros.',
                style: AppTypography.metadata,
              )
            else
              Wrap(
                spacing: 12.0,
                runSpacing: 16.0,
                children: filmography.map((item) {
                  final rawId = (item['id'] ?? '').toString();
                  final type = (item['type'] ?? 'movie').toString();
                  final poster = item['poster'] as String?;

                  return NuvioPosterCard(
                    imageUrl: poster,
                    onTap: () {
                      if (rawId.isNotEmpty) {
                        Navigator.of(context).push(
                          MaterialPageRoute(
                            builder: (_) => MetaDetailsScreen(
                              type: type,
                              id: rawId,
                            ),
                          ),
                        );
                      }
                    },
                  );
                }).toList(),
              ),
          ],
        ),
      ),
    );
  }
}

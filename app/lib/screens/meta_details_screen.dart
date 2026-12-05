import 'package:flutter/material.dart';
import '../services/api_service.dart';
import '../theme/app_theme.dart';
import '../widgets/nuvio_poster_card.dart';
import 'person_screen.dart';

class MetaDetailsScreen extends StatefulWidget {
  final String type;
  final String id;

  const MetaDetailsScreen({
    super.key,
    required this.type,
    required this.id,
  });

  @override
  State<MetaDetailsScreen> createState() => _MetaDetailsScreenState();
}

class _MetaDetailsScreenState extends State<MetaDetailsScreen> {
  bool _loading = true;
  Map<String, dynamic>? _meta;
  int _selectedSeason = 1;
  bool _isFavorite = false;
  bool _isWatched = false;

  @override
  void initState() {
    super.initState();
    _loadMeta();
  }

  Future<void> _loadMeta() async {
    setState(() => _loading = true);
    final data = await ApiService.getMeta(widget.type, widget.id);
    if (!mounted) return;

    int firstSeason = 1;
    final videos = (data?['videos'] as List<dynamic>? ?? []);
    if (videos.isNotEmpty) {
      final seasons = videos
          .map((v) => (v['season'] as num?)?.toInt() ?? 1)
          .where((s) => s > 0)
          .toSet()
          .toList()
        ..sort();
      if (seasons.isNotEmpty) firstSeason = seasons.first;
    }

    setState(() {
      _meta = data;
      _selectedSeason = firstSeason;
      _loading = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;
    final isCompact = screenWidth < 680;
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

    if (_meta == null) {
      return Scaffold(
        appBar: AppBar(backgroundColor: AppColors.background),
        body: Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text(
                'Não foi possível carregar os detalhes.',
                style: AppTypography.cardTitle,
              ),
              const SizedBox(height: 12),
              OutlinedButton(
                onPressed: _loadMeta,
                child: const Text('Tentar novamente'),
              ),
            ],
          ),
        ),
      );
    }

    final meta = _meta!;
    final isSeries = widget.type == 'series' || widget.type == 'tv';
    final videos = (meta['videos'] as List<dynamic>? ?? []);
    final seasons = videos
        .map((v) => (v['season'] as num?)?.toInt() ?? 1)
        .where((s) => s > 0)
        .toSet()
        .toList()
      ..sort();
    final seasonEpisodes = videos
        .where((v) => ((v['season'] as num?)?.toInt() ?? 1) == _selectedSeason)
        .toList();

    final directors = (meta['director'] as List<dynamic>? ?? [])
        .map((d) => {'name': d.toString(), 'role': 'Direção', 'id': ''})
        .toList();
    final cast = (meta['cast'] as List<dynamic>? ?? [])
        .map((c) => {'name': c.toString(), 'role': 'Elenco', 'id': ''})
        .toList();

    final links = (meta['links'] as List<dynamic>? ?? []);
    final recommendations = links
        .where((l) => l['category'] == 'Mais como este')
        .toList();

    return Scaffold(
      body: Stack(
        children: [
          ListView(
            padding: EdgeInsets.zero,
            children: [
              _DetailsHero(
                meta: meta,
                isSeries: isSeries,
                horizontalPad: horizontalPad,
                isCompact: isCompact,
                isFavorite: _isFavorite,
                isWatched: _isWatched,
                onToggleFavorite: () =>
                    setState(() => _isFavorite = !_isFavorite),
                onToggleWatched: () =>
                    setState(() => _isWatched = !_isWatched),
              ),

              // Temporadas e Episódios (apenas séries, sem título "Temporadas")
              if (isSeries && seasons.isNotEmpty) ...[
                const SizedBox(height: AppSpacing.rowGap),
                SizedBox(
                  height: 40,
                  child: ListView.separated(
                    padding: EdgeInsets.symmetric(horizontal: horizontalPad),
                    scrollDirection: Axis.horizontal,
                    itemCount: seasons.length,
                    separatorBuilder: (_, _) => const SizedBox(width: 10),
                    itemBuilder: (_, i) {
                      final s = seasons[i];
                      final selected = s == _selectedSeason;
                      return _SeasonChip(
                        label: 'Temporada $s',
                        selected: selected,
                        onTap: () => setState(() => _selectedSeason = s),
                      );
                    },
                  ),
                ),
                const SizedBox(height: AppSpacing.headerBottom),
                SizedBox(
                  height: 135.0,
                  child: ListView.separated(
                    padding: EdgeInsets.symmetric(horizontal: horizontalPad),
                    scrollDirection: Axis.horizontal,
                    itemCount: seasonEpisodes.length,
                    separatorBuilder: (_, _) =>
                        const SizedBox(width: AppSpacing.itemGap),
                    itemBuilder: (_, i) => _EpisodeCard(
                      episode: seasonEpisodes[i] as Map<String, dynamic>,
                    ),
                  ),
                ),
              ],

              // Elenco e Direção
              if (directors.isNotEmpty || cast.isNotEmpty) ...[
                const SizedBox(height: AppSpacing.rowGap),
                Padding(
                  padding: EdgeInsets.symmetric(horizontal: horizontalPad),
                  child: const Text(
                    'Elenco e Direção',
                    style: TextStyle(
                      fontFamily: AppTypography.fontFamily,
                      fontSize: 20,
                      fontWeight: FontWeight.w500,
                      color: AppColors.textPrimary,
                    ),
                  ),
                ),
                const SizedBox(height: AppSpacing.headerBottom),
                SizedBox(
                  height: 158,
                  child: ListView(
                    padding: EdgeInsets.symmetric(horizontal: horizontalPad),
                    scrollDirection: Axis.horizontal,
                    children: [
                      ...directors.map(
                        (p) => _PersonCard(
                          name: p['name'] ?? '',
                          role: p['role'] ?? 'Direção',
                        ),
                      ),
                      if (directors.isNotEmpty && cast.isNotEmpty)
                        Padding(
                          padding: const EdgeInsets.only(
                            left: 4,
                            right: 16,
                            top: 14,
                          ),
                          child: Align(
                            alignment: Alignment.topCenter,
                            child: Container(
                              width: 1.0,
                              height: 72.0,
                              color: AppColors.surfaceVariant,
                            ),
                          ),
                        ),
                      ...cast.map(
                        (p) => _PersonCard(
                          name: p['name'] ?? '',
                          role: p['role'] ?? 'Elenco',
                        ),
                      ),
                    ],
                  ),
                ),
              ],

              // Títulos Semelhantes (encerra limpo após esta fileira)
              if (recommendations.isNotEmpty) ...[
                const SizedBox(height: AppSpacing.rowGap),
                Padding(
                  padding: EdgeInsets.symmetric(horizontal: horizontalPad),
                  child: const Text(
                    'Títulos Semelhantes',
                    style: AppTypography.rowTitle,
                  ),
                ),
                const SizedBox(height: AppSpacing.headerBottom),
                SizedBox(
                  height: 196.0,
                  child: ListView.separated(
                    padding: EdgeInsets.symmetric(horizontal: horizontalPad),
                    scrollDirection: Axis.horizontal,
                    itemCount: recommendations.length,
                    separatorBuilder: (_, _) =>
                        const SizedBox(width: AppSpacing.itemGap),
                    itemBuilder: (_, i) {
                      final rec = recommendations[i] as Map<String, dynamic>;
                      final url = (rec['url'] ?? '').toString();
                      final recId = url.split('/').last;
                      return Center(
                        child: NuvioPosterCard(
                          imageUrl: rec['poster'] as String?,
                          onTap: () {
                            if (recId.isNotEmpty) {
                              Navigator.of(context).push(
                                MaterialPageRoute(
                                  builder: (_) => MetaDetailsScreen(
                                    type: widget.type,
                                    id: recId,
                                  ),
                                ),
                              );
                            }
                          },
                        ),
                      );
                    },
                  ),
                ),
              ],

              const SizedBox(height: 36),
            ],
          ),
          Positioned(
            top: 16,
            left: 16,
            child: SafeArea(
              child: CircleAvatar(
                backgroundColor: AppColors.background.withValues(alpha: 0.7),
                child: IconButton(
                  icon: const Icon(
                    Icons.arrow_back_rounded,
                    color: AppColors.textPrimary,
                  ),
                  onPressed: () => Navigator.of(context).pop(),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _DetailsHero extends StatelessWidget {
  final Map<String, dynamic> meta;
  final bool isSeries;
  final double horizontalPad;
  final bool isCompact;
  final bool isFavorite;
  final bool isWatched;
  final VoidCallback onToggleFavorite;
  final VoidCallback onToggleWatched;

  const _DetailsHero({
    required this.meta,
    required this.isSeries,
    required this.horizontalPad,
    required this.isCompact,
    required this.isFavorite,
    required this.isWatched,
    required this.onToggleFavorite,
    required this.onToggleWatched,
  });

  @override
  Widget build(BuildContext context) {
    final bgUrl = (meta['background'] ?? meta['poster']) as String?;
    final logoUrl = meta['logo'] as String?;
    final genres = (meta['genres'] as List<dynamic>? ?? []);
    final mainGenre = genres.isNotEmpty ? genres.first.toString() : null;
    final runtime = meta['runtime']?.toString();
    final year = meta['releaseInfo']?.toString();
    final rating = meta['imdbRating']?.toString();
    final trailers = (meta['trailers'] as List<dynamic>? ?? []);

    final metaParts = <String>[
      isSeries ? 'Série' : 'Filme',
      if (mainGenre != null && mainGenre.isNotEmpty) mainGenre,
      if (runtime != null && runtime.isNotEmpty) runtime,
      if (year != null && year.isNotEmpty) year,
    ];

    return SizedBox(
      height: AppSizes.heroHeight,
      child: Stack(
        children: [
          Positioned.fill(
            child: bgUrl != null
                ? Image.network(
                    bgUrl,
                    fit: BoxFit.cover,
                    cacheWidth: 1280,
                    errorBuilder: (_, _, _) =>
                        Container(color: AppColors.backgroundElevated),
                  )
                : Container(color: AppColors.backgroundElevated),
          ),

          // Degradê vertical para #0D0D0D
          Positioned.fill(
            child: DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: const Alignment(0, -0.4),
                  end: Alignment.bottomCenter,
                  stops: const [0.0, 0.43, 0.71, 1.0],
                  colors: [
                    Colors.transparent,
                    AppColors.background.withValues(alpha: 0.50),
                    AppColors.background.withValues(alpha: 0.85),
                    AppColors.background,
                  ],
                ),
              ),
            ),
          ),

          // Degradê horizontal até 66% da largura
          Positioned.fill(
            child: FractionallySizedBox(
              alignment: Alignment.centerLeft,
              widthFactor: 0.66,
              child: DecoratedBox(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.centerLeft,
                    end: Alignment.centerRight,
                    stops: const [0.0, 0.25, 0.55, 1.0],
                    colors: [
                      AppColors.background.withValues(alpha: 0.98),
                      AppColors.background.withValues(alpha: 0.85),
                      AppColors.background.withValues(alpha: 0.45),
                      Colors.transparent,
                    ],
                  ),
                ),
              ),
            ),
          ),

          Align(
            alignment: Alignment.bottomLeft,
            child: Padding(
              padding: EdgeInsets.fromLTRB(horizontalPad, 24, horizontalPad, 24),
              child: FractionallySizedBox(
                widthFactor: isCompact ? 1.0 : 0.50,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    if (logoUrl != null && logoUrl.isNotEmpty)
                      ConstrainedBox(
                        constraints: const BoxConstraints(
                          maxHeight: AppSizes.heroLogoMaxHeight,
                          maxWidth: AppSizes.heroLogoMaxWidth,
                        ),
                        child: Image.network(
                          logoUrl,
                          fit: BoxFit.contain,
                          errorBuilder: (_, _, _) => Text(
                            (meta['name'] ?? '').toString(),
                            style: AppTypography.heroTitle,
                          ),
                        ),
                      )
                    else
                      Text(
                        (meta['name'] ?? '').toString(),
                        style: AppTypography.heroTitle,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                    const SizedBox(height: 10),
                    Wrap(
                      spacing: 8,
                      runSpacing: 6,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      children: [
                        Text(
                          metaParts.join(' • '),
                          style: AppTypography.metadata,
                        ),
                        if (rating != null && rating.isNotEmpty)
                          Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              const Icon(
                                Icons.star_rounded,
                                color: AppColors.imdbBadge,
                                size: 16,
                              ),
                              const SizedBox(width: 3),
                              Text(
                                rating,
                                style: AppTypography.metadata.copyWith(
                                  color: AppColors.imdbBadge,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ],
                          ),
                      ],
                    ),
                    const SizedBox(height: 10),
                    Text(
                      (meta['description'] ?? '').toString(),
                      maxLines: 4,
                      overflow: TextOverflow.ellipsis,
                      style: AppTypography.synopsis,
                    ),
                    const SizedBox(height: 16),
                    Wrap(
                      spacing: 10,
                      runSpacing: 8,
                      children: [
                        ElevatedButton.icon(
                          onPressed: () {},
                          icon: const Icon(Icons.play_arrow_rounded, size: 20),
                          label: const Text(
                            'Assistir',
                            style: TextStyle(fontWeight: FontWeight.w600),
                          ),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: AppColors.secondary,
                            foregroundColor: AppColors.onSecondary,
                            padding: const EdgeInsets.symmetric(
                              horizontal: 22,
                              vertical: 12,
                            ),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(24),
                            ),
                          ),
                        ),
                        if (trailers.isNotEmpty)
                          _ActionPill(
                            icon: Icons.ondemand_video_rounded,
                            label: 'Trailer',
                            onTap: () {},
                          ),
                        _ActionPill(
                          icon: isFavorite
                              ? Icons.bookmark_rounded
                              : Icons.bookmark_border_rounded,
                          label: isFavorite ? 'Na Lista' : 'Minha Lista',
                          onTap: onToggleFavorite,
                        ),
                        _ActionPill(
                          icon: isWatched
                              ? Icons.check_circle_rounded
                              : Icons.check_circle_outline_rounded,
                          label: isWatched ? 'Assistido' : 'Marcar assistido',
                          onTap: onToggleWatched,
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _ActionPill extends StatelessWidget {
  final IconData icon;
  final String label;
  final VoidCallback onTap;

  const _ActionPill({
    required this.icon,
    required this.label,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return OutlinedButton.icon(
      onPressed: onTap,
      icon: Icon(icon, size: 18),
      label: Text(label),
      style: OutlinedButton.styleFrom(
        backgroundColor: AppColors.backgroundCard,
        foregroundColor: AppColors.textPrimary,
        side: const BorderSide(color: AppColors.border),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(24),
        ),
      ),
    );
  }
}

class _SeasonChip extends StatelessWidget {
  final String label;
  final bool selected;
  final VoidCallback onTap;

  const _SeasonChip({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(14.0),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        decoration: BoxDecoration(
          color: selected ? AppColors.focusBackground : AppColors.backgroundCard,
          borderRadius: BorderRadius.circular(14.0),
          border: Border.all(
            color: selected ? AppColors.focusBorder : AppColors.border,
            width: selected ? AppSizes.focusBorderWidth : 1.0,
          ),
        ),
        child: Center(
          child: Text(
            label,
            style: TextStyle(
              fontFamily: AppTypography.fontFamily,
              fontSize: 13,
              fontWeight: selected ? FontWeight.w600 : FontWeight.w500,
              color: AppColors.textPrimary,
            ),
          ),
        ),
      ),
    );
  }
}

class _EpisodeCard extends StatefulWidget {
  final Map<String, dynamic> episode;

  const _EpisodeCard({required this.episode});

  @override
  State<_EpisodeCard> createState() => _EpisodeCardState();
}

class _EpisodeCardState extends State<_EpisodeCard> {
  bool _focused = false;

  @override
  Widget build(BuildContext context) {
    final epNum = widget.episode['episode']?.toString() ?? '1';
    final title = widget.episode['title']?.toString() ?? 'Episódio $epNum';
    final thumb = widget.episode['thumbnail'] as String?;

    return AnimatedScale(
      scale: _focused ? AppSizes.focusScale : 1.0,
      duration: const Duration(milliseconds: 140),
      child: InkWell(
        onTap: () {},
        onFocusChange: (f) => setState(() => _focused = f),
        onHover: (h) => setState(() => _focused = h),
        borderRadius: BorderRadius.circular(12.0),
        child: Container(
          width: 240.0,
          height: 135.0,
          clipBehavior: Clip.antiAlias,
          decoration: BoxDecoration(
            color: AppColors.backgroundCard,
            borderRadius: BorderRadius.circular(12.0),
            border: Border.all(
              color: _focused ? AppColors.focusBorder : AppColors.border,
              width: _focused ? AppSizes.focusBorderWidth : 1.0,
            ),
          ),
          child: Stack(
            children: [
              Positioned.fill(
                child: thumb != null
                    ? Image.network(
                        thumb,
                        fit: BoxFit.cover,
                        cacheWidth: 320,
                        errorBuilder: (_, _, _) => const Center(
                          child: Icon(
                            Icons.play_circle_outline_rounded,
                            color: AppColors.textDisabled,
                            size: 32,
                          ),
                        ),
                      )
                    : const Center(
                        child: Icon(
                          Icons.play_circle_outline_rounded,
                          color: AppColors.textDisabled,
                          size: 32,
                        ),
                      ),
              ),
              Positioned.fill(
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.center,
                      end: Alignment.bottomCenter,
                      colors: [
                        Colors.transparent,
                        Colors.black.withValues(alpha: 0.85),
                      ],
                    ),
                  ),
                ),
              ),
              Positioned(
                left: 10,
                right: 10,
                bottom: 10,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      'E$epNum',
                      style: AppTypography.badge.copyWith(
                        fontSize: 11,
                        color: AppColors.textSecondary,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontFamily: AppTypography.fontFamily,
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                        color: AppColors.textPrimary,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _PersonCard extends StatelessWidget {
  final String name;
  final String role;

  const _PersonCard({required this.name, required this.role});

  @override
  Widget build(BuildContext context) {
    final initial = name.isNotEmpty ? name[0].toUpperCase() : '?';
    return InkWell(
      onTap: () {
        Navigator.of(context).push(
          MaterialPageRoute(
            builder: (_) => PersonScreen(
              personId: name,
              personName: name,
            ),
          ),
        );
      },
      borderRadius: BorderRadius.circular(12),
      child: SizedBox(
        width: 150.0,
        child: Column(
          children: [
            Container(
              width: 100.0,
              height: 100.0,
              decoration: BoxDecoration(
                color: AppColors.surfaceVariant,
                shape: BoxShape.circle,
                border: Border.all(color: AppColors.border),
              ),
              child: Center(
                child: Text(
                  initial,
                  style: const TextStyle(
                    fontFamily: AppTypography.fontFamily,
                    fontSize: 28,
                    fontWeight: FontWeight.w600,
                    color: AppColors.textPrimary,
                  ),
                ),
              ),
            ),
            const SizedBox(height: 10.0),
            Text(
              name,
              textAlign: TextAlign.center,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: AppTypography.metadata,
            ),
            const SizedBox(height: 4.0),
            Text(
              role,
              textAlign: TextAlign.center,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: AppTypography.badge.copyWith(color: AppColors.textTertiary),
            ),
          ],
        ),
      ),
    );
  }
}

class _SimilarCard extends StatefulWidget {
  final String title;
  final VoidCallback onTap;

  const _SimilarCard({required this.title, required this.onTap});

  @override
  State<_SimilarCard> createState() => _SimilarCardState();
}

class _SimilarCardState extends State<_SimilarCard> {
  bool _focused = false;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: AppSizes.posterWidth,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          AnimatedScale(
            scale: _focused ? AppSizes.focusScale : 1.0,
            duration: const Duration(milliseconds: 140),
            child: InkWell(
              onTap: widget.onTap,
              onFocusChange: (f) => setState(() => _focused = f),
              onHover: (h) => setState(() => _focused = h),
              borderRadius: BorderRadius.circular(AppSizes.posterRadius),
              child: Container(
                width: AppSizes.posterWidth,
                height: AppSizes.posterHeight,
                decoration: BoxDecoration(
                  color: AppColors.backgroundCard,
                  borderRadius: BorderRadius.circular(AppSizes.posterRadius),
                  border: Border.all(
                    color: _focused ? AppColors.focusBorder : AppColors.border,
                    width: _focused ? AppSizes.focusBorderWidth : 1.0,
                  ),
                ),
                child: const Center(
                  child: Icon(
                    Icons.movie_outlined,
                    color: AppColors.textDisabled,
                    size: 30,
                  ),
                ),
              ),
            ),
          ),
          const SizedBox(height: 8),
          Text(
            widget.title,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: AppTypography.cardTitle,
          ),
        ],
      ),
    );
  }
}

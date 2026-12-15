import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../theme/app_theme.dart';
import '../screens/meta_details_screen.dart';
import '../screens/person_screen.dart';
import 'details_extra_cards.dart';
import 'poster_card.dart';

class DetailsStageTwo extends StatelessWidget {
  final Map<String, dynamic> meta;
  final bool isSeries;
  final int selectedSeason;
  final double horizontalPad;
  final ValueChanged<int> onSelectSeason;
  final VoidCallback onReachTop;
  final VoidCallback onReachBottom;
  final ValueChanged<Map<String, dynamic>>? onSelectEpisode;

  const DetailsStageTwo({
    super.key,
    required this.meta,
    required this.isSeries,
    required this.selectedSeason,
    required this.horizontalPad,
    required this.onSelectSeason,
    required this.onReachTop,
    required this.onReachBottom,
             this.onSelectEpisode,
  });

  @override
  Widget build(BuildContext context) {
    final seasons = (meta['seasons'] as List<dynamic>? ?? []);
    final networks = (meta['networks'] as List<dynamic>? ?? []);
    final studios = (meta['studios'] as List<dynamic>? ?? []);
    final companies = isSeries && networks.isNotEmpty ? networks : studios;
    final directors = (meta['directors'] as List<dynamic>? ?? []);
    final cast = (meta['cast'] as List<dynamic>? ?? []);
    final collection = meta['collection'] as Map<String, dynamic>?;
    final colParts = (collection?['parts'] as List<dynamic>? ?? []);

    Map<String, dynamic>? currentSeason;
    for (final s in seasons) {
      if ((s['seasonNumber'] as num?)?.toInt() == selectedSeason) {
        currentSeason = s as Map<String, dynamic>;
        break;
      }
    }
    final episodes = (currentSeason?['episodes'] as List<dynamic>? ?? []);
    return SafeArea(
      child: ListView(
        padding: const EdgeInsets.only(top: 56, bottom: 28),
        children: [
          if (isSeries && seasons.isNotEmpty) ...[
            _buildSeasonsRow(seasons),
            const SizedBox(height: 14),
            _buildEpisodesRow(episodes),
            const SizedBox(height: AppSpacing.rowGap),
          ],
          if (companies.isNotEmpty) ...[
            _sectionTitle(isSeries && networks.isNotEmpty ? 'Emissoras' : 'Produtoras'),
            _buildCompaniesRow(context, companies),
            const SizedBox(height: AppSpacing.rowGap),
          ],
          if (directors.isNotEmpty || cast.isNotEmpty) ...[
            _sectionTitle('Elenco e Direção'),
            _buildPeopleRow(context, directors, cast),
            const SizedBox(height: AppSpacing.rowGap),
          ],
          if (!isSeries && colParts.isNotEmpty) ...[
            _sectionTitle((collection?['name'] ?? 'Coleção').toString()),
            _buildCollectionRow(context, colParts),
          ],
        ],
      ),
    );
  }
  Widget _sectionTitle(String text) {
    return Padding(
      padding: EdgeInsets.fromLTRB(horizontalPad, 0, horizontalPad, 10),
      child: Text(text, style: AppTypography.rowTitle),
    );
  }

  Widget _buildSeasonsRow(List<dynamic> seasons) {
    return SizedBox(
      height: 40,
      child: ListView.separated(
        padding: EdgeInsets.symmetric(horizontal: horizontalPad),
        scrollDirection: Axis.horizontal,
        itemCount: seasons.length,
        separatorBuilder: (_, _) => const SizedBox(width: 10),
        itemBuilder: (_, i) {
          final s = seasons[i] as Map<String, dynamic>;
          final numVal = (s['seasonNumber'] as num?)?.toInt() ?? 1;
          final active = numVal == selectedSeason;
          return _SeasonPill(
            label: 'Temporada $numVal',
            active: active,
            autofocus: i == 0,
            onTap: () => onSelectSeason(numVal),
          );
        },
      ),
    );
  }
  Widget _buildEpisodesRow(List<dynamic> episodes) {
    return SizedBox(
      height: 146,
      child: ListView.separated(
        padding: EdgeInsets.symmetric(horizontal: horizontalPad),
        scrollDirection: Axis.horizontal,
        itemCount: episodes.length,
        separatorBuilder: (_, _) => const SizedBox(width: AppSpacing.itemGap),
        itemBuilder: (_, i) {
          final ep = episodes[i] as Map<String, dynamic>;
          return DetailsEpisodeCard(
            episode: ep,
            onTap: () => onSelectEpisode?.call(ep),
          );
        },
      ),
    );
  }
  Widget _buildCompaniesRow(BuildContext context, List<dynamic> companies) {
    return SizedBox(
      height: 82,
      child: ListView.separated(
        padding: EdgeInsets.symmetric(horizontal: horizontalPad),
        scrollDirection: Axis.horizontal,
        itemCount: companies.length,
        separatorBuilder: (_, _) => const SizedBox(width: 12),
        itemBuilder: (_, i) {
          final c = companies[i] as Map<String, dynamic>;
          return DetailsCompanyCard(
            company: c,
            onTap: () {
              final cid = (c['id'] ?? '').toString();
              if (cid.isEmpty) return;
              Navigator.of(context).push(
                MaterialPageRoute(
                  builder: (_) => PersonScreen(personId: cid, personName: '${c['name']}'),
                 ),
                );
              },
            );
        },
      ),
    );
  }
  Widget _buildPeopleRow(BuildContext context, List<dynamic> directors, List<dynamic> cast) {
    final all = <Map<String, dynamic>>[
      for (final d in directors) {...(d as Map<String, dynamic>), '_role': 'Direção'},
      for (final c in cast) {...(c as Map<String, dynamic>), '_role': (c['character'] ?? 'Elenco').toString()},
    ];
    return SizedBox(
      height: 152,
      child: ListView.separated(
        padding: EdgeInsets.symmetric(horizontal: horizontalPad),
        scrollDirection: Axis.horizontal,
        itemCount: all.length,
        separatorBuilder: (_, _) => const SizedBox(width: 8),
        itemBuilder: (_, i) {
          final p = all[i];
          return DetailsPersonCard(
            person: p,
            roleLabel: p['_role'].toString(),
            onTap: () => Navigator.of(context).push(
              MaterialPageRoute(
                builder: (_) => PersonScreen(personId: (p['id'] ?? '').toString(), personName: (p['name'] ?? '').toString()),
              ),
            ),
          );
        },
      ),
    );
  }
  Widget _buildCollectionRow(BuildContext context, List<dynamic> parts) {
    return SizedBox(
      height: 146,
      child: ListView.separated(
        padding: EdgeInsets.symmetric(horizontal: horizontalPad),
        scrollDirection: Axis.horizontal,
        itemCount: parts.length,
        separatorBuilder: (_, _) => const SizedBox(width: AppSpacing.itemGap),
        itemBuilder: (_, i) {
          final p = parts[i] as Map<String, dynamic>;
          return DetailsCollectionCard(
            item: p,
            onTap: () => Navigator.of(context).push(
              MaterialPageRoute(
                builder: (_) => MetaDetailsScreen(type: 'movie', id: (p['id'] ?? '').toString()),
              ),
            ),
          );
        },
      ),
    );
  }
}
class DetailsStageThree extends StatelessWidget {
  final List<dynamic> recommendations;
  final String mediaType;
  final double horizontalPad;

  const DetailsStageThree({
    super.key,
    required this.recommendations,
    required this.mediaType,
    required this.horizontalPad,
  });

  @override
  Widget build(BuildContext context) {
    final screenW = MediaQuery.of(context).size.width;
    final usableW = (screenW - horizontalPad * 2).clamp(280.0, 4000.0);
    final cardW = ((usableW - AppSpacing.itemGap * 7) / 7.5).clamp(115.0, 220.0);
    final cardH = cardW * 1.48;
    final expW = cardW * 2.5 + AppSpacing.itemGap * 1.5;
    return Align(
      alignment: Alignment.bottomLeft,
      child: Padding(
        padding: const EdgeInsets.only(bottom: 28),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: EdgeInsets.fromLTRB(horizontalPad, 0, horizontalPad, 12),
              child: const Text('Títulos Semelhantes', style: AppTypography.rowTitle),
            ),
            SizedBox(
              height: cardH + 6,
              child: ListView.separated(
                padding: EdgeInsets.symmetric(horizontal: horizontalPad),
                scrollDirection: Axis.horizontal,
                itemCount: recommendations.length,
                separatorBuilder: (_, _) => const SizedBox(width: AppSpacing.itemGap),
                itemBuilder: (ctx, i) {
                  final rec = recommendations[i] as Map<String, dynamic>;
                  return Center(
                    child: PosterCard(
                      imageUrl: rec['poster'] as String?,
                      backdropUrl: rec['background'] as String?,
                      logoUrl: rec['logo'] as String?,
                      title: (rec['name'] ?? '').toString(),
                      width: cardW,
                      height: cardH,
                      expandedWidth: expW,
                      onTap: () => Navigator.of(ctx).push(
                        MaterialPageRoute(
                          builder: (_) => MetaDetailsScreen(type: (rec['type'] ?? mediaType).toString(), id: (rec['id'] ?? '').toString()),
                        ),
                      ),
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}
class _SeasonPill extends StatefulWidget {
  final String label;
  final bool active;
  final bool autofocus;
  final VoidCallback onTap;
  const _SeasonPill({required this.label, required this.active, this.autofocus = false, required this.onTap});

  @override
  State<_SeasonPill> createState() => _SeasonPillState();
}

class _SeasonPillState extends State<_SeasonPill> {
  bool _focused = false;
  @override
  Widget build(BuildContext context) {
    final highlight = widget.active || _focused;
    return ChoiceChip(
      label: Text(widget.label),
      selected: widget.active,
      autofocus: widget.autofocus,
      onSelected: (_) => widget.onTap(),
      selectedColor: AppColors.focusBackground,
      backgroundColor: AppColors.backgroundCard,
      side: BorderSide(color: highlight ? AppColors.focusBorder : AppColors.border, width: highlight ? 2.0 : 1.0),
      labelStyle: TextStyle(color: Colors.white, fontSize: 13, fontWeight: highlight ? FontWeight.w600 : FontWeight.w500),
    );
  }
}

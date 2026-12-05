import 'package:flutter/material.dart';
import '../services/api_service.dart';
import '../theme/app_theme.dart';
import 'nuvio_poster_card.dart';

class HomeCarouselRow extends StatelessWidget {
  final String title;
  final List<MediaItem> items;
  final MediaItem? activeHero;
  final Map<String, Map<String, dynamic>> metaCache;
  final double horizontalPad;
  final double cardWidth;
  final double cardHeight;
  final double expandedWidth;
  final bool isCompact;
  final bool isTvMode;
  final bool isRowActive;
  final int activeCardIndex;
  final ScrollController scrollController;
  final void Function(int index, MediaItem item) onCardHoverOrFocus;
  final void Function(int index, bool expanded) onCardExpanded;
  final void Function(int index, MediaItem item) onCardTap;

  const HomeCarouselRow({
    super.key,
    required this.title,
    required this.items,
    required this.activeHero,
    required this.metaCache,
    required this.horizontalPad,
    required this.cardWidth,
    required this.cardHeight,
    required this.expandedWidth,
    required this.isCompact,
    required this.isTvMode,
    required this.isRowActive,
    required this.activeCardIndex,
    required this.scrollController,
    required this.onCardHoverOrFocus,
    required this.onCardExpanded,
    required this.onCardTap,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Padding(
          padding: EdgeInsets.symmetric(horizontal: horizontalPad),
          child: SizedBox(
            height: 28,
            child: Align(
              alignment: Alignment.centerLeft,
              child: Text(title, style: AppTypography.rowTitle),
            ),
          ),
        ),
        const SizedBox(height: AppSpacing.headerBottom),
        SizedBox(
          height: cardHeight + 6,
          child: ListView.separated(
            controller: scrollController,
            scrollDirection: Axis.horizontal,
            physics: isTvMode
                ? const NeverScrollableScrollPhysics()
                : const BouncingScrollPhysics(),
            padding: EdgeInsets.symmetric(horizontal: horizontalPad),
            itemCount: items.length,
            separatorBuilder: (ctx, idx) =>
                const SizedBox(width: AppSpacing.itemGap),
            itemBuilder: (ctx, index) {
              final item = items[index];
              final isSelectedSlot = isRowActive && index == activeCardIndex;
              final resolvedLogo = (activeHero?.id == item.id)
                  ? activeHero?.logo
                  : (metaCache[item.id]?['logo']?.toString() ?? item.logo);

              return Center(
                child: NuvioPosterCard(
                  key: ValueKey('${title}_${item.id}_$index'),
                  imageUrl: item.poster,
                  backdropUrl: item.background,
                  logoUrl: resolvedLogo,
                  title: item.name,
                  width: cardWidth,
                  height: cardHeight,
                  expandedWidth: expandedWidth,
                  expandAfterDelay: !isCompact,
                  isSelectedSlot: isSelectedSlot,
                  allowMouseHover: !isTvMode,
                  onFocus: () => onCardHoverOrFocus(index, item),
                  onExpandChanged: (exp) => onCardExpanded(index, exp),
                  onTap: () => onCardTap(index, item),
                ),
              );
            },
          ),
        ),
      ],
    );
  }
}
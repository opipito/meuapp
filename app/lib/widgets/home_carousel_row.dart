import 'package:flutter/material.dart';
import '../services/api_service.dart';
import '../theme/app_theme.dart';
import 'poster_card.dart';

class HomeCarouselRow extends StatelessWidget {
  final String title;
  final List<MediaItem> items;
  final MediaItem? activeHero;
  final Map<String, Map<String, dynamic>> metaCache;
  final double? horizontalPad;
  final double? cardWidth;
  final double? cardHeight;
  final double? expandedWidth;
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
    this.horizontalPad,
    this.cardWidth,
    this.cardHeight,
    this.expandedWidth,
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
    final hPad = horizontalPad ?? AppSpacing.side(context);
    final cW = cardWidth ?? AppSizes.posterW(context);
    final cH = cardHeight ?? AppSizes.posterH(context);
    final expW = expandedWidth ?? AppSizes.wideW(context);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Padding(
          padding: EdgeInsets.symmetric(horizontal: hPad),
          child: SizedBox(
            height: 28,
            child: Align(
              alignment: Alignment.centerLeft,
              child: Text(title, style: AppTypography.rowTitle),
            ),
          ),
        ),
        SizedBox(height: AppSpacing.headerBottom(context)),
        SizedBox(
          height: cH + 6,
          child: ListView.separated(
            controller: scrollController,
            scrollDirection: Axis.horizontal,
            physics: const BouncingScrollPhysics(),
            padding: EdgeInsets.symmetric(horizontal: hPad),
            itemCount: items.length,
            separatorBuilder: (ctx, idx) =>
                SizedBox(width: AppSpacing.gap(context)),
            itemBuilder: (ctx, index) {
              final item = items[index];
              final isSelectedSlot = isRowActive && index == activeCardIndex;
              final resolvedLogo = (activeHero?.id == item.id)
                  ? activeHero?.logo
                  : (metaCache[item.id]?['logo']?.toString() ?? item.logo);

              return Center(
                child: PosterCard(
                  key: ValueKey('${title}_${item.id}_$index'),
                  imageUrl: item.poster,
                  backdropUrl: item.background,
                  logoUrl: resolvedLogo,
                  title: item.name,
                  width: cW,
                  height: cH,
                  expandedWidth: expW,
                  expandAfterDelay: !isCompact,
                  isSelectedSlot: isSelectedSlot,
                  allowMouseHover: true,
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
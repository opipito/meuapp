import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../services/api_service.dart';
import '../theme/app_theme.dart';
import 'poster_card.dart';

class HomeCarouselRow extends StatelessWidget {
  final String title;
  final List<MediaItem> items;
  final bool autofocusFirst;
  final VoidCallback? onOpenSidebar;
  final void Function(MediaItem item) onCardFocus;
  final void Function(MediaItem item) onCardTap;
  const HomeCarouselRow({
    super.key,
    required this.title,
    required this.items,
    this.autofocusFirst = false,
    this.onOpenSidebar,
    required this.onCardFocus,
    required this.onCardTap,
  });

  @override
  Widget build(BuildContext context) {
    final hPad = AppSpacing.side(context);
    final cW = AppSizes.posterW(context);
    final cH = AppSizes.posterH(context);
    final expW = AppSizes.wideW(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Padding(
          padding: EdgeInsets.symmetric(horizontal: hPad),
          child: Text(title, style: AppTypography.rowTitle),
        ),
        SizedBox(height: AppSpacing.headerBottom(context)),
        SizedBox(
          height: cH + 6,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            physics: const BouncingScrollPhysics(),
            padding: EdgeInsets.symmetric(horizontal: hPad),
            itemCount: items.length,
            separatorBuilder: (_, _) =>
                SizedBox(width: AppSpacing.gap(context)),
            itemBuilder: (ctx, index) {
              final item = items[index];
              final card = PosterCard(
                key: ValueKey('${title}_${item.id}_$index'),
                imageUrl: item.poster,
                backdropUrl: item.background,
                logoUrl: item.logo,
                title: item.name,
                width: cW,
                height: cH,
                expandedWidth: expW,
                autofocus: autofocusFirst && index == 0,
                expandAfterDelay: MediaQuery.sizeOf(context).width >= 700,
                onFocus: () => onCardFocus(item),
                onTap: () => onCardTap(item),
              );
              if (index == 0 && onOpenSidebar != null) {
                return Focus(
                  onKeyEvent: (_, e) {
                    if (e is KeyDownEvent &&
                        (e.logicalKey == LogicalKeyboardKey.arrowLeft ||
                            e.logicalKey == LogicalKeyboardKey.numpad4)) {
                      onOpenSidebar!();
                      return KeyEventResult.handled;
                    }
                    return KeyEventResult.ignored;
                  },
                  child: card,
                );
              }
              return card;
            },
          ),
        ),
      ],
    );
  }
}

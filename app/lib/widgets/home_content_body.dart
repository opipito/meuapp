import 'package:flutter/material.dart';
import '../controllers/home_controller.dart';
import '../services/api_service.dart';
import '../theme/app_theme.dart';
import '../utils/input_nav.dart';
import 'home_carousel_row.dart';

class HomeContentBody extends StatelessWidget {
  final HomeController ctrl;
  final double horizontalPad;
  final double cardWidth;
  final double cardHeight;
  final double expandedWidth;
  final double rowContentHeight;
  final double rowSlotHeight;
  final double bottomPadding;
  final bool isCompact;
  final bool isTvMode;
  final void Function(MediaItem item) onOpenDetails;

  const HomeContentBody({
    super.key,
    required this.ctrl,
    required this.horizontalPad,
    required this.cardWidth,
    required this.cardHeight,
    required this.expandedWidth,
    required this.rowContentHeight,
    required this.rowSlotHeight,
    required this.bottomPadding,
    required this.isCompact,
    required this.isTvMode,
    required this.onOpenDetails,
  });

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<bool>(
      valueListenable: InputNav.keyboardMode,
      builder: (context, kbMode, _) {
        return Scrollbar(
      controller: ctrl.verticalScrollController,
      thumbVisibility: !isCompact,
      interactive: true,
      child: RefreshIndicator(
        onRefresh: () => ctrl.loadCatalogs(),
        child: ListView(
          controller: ctrl.verticalScrollController,
          physics: const BouncingScrollPhysics(),
          padding: EdgeInsets.only(bottom: bottomPadding),
          children: [
            if (ctrl.loading)
              const Padding(
                padding: EdgeInsets.symmetric(vertical: 48),
                child: Center(
                  child: CircularProgressIndicator(color: AppColors.accentBlue),
                ),
              )
            else if (ctrl.rows.isEmpty)
              _buildErrorState()
            else
              ...List.generate(ctrl.rows.length, (rIdx) {
                final row = ctrl.rows[rIdx];
                final active = kbMode && ctrl.selectedRow == rIdx;
                final cardIdx = ctrl.rowIndices[rIdx];

                return SizedBox(
                  height: rIdx < ctrl.rows.length - 1
                      ? rowSlotHeight
                      : rowContentHeight,
                  child: Align(
                    alignment: Alignment.topLeft,
                    child: HomeCarouselRow(
                      title: row.title,
                      items: row.items,
                      activeHero: ctrl.activeHero,
                      metaCache: ctrl.metaCache,
                      horizontalPad: horizontalPad,
                      cardWidth: cardWidth,
                      cardHeight: cardHeight,
                      expandedWidth: expandedWidth,
                      isCompact: isCompact,
                      isTvMode: isTvMode,
                      isRowActive: active,
                      activeCardIndex: cardIdx,
                      scrollController: ctrl.rowScrollControllers[rIdx],
                      onCardHoverOrFocus: (idx, item) {
                        if (!kbMode) ctrl.setHeroItem(item);
                      },
                      onCardExpanded: (idx, expanded) {
                        if (active && idx == cardIdx && expanded) {
                          WidgetsBinding.instance.addPostFrameCallback((_) {
                            ctrl.scrollHorizontalRow(
                              rIdx,
                              idx,
                              isExpanded: true,
                            );
                          });
                        }
                      },
                      onCardTap: (idx, item) {
                        ctrl.selectPosition(rIdx, idx);
                        onOpenDetails(item);
                      },
                    ),
                  ),
                );
              }),
          ],
        ),
      ),
    );
    },
    );
  }

  Widget _buildErrorState() {
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: horizontalPad, vertical: 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Não foi possível conectar ao servidor local.',
            style: AppTypography.cardTitle,
          ),
          const SizedBox(height: 6),
          const Text(
            'Verifique se o backend está rodando em http://localhost:3000.',
            style: AppTypography.metadata,
          ),
          const SizedBox(height: 12),
          OutlinedButton(
            onPressed: () => ctrl.loadCatalogs(),
            style: OutlinedButton.styleFrom(
              foregroundColor: AppColors.textPrimary,
              side: const BorderSide(color: AppColors.border),
            ),
            child: const Text('Tentar novamente'),
          ),
        ],
      ),
    );
  }
}

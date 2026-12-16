import 'package:flutter/material.dart';
import '../controllers/home_controller.dart';
import '../services/api_service.dart';
import '../theme/app_theme.dart';
import 'home_carousel_row.dart';

class HomeContentBody extends StatelessWidget {
  final HomeController ctrl;
  final double horizontalPad;
  final double rowContentHeight;
  final double rowSlotHeight;
  final double bottomPadding;
  final VoidCallback? onOpenSidebar;
  final void Function(MediaItem item) onOpenDetails;
  
  const HomeContentBody({
    super.key,
    required this.ctrl,
    required this.horizontalPad,
    required this.rowContentHeight,
    required this.rowSlotHeight,
    required this.bottomPadding,
    this.onOpenSidebar,
    required this.onOpenDetails,
  });

  @override
  Widget build(BuildContext context) {
    return Scrollbar(
      controller: ctrl.verticalScrollController,
      thumbVisibility: MediaQuery.sizeOf(context).width >= 700,
      interactive: true,
      child: RefreshIndicator(
        onRefresh: () => ctrl.loadCatalogs(),
        child: ListView(
          controller: ctrl.verticalScrollController,
          physics: const BouncingScrollPhysics(),
          padding: EdgeInsets.only(bottom: bottomPadding),
          children: [
            else
              ...List.generate(ctrl.rows.length, (rIdx) {
                final row = ctrl.rows[rIdx];
                return SizedBox(
                  height: rIdx < ctrl.rows.length - 1
                      ? rowSlotHeight
                      : rowContentHeight,
                  child: Align(
                    alignment: Alignment.topLeft,
                    child: HomeCarouselRow(
                      title: row.title,
                      items: row.items,
                      autofocusFirst: rIdx == 0,
                      onOpenSidebar: onOpenSidebar,
                      onCardFocus: (item) => ctrl.setHeroItem(item),
                      onCardTap: (item) => onOpenDetails(item),
                    ),
                  ),
                );
              }),
          ],
        ),
      ),
    );
  }

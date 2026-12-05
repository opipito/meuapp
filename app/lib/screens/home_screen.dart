import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../controllers/home_controller.dart';
import '../services/api_service.dart';
import '../theme/app_theme.dart';
import '../widgets/home_carousel_row.dart';
import '../widgets/home_hero_banner.dart';
import 'meta_details_screen.dart';

class HomeScreen extends StatefulWidget {
  final bool isTvMode;
  final bool isFullScreen;
  final bool showFullScreenButton;
  final VoidCallback? onToggleFullScreen;
  final VoidCallback? onOpenSidebar;
  final FocusNode? contentFocusNode;

  const HomeScreen({
    super.key,
    this.isTvMode = false,
    this.isFullScreen = false,
    this.showFullScreenButton = false,
    this.onToggleFullScreen,
    this.onOpenSidebar,
    this.contentFocusNode,
  });

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final HomeController _ctrl = HomeController();
  DateTime _lastKeyRepeat = DateTime.fromMillisecondsSinceEpoch(0);

  @override
  void initState() {
    super.initState();
    _ctrl.addListener(_onUpdate);
    _ctrl.loadCatalogs(onReady: _requestContentFocus);
  }

  void _onUpdate() {
    if (mounted) setState(() {});
  }

  void _requestContentFocus() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted &&
          widget.contentFocusNode != null &&
          widget.contentFocusNode!.canRequestFocus) {
        widget.contentFocusNode!.requestFocus();
      }
    });
  }

  @override
  void didUpdateWidget(covariant HomeScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (!oldWidget.isTvMode && widget.isTvMode && _ctrl.rows.isNotEmpty) {
      final item = _ctrl.currentTvItem;
      if (item != null) _ctrl.setHeroItem(item);

      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted) return;
        _ctrl.scrollVerticalToRow(_ctrl.selectedRow, instant: true);
        _ctrl.scrollHorizontalRow(
          _ctrl.selectedRow,
          _ctrl.rowIndices[_ctrl.selectedRow],
          instant: true,
        );
        _requestContentFocus();
      });
    }
  }

  @override
  void dispose() {
    _ctrl.removeListener(_onUpdate);
    _ctrl.dispose();
    super.dispose();
  }

  void _openDetails(MediaItem item) {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (ctx) => MetaDetailsScreen(type: item.type, id: item.id),
      ),
    );
  }

  KeyEventResult _handleTvKey(FocusNode node, KeyEvent event) {
    if (_ctrl.rows.isEmpty) return KeyEventResult.ignored;

    if (event is KeyRepeatEvent) {
      final now = DateTime.now();
      if (now.difference(_lastKeyRepeat).inMilliseconds < 135) {
        return KeyEventResult.handled;
      }
      _lastKeyRepeat = now;
    } else if (event is KeyDownEvent) {
      _lastKeyRepeat = DateTime.now();
    } else {
      return KeyEventResult.ignored;
    }

    final key = event.logicalKey;

    if (key == LogicalKeyboardKey.arrowUp && _ctrl.selectedRow > 0) {
      _ctrl.selectPosition(
          _ctrl.selectedRow - 1, _ctrl.rowIndices[_ctrl.selectedRow - 1]);
      _ctrl.scrollVerticalToRow(_ctrl.selectedRow);
      if (_ctrl.currentTvItem != null) _ctrl.setHeroItem(_ctrl.currentTvItem!);
      return KeyEventResult.handled;
    }

    if (key == LogicalKeyboardKey.arrowDown &&
        _ctrl.selectedRow < _ctrl.rows.length - 1) {
      _ctrl.selectPosition(
          _ctrl.selectedRow + 1, _ctrl.rowIndices[_ctrl.selectedRow + 1]);
      _ctrl.scrollVerticalToRow(_ctrl.selectedRow);
      if (_ctrl.currentTvItem != null) _ctrl.setHeroItem(_ctrl.currentTvItem!);
      return KeyEventResult.handled;
    }

    if (key == LogicalKeyboardKey.arrowRight) {
      final items = _ctrl.rows[_ctrl.selectedRow].items;
      final nextIdx = _ctrl.rowIndices[_ctrl.selectedRow] + 1;
      if (nextIdx < items.length) {
        _ctrl.selectPosition(_ctrl.selectedRow, nextIdx);
        _ctrl.scrollHorizontalRow(_ctrl.selectedRow, nextIdx);
        _ctrl.setHeroItem(items[nextIdx]);
      }
      return KeyEventResult.handled;
    }

    if (key == LogicalKeyboardKey.arrowLeft) {
      final prevIdx = _ctrl.rowIndices[_ctrl.selectedRow] - 1;
      if (prevIdx >= 0) {
        _ctrl.selectPosition(_ctrl.selectedRow, prevIdx);
        _ctrl.scrollHorizontalRow(_ctrl.selectedRow, prevIdx);
        _ctrl.setHeroItem(_ctrl.rows[_ctrl.selectedRow].items[prevIdx]);
      } else if (event is KeyDownEvent) {
        widget.onOpenSidebar?.call();
      }
      return KeyEventResult.handled;
    }

    if (event is KeyDownEvent &&
        (key == LogicalKeyboardKey.enter ||
            key == LogicalKeyboardKey.select ||
            key == LogicalKeyboardKey.space)) {
      if (_ctrl.currentTvItem != null) _openDetails(_ctrl.currentTvItem!);
      return KeyEventResult.handled;
    }

    return KeyEventResult.ignored;
  }

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final w = constraints.maxWidth;
        final h = constraints.maxHeight;
        final isCompact = w < 680;
        final pad = isCompact
            ? AppSpacing.screenHorizontalCompact
            : AppSpacing.screenHorizontal;

        final usableW = (w - pad).clamp(320.0, 2600.0);
        final slots = isCompact ? 2.6 : 7.5;
        final gaps = isCompact ? 2 : 7;

        final cardW = ((usableW - (gaps * AppSpacing.itemGap)) / slots)
            .floorToDouble();
        final cardH = (cardW * 1.48).roundToDouble();
        final expW = (cardW * 2) + AppSpacing.itemGap;

        const titleH = 28.0 + AppSpacing.headerBottom;
        final rowContentH = titleH + cardH + 6.0;
        final rowSlotH = rowContentH + AppSpacing.rowGap;

        _ctrl.currentCardWidth = cardW;
        _ctrl.currentExpandedWidth = expW;
        _ctrl.currentRowExtent = rowSlotH;

        final peekH = isCompact ? 56.0 : 88.0;
        final heroH = isCompact
            ? 275.0
            : (h - (rowSlotH + peekH)).clamp(290.0, h * 0.54);
        final bottomPad = (h - heroH - rowContentH).clamp(24.0, 600.0);

        return Focus(
          autofocus: true,
          onKeyEvent: _handleTvKey,
          child: Column(
            children: [
              HomeHeroBanner(
                item: _ctrl.activeHero,
                height: heroH,
                horizontalPad: pad,
                isCompact: isCompact,
                isFullScreen: widget.isFullScreen,
                showFullScreenButton: widget.showFullScreenButton,
                onToggleFullScreen: widget.onToggleFullScreen,
              ),
              Expanded(
                child: Scrollbar(
                  controller: _ctrl.verticalScrollController,
                  thumbVisibility: !widget.isTvMode && !isCompact,
                  interactive: !widget.isTvMode,
                  child: RefreshIndicator(
                    onRefresh: () => _ctrl.loadCatalogs(),
                    child: ListView(
                      controller: _ctrl.verticalScrollController,
                      physics: widget.isTvMode
                          ? const NeverScrollableScrollPhysics()
                          : const BouncingScrollPhysics(),
                      padding: EdgeInsets.only(bottom: bottomPad),
                      children: [
                        if (_ctrl.loading)
                          const Padding(
                            padding: EdgeInsets.symmetric(vertical: 48),
                            child: Center(
                              child: CircularProgressIndicator(
                                color: AppColors.accentBlue,
                              ),
                            ),
                          )
                        else if (_ctrl.rows.isEmpty)
                          _buildErrorState(pad)
                        else
                          ...List.generate(_ctrl.rows.length, (rIdx) {
                            final row = _ctrl.rows[rIdx];
                            final active =
                                widget.isTvMode && _ctrl.selectedRow == rIdx;
                            final cardIdx = _ctrl.rowIndices[rIdx];

                            return SizedBox(
                              height: rIdx < _ctrl.rows.length - 1
                                  ? rowSlotH
                                  : rowContentH,
                              child: Align(
                                alignment: Alignment.topLeft,
                                child: HomeCarouselRow(
                                  title: row.title,
                                  items: row.items,
                                  activeHero: _ctrl.activeHero,
                                  metaCache: _ctrl.metaCache,
                                  horizontalPad: pad,
                                  cardWidth: cardW,
                                  cardHeight: cardH,
                                  expandedWidth: expW,
                                  isCompact: isCompact,
                                  isTvMode: widget.isTvMode,
                                  isRowActive: active,
                                  activeCardIndex: cardIdx,
                                  scrollController:
                                      _ctrl.rowScrollControllers[rIdx],
                                  onCardHoverOrFocus: (idx, item) {
                                    if (!widget.isTvMode) {
                                      _ctrl.setHeroItem(item);
                                    }
                                  },
                                  onCardExpanded: (idx, expanded) {
                                    if (active &&
                                        idx == cardIdx &&
                                        expanded) {
                                      WidgetsBinding.instance
.addPostFrameCallback((_) {
if (mounted) {
_ctrl.scrollHorizontalRow(
rIdx,
idx,
isExpanded: true,
);
}
});
}
},
onCardTap: (idx, item) {
_ctrl.selectPosition(rIdx, idx);
_openDetails(item);
},
),
),
);
}),
],
),
),
),
),
],
),
);
},
);
}
Widget _buildErrorState(double pad) {
return Padding(
padding: EdgeInsets.symmetric(horizontal: pad, vertical: 24),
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
onPressed: () => _ctrl.loadCatalogs(),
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
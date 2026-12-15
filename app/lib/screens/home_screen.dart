import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../controllers/home_controller.dart';
import '../services/api_service.dart';
import '../theme/app_theme.dart';
import '../widgets/home_content_body.dart';
import '../widgets/home_hero_banner.dart';
import '../widgets/app_startup_splash.dart';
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
  final FocusNode _homeFocusNode = FocusNode(debugLabel: 'HomeScreenFocus');
  DateTime _lastKeyRepeat = DateTime.fromMillisecondsSinceEpoch(0);

  @override
  void initState() {
    super.initState();
    _ctrl.addListener(_onUpdate);
    widget.contentFocusNode?.addListener(_onParentFocusChange);
    _ctrl.loadCatalogs(onReady: () {
      AppStartupSplash.notifyReady();
      _requestHomeFocus();
    });
  }

  void _onParentFocusChange() {
    if (widget.contentFocusNode?.hasPrimaryFocus == true) {
      _requestHomeFocus();
    }
  }

  void _onUpdate() {
    if (mounted) setState(() {});
  }

  void _requestHomeFocus() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted && _homeFocusNode.canRequestFocus) {
        _homeFocusNode.requestFocus();
      }
    });
  }

  @override
  void didUpdateWidget(covariant HomeScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.contentFocusNode != widget.contentFocusNode) {
      oldWidget.contentFocusNode?.removeListener(_onParentFocusChange);
      widget.contentFocusNode?.addListener(_onParentFocusChange);
    }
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
        _requestHomeFocus();
      });
    }
  }

  @override
  void dispose() {
    widget.contentFocusNode?.removeListener(_onParentFocusChange);
    _homeFocusNode.dispose();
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
          focusNode: _homeFocusNode,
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
                child: HomeContentBody(
                  ctrl: _ctrl,
                  horizontalPad: pad,
                  cardWidth: cardW,
                  cardHeight: cardH,
                  expandedWidth: expW,
                  rowContentHeight: rowContentH,
                  rowSlotHeight: rowSlotH,
                  bottomPadding: bottomPad,
                  isCompact: isCompact,
                  isTvMode: widget.isTvMode,
                  onOpenDetails: _openDetails,
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

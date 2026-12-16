import 'package:flutter/material.dart';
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

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final w = constraints.maxWidth;
        final h = constraints.maxHeight;
        final isCompact = w < 700;
        final pad = AppSpacing.side(context);
        final cardH = AppSizes.posterH(context);
        final titleH = AppScale.dp(context, 28.0) + AppSpacing.headerBottom(context);
        final rowContentH = titleH + cardH + 6.0;
        final rowSlotH = rowContentH + AppSpacing.rowGap(context);

        final peekH = isCompact ? AppScale.dp(context, 56.0) : AppScale.dp(context, 88.0);
        final heroH = isCompact
            ? AppScale.dp(context, 275.0)
            : (h - (rowSlotH + peekH)).clamp(AppScale.dp(context, 290.0), h * 0.54);
        final bottomPad = (h - heroH - rowContentH).clamp(24.0, 600.0);
               
         return Column(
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
                rowContentHeight: rowContentH,
                rowSlotHeight: rowSlotH,
                bottomPadding: bottomPad,
                onOpenSidebar: widget.onOpenSidebar,
                onOpenDetails: _openDetails,
              ),
            ),
          ],
        );
      },
    );
  }
}

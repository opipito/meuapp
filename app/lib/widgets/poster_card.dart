import 'dart:async';
import 'package:flutter/material.dart';
import '../theme/app_theme.dart';
import '../utils/input_nav.dart';

class PosterCard extends StatefulWidget {
  final String? imageUrl;
  final String? backdropUrl;
  final String? logoUrl;
  final String? title;
  final double? width;
  final double? height;
  final double? expandedWidth;
  final bool expandAfterDelay;
  final bool isSelectedSlot;
  final bool allowMouseHover;
  final VoidCallback onTap;
  final VoidCallback? onFocus;
  final ValueChanged<bool>? onExpandChanged;

  const PosterCard({
    super.key,
    required this.imageUrl,
    this.backdropUrl,
    this.logoUrl,
    this.title,
    this.width,
    this.height,
    this.expandedWidth,
    this.expandAfterDelay = false,
    this.isSelectedSlot = false,
    this.allowMouseHover = true,
    required this.onTap,
    this.onFocus,
    this.onExpandChanged,
  });

  @override
  State<PosterCard> createState() => _PosterCardState();
}

class _PosterCardState extends State<PosterCard> {
  bool _focused = false;
  bool _hovered = false;
  bool _expanded = false;
  Timer? _expandTimer;

  bool get _isActive =>
    (InputNav.keyboardMode.value && (widget.isSelectedSlot || _focused)) ||
    (!InputNav.keyboardMode.value && widget.allowMouseHover && _hovered);

  @override
  void initState() {
    InputNav.keyboardMode.addListener(_onModeChange);
    super.initState();
    _syncExpandTimer();
  }

  @override
  void didUpdateWidget(covariant PosterCard oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (!widget.allowMouseHover) {
      _hovered = false;
      _focused = false;
    }
    if (oldWidget.isSelectedSlot != widget.isSelectedSlot ||
        oldWidget.imageUrl != widget.imageUrl ||
        oldWidget.allowMouseHover != widget.allowMouseHover ||
        oldWidget.expandAfterDelay != widget.expandAfterDelay) {
      if (!_isActive && _expanded) {
        _setExpanded(false);
      }
      _syncExpandTimer();
    }
  }

  @override
  void deactivate() {
    _expandTimer?.cancel();
    _expanded = false;
    super.deactivate();
  }

  @override
  void dispose() {
    InputNav.keyboardMode.removeListener(_onModeChange);
    _expandTimer?.cancel();
    super.dispose();
  }

  void _onModeChange() { if (mounted) { if (InputNav.keyboardMode.value) _hovered = false; setState(() {}); _syncExpandTimer(); } }

  void _setExpanded(bool value) {
    if (_expanded == value) return;
    if (mounted) {
      setState(() => _expanded = value);
    } else {
      _expanded = value;
    }
    widget.onExpandChanged?.call(value);
  }

  void _syncExpandTimer() {
    _expandTimer?.cancel();
    if (!widget.expandAfterDelay || !_isActive) {
      if (_expanded) {
        _setExpanded(false);
      }
      return;
    }

    _expandTimer = Timer(const Duration(seconds: 3), () {
      if (!mounted || !_isActive) return;
      if (widget.backdropUrl != null && widget.backdropUrl!.isNotEmpty) {
        _setExpanded(true);
      }
    });
  }

  void _handleFocus(bool value) {
    if (!widget.allowMouseHover) return;
    if (_focused == value) return;
    setState(() => _focused = value);
    if (value) {
      widget.onFocus?.call();
    }
    _syncExpandTimer();
  }

  void _handleHover(bool value) {
    if (!widget.allowMouseHover) return;
    if (_hovered == value) return;
    setState(() => _hovered = value);
    if (value) {
      widget.onFocus?.call();
    }
    _syncExpandTimer();
  }

    @override
  Widget build(BuildContext context) {
    final showExpanded = widget.expandAfterDelay && _expanded && _isActive;
    final w = widget.width ?? AppSizes.posterW(context);
    final h = widget.height ?? AppSizes.posterH(context);
    final expW = widget.expandedWidth ?? AppSizes.wideW(context);
    final cardWidth = showExpanded ? expW : w;
    final activeImage = (showExpanded &&
            widget.backdropUrl != null &&
            widget.backdropUrl!.isNotEmpty)
        ? widget.backdropUrl
        : widget.imageUrl;
    final radius = BorderRadius.circular(AppSizes.posterRadius);

    return AnimatedScale(
      scale: (!showExpanded && _isActive) ? AppSizes.focusScale : 1.0,
      duration: const Duration(milliseconds: 140),
      child: InkWell(
        canRequestFocus: widget.allowMouseHover,
        onTap: widget.onTap,
        onFocusChange: _handleFocus,
        onHover: _handleHover,
        borderRadius: radius,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 220),
          curve: Curves.easeOutCubic,
          width: cardWidth,
          height: h,
          decoration: BoxDecoration(
            color: AppColors.backgroundCard,
            borderRadius: radius,
          ),
          foregroundDecoration: BoxDecoration(
            borderRadius: radius,
            border: Border.all(
              color: _isActive ? AppColors.accentBlue : Colors.transparent,
              width: AppSizes.focusBorderWidth,
            ),
          ),
          child: ClipRRect(
            borderRadius: radius,
            child: Stack(
              fit: StackFit.expand,
              children: [
                if (activeImage != null && activeImage.isNotEmpty)
                  Image.network(
                    activeImage,
                    fit: BoxFit.cover,
                    errorBuilder: (ctx, err, stack) => const Center(
                      child: Icon(
                        Icons.movie_outlined,
                        color: AppColors.textDisabled,
                        size: 32,
                      ),
                    ),
                  )
                else
                  const Center(
                    child: Icon(
                      Icons.movie_outlined,
                      color: AppColors.textDisabled,
                      size: 32,
                    ),
                  ),
                if (showExpanded)
                  Positioned(
                    left: 0,
                    right: 0,
                    bottom: 0,
                    child: Container(
                      padding: const EdgeInsets.fromLTRB(12, 28, 12, 10),
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          begin: Alignment.topCenter,
                          end: Alignment.bottomCenter,
                          colors: [
                            Colors.transparent,
                            Colors.black.withValues(alpha: 0.90),
                          ],
                        ),
                      ),
                      child: Align(
                        alignment: Alignment.bottomLeft,
                        child: (widget.logoUrl != null &&
                                widget.logoUrl!.isNotEmpty)
                            ? ConstrainedBox(
                                constraints: BoxConstraints(
                                  maxHeight: 44,
                                  maxWidth: expW * 0.62,
                                ),
                                child: Image.network(
                                  widget.logoUrl!,
                                  fit: BoxFit.contain,
                                  alignment: Alignment.bottomLeft,
                                  errorBuilder: (ctx, err, stack) =>
                                      _buildFallbackTitle(),
                                ),
                              )
                            : _buildFallbackTitle(),
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildFallbackTitle() {
    if (widget.title == null || widget.title!.isEmpty) {
      return const SizedBox.shrink();
    }
    return Text(
      widget.title!,
      maxLines: 1,
      overflow: TextOverflow.ellipsis,
      style: const TextStyle(
        fontFamily: AppTypography.fontFamily,
        color: Colors.white,
        fontSize: 14,
        fontWeight: FontWeight.w700,
      ),
    );
  }
}
enum WideCardType { standard, continueWatching, episode }

class WidePosterCard extends StatefulWidget {
  final WideCardType type;
  final String? imageUrl;
  final String? logoUrl;
  final String title;
  final String? topLabel;
  final String? rightLabel;
  final double? progress;
  final VoidCallback onTap;

  const WidePosterCard({
    super.key,
    this.type = WideCardType.standard,
    required this.imageUrl,
    this.logoUrl,
    required this.title,
    this.topLabel,
    this.rightLabel,
    this.progress,
    required this.onTap,
  });

  @override
  State<WidePosterCard> createState() => _WidePosterCardState();
}

class _WidePosterCardState extends State<WidePosterCard> {
  bool _focused = false;
  bool _hovered = false;
  bool get _active =>
      (InputNav.keyboardMode.value && _focused) ||
      (!InputNav.keyboardMode.value && _hovered);

class _WidePosterCardState extends State<WidePosterCard> {
  bool _focused = false;
  bool _hovered = false;
  bool get _active =>
      (InputNav.keyboardMode.value && _focused) ||
      (!InputNav.keyboardMode.value && _hovered);

  @override
  void initState() {
    super.initState();
    InputNav.keyboardMode.addListener(_sync);
  }

  @override
  void dispose() {
    InputNav.keyboardMode.removeListener(_sync);
    super.dispose();
  }

  void _sync() { if (mounted) setState(() => _hovered = false); }

  @override
  Widget build(BuildContext context) {
    final w = AppSizes.wideW(context);
    final h = AppSizes.wideH(context);
    final rad = BorderRadius.circular(AppSizes.wideRadius);
    return AnimatedScale(
      scale: _active ? AppSizes.focusScale : 1.0,
      duration: const Duration(milliseconds: 140),
      child: InkWell(
        onTap: widget.onTap,
        onFocusChange: (v) => setState(() => _focused = v),
        onHover: (v) => setState(() => _hovered = v),
        borderRadius: rad,
        child: Container(
          width: w,
          height: h,
          decoration: BoxDecoration(
            color: AppColors.backgroundCard,
            borderRadius: rad,
          ),
          foregroundDecoration: BoxDecoration(
            borderRadius: rad,
            border: Border.all(
              color: _active ? AppColors.accentBlue : Colors.transparent,
              width: AppSizes.focusBorderWidth,
            ),
          ),
          child: ClipRRect(
            borderRadius: rad,
            child: Stack(
              fit: StackFit.expand,
              children: [
                if (widget.imageUrl != null && widget.imageUrl!.isNotEmpty)
                  Image.network(widget.imageUrl!, fit: BoxFit.cover),

                DecoratedBox(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: [
                        Colors.transparent,
                        Colors.black.withValues(alpha: 0.90),
                      ],
                    ),
                  ),
                ),
                if (widget.type == WideCardType.continueWatching &&
                    widget.rightLabel != null)
                  Positioned(
                    top: 10,
                    right: 10,
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 10, vertical: 4),
                      decoration: BoxDecoration(
                        color: Colors.black.withValues(alpha: 0.72),
                        borderRadius: BorderRadius.circular(14),
                      ),
                      child: Text(widget.rightLabel!,
                          style: AppTypography.badge),
                    ),
                  ),
                Positioned(
                  left: 12,
                  right: 12,
                  bottom: 10,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      _buildFooter(w),
                      if (widget.type == WideCardType.continueWatching &&
                          widget.progress != null) ...[
                        const SizedBox(height: 6),
                        LinearProgressIndicator(
                          value: widget.progress!.clamp(0.0, 1.0),
                          minHeight: 3.5,
                          backgroundColor: Colors.white24,
                          color: AppColors.accentBlue,
                          borderRadius: BorderRadius.circular(2),
                        ),
                      ],
                    ],
                  ),
                ),

              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildFooter(double w) {
    if (widget.type == WideCardType.standard &&
        widget.logoUrl != null &&
        widget.logoUrl!.isNotEmpty) {
      return ConstrainedBox(
        constraints: BoxConstraints(maxHeight: 42, maxWidth: w * 0.65),
        child: Image.network(widget.logoUrl!, fit: BoxFit.contain, alignment: Alignment.bottomLeft),
      );
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        if (widget.topLabel != null && widget.topLabel!.isNotEmpty)
          Text(widget.topLabel!, maxLines: 1, style: AppTypography.metadata),
        Row(
          children: [
            Expanded(
              child: Text(
                widget.title,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: AppTypography.cardTitle,
              ),
            ),
            if (widget.type == WideCardType.episode &&
                widget.rightLabel != null) ...[
              const SizedBox(width: 8),
              Text(widget.rightLabel!, style: AppTypography.metadata),
            ],
          ],
        ),
      ],
    );
  }
}

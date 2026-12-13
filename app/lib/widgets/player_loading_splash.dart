import 'package:flutter/material.dart';
import '../theme/app_theme.dart';

class PlayerLoadingSplash extends StatefulWidget {
  final String? backdropUrl;
  final String? logoUrl;
  final String title;
  final bool visible;

  const PlayerLoadingSplash({
    super.key,
    this.backdropUrl,
    this.logoUrl,
    required this.title,
    required this.visible,
  });

  @override
  State<PlayerLoadingSplash> createState() => _PlayerLoadingSplashState();
}

class _PlayerLoadingSplashState extends State<PlayerLoadingSplash>
    with SingleTickerProviderStateMixin {
  late final AnimationController _anim;
  late final Animation<double> _scale;

  @override
  void initState() {
    super.initState();
    _anim = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1800),
    )..repeat(reverse: true);
    _scale = Tween<double>(begin: 0.97, end: 1.03).animate(
      CurvedAnimation(parent: _anim, curve: Curves.easeInOut),
    );
  }

  @override
  void dispose() {
    _anim.dispose();
    super.dispose();
  }

  Widget _buildLogo() {
    final logo = widget.logoUrl?.trim() ?? '';
    if (logo.isNotEmpty) {
      return ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 380, maxHeight: 160),
        child: Image.network(
          logo,
          fit: BoxFit.contain,
          errorBuilder: (_, __, ___) => Text(
            widget.title,
            style: AppTypography.heroTitle,
            textAlign: TextAlign.center,
          ),
        ),
      );
    }
    return Text(
      widget.title,
      style: AppTypography.heroTitle,
      textAlign: TextAlign.center,
    );
  }

  @override
  Widget build(BuildContext context) {
    final bg = widget.backdropUrl?.trim() ?? '';
    return AnimatedOpacity(
      opacity: widget.visible ? 1 : 0,
      duration: const Duration(milliseconds: 500),
      child: IgnorePointer(
        ignoring: !widget.visible,
        child: Container(
          color: AppColors.background,
          child: Stack(
            fit: StackFit.expand,
            children: [
              if (bg.isNotEmpty)
                Image.network(
                  bg,
                  fit: BoxFit.cover,
                  errorBuilder: (_, __, ___) => const SizedBox.shrink(),
                ),
              DecoratedBox(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.center,
                    end: Alignment.bottomCenter,
                    colors: [
                      Colors.transparent,
                      Colors.black.withValues(alpha: 0.85),
                    ],
                  ),
                ),
              ),
              Center(
                child: ScaleTransition(
                  scale: _scale,
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 32),
                    child: _buildLogo(),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

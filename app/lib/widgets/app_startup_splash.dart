import 'dart:math' as math;
import 'package:flutter/material.dart';
import '../theme/app_theme.dart';
import 'play_logo.dart';

class AppStartupSplash extends StatefulWidget {
  final Widget child;
  final int minTurns;
  const AppStartupSplash({super.key, required this.child, this.minTurns = 2});

  static final ValueNotifier<bool> appReady = ValueNotifier<bool>(false);
  static void notifyReady() => appReady.value = true;

  @override
  State<AppStartupSplash> createState() => _AppStartupSplashState();
}

class _AppStartupSplashState extends State<AppStartupSplash>
    with SingleTickerProviderStateMixin {
  late final AnimationController _spin;
  int _turns = 0;
  bool _visible = true;
  bool _removed = false;

  @override
  void initState() {
    super.initState();
    _spin = AnimationController(vsync: this, duration: const Duration(milliseconds: 1100))
      ..addStatusListener((s) {
        if (s != AnimationStatus.completed) return;
        _turns++;
        if (_turns >= widget.minTurns && AppStartupSplash.appReady.value) {
          if (mounted) setState(() => _visible = false);
        } else {
          _spin.forward(from: 0);
        }
      })
      ..forward();
    Future.delayed(const Duration(seconds: 8), AppStartupSplash.notifyReady);
  }
  @override
  void dispose() {
    _spin.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Stack(children: [
      widget.child,
      if (!_removed)
        Positioned.fill(
          child: IgnorePointer(
            ignoring: !_visible,
            child: AnimatedOpacity(
              opacity: _visible ? 1.0 : 0.0,
              duration: const Duration(milliseconds: 350),
              onEnd: () { if (!_visible && mounted) setState(() => _removed = true); },
              child: ColoredBox(
                color: AppColors.background,
                child: Center(
                  child: Column(mainAxisSize: MainAxisSize.min, children: [
                    const PlayLogo(width: 210),
                    const SizedBox(height: 28),
                    AnimatedBuilder(
                      animation: _spin,
                      builder: (_, child) => Transform.rotate(
                        angle: _spin.value * 2 * math.pi,
                        child: child,
                      ),
                      child: const SizedBox(
                        width: 28,
                        height: 28,
                        child: CircularProgressIndicator(value: 0.72, strokeWidth: 3),
                      ),
                    ),
                  ]),
                ),
              ),
            ),
          ),
        ),
    ]);
  }
}

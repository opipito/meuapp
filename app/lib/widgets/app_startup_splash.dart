import 'package:flutter/material.dart';
import '../theme/app_theme.dart';
import 'play_logo.dart';

class AppStartupSplash extends StatefulWidget {
  final Widget child;
  const AppStartupSplash({super.key, required this.child});

  static final ValueNotifier<bool> appReady = ValueNotifier<bool>(false);
  static void notifyReady() => appReady.value = true;

  @override
  State<AppStartupSplash> createState() => _AppStartupSplashState();
}

class _AppStartupSplashState extends State<AppStartupSplash> {
  bool _removed = false;

  @override
  void initState() {
    super.initState();
    Future.delayed(const Duration(seconds: 8), AppStartupSplash.notifyReady);
  }
  @override
  Widget build(BuildContext context) {
    return Stack(children: [
      widget.child,
      if (!_removed)
        ValueListenableBuilder<bool>(
          valueListenable: AppStartupSplash.appReady,
          builder: (_, ready, child) => IgnorePointer(
            ignoring: ready,
            child: AnimatedOpacity(
              opacity: ready ? 0.0 : 1.0,
              duration: const Duration(milliseconds: 350),
              onEnd: () { if (ready && mounted) setState(() => _removed = true); },
              child: child,
            ),
          ),
          child: const ColoredBox(
            color: AppColors.background,
            child: Center(
              child: Column(mainAxisSize: MainAxisSize.min, children: [
                PlayLogo(width: 210),
                SizedBox(height: 28),
                SizedBox(width: 28, height: 28, child: CircularProgressIndicator(strokeWidth: 3)),
              ]),
            ),
          ),
        ),
    ]);
  }
}

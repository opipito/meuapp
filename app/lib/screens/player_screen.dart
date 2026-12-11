import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:media_kit_video/media_kit_video.dart';
import 'package:video_player/video_player.dart';
import '../controllers/player_controller.dart';
import '../theme/app_theme.dart';
import '../widgets/player_osd_overlay.dart';

cclass PlayerScreen extends StatefulWidget {
  final String title;
  final String? subtitle;
  final String streamUrl;
  final Map<String, String> headers;
  final Duration startPosition;

  const PlayerScreen({
    super.key,
    required this.title,
    this.subtitle,
    required this.streamUrl,
    this.headers = const {},
    this.startPosition = Duration.zero,
  });

  @override
  State<PlayerScreen> createState() => _PlayerScreenState();
}
class _PlayerScreenState extends State<PlayerScreen> {
  late final UnifiedPlayerController _ctrl;
  bool _timelineFocused = false;
  Duration? _previewPos;

  @override
  void initState() {
    super.initState();
    _ctrl = UnifiedPlayerController(
      url: widget.streamUrl,
      headers: widget.headers,
      startPosition: widget.startPosition,
    )..addListener(() {
        if (mounted) setState(() {});
      });
    _ctrl.init();
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }
  Duration _clampPos(Duration target) {
    final max = _ctrl.duration;
    if (target < Duration.zero) return Duration.zero;
    if (max > Duration.zero && target > max) return max;
    return target;
  }

  void _stepPreview(Duration delta) {
    final base = _previewPos ?? _ctrl.position;
    setState(() {
      _previewPos = _clampPos(base + delta);
    });
    _ctrl.resetHideTimer();
  }
  KeyEventResult _handleKey(FocusNode node, KeyEvent event) {
    if (event is! KeyDownEvent && event is! KeyRepeatEvent) {
      return KeyEventResult.ignored;
    }
    final key = event.logicalKey;
    if (key == LogicalKeyboardKey.arrowUp && !_timelineFocused) {
      setState(() {
        _timelineFocused = true;
        _previewPos = _ctrl.position;
      });
      _ctrl.resetHideTimer();
      return KeyEventResult.handled;
    }
    if (!_timelineFocused) return KeyEventResult.ignored;
    if (key == LogicalKeyboardKey.arrowLeft) {
      _stepPreview(const Duration(seconds: -10));
      return KeyEventResult.handled;
    }
    if (key == LogicalKeyboardKey.arrowRight) {
      _stepPreview(const Duration(seconds: 10));
      return KeyEventResult.handled;
    }
    if (key == LogicalKeyboardKey.arrowDown ||
        key == LogicalKeyboardKey.escape) {
      setState(() {
        _timelineFocused = false;
        _previewPos = null;
      });
      return KeyEventResult.handled;
    }
    if (key == LogicalKeyboardKey.enter ||
        key == LogicalKeyboardKey.select) {
      final target = _previewPos;
      setState(() {
        _timelineFocused = false;
        _previewPos = null;
      });
      if (target != null) _ctrl.seekTo(target);
      return KeyEventResult.handled;
    }
    return KeyEventResult.ignored;
  }
  Widget _buildVideo() {
    if (_ctrl.isWindows) {
      final vc = _ctrl.windowsVideoController;
      if (vc == null) return const SizedBox.shrink();
      return Video(controller: vc, fit: _ctrl.fit, controls: NoVideoControls);
    }
    final ac = _ctrl.androidController;
    if (ac == null || !ac.value.isInitialized) return const SizedBox.shrink();
    return FittedBox(
      fit: _ctrl.fit,
      clipBehavior: Clip.hardEdge,
      child: SizedBox(
        width: ac.value.size.width,
        height: ac.value.size.height,
        child: VideoPlayer(ac),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: Focus(
        onKeyEvent: _handleKey,
        child: Stack(
          fit: StackFit.expand,
          children: [
            _buildVideo(),
            if (_ctrl.isBuffering)
              const Center(child: CircularProgressIndicator()),
            PlayerOsdOverlay(
              title: widget.title,
              subtitle: widget.subtitle,
              controller: _ctrl,
              onBack: () => Navigator.of(context).pop(),
              previewPosition: _previewPos,
              timelineFocused: _timelineFocused,
            ),
          ],
        ),
      ),
    );
  }
}

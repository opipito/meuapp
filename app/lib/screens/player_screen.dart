import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:media_kit_video/media_kit_video.dart';
import 'package:video_player/video_player.dart';
import '../controllers/player_controller.dart';
import '../theme/app_theme.dart';
import '../widgets/player_osd_overlay.dart';

class PlayerScreen extends StatefulWidget {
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

  @override
  void initState() {
    super.initState();
    _ctrl = UnifiedPlayerController(
      url: widget.streamUrl,
      headers: widget.headers,
      startPosition: widget.startPosition,
    )..addListener(_onUpdate);
    _ctrl.init();
  }

  void _onUpdate() {
    if (mounted) setState(() {});
  }

  @override
  void dispose() {
    _ctrl.removeListener(_onUpdate);
    _ctrl.dispose();
    super.dispose();
  }

  KeyEventResult _handleKey(FocusNode node, KeyEvent event) {
    if (event is! KeyDownEvent) return KeyEventResult.ignored;
    final k = event.logicalKey;
    if (k == LogicalKeyboardKey.escape || k == LogicalKeyboardKey.goBack) {
      Navigator.of(context).pop(_ctrl.position);
      return KeyEventResult.handled;
    }
    if (k == LogicalKeyboardKey.space ||
        k == LogicalKeyboardKey.select ||
        k == LogicalKeyboardKey.enter) {
      _ctrl.togglePlay();
      return KeyEventResult.handled;
    }
    if (k == LogicalKeyboardKey.arrowRight) {
      _ctrl.seekRelative(const Duration(seconds: 10));
      return KeyEventResult.handled;
    }
    if (k == LogicalKeyboardKey.arrowLeft) {
      _ctrl.seekRelative(const Duration(seconds: -10));
      return KeyEventResult.handled;
    }
    _ctrl.resetHideTimer();
    return KeyEventResult.ignored;
  }
  Widget _buildVideoSurface() {
    if (_ctrl.errorMessage != null) {
      return Center(
        child: Text(_ctrl.errorMessage!, style: AppTypography.synopsis),
      );
    }
    if (!_ctrl.isReady) {
      return const Center(child: CircularProgressIndicator());
    }
    if (_ctrl.isWindows && _ctrl.windowsVideoController != null) {
      return Video(
        controller: _ctrl.windowsVideoController!,
        controls: NoVideoControls,
      );
    }
    final ac = _ctrl.androidController;
    if (ac != null && ac.value.isInitialized) {
      return Center(
        child: AspectRatio(
          aspectRatio: ac.value.aspectRatio,
          child: VideoPlayer(ac),
        ),
      );
    }
    return const SizedBox.shrink();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      body: Focus(
        autofocus: true,
        onKeyEvent: _handleKey,
        child: GestureDetector(
          onTap: _ctrl.resetHideTimer,
          child: Stack(
            fit: StackFit.expand,
            children: [
              _buildVideoSurface(),
              if (_ctrl.isBuffering && _ctrl.errorMessage == null)
                const Center(child: CircularProgressIndicator()),
              PlayerOsdOverlay(
                title: widget.title,
                subtitle: widget.subtitle,
                controller: _ctrl,
                onBack: () => Navigator.of(context).pop(_ctrl.position),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

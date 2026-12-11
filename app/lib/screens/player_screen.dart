import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:media_kit_video/media_kit_video.dart';
import 'package:video_player/video_player.dart';
import '../controllers/player_controller.dart';
import '../theme/app_theme.dart';
import '../widgets/player_osd_overlay.dart';
import '../widgets/player_track_dialog.dart';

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
  final _playFocus = FocusNode();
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
    _playFocus.dispose();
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
    String _trackLabel(String? title, String? language, String fallback) {
    final parts = [title?.trim() ?? '', language?.trim() ?? '']
        .where((s) => s.isNotEmpty)
        .toList();
    return parts.isEmpty ? fallback : parts.join(' · ');
  }

  void _openAudioDialog() {
    final options = _ctrl.audioTracks
        .map(
          (t) => TrackOption(
            id: t.id,
            label: _trackLabel(t.title, t.language, 'Faixa ${t.id}'),
            onSelect: () => _ctrl.setAudioTrack(t),
          ),
        )
        .toList();
    showDialog<void>(
      context: context,
      builder: (_) => PlayerTrackDialog(
        title: 'Idiomas',
        selectedId: _ctrl.currentAudioId,
        options: options,
      ),
    );
  }

  void _openSubtitleDialog() {
    final options = <TrackOption>[
      TrackOption(
        id: 'no',
        label: 'Desligada',
        onSelect: () => _ctrl.setSubtitleTrack(null),
      ),
      ..._ctrl.subtitleTracks.map(
        (t) => TrackOption(
          id: t.id,
          label: _trackLabel(t.title, t.language, 'Legenda ${t.id}'),
          onSelect: () => _ctrl.setSubtitleTrack(t),
        ),
      ),
    ];
    showDialog<void>(
      context: context,
      builder: (_) => PlayerTrackDialog(
        title: 'Legendas',
        selectedId: _ctrl.currentSubtitleId,
        options: options,
      ),
    );
  }

    void _focusPlay() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _playFocus.requestFocus();
    });
  }
    KeyEventResult _handleKey(FocusNode node, KeyEvent ev) {
    if (ev is! KeyDownEvent && ev is! KeyRepeatEvent) return KeyEventResult.ignored;
    final k = ev.logicalKey;
    final ok = k == LogicalKeyboardKey.enter || k == LogicalKeyboardKey.select;
    if (!_ctrl.showControls) {
      if (ok) { _ctrl.resetHideTimer(); _focusPlay(); _ctrl.togglePlay(); return KeyEventResult.handled; }
      if (k == LogicalKeyboardKey.arrowUp) { _ctrl.resetHideTimer(); _focusPlay(); return KeyEventResult.handled; }
      return KeyEventResult.ignored;
    }
    if (k == LogicalKeyboardKey.arrowUp && !_timelineFocused) {
      setState(() { _timelineFocused = true; _previewPos = _ctrl.position; });
      _ctrl.resetHideTimer();
      return KeyEventResult.handled;
    }
    if (!_timelineFocused) return KeyEventResult.ignored;
    if (k == LogicalKeyboardKey.arrowLeft) {
      _stepPreview(const Duration(seconds: -10));
      return KeyEventResult.handled;
    }
    if (k == LogicalKeyboardKey.arrowRight) {
      _stepPreview(const Duration(seconds: 10));
      return KeyEventResult.handled;
    }
    if (k == LogicalKeyboardKey.arrowDown || k == LogicalKeyboardKey.escape) {
      setState(() {
        _timelineFocused = false;
        _previewPos = null;
      });
      _focusPlay();
      return KeyEventResult.handled;
    }
    if (ok) {
      final target = _previewPos;
      setState(() {
        _timelineFocused = false;
        _previewPos = null;
      });
      _focusPlay();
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
              playFocusNode: _playFocus,
              onAudio: _openAudioDialog,
              onSubtitles: _openSubtitleDialog,
            ),
          ],
        ),
      ),
    );
  }
}

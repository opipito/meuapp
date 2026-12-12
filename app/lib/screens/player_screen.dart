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
  static const _langNames = {
    'por': 'Português', 'pt': 'Português', 'pt-br': 'Português', 'pt_br': 'Português',
    'eng': 'Inglês', 'en': 'Inglês', 'en-us': 'Inglês', 'en-gb': 'Inglês',
    'spa': 'Espanhol', 'es': 'Espanhol', 'es-la': 'Espanhol', 'es-419': 'Espanhol',
    'fre': 'Francês', 'fra': 'Francês', 'fr': 'Francês',
    'ita': 'Italiano', 'it': 'Italiano',
    'ger': 'Alemão', 'deu': 'Alemão', 'de': 'Alemão',
    'jpn': 'Japonês', 'ja': 'Japonês',
    'kor': 'Coreano', 'ko': 'Coreano',
    'rus': 'Russo', 'ru': 'Russo',
    'chi': 'Chinês', 'zho': 'Chinês', 'zh': 'Chinês',
  };

  String _trackLabel(String? title, String? language, String fallback) {
    final t = title?.trim() ?? '';
    final lang = language?.trim() ?? '';
    final forced = RegExp(r'for[çc]ad|forced', caseSensitive: false).hasMatch('$t $lang');
    String base = _langNames[lang.toLowerCase()] ?? (t.isNotEmpty ? t : lang);
    base = base.replaceAll(RegExp(r'\s*\([^)]*\)'), '').trim();
    if (base.isEmpty || RegExp(r'^for[çc]ad[oa]?$|^forced$', caseSensitive: false).hasMatch(base)) {
      base = _langNames[lang.toLowerCase()] ?? fallback;
    }
    if (base == 'English') base = 'Inglês';
    if (base == 'Spanish') base = 'Espanhol';
    if (base == 'French') base = 'Francês';
    return forced ? '$base (F)' : base;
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
    final sel = _ctrl.currentAudioId;
    final selectedId = (sel.isEmpty || sel == 'auto') && options.isNotEmpty
        ? options.first.id
        : sel;
    showDialog<void>(
      context: context,
      builder: (_) => PlayerTrackDialog(
        title: 'Idiomas',
        selectedId: selectedId,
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

  void _openSpeedDialog() {
    const speeds = [1.0, 1.25, 1.5, 1.75, 2.0];
    final options = speeds
        .map(
          (s) => TrackOption(
            id: s.toString(),
            label: '${s == s.toInt() ? s.toInt() : s}x',
            onSelect: () => _ctrl.setSpeed(s),
          ),
        )
        .toList();
    showDialog<void>(
      context: context,
      builder: (_) => PlayerTrackDialog(
        title: 'Velocidades',
        selectedId: _ctrl.speed.toString(),
        options: options,
      ),
    );
  }

  void _openFitDialog() {
    const fits = [
      (BoxFit.contain, 'Conter'),
      (BoxFit.cover, 'Preencher'),
      (BoxFit.fill, 'Esticar'),
    ];
    final options = fits
        .map(
          (f) => TrackOption(
            id: f.$1.name,
            label: f.$2,
            onSelect: () => _ctrl.setFit(f.$1),
          ),
        )
        .toList();
    showDialog<void>(
      context: context,
      builder: (_) => PlayerTrackDialog(
        title: 'Ajustes',
        selectedId: _ctrl.fit.name,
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
              onSpeed: _openSpeedDialog,
              onFit: _openFitDialog,
            ),
          ],
        ),
      ),
    );
  }
}

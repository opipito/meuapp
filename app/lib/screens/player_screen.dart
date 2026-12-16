import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:media_kit_video/media_kit_video.dart';
import 'package:video_player/video_player.dart';
import '../controllers/player_controller.dart';
import '../theme/app_theme.dart';
import '../utils/input_nav.dart';
import '../widgets/player_loading_splash.dart';
import '../widgets/player_osd_overlay.dart';
import '../widgets/player_track_dialog.dart';

class PlayerScreen extends StatefulWidget {
  final String title;
  final String? subtitle;
  final String? backdropUrl;
  final String? logoUrl;
  final String streamUrl;
  final Map<String, String> headers;
  final Duration startPosition;
  final String? originalLanguage;

  const PlayerScreen({
    super.key,
    required this.title,
    this.subtitle,
    this.backdropUrl,
    this.logoUrl,
    required this.streamUrl,
    this.headers = const {},
    this.startPosition = Duration.zero,
    this.originalLanguage,
  });

  @override
  State<PlayerScreen> createState() => _PlayerScreenState();
}
class _PlayerScreenState extends State<PlayerScreen> {
  late final UnifiedPlayerController _ctrl;
  final _rootFocus = FocusNode();
  final _playFocus = FocusNode();
  final _replayFocus = FocusNode();
  FocusNode? _lastBottomFocus;
  bool _timelineFocused = false;
  bool _timelineOnly = false;
  bool _hidePlayerCursor = false;
  Duration? _previewPos;
  Timer? _timelineOnlyTimer;
    @override
  void initState() {
    super.initState();
    InputNav.isPlayerActive = true;
    _ctrl = UnifiedPlayerController(
      url: widget.streamUrl,
      headers: widget.headers,
      startPosition: widget.startPosition,
    )..addListener(() {
        if (!_ctrl.showControls &&
            !_timelineOnly &&
            (_previewPos != null || _timelineFocused)) {
          _previewPos = null;
          _timelineFocused = false;
        }
        if (mounted) setState(() {});
      });
    _ctrl.init();
  }

  @override
  void dispose() {
    _timelineOnlyTimer?.cancel();
    _rootFocus.dispose();
    _playFocus.dispose();
    _replayFocus.dispose();
    _ctrl.dispose();
    InputNav.isPlayerActive = false;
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

    String _normCode(String? lang, String? title) {
    final v = '${lang ?? ''} ${title ?? ''}'.toLowerCase();
    if (RegExp(r'\b(por|pt|pt-br|pt_br|portugu[eê]s|dub)\b').hasMatch(v)) return 'pt';
    if (RegExp(r'\b(ita|it|italian[oa]?)\b').hasMatch(v)) return 'it';
    if (RegExp(r'\b(spa|es|espa[nñ]ol|latino)\b').hasMatch(v)) return 'es';
    if (RegExp(r'\b(eng|en|english|ingl[eê]s)\b').hasMatch(v)) return 'en';
    if (RegExp(r'\b(fre|fra|fr|french|franc[eê]s)\b').hasMatch(v)) return 'fr';
    return (lang ?? '').trim().toLowerCase();
  }

  List<T> _filterAndSortTracks<T>(
    List<T> tracks,
    String? Function(T) getLang,
    String? Function(T) getTitle,
  ) {
    final orig = _normCode(widget.originalLanguage, null);
    final order = <String>{'pt', if (orig.isNotEmpty) orig, 'it', 'es', 'en', 'fr'}.toList();
    final filtered = tracks.where((t) {
      final c = _normCode(getLang(t), getTitle(t));
      return order.contains(c);
    }).toList();
    final base = filtered.isNotEmpty ? filtered : List<T>.from(tracks);
    base.sort((a, b) {
      final ia = order.indexOf(_normCode(getLang(a), getTitle(a)));
      final ib = order.indexOf(_normCode(getLang(b), getTitle(b)));
      return (ia < 0 ? 99 : ia).compareTo(ib < 0 ? 99 : ib);
    });
    return base;
  }
  void _openAudioDialog() {
    final list = _filterAndSortTracks(_ctrl.audioTracks, (t) => t.language, (t) => t.title);
    final opts = list.map((t) => TrackOption(id: t.id, label: _trackLabel(t.title, t.language, 'Faixa ${t.id}'), onSelect: () => _ctrl.setAudioTrack(t))).toList();
    final sel = (_ctrl.currentAudioId.isEmpty || _ctrl.currentAudioId == 'auto') && opts.isNotEmpty ? opts.first.id : _ctrl.currentAudioId;
    showDialog<void>(context: context, builder: (_) => PlayerTrackDialog(title: 'Idiomas', selectedId: sel, options: opts, controller: _ctrl));
  }
  void _openSubtitleDialog() {
    final list = _filterAndSortTracks(_ctrl.subtitleTracks, (t) => t.language, (t) => t.title);
    final opts = [TrackOption(id: 'no', label: 'Desligada', onSelect: () => _ctrl.setSubtitleTrack(null)), ...list.map((t) => TrackOption(id: t.id, label: _trackLabel(t.title, t.language, 'Legenda ${t.id}'), onSelect: () => _ctrl.setSubtitleTrack(t)))];
    final sel = (_ctrl.currentSubtitleId.isEmpty || _ctrl.currentSubtitleId == 'auto') ? 'no' : _ctrl.currentSubtitleId;
    showDialog<void>(context: context, builder: (_) => PlayerTrackDialog(title: 'Legendas', selectedId: sel, options: opts, controller: _ctrl));
  }


  static const _speeds = [0.25, 0.5, 0.75, 1.0, 1.25, 1.5, 1.75, 2.0];

  void _stepSpeed(int delta) {
    final idx = _speeds.indexOf(_ctrl.speed);
    final cur = idx >= 0 ? idx : _speeds.indexOf(1.0);
    final next = (cur + delta).clamp(0, _speeds.length - 1);
    _ctrl.setSpeed(_speeds[next]);
  }

  void _openSpeedDialog() {
    final options = _speeds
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
        controller: _ctrl,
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
        controller: _ctrl,
      ),
    );
  }

    void _focusPlay() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _playFocus.requestFocus();
    });
  }
    void _stepTimelineOnly(Duration delta) {
    final base = _previewPos ?? _ctrl.position;
    setState(() {
      _timelineOnly = true;
      _timelineFocused = true;
      _previewPos = _clampPos(base + delta);
    });
    _timelineOnlyTimer?.cancel();
    _timelineOnlyTimer = Timer(const Duration(seconds: 4), () {
      if (mounted) setState(() { _timelineOnly = false; _timelineFocused = false; _previewPos = null; });
    });
  }

  void _closeTimelineOnly() {
    _timelineOnlyTimer?.cancel();
    setState(() { _timelineOnly = false; _timelineFocused = false; _previewPos = null; });
  }

  KeyEventResult _handleKey(FocusNode node, KeyEvent ev) {
    if (ev is! KeyDownEvent && ev is! KeyRepeatEvent) return KeyEventResult.ignored;
    final k = ev.logicalKey;
    if (InputNav.isDirection(k) && !_hidePlayerCursor) { setState(() => _hidePlayerCursor = true); }
    if (k == LogicalKeyboardKey.add ||
        k == LogicalKeyboardKey.numpadAdd ||
        ev.character == '+') {
      _stepSpeed(1);
      return KeyEventResult.handled;
    }
    if (k == LogicalKeyboardKey.minus ||
        k == LogicalKeyboardKey.numpadSubtract ||
        ev.character == '-') {
      _stepSpeed(-1);
      return KeyEventResult.handled;
    }
    final ok = InputNav.isSelect(k);
    final left = k == LogicalKeyboardKey.arrowLeft || k == LogicalKeyboardKey.numpad4;
    final right = k == LogicalKeyboardKey.arrowRight || k == LogicalKeyboardKey.numpad6;
    final up = k == LogicalKeyboardKey.arrowUp || k == LogicalKeyboardKey.numpad8;
    final down = k == LogicalKeyboardKey.arrowDown || k == LogicalKeyboardKey.numpad2;
      if (_timelineOnly) {
      if (left) { _stepTimelineOnly(const Duration(seconds: -10)); return KeyEventResult.handled; }
      if (right) { _stepTimelineOnly(const Duration(seconds: 10)); return KeyEventResult.handled; }
      if (ok) {
        final target = _previewPos;
        _closeTimelineOnly();
        if (target != null) _ctrl.seekTo(target, showOsd: false);
        return KeyEventResult.handled;
      }
      _closeTimelineOnly();
      return KeyEventResult.handled;
    }
    if (_ctrl.showControls && InputNav.isDirection(k)) {
      _ctrl.resetHideTimer();
    }
    if (!_ctrl.showControls) {
      if (left) { _stepTimelineOnly(const Duration(seconds: -10)); return KeyEventResult.handled; }
      if (right) { _stepTimelineOnly(const Duration(seconds: 10)); return KeyEventResult.handled; }
      if (ok) { _ctrl.resetHideTimer(); _focusPlay(); _ctrl.togglePlay(); return KeyEventResult.handled; }
      if (up) { _ctrl.resetHideTimer(); _focusPlay(); return KeyEventResult.handled; }
      return KeyEventResult.ignored;
    }

    if (!_timelineFocused) {
      if (left && _replayFocus.hasFocus) {
        return KeyEventResult.handled;
      }
      if (down) {
        _ctrl.hideControls();
        return KeyEventResult.handled;
      }
      if (up) {
        _lastBottomFocus = FocusManager.instance.primaryFocus;
        _rootFocus.requestFocus();
        setState(() { _timelineFocused = true; _previewPos = _ctrl.position; });
        return KeyEventResult.handled;
      }
      return KeyEventResult.ignored;
    }
    
    if (up) {
      setState(() { _timelineFocused = false; _previewPos = null; });
      _ctrl.hideControls();
      return KeyEventResult.handled;
    }

    if (left) {
      _stepPreview(const Duration(seconds: -10));
      return KeyEventResult.handled;
    }
    if (right) {
      _stepPreview(const Duration(seconds: 10));
      return KeyEventResult.handled;
    }
    if (down || k == LogicalKeyboardKey.escape) {
      setState(() { _timelineFocused = false; _previewPos = null; });
      if (_lastBottomFocus != null && _lastBottomFocus!.canRequestFocus) {
        _lastBottomFocus!.requestFocus();
      } else {
        _focusPlay();
      }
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
        focusNode: _rootFocus,
        autofocus: true,
        onKeyEvent: _handleKey,
        child: MouseRegion(
          cursor: (!_hidePlayerCursor && (_ctrl.showControls || _timelineOnly))
              ? SystemMouseCursors.basic
              : SystemMouseCursors.none,
          onHover: (_) {
            if (_hidePlayerCursor) setState(() => _hidePlayerCursor = false);
            _ctrl.resetHideTimer();
          },

          child: Stack(
            fit: StackFit.expand,
            children: [
              GestureDetector(
                behavior: HitTestBehavior.opaque,
                onTap: _ctrl.togglePlay,
                child: _buildVideo(),
              ),
              if (_ctrl.isBuffering && _ctrl.position > Duration.zero)
                const Center(child: CircularProgressIndicator()),
              PlayerLoadingSplash(
                backdropUrl: widget.backdropUrl,
                logoUrl: widget.logoUrl,
                title: widget.title,
                visible: !_ctrl.isReady ||
                    (_ctrl.isBuffering && _ctrl.position == Duration.zero),
              ),
              PlayerOsdOverlay(
                title: widget.title,
                subtitle: widget.subtitle,
                controller: _ctrl,
                onBack: () => Navigator.of(context).pop(),
                previewPosition: _previewPos,
                timelineFocused: _timelineFocused,
                timelineOnly: _timelineOnly,
                playFocusNode: _playFocus,
                replayFocusNode: _replayFocus,
                onAudio: _openAudioDialog,
                onSubtitles: _openSubtitleDialog,
                onSpeed: _openSpeedDialog,
                onFit: _openFitDialog,
                onSeek: (d) {
                  setState(() { _previewPos = null; _timelineFocused = false; });
                  _ctrl.seekTo(d);
                },
                onPreview: (d) {
                  setState(() { _previewPos = d; _timelineFocused = true; });
                  _ctrl.resetHideTimer();
                },
              ),
            ],
          ),
        ),
      ),
    );
  }
}

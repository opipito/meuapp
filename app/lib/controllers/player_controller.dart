import 'dart:async';
import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:media_kit/media_kit.dart';
import 'package:media_kit_video/media_kit_video.dart';
import 'package:video_player/video_player.dart';

class UnifiedPlayerController extends ChangeNotifier {
  UnifiedPlayerController({required this.url, this.headers = const {}, this.startPosition = Duration.zero});
  final String url;
  final Map<String, String> headers;
  final Duration startPosition;
  VideoPlayerController? androidController;
  Player? windowsPlayer;
  VideoController? windowsVideoController;
  bool isReady = false, isPlaying = false, isBuffering = true, showControls = false;
  String? errorMessage;
  Duration position = Duration.zero, duration = Duration.zero, buffered = Duration.zero;
  double speed = 1.0;
  BoxFit fit = BoxFit.contain;
  Timer? _hideTimer, _posTimer;
  bool get isWindows => !kIsWeb && Platform.isWindows;
  Future<void> init() async {
    try {
      await (isWindows ? _initWindows() : _initAndroid());
      isReady = true; isBuffering = false;
    } catch (err) {
      errorMessage = '$err'; isBuffering = false;
    }
    notifyListeners();
  }
  Future<void> _initWindows() async {
    windowsPlayer = Player();
    windowsVideoController = VideoController(windowsPlayer!);
    windowsPlayer!.stream.playing.listen((v) {
      isPlaying = v;
      notifyListeners();
    });
    windowsPlayer!.stream.buffering.listen((v) {
      isBuffering = v;
      notifyListeners();
    });
    windowsPlayer!.stream.position.listen((v) {
      position = v;
      notifyListeners();
    });
    windowsPlayer!.stream.buffer.listen((v) {
      buffered = v;
      notifyListeners();
    });
    windowsPlayer!.stream.duration.listen((v) {
      duration = v;
      notifyListeners();
    });
    var appliedDefaults = false;
    windowsPlayer!.stream.tracks.listen((tracks) {
      if (appliedDefaults) return;
      final realAudio = tracks.audio.where((t) => t.id != 'auto' && t.id != 'no').toList();
      if (realAudio.isEmpty) return;
      appliedDefaults = true;
      final pt = realAudio.where((t) {
        final s = '${t.language ?? ''} ${t.title ?? ''}'.toLowerCase();
        return s.contains('por') || s.contains('pt') || s.contains('portug');
      }).firstOrNull;
      if (pt != null) {
        windowsPlayer!.setAudioTrack(pt);
      }
      windowsPlayer!.setSubtitleTrack(SubtitleTrack.no());
    });
    await windowsPlayer!.open(
      Media(url, httpHeaders: headers, start: startPosition),
    );
  }
    Future<void> _initAndroid() async {
    final ctrl = VideoPlayerController.networkUrl(
      Uri.parse(url),
      httpHeaders: headers,
    );
    androidController = ctrl;
    await ctrl.initialize();
    if (startPosition > Duration.zero) await ctrl.seekTo(startPosition);
    await ctrl.play();
    duration = ctrl.value.duration;
    _posTimer = Timer.periodic(const Duration(milliseconds: 500), (_) {
      final v = androidController?.value;
      if (v == null) return;
      position = v.position;
      duration = v.duration;
      isPlaying = v.isPlaying;
      isBuffering = v.isBuffering;
      notifyListeners();
    });
  }
  Future<void> togglePlay() async {
    resetHideTimer();
    if (isWindows) { await windowsPlayer?.playOrPause(); return; }
    final ac = androidController;
    if (ac != null) await (isPlaying ? ac.pause() : ac.play());
  }
  Future<void> seekTo(Duration dest, {bool showOsd = true}) async {
    if (showOsd) resetHideTimer();
    final top = duration > Duration.zero ? duration : dest;
    final pos = dest < Duration.zero ? Duration.zero : (dest > top ? top : dest);
    await (isWindows ? windowsPlayer?.seek(pos) : androidController?.seekTo(pos));
  }
  Future<void> seekRelative(Duration delta) => seekTo(position + delta);

  Future<void> setSpeed(double value) async {
    resetHideTimer();
    speed = value;
    isWindows ? await windowsPlayer?.setRate(speed) : await androidController?.setPlaybackSpeed(speed);
    notifyListeners();
  }

  Future<void> cycleSpeed() async {
    resetHideTimer();
    const list = [1.0, 1.25, 1.5, 2.0];
    await setSpeed(list[(list.indexOf(speed) + 1) % list.length]);
  }

  void setFit(BoxFit value) {
    resetHideTimer();
    fit = value;
    notifyListeners();
  }

  void cycleFit() {
    const list = [BoxFit.contain, BoxFit.cover, BoxFit.fill];
    setFit(list[(list.indexOf(fit) + 1) % list.length]);
  }
  void hideControls() {
    _hideTimer?.cancel();
    if (!showControls) return;
    showControls = false;
    notifyListeners();
  }

  void resetHideTimer() {
    showControls = true;
    notifyListeners();
    _hideTimer?.cancel();
    _hideTimer = Timer(const Duration(seconds: 4), () {
      showControls = false;
      notifyListeners();
    });
  }

  @override
  void dispose() {
    _hideTimer?.cancel();
    _posTimer?.cancel();
    androidController?.dispose();
    windowsPlayer?.dispose();
    super.dispose();
  }
    List<AudioTrack> get audioTracks {
    final raw = windowsPlayer?.state.tracks.audio ?? const [];
    return raw.where((t) => t.id != 'auto' && t.id != 'no').toList();
  }

  List<SubtitleTrack> get subtitleTracks {
    final raw = windowsPlayer?.state.tracks.subtitle ?? const [];
    return raw.where((t) => t.id != 'auto' && t.id != 'no').toList();
  }

  String get currentAudioId => windowsPlayer?.state.track.audio.id ?? '';
  String get currentSubtitleId =>
      windowsPlayer?.state.track.subtitle.id ?? 'no';

  Future<void> setAudioTrack(AudioTrack track) async {
    resetHideTimer();
    await windowsPlayer?.setAudioTrack(track);
    notifyListeners();
  }

  Future<void> setSubtitleTrack(SubtitleTrack? track) async {
    resetHideTimer();
    await windowsPlayer?.setSubtitleTrack(track ?? SubtitleTrack.no());
    notifyListeners();
  }
}

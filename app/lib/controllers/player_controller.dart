import 'dart:async';
import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:media_kit/media_kit.dart';
import 'package:media_kit_video/media_kit_video.dart';
import 'package:video_player/video_player.dart';

class UnifiedPlayerController extends ChangeNotifier {
  final String url;
  final Map<String, String> headers;
  final Duration startPosition;

  VideoPlayerController? androidController;
  Player? windowsPlayer;
  VideoController? windowsVideoController;

  bool isReady = false;
  bool isPlaying = false;
  bool isBuffering = true;
  bool showControls = true;
  String? errorMessage;
  Duration position = Duration.zero;
  Duration duration = Duration.zero;
  Timer? _hideTimer;
  Timer? _posTimer;
  UnifiedPlayerController({
    required this.url,
    this.headers = const {},
    this.startPosition = Duration.zero,
  });

  bool get isWindows => !kIsWeb && Platform.isWindows;

  Future<void> init() async {
    try {
      if (isWindows) {
        await _initWindows();
      } else {
        await _initAndroid();
      }
      isReady = true;
      isBuffering = false;
      resetHideTimer();
      notifyListeners();
    } catch (e) {
      errorMessage = 'Erro ao abrir stream: $e';
      isBuffering = false;
      notifyListeners();
    }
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
    windowsPlayer!.stream.duration.listen((v) {
      duration = v;
      notifyListeners();
    });
    await windowsPlayer!.open(
      Media(url, httpHeaders: headers, start: startPosition),
    );
  }
  Future<void> _initAndroid() async {
    androidController = VideoPlayerController.networkUrl(
      Uri.parse(url),
      httpHeaders: headers,
    );
    await androidController!.initialize();
    if (startPosition > Duration.zero) {
      await androidController!.seekTo(startPosition);
    }
    await androidController!.play();
    duration = androidController!.value.duration;
    _posTimer = Timer.periodic(const Duration(milliseconds: 500), (_) {
      final val = androidController?.value;
      if (val == null) return;
      position = val.position;
      duration = val.duration;
      isPlaying = val.isPlaying;
      isBuffering = val.isBuffering;
      notifyListeners();
    });
  }
  Future<void> togglePlay() async {
    resetHideTimer();
    if (isWindows) {
      await windowsPlayer?.playOrPause();
    } else if (androidController != null) {
      isPlaying ? await androidController!.pause() : await androidController!.play();
    }
  }

  Future<void> seekRelative(Duration offset) async {
    resetHideTimer();
    final target = position + offset;
    final clamped = target < Duration.zero
        ? Duration.zero
        : (duration > Duration.zero && target > duration ? duration : target);
    if (isWindows) {
      await windowsPlayer?.seek(clamped);
    } else {
      await androidController?.seekTo(clamped);
    }
  }

  void resetHideTimer() {
    showControls = true;
    notifyListeners();
    _hideTimer?.cancel();
    _hideTimer = Timer(const Duration(seconds: 4), () {
      if (isPlaying) {
        showControls = false;
        notifyListeners();
      }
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
}

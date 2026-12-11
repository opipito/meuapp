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
  bool isReady = false, isPlaying = false, isBuffering = true, showControls = true;
  String? errorMessage;
  Duration position = Duration.zero, duration = Duration.zero;
  double speed = 1.0;
  BoxFit fit = BoxFit.contain;
  Timer? _hideTimer, _posTimer;
  bool get isWindows => !kIsWeb && Platform.isWindows;
  Future<void> init() async {
    try {
      await (isWindows ? _initWindows() : _initAndroid());
      isReady = true; isBuffering = false; resetHideTimer();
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
    windowsPlayer!.stream.duration.listen((v) {
      duration = v;
      notifyListeners();
    });
    await windowsPlayer!.open(
      Media(url, httpHeaders: headers, start: startPosition),
    );
  }
  Future<void> _initAndroid() async {
    final ctrl = VideoPlayerController.networkUrl(Uri.parse(url), httpHeaders: headers);
    androidController = ctrl;
    await ctrl.initialize();
    if (startPosition > Duration.zero) await ctrl.seekTo(startPosition);
    await ctrl.play();
  }
  Future<void> togglePlay() async {
    resetHideTimer();
    if (isWindows) return windowsPlayer?.playOrPause();
    final ac = androidController;
    if (ac != null) await (isPlaying ? ac.pause() : ac.play());
  }
Future<void> seekTo(Duration target) async {
  resetHideTimer();
  final max = duration > Duration.zero ? duration : target;
  final goal = target < Duration.zero ? Duration.zero : (target > max ? max : target);
  await (isWindows ? windowsPlayer?.seek(goal) : androidController?.seekTo(goal));
}
  void restartOverlayClock() {
    showControls = true;
    _hideTimer?.cancel();
    _hideTimer = Timer(const Duration(seconds: 4), () {
      if (isPlaying) { showControls = false; notifyListeners(); }
    });
    notifyListeners();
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

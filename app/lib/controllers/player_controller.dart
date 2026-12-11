import 'dart:async';
import 'dart:io';
import 'package:flutter/widgets.dart';
import 'package:media_kit/media_kit.dart';
import 'package:media_kit_video/media_kit_video.dart';
import 'package:video_player/video_player.dart';

class UnifiedPlayerController extends ChangeNotifier {
  final String url;
  final Map<String, String> headers;
  final Duration startPosition;
  double speed = 1.0;
  BoxFit fit = BoxFit.contain;
  static const _rates = [1.0, 1.25, 1.5, 2.0];
  static const _modes = [BoxFit.contain, BoxFit.cover, BoxFit.fill];
  bool get isDesktopWin => !kIsWeb && Platform.isWindows;
  Future<void> bootDeck() async {
    isReady = true;
    isBuffering = false;
    resetHideTimer();
    notifyListeners();
  }
  bool ready = false;
  bool playing = false;
  bool buffering = true;
  bool hudOpen = true;
  Duration elapsed = Duration.zero;
  Duration length = Duration.zero;
Future<void> bootStream() async {
  try {
    isWindows ? await _bootDesktop() : await _bootMobile();
    isReady = true; isBuffering = false;
    resetHideTimer(); notifyListeners();
  } catch (err) { errorMessage = '$err'; notifyListeners(); }
}
Future<void> jumpToMoment(Duration dest) async {
  final cap = duration > Duration.zero && dest > duration ? duration : dest;
  final safe = cap < Duration.zero ? Duration.zero : cap;
  isWindows ? await windowsPlayer?.seek(safe) : await androidController?.seekTo(safe);
  resetHideTimer();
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

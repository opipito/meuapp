import 'dart:async';
import 'dart:io';
import 'package:flutter/widgets.dart';
import 'package:media_kit/media_kit.dart';
import 'package:media_kit_video/media_kit_video.dart';
import 'package:video_player/video_player.dart';

  double speed = 1.0;
  BoxFit fit = BoxFit.contain;

  static const _speeds = [1.0, 1.25, 1.5, 2.0];
  static const _fits = [BoxFit.contain, BoxFit.cover, BoxFit.fill];
  Future<void> seekTo(Duration target) async {
    resetHideTimer();
    final clamped = target < Duration.zero
        ? Duration.zero
        : (duration > Duration.zero && target > duration
            ? duration
            : target);
    if (isWindows) {
      await windowsPlayer?.seek(clamped);
    } else {
      await androidController?.seekTo(clamped);
    }
  }

  Future<void> seekRelative(Duration offset) async {
    await seekTo(position + offset);
  }
  Future<void> cycleSpeed() async {
    resetHideTimer();
    final idx = _speeds.indexOf(speed);
    speed = _speeds[(idx + 1) % _speeds.length];
    if (isWindows) {
      await windowsPlayer?.setRate(speed);
    } else {
      await androidController?.setPlaybackSpeed(speed);
    }
    notifyListeners();
  }

  void cycleFit() {
    resetHideTimer();
    final idx = _fits.indexOf(fit);
    fit = _fits[(idx + 1) % _fits.length];
    notifyListeners();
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

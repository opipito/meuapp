import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

class InputNav {
  static bool isPlayerActive = false;
  static final ValueNotifier<bool> keyboardMode = ValueNotifier<bool>(false);

  static void setKeyboardMode(bool active) {
    if (keyboardMode.value != active) {
      keyboardMode.value = active;
    }
  }

  static bool isDirection(LogicalKeyboardKey k) =>
      k == LogicalKeyboardKey.arrowUp ||
      k == LogicalKeyboardKey.arrowDown ||
      k == LogicalKeyboardKey.arrowLeft ||
      k == LogicalKeyboardKey.arrowRight ||
      k == LogicalKeyboardKey.numpad8 ||
      k == LogicalKeyboardKey.numpad2 ||
      k == LogicalKeyboardKey.numpad4 ||
      k == LogicalKeyboardKey.numpad6;

  static bool isSelect(LogicalKeyboardKey k) =>
      k == LogicalKeyboardKey.enter ||
      k == LogicalKeyboardKey.numpadEnter ||
      k == LogicalKeyboardKey.select ||
      k == LogicalKeyboardKey.space;
}

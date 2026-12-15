import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

class InputNav {
  static Offset? lastPointerPos;
  static FocusNode? hoveredNode;
  static bool isPlayerActive = false;
  static final ValueNotifier<bool> keyboardMode = ValueNotifier<bool>(false);

  static bool isUp(LogicalKeyboardKey k) =>
      k == LogicalKeyboardKey.arrowUp || k == LogicalKeyboardKey.numpad8;
  static bool isDown(LogicalKeyboardKey k) =>
      k == LogicalKeyboardKey.arrowDown || k == LogicalKeyboardKey.numpad2;
  static bool isLeft(LogicalKeyboardKey k) =>
      k == LogicalKeyboardKey.arrowLeft || k == LogicalKeyboardKey.numpad4;
  static bool isRight(LogicalKeyboardKey k) =>
      k == LogicalKeyboardKey.arrowRight || k == LogicalKeyboardKey.numpad6;
  static bool isDirection(LogicalKeyboardKey k) =>
      isUp(k) || isDown(k) || isLeft(k) || isRight(k);
  static bool isSelect(LogicalKeyboardKey k) =>
      k == LogicalKeyboardKey.enter ||
      k == LogicalKeyboardKey.numpadEnter ||
      k == LogicalKeyboardKey.select ||
      k == LogicalKeyboardKey.space;
  static bool focusNearest(BuildContext context) {
    keyboardMode.value = true;
    final hovered = hoveredNode;
    if (hovered != null && hovered.canRequestFocus && hovered.context != null) {
      hovered.requestFocus();
      return true;
    }
    final pos = lastPointerPos;
    final scope = FocusScope.of(context);
    FocusNode? best;
    double bestDist = double.infinity;
    for (final node in scope.traversalDescendants) {
      if (!node.canRequestFocus || node.size.isEmpty) continue;
      final d = pos == null ? 0.0 : (node.rect.center - pos).distanceSquared;
      if (d < bestDist) {
        bestDist = d;
        best = node;
      }
    }
    if (best != null) {
      best.requestFocus();
      return true;
    }
    return false;
  }
}

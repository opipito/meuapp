import 'package:flutter/material.dart';

class LangFlagIcon extends StatelessWidget {
  final String code;
  final double width;

  const LangFlagIcon({super.key, required this.code, this.width = 18});

  @override
  Widget build(BuildContext context) {
    final c = code.toLowerCase();
    final h = width * 0.68;
    return ClipRRect(
      borderRadius: BorderRadius.circular(2.5),
      child: SizedBox(
        width: width,
        height: h,
        child: CustomPaint(painter: _FlagPainter(c)),
      ),
    );
  }
}

class _FlagPainter extends CustomPainter {
  final String code;
  _FlagPainter(this.code);

  @override
  void paint(Canvas canvas, Size s) {
    final p = Paint();
    if (code == 'pt') {
      canvas.drawRect(Offset.zero & s, p..color = const Color(0xFF009C3B));
      final path = Path()
        ..moveTo(s.width * 0.5, s.height * 0.12)
        ..lineTo(s.width * 0.88, s.height * 0.5)
        ..lineTo(s.width * 0.5, s.height * 0.88)
        ..lineTo(s.width * 0.12, s.height * 0.5)
        ..close();
      canvas.drawPath(path, p..color = const Color(0xFFFFDF00));
      canvas.drawCircle(
        Offset(s.width * 0.5, s.height * 0.5),
        s.height * 0.22,
        p..color = const Color(0xFF002776),
      );
      return;
    }
    if (code == 'it' || code == 'fr') {
      final c1 = code == 'it' ? const Color(0xFF009246) : const Color(0xFF002395);
      final c3 = code == 'it' ? const Color(0xFFCE2B37) : const Color(0xFFED2939);
      final w3 = s.width / 3;
      canvas.drawRect(Rect.fromLTWH(0, 0, w3, s.height), p..color = c1);
      canvas.drawRect(Rect.fromLTWH(w3, 0, w3, s.height), p..color = Colors.white);
      canvas.drawRect(Rect.fromLTWH(w3 * 2, 0, w3, s.height), p..color = c3);
      return;
    }
    if (code == 'es') {
      canvas.drawRect(Offset.zero & s, p..color = const Color(0xFFAA151B));
      canvas.drawRect(
        Rect.fromLTWH(0, s.height * 0.25, s.width, s.height * 0.5),
        p..color = const Color(0xFFF1BF00),
      );
      return;
    }
    // Padrão 'en' (EUA/Inglês)
    canvas.drawRect(Offset.zero & s, p..color = const Color(0xFFB22234));
    for (int i = 1; i < 7; i += 2) {
      canvas.drawRect(
        Rect.fromLTWH(0, s.height * (i / 7), s.width, s.height / 7),
        p..color = Colors.white,
      );
    }
    canvas.drawRect(
      Rect.fromLTWH(0, 0, s.width * 0.45, s.height * 0.55),
      p..color = const Color(0xFF3C3B6E),
    );
  }

  @override
  bool shouldRepaint(covariant _FlagPainter old) => old.code != code;
}

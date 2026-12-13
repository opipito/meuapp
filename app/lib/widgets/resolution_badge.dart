import 'package:flutter/material.dart';

enum BadgeTheme { gold, silver, holographic, bronze }

class ResolutionBadge extends StatelessWidget {
  final String topText;
  final String bottomText;
  final BadgeTheme theme;
  final double width;

  const ResolutionBadge({
    super.key,
    required this.topText,
    required this.bottomText,
    this.theme = BadgeTheme.gold,
    this.width = 76,
  });

  LinearGradient get _metallicGradient {
    switch (theme) {
      case BadgeTheme.gold:
        return const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            Color(0xFFF6E27A),
            Color(0xFFD4AF37),
            Color(0xFFFBF5B7),
            Color(0xFFAA771C),
          ],
        );
      case BadgeTheme.silver:
        return const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            Color(0xFFF5F7FA),
            Color(0xFFB8C0C8),
            Color(0xFFFFFFFF),
            Color(0xFF7D858E),
          ],
        );
      case BadgeTheme.holographic:
        return const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            Color(0xFF8BE9FD),
            Color(0xFFC5F4FF),
            Color(0xFFD8B4FE),
            Color(0xFF93C5FD),
          ],
        );
      case BadgeTheme.bronze:
        return const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            Color(0xFFF3C69F),
            Color(0xFFCD7F32),
            Color(0xFFF7D9BE),
            Color(0xFF8C4A19),
          ],
        );
    }
  }

  @override
  Widget build(BuildContext context) {
    final gradient = _metallicGradient;
    final borderWidth = width * 0.035;

    return Container(
      width: width,
      decoration: BoxDecoration(
        gradient: gradient,
        borderRadius: BorderRadius.circular(width * 0.04),
      ),
      padding: EdgeInsets.all(borderWidth),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // Caixa preta superior com texto metálico
          Container(
            width: double.infinity,
            padding: EdgeInsets.symmetric(vertical: width * 0.08),
            decoration: BoxDecoration(
              color: const Color(0xFF0A0A0A),
              borderRadius: BorderRadius.only(
                topLeft: Radius.circular(width * 0.02),
                topRight: Radius.circular(width * 0.02),
              ),
            ),
            child: ShaderMask(
              shaderCallback: (bounds) => gradient.createShader(
                Rect.fromLTWH(0, 0, bounds.width, bounds.height),
              ),
              child: Text(
                topText,
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: Colors.white, // Base obrigatória para o ShaderMask
                  fontSize: width * 0.26,
                  fontWeight: FontWeight.w800,
                  height: 1.0,
                  letterSpacing: -0.5,
                ),
              ),
            ),
          ),
          // Faixa inferior metálica com texto preto
          Padding(
            padding: EdgeInsets.symmetric(vertical: width * 0.045),
            child: Text(
              bottomText,
              textAlign: TextAlign.center,
              style: TextStyle(
                color: const Color(0xFF0A0A0A),
                fontSize: width * 0.135,
                fontWeight: FontWeight.w900,
                height: 1.0,
                letterSpacing: 0.3,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

import 'package:flutter/material.dart';
import '../theme/app_theme.dart';

class LibraryScreen extends StatelessWidget {
  const LibraryScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final isCompact = MediaQuery.of(context).size.width < 680;
    final horizontalPad = isCompact
        ? AppSpacing.screenHorizontalCompact
        : AppSpacing.screenHorizontal;

    return ListView(
      padding: EdgeInsets.fromLTRB(horizontalPad, 28, horizontalPad, 24),
      children: [
        const Text('Biblioteca', style: AppTypography.heroTitle),
        const SizedBox(height: 8),
        Text(
          'Seus favoritos, lista pessoal e itens salvos para assistir depois.',
          style: AppTypography.synopsis.copyWith(color: AppColors.textSecondary),
        ),
        const SizedBox(height: 28),
        const Center(
          child: Padding(
            padding: EdgeInsets.symmetric(vertical: 60),
            child: Column(
              children: [
                Icon(
                  Icons.bookmark_border_rounded,
                  color: AppColors.textDisabled,
                  size: 48,
                ),
                SizedBox(height: 12),
                Text(
                  'Sua lista de favoritos aparecerá aqui.',
                  style: TextStyle(color: AppColors.textSecondary),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

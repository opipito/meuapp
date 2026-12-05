import 'package:flutter/material.dart';
import '../services/api_service.dart';
import '../theme/app_theme.dart';

String formatHeroDuration(String? raw) {
  if (raw == null || raw.trim().isEmpty) return '';
  final text = raw.trim();
  if (text.contains('h')) return text;
  final match = RegExp(r'(\d+)').firstMatch(text);
  if (match == null) return text;
  final totalMinutes = int.tryParse(match.group(1)!) ?? 0;
  if (totalMinutes <= 0) return text;
  final hours = totalMinutes ~/ 60;
  final minutes = totalMinutes % 60;
  if (hours == 0) return '${minutes}m';
  if (minutes == 0) return '${hours}h';
  return '${hours}h ${minutes}m';
}

class HomeHeroBanner extends StatelessWidget {
  final MediaItem? item;
  final double height;
  final double horizontalPad;
  final bool isCompact;
  final bool isFullScreen;
  final bool showFullScreenButton;
  final VoidCallback? onToggleFullScreen;

  const HomeHeroBanner({
    super.key,
    required this.item,
    required this.height,
    required this.horizontalPad,
    required this.isCompact,
    required this.isFullScreen,
    required this.showFullScreenButton,
    this.onToggleFullScreen,
  });

  @override
  Widget build(BuildContext context) {
    final bgUrl = item?.background ?? item?.poster;
    final cert = (item?.certification ?? 'L').toUpperCase();
    final certBg = AppColors.certificationColor(cert);
    final certTextColor = cert == '12' ? Colors.black : Colors.white;

    final primaryGenre = (item != null && item!.genres.isNotEmpty)
        ? item!.genres.first
        : '';
    final formattedRuntime = formatHeroDuration(item?.runtime);

    final metaParts = [
      item?.type == 'series' ? 'Série' : 'Filme',
      if (primaryGenre.isNotEmpty) primaryGenre,
      if (formattedRuntime.isNotEmpty) formattedRuntime,
      if (item?.releaseInfo != null && item!.releaseInfo!.isNotEmpty)
        item!.releaseInfo!,
    ];

    return Container(
      height: height,
      width: double.infinity,
      color: AppColors.background,
      child: Stack(
        fit: StackFit.expand,
        children: [
          Positioned.fill(
            child: AnimatedSwitcher(
              duration: const Duration(milliseconds: 220),
              child: bgUrl != null
                  ? SizedBox.expand(
                      key: ValueKey(bgUrl),
                      child: Align(
                        alignment: Alignment.topRight,
                        child: FractionallySizedBox(
                          widthFactor: isCompact ? 1.0 : 0.74,
                          heightFactor: 1.0,
                          child: Image.network(
                            bgUrl,
                            fit: BoxFit.cover,
                            alignment: Alignment.topRight,
                            cacheWidth: 1280,
                            errorBuilder: (ctx, err, stack) =>
                                Container(color: AppColors.background),
                          ),
                        ),
                      ),
                    )
                  : Container(color: AppColors.background),
            ),
          ),
          Positioned.fill(
            child: DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.centerLeft,
                  end: Alignment.centerRight,
                  stops: isCompact
                      ? const [0.0, 0.45, 1.0]
                      : const [0.0, 0.25, 0.46, 0.74, 1.0],
                  colors: isCompact
                      ? [
                          AppColors.background,
                          AppColors.background.withValues(alpha: 0.75),
                          Colors.transparent,
                        ]
                      : [
                          AppColors.background,
                          AppColors.background,
                          AppColors.background.withValues(alpha: 0.78),
                          AppColors.background.withValues(alpha: 0.12),
                          Colors.transparent,
                        ],
                ),
              ),
            ),
          ),
          Positioned.fill(
            child: DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  stops: const [0.0, 0.56, 0.84, 1.0],
                  colors: [
                    Colors.transparent,
                    Colors.transparent,
                    AppColors.background.withValues(alpha: 0.78),
                    AppColors.background,
                  ],
                ),
              ),
            ),
          ),
          if (showFullScreenButton)
            Positioned(
              top: 16,
              right: 20,
              child: Material(
                color: Colors.black.withValues(alpha: 0.50),
                borderRadius: BorderRadius.circular(10),
                child: InkWell(
                  onTap: onToggleFullScreen,
                  borderRadius: BorderRadius.circular(10),
                  child: Container(
                    padding: const EdgeInsets.all(9),
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(
                        color: AppColors.textSecondary.withValues(alpha: 0.35),
                      ),
                    ),
                    child: Icon(
                      isFullScreen
                          ? Icons.fullscreen_exit_rounded
                          : Icons.fullscreen_rounded,
                      color: AppColors.textPrimary,
                      size: 22,
                    ),
                  ),
                ),
              ),
            ),
          Align(
            alignment: Alignment.centerLeft,
            child: Padding(
              padding: EdgeInsets.fromLTRB(horizontalPad, 16, horizontalPad, 10),
              child: FractionallySizedBox(
                widthFactor: isCompact ? 0.92 : 0.45,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    if (item?.logo != null && item!.logo!.isNotEmpty)
                      ConstrainedBox(
                        constraints: const BoxConstraints(
                          maxHeight: 88,
                          maxWidth: 330,
                        ),
                        child: Image.network(
                          item!.logo!,
                          fit: BoxFit.contain,
                          alignment: Alignment.centerLeft,
                          errorBuilder: (ctx, err, stack) => Text(
                            item?.name ?? 'Destaque do Catálogo',
                            style: AppTypography.heroTitle,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      )
                    else
                      Text(
                        item?.name ?? 'Destaque do Catálogo',
                        style: AppTypography.heroTitle,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                    const SizedBox(height: 10),
                    Text(
                      metaParts.join('  •  '),
                      style: AppTypography.metadata.copyWith(
                        color: AppColors.textPrimary.withValues(alpha: 0.90),
                        fontWeight: FontWeight.w500,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 10),
                    Wrap(
                      spacing: 10,
                      runSpacing: 6,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      children: [
                        Container(
                          width: 26,
                          height: 26,
                          alignment: Alignment.center,
                          decoration: BoxDecoration(
                            color: certBg,
                            borderRadius: BorderRadius.circular(5),
                            border: cert == '18'
                                ? Border.all(
                                    color: Colors.white.withValues(alpha: 0.6),
                                    width: 1,
                                  )
                                : null,
                          ),
                          child: Text(
                            cert,
                            style: TextStyle(
                              fontFamily: AppTypography.fontFamily,
                              fontSize: 12,
                              fontWeight: FontWeight.w800,
                              color: certTextColor,
                            ),
                          ),
                        ),
                        if (item?.rating != null &&
                            item!.rating!.isNotEmpty) ...[
                          Text(
                            '•',
                            style: TextStyle(
                              color:
                                  AppColors.textPrimary.withValues(alpha: 0.65),
                              fontSize: 14,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Container(
                                padding: const EdgeInsets.symmetric(
horizontal: 7,
vertical: 2.5,
),
decoration: BoxDecoration(
color: AppColors.imdbBadge,
borderRadius: BorderRadius.circular(4),
),
child: const Text(
'IMDb',
style: TextStyle(
fontFamily: AppTypography.fontFamily,
color: Colors.black,
fontWeight: FontWeight.w900,
fontSize: 11.5,
letterSpacing: -0.3,
),
),
),
const SizedBox(width: 7),
Text(
item!.rating!,
style: const TextStyle(
fontFamily: AppTypography.fontFamily,
color: AppColors.imdbBadge,
fontWeight: FontWeight.w700,
fontSize: 14,
),
),
],
),
],
],
),
const SizedBox(height: 12),
Text(
item?.description ??
'Catálogo 100% filtrado conectado ao seu servidor próprio.',
maxLines: isCompact ? 3 : 4,
overflow: TextOverflow.ellipsis,
style: AppTypography.synopsis,
),
],
),
),
),
),
],
),
);
}
}
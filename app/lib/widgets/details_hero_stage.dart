import 'package:flutter/material.dart';
import '../theme/app_theme.dart';
import 'home_hero_banner.dart';
import 'source_selector_button.dart';

class DetailsHeroStage extends StatelessWidget {
  final Map<String, dynamic> meta;
  final bool isSeries;
  final double horizontalPad;
  final bool isCompact;
  final bool isFavorite;
  final bool isWatched;
  final VoidCallback onPlay;
  final VoidCallback onToggleFavorite;
  final VoidCallback onToggleWatched;
  final List<Map<String, dynamic>> streams;
  final int selectedStreamIndex;
  final bool loadingStreams;
  final ValueChanged<int> onSelectStream;


  const DetailsHeroStage({
    super.key,
    required this.meta,
    required this.isSeries,
    required this.horizontalPad,
    required this.isCompact,
    required this.isFavorite,
    required this.isWatched,
    required this.onPlay,
    required this.onToggleFavorite,
    required this.onToggleWatched,
    this.streams = const [],
    this.selectedStreamIndex = 0,
    this.loadingStreams = false,
    required this.onSelectStream,
  });
  @override
  Widget build(BuildContext context) {
    final logoUrl = meta['logo'] as String?;
    final genres = (meta['genres'] as List<dynamic>? ?? [])
        .map((e) => e.toString())
        .where((e) => e.isNotEmpty)
        .toList();
    final runtime = formatHeroDuration(meta['runtime']?.toString());
    final year = meta['releaseInfo']?.toString() ?? '';
    final rating = meta['imdbRating']?.toString() ?? '';
    final cert = (meta['certification'] ?? 'L').toString().toUpperCase();
    final certBg = AppColors.certificationColor(cert);
    final certTextColor = cert == '12' ? Colors.black : Colors.white;
    final seasons = (meta['seasons'] as List<dynamic>? ?? []);
    final seasonLabel = isSeries && seasons.isNotEmpty
        ? '${seasons.length} ${seasons.length == 1 ? 'temporada' : 'temporadas'}'
        : '';
    final textParts = [
      if (year.isNotEmpty) year,
      if (seasonLabel.isNotEmpty) seasonLabel,
      if (runtime.isNotEmpty) runtime,
    ];

    return Align(
      alignment: Alignment.bottomLeft,
      child: Padding(
        padding: EdgeInsets.fromLTRB(horizontalPad, 24, horizontalPad, 34),
        child: FractionallySizedBox(
          widthFactor: isCompact ? 1.0 : 0.54,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildLogo(context, logoUrl),
              const SizedBox(height: 14),
              Wrap(
                spacing: 8,
                runSpacing: 6,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  if (textParts.isNotEmpty)
                    Text(
                      textParts.join('  •  '),
                      style: AppTypography.metadata.copyWith(
                        color: AppColors.textPrimary.withValues(alpha: 0.92),
                      ),
                    ),
                  _buildCertBadge(cert, certBg, certTextColor),
                  if (rating.isNotEmpty) _buildScore(rating),
                ],
              ),
              const SizedBox(height: 12),
              Text(
                (meta['description'] ?? '').toString(),
                style: AppTypography.synopsis,
              ),
              if (genres.isNotEmpty) ...[
                const SizedBox(height: 10),
                Text(
                  genres.join('  •  '),
                  style: AppTypography.metadata.copyWith(
                    color: AppColors.textSecondary,
                  ),
                ),
              ],
              const SizedBox(height: 18),
              Wrap(
                spacing: 12,
                runSpacing: 10,
                children: [
                  _HeroBigButton(
                    icon: Icons.play_arrow_rounded,
                    label: 'Assistir',
                    primary: true,
                    autofocus: true,
                    onTap: onPlay,
                  ),
                  _HeroRoundButton(
                    icon: isFavorite
                        ? Icons.bookmark_added_rounded
                        : Icons.bookmark_add_rounded,
                    active: isFavorite,
                    onTap: onToggleFavorite,
                  ),
                  _HeroRoundButton(
                    icon: isWatched
                        ? Icons.visibility_rounded
                        : Icons.visibility_off_rounded,
                    active: isWatched,
                    onTap: onToggleWatched,
                  ),
                  SourceSelectorButton(
                    title: (meta['name'] ?? '').toString(),
                    streams: streams,
                    selectedIndex: selectedStreamIndex,
                    loading: loadingStreams,
                    onSelect: onSelectStream,
                  ),

                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
    Widget _buildLogo(BuildContext context, String? logoUrl) {
    final title = (meta['name'] ?? '').toString();
    if (logoUrl == null || logoUrl.isEmpty) {
      return Text(title, style: AppTypography.heroTitle);
    }
    return ConstrainedBox(
      constraints: BoxConstraints(
        maxHeight: AppScale.dp(context, 96.0),
        maxWidth: AppScale.dp(context, 340.0),
      ),
      child: Image.network(
        logoUrl,
        fit: BoxFit.contain,
        alignment: Alignment.centerLeft,
        errorBuilder: (_, _, _) =>
            Text(title, style: AppTypography.heroTitle),
      ),
    );
  }
  Widget _buildCertBadge(String cert, Color bg, Color fg) {
    return Container(
      width: 26,
      height: 26,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(5),
        border: cert == '18'
            ? Border.all(color: Colors.white.withValues(alpha: 0.6))
            : null,
      ),
      child: Text(
        cert,
        style: TextStyle(
          fontFamily: AppTypography.fontFamily,
          fontSize: 12,
          fontWeight: FontWeight.w800,
          color: fg,
        ),
      ),
    );
  }
    Widget _buildScore(String score) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Chip(
          label: const Text('IMDb', style: TextStyle(color: Colors.black, fontWeight: FontWeight.w900, fontSize: 11)),
          backgroundColor: const Color(0xFFF5C518),
          visualDensity: VisualDensity.compact,
          padding: EdgeInsets.zero,
        ),
        const SizedBox(width: 6),
        Text(score, style: const TextStyle(color: Color(0xFFF5C518), fontWeight: FontWeight.w700, fontSize: 14)),
      ],
    );
  }
}
class _HeroBigButton extends StatefulWidget {
  final IconData icon;
  final String label;
  final bool primary;
  final bool autofocus;
  final VoidCallback onTap;

  const _HeroBigButton({
    required this.icon,
    required this.label,
    this.primary = false,
    this.autofocus = false,
    required this.onTap,
  });

  @override
  State<_HeroBigButton> createState() => _HeroBigButtonState();
}
class _HeroBigButtonState extends State<_HeroBigButton> {
  bool _focused = false;

  @override
  Widget build(BuildContext context) {
    final active = widget.primary || _focused;
    final bg = widget.primary
        ? Colors.white
        : (_focused ? const Color(0x331D7AFC) : const Color(0xCC1E1E1E));
    final fg = widget.primary ? Colors.black : Colors.white;
    return InkWell(
      autofocus: widget.autofocus,
      onTap: widget.onTap,
      onFocusChange: (f) => setState(() => _focused = f),
      onHover: (h) => setState(() => _focused = h),
      borderRadius: BorderRadius.circular(99),
      child: Container(
        height: 54,
        padding: const EdgeInsets.symmetric(horizontal: 24),
        decoration: BoxDecoration(
          color: bg,
          borderRadius: BorderRadius.circular(99),
          border: Border.all(
            color: _focused ? AppColors.focusBorder : Colors.white24,
            width: 2.0,
          ),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            Icon(widget.icon, color: fg, size: 24),
            const SizedBox(width: 6),
            Text(widget.label, style: TextStyle(color: fg, fontSize: 15, fontWeight: FontWeight.w700, height: 1.0)),
          ],
        ),
      ),
    );
  }
}

class _HeroRoundButton extends StatefulWidget {
  final IconData icon;
  final bool active;
  final VoidCallback onTap;

  const _HeroRoundButton({
    required this.icon,
    required this.active,
    required this.onTap,
  });

  @override
  State<_HeroRoundButton> createState() => _HeroRoundButtonState();
}

class _HeroRoundButtonState extends State<_HeroRoundButton> {
  bool _focused = false;

  @override
  Widget build(BuildContext context) {
    final radius = BorderRadius.circular(27);
    return InkWell(
      borderRadius: radius,
      onFocusChange: (v) => setState(() => _focused = v),
      onTap: widget.onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 120),
        width: 54,
        height: 54,
        decoration: BoxDecoration(
          color: widget.active
              ? Colors.white
              : (_focused ? Colors.white24 : Colors.white.withValues(alpha: 0.08)),
          borderRadius: radius,
          border: Border.all(
            color: _focused ? Theme.of(context).colorScheme.primary : Colors.transparent,
            width: 2,
          ),
        ),
        child: Icon(
          widget.icon,
          size: 24,
          color: widget.active ? Colors.black : Colors.white,
        ),
      ),
    );
  }
}

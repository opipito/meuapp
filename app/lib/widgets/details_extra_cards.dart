import 'package:flutter/material.dart';
import '../theme/app_theme.dart';
import '../utils/input_nav.dart';
import 'home_hero_banner.dart';

class DetailsEpisodeCard extends StatefulWidget {
  final Map<String, dynamic> episode;
  final VoidCallback onTap;
  const DetailsEpisodeCard({super.key, required this.episode, required this.onTap});

  @override
  State<DetailsEpisodeCard> createState() => _DetailsEpisodeCardState();
}

class _DetailsEpisodeCardState extends State<DetailsEpisodeCard> {
  bool _focused = false;
  @override
  Widget build(BuildContext context) {
    final ep = widget.episode;
    final numStr = 'E${ep['episode'] ?? 1}';
    final title = (ep['title'] ?? '').toString();
    final rating = (ep['rating'] ?? '').toString();
    final dur = formatHeroDuration(ep['runtime']?.toString());
    final thumb = ep['thumbnail'] as String?;

    return AnimatedScale(
      scale: _focused ? AppSizes.focusScale : 1.0,
      duration: const Duration(milliseconds: 140),
      child: InkWell(
        onTap: widget.onTap,
        onFocusChange: (f) => setState(() => _focused = f),
        onHover: (h) { if (!InputNav.keyboardMode.value) setState(() => _focused = h); },
        borderRadius: BorderRadius.circular(14),
        child: Container(
          width: 248,
          height: 140,
          clipBehavior: Clip.antiAlias,
          decoration: BoxDecoration(
            color: AppColors.backgroundCard,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(
              color: _focused ? AppColors.focusBorder : AppColors.border,
              width: _focused ? 2.5 : 1.0,
            ),
          ),
          child: Stack(
            fit: StackFit.expand,
            children: [
              if (thumb != null)
                Image.network(thumb, fit: BoxFit.cover, cacheWidth: 420)
              else
                const Icon(Icons.play_circle_outline_rounded, color: AppColors.textDisabled, size: 36),
              const DecoratedBox(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    stops: [0.45, 1.0],
                    colors: [Colors.transparent, Color(0xE6000000)],
                  ),
                ),
              ),
              Positioned(
                left: 10,
                right: 10,
                bottom: 8,
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Expanded(
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Text(numStr, style: const TextStyle(color: AppColors.textSecondary, fontSize: 11, fontWeight: FontWeight.w700)),
                              if (rating.isNotEmpty) ...[
                                const SizedBox(width: 6),
                                const Text('IMDb', style: TextStyle(backgroundColor: Color(0xFFF5C518), color: Colors.black, fontSize: 10, fontWeight: FontWeight.w900)),
                                const SizedBox(width: 4),
                                Text(rating, style: const TextStyle(color: Color(0xFFF5C518), fontSize: 11, fontWeight: FontWeight.w700)),
                              ],
                            ],
                          ),
                          const SizedBox(height: 2),
                          Text(title, maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(color: Colors.white, fontSize: 13, fontWeight: FontWeight.w600)),
                        ],
                      ),
                    ),
                    if (dur.isNotEmpty) ...[
                      const SizedBox(width: 8),
                      Text(dur, style: const TextStyle(color: AppColors.textSecondary, fontSize: 11, fontWeight: FontWeight.w600)),
                    ],
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
class DetailsPersonCard extends StatefulWidget {
  final Map<String, dynamic> person;
  final String roleLabel;
  final VoidCallback onTap;
  const DetailsPersonCard({
    super.key,
    required this.person,
    required this.roleLabel,
    required this.onTap,
  });

  @override
  State<DetailsPersonCard> createState() => _DetailsPersonCardState();
}

class _DetailsPersonCardState extends State<DetailsPersonCard> {
  bool _focused = false;
  @override
  Widget build(BuildContext context) {
    final name = (widget.person['name'] ?? '').toString();
    final photo = widget.person['photo'] as String?;

    return InkWell(
      onTap: widget.onTap,
      onFocusChange: (f) => setState(() => _focused = f),
      onHover: (h) { if (!InputNav.keyboardMode.value) setState(() => _focused = h); },
      borderRadius: BorderRadius.circular(12),
      child: SizedBox(
        width: 132,
        child: Column(
          children: [
            Container(
              width: 96,
              height: 96,
              decoration: BoxDecoration(
                color: AppColors.surfaceVariant,
                shape: BoxShape.circle,
                border: Border.all(
                  color: _focused ? AppColors.focusBorder : AppColors.border,
                  width: _focused ? 2.5 : 1.0,
                ),
              ),
              child: ClipOval(
                child: photo != null && photo.isNotEmpty
                    ? Image.network(photo, fit: BoxFit.cover, cacheWidth: 200)
                    : Center(
                        child: Text(
                          name.isNotEmpty ? name[0].toUpperCase() : '?',
                          style: const TextStyle(fontSize: 26, fontWeight: FontWeight.w600, color: Colors.white),
                        ),
                      ),
              ),
            ),
            const SizedBox(height: 8),
            Text(name, textAlign: TextAlign.center, maxLines: 1, overflow: TextOverflow.ellipsis, style: AppTypography.metadata),
            const SizedBox(height: 2),
            Text(widget.roleLabel, textAlign: TextAlign.center, maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(fontSize: 11, color: AppColors.textTertiary)),
          ],
        ),
      ),
    );
  }
}
class DetailsCompanyCard extends StatefulWidget {
  final Map<String, dynamic> company;
  final VoidCallback onTap;
  const DetailsCompanyCard({super.key, required this.company, required this.onTap});

  @override
  State<DetailsCompanyCard> createState() => _DetailsCompanyCardState();
}

class _DetailsCompanyCardState extends State<DetailsCompanyCard> {
  bool _focused = false;
  @override
  Widget build(BuildContext context) {
    final name = (widget.company['name'] ?? '').toString();
    final logo = widget.company['logo'] as String?;

    return InkWell(
      onTap: widget.onTap,
      onFocusChange: (f) => setState(() => _focused = f),
      onHover: (h) { if (!InputNav.keyboardMode.value) setState(() => _focused = h); },
      borderRadius: BorderRadius.circular(12),
      child: Container(
        width: 140,
        height: 76,
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: Colors.white.withValues(alpha: 0.92),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: _focused ? AppColors.focusBorder : Colors.transparent,
            width: 2.5,
          ),
        ),
        child: Center(
          child: logo != null && logo.isNotEmpty
              ? Image.network(logo, fit: BoxFit.contain, cacheWidth: 220)
              : Text(
                  name,
                  textAlign: TextAlign.center,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(color: Colors.black87, fontSize: 12, fontWeight: FontWeight.w700),
                ),
        ),
      ),
    );
  }
}
class DetailsCollectionCard extends StatefulWidget {
  final Map<String, dynamic> item;
  final VoidCallback onTap;
  const DetailsCollectionCard({super.key, required this.item, required this.onTap});

  @override
  State<DetailsCollectionCard> createState() => _DetailsCollectionCardState();
}

class _DetailsCollectionCardState extends State<DetailsCollectionCard> {
  bool _focused = false;
  @override
  Widget build(BuildContext context) {
    final bg = (widget.item['background'] ?? widget.item['poster']) as String?;
    final logo = widget.item['logo'] as String?;
    final title = (widget.item['name'] ?? '').toString();

    return AnimatedScale(
      scale: _focused ? AppSizes.focusScale : 1.0,
      duration: const Duration(milliseconds: 140),
      child: InkWell(
        onTap: widget.onTap,
        onFocusChange: (f) => setState(() => _focused = f),
        onHover: (h) { if (!InputNav.keyboardMode.value) setState(() => _focused = h); },
        borderRadius: BorderRadius.circular(14),
        child: Container(
          width: 248,
          height: 140,
          clipBehavior: Clip.antiAlias,
          decoration: BoxDecoration(
            color: AppColors.backgroundCard,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(
              color: _focused ? AppColors.focusBorder : AppColors.border,
              width: _focused ? 2.5 : 1.0,
            ),
          ),
          child: Stack(
            fit: StackFit.expand,
            children: [
              if (bg != null)
                Image.network(bg, fit: BoxFit.cover, cacheWidth: 420),
              const DecoratedBox(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    stops: [0.35, 1.0],
                    colors: [Colors.transparent, Color(0xCC000000)],
                  ),
                ),
              ),
              Positioned(
                left: 12,
                right: 12,
                bottom: 10,
                child: logo != null && logo.isNotEmpty
                    ? ConstrainedBox(
                        constraints: const BoxConstraints(maxHeight: 48, maxWidth: 180),
                        child: Image.network(logo, fit: BoxFit.contain, alignment: Alignment.centerLeft),
                      )
                    : Text(title, maxLines: 2, overflow: TextOverflow.ellipsis, style: const TextStyle(color: Colors.white, fontSize: 14, fontWeight: FontWeight.w700)),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

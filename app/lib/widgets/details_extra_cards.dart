import 'package:flutter/material.dart';
import '../theme/app_theme.dart';
import '../utils/input_nav.dart';
import 'home_hero_banner.dart';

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

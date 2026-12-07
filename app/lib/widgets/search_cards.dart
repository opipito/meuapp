import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../theme/app_theme.dart';

class SearchCircleEntityCard extends StatefulWidget {
  final String name;
  final String? imageUrl;
  final double diameter;
  final bool isSelected;
  final VoidCallback onTap;

  const SearchCircleEntityCard({
    super.key,
    required this.name,
    required this.imageUrl,
    this.diameter = 96,
    this.isSelected = false,
    required this.onTap,
  });

  @override
  State<SearchCircleEntityCard> createState() => _SearchCircleEntityCardState();
}

class _SearchCircleEntityCardState extends State<SearchCircleEntityCard> {
  bool _focused = false;

  @override
  Widget build(BuildContext context) {
    final initial = widget.name.isNotEmpty ? widget.name[0].toUpperCase() : '?';
    final active = _focused  || widget.isSelected;
    return Focus(
      onFocusChange: (f) => setState(() => _focused = f),
      onKeyEvent: (_, event) {
        if (event is KeyDownEvent &&
            (event.logicalKey == LogicalKeyboardKey.enter ||
                event.logicalKey == LogicalKeyboardKey.select)) {
          widget.onTap();
          return KeyEventResult.handled;
        }
        return KeyEventResult.ignored;
      },
      child: GestureDetector(
        onTap: widget.onTap,
        child: SizedBox(
          width: widget.diameter,
          child: Column(
            children: [
              AnimatedContainer(
                duration: const Duration(milliseconds: 140),
                width: widget.diameter,
                height: widget.diameter,
                clipBehavior: Clip.antiAlias,
                decoration: BoxDecoration(
                  color: AppColors.surfaceVariant,
                  shape: BoxShape.circle,
                  border: Border.all(
                    color: active ? AppColors.focusBorder : AppColors.border,
                    width: active ? 2.5 : 1.0,
                  ),
                ),
                child: widget.imageUrl != null && widget.imageUrl!.isNotEmpty
                    ? Image.network(
                        widget.imageUrl!,
                        fit: BoxFit.cover,
                        cacheWidth: 200,
                        errorBuilder: (_, _, _) => Center(
                          child: Text(initial, style: AppTypography.rowTitle),
                        ),
                      )
                    : Center(
                        child: Text(initial, style: AppTypography.rowTitle),
                      ),
              ),
              const SizedBox(height: 8),
              Text(
                widget.name,
                textAlign: TextAlign.center,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: AppTypography.metadata.copyWith(
                  color: active ? AppColors.textPrimary : AppColors.textSecondary,
                  fontWeight: active ? FontWeight.w600 : FontWeight.w400,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class SearchYoutubeVideoCard extends StatefulWidget {
  final String title;
  final String? thumbnail;
  final double width;
  final double height;
  final bool isSelected;
  final VoidCallback onTap;

  const SearchYoutubeVideoCard({
    super.key,
    required this.title,
    required this.thumbnail,
    this.width = 216,
    this.height = 122,
    this.isSelected = false,
    required this.onTap,
  });

  @override
  State<SearchYoutubeVideoCard> createState() => _SearchYoutubeVideoCardState();
}

class _SearchYoutubeVideoCardState extends State<SearchYoutubeVideoCard> {
  bool _focused = false;

  @override
  Widget build(BuildContext context) {
    final active = _focused || widget.isSelected;
    return Focus(
      onFocusChange: (f) => setState(() => _focused = f),
      onKeyEvent: (_, event) {
        if (event is KeyDownEvent &&
            (event.logicalKey == LogicalKeyboardKey.enter ||
                event.logicalKey == LogicalKeyboardKey.select)) {
          widget.onTap();
          return KeyEventResult.handled;
        }
        return KeyEventResult.ignored;
      },
      child: GestureDetector(
        onTap: widget.onTap,
        child: SizedBox(
          width: widget.width,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              AnimatedContainer(
                duration: const Duration(milliseconds: 140),
                width: widget.width,
                height: widget.height,
                clipBehavior: Clip.antiAlias,
                decoration: BoxDecoration(
                  color: AppColors.backgroundCard,
                  borderRadius: BorderRadius.circular(12.0),
                  border: Border.all(
                    color: active ? AppColors.focusBorder : AppColors.border,
                    width: active ? 2.5 : 1.0,
                  ),
                ),
                child: widget.thumbnail != null && widget.thumbnail!.isNotEmpty
                    ? Image.network(widget.thumbnail!, fit: BoxFit.cover, cacheWidth: 320)
                    : const Icon(Icons.ondemand_video_rounded, color: AppColors.textDisabled),
              ),
              const SizedBox(height: 6),
              Text(
                widget.title,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontFamily: AppTypography.fontFamily,
                  fontSize: 13,
                  color: active ? AppColors.textPrimary : AppColors.textSecondary,
                  fontWeight: active ? FontWeight.w600 : FontWeight.w400,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

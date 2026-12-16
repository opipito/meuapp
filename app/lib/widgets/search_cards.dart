import 'package:flutter/material.dart';
import '../theme/app_theme.dart';
import '../utils/input_nav.dart';

class SearchCircleEntityCard extends StatefulWidget {
  final String name;
  final String? imageUrl;
  final double diameter;
  final VoidCallback onTap;

  const SearchCircleEntityCard({
    super.key,
    required this.name,
    required this.imageUrl,
    this.diameter = 96,
    required this.onTap,
  });

  @override
  State<SearchCircleEntityCard> createState() => _SearchCircleEntityCardState();
}

class _SearchCircleEntityCardState extends State<SearchCircleEntityCard> {
  bool _focused = false;
  final FocusNode _node = FocusNode();

  @override
  void dispose() {
    _node.dispose();
    super.dispose();
  }
  @override
  Widget build(BuildContext context) {
    final initial = widget.name.isNotEmpty ? widget.name[0].toUpperCase() : '?';
    return AnimatedScale(
      scale: _focused ? AppSizes.focusScale : 1.0,
      duration: const Duration(milliseconds: 140),
      child: InkWell(
        focusNode: _node,
        onTap: widget.onTap,

        onFocusChange: (v) {
          if (_focused != v) setState(() => _focused = v);
          if (v && InputNav.keyboardMode.value) {
            Scrollable.ensureVisible(context, alignment: 0.15, duration: const Duration(milliseconds: 160));
          }
        },
        onHover: (v) {
          if (!InputNav.keyboardMode.value && v && !_node.hasFocus) _node.requestFocus();
        },
        customBorder: const CircleBorder(),
        child: SizedBox(
          width: widget.diameter,
          child: Column(
            children: [
              Container(
                width: widget.diameter,
                height: widget.diameter,
                clipBehavior: Clip.antiAlias,
                decoration: BoxDecoration(
                  color: AppColors.surfaceVariant,
                  shape: BoxShape.circle,
                  border: Border.all(
                    color: _focused ? AppColors.accentBlue : AppColors.border,
                    width: _focused ? AppSizes.focusBorderWidth : 1.0,
                  ),
                ),

                child: widget.imageUrl != null && widget.imageUrl!.isNotEmpty
                    ? Image.network(widget.imageUrl!, fit: BoxFit.cover, cacheWidth: 200,
                        errorBuilder: (_, _, _) => Center(child: Text(initial, style: AppTypography.rowTitle)))
                    : Center(child: Text(initial, style: AppTypography.rowTitle)),
              ),
              const SizedBox(height: 8),
              Text(
                widget.name,
                textAlign: TextAlign.center,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: AppTypography.metadata.copyWith(
                  color: _focused ? AppColors.textPrimary : AppColors.textSecondary,
                  fontWeight: _focused ? FontWeight.w600 : FontWeight.w400,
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
  final VoidCallback onTap;

  const SearchYoutubeVideoCard({
    super.key,
    required this.title,
    required this.thumbnail,
    this.width = 216,
    this.height = 122,
    required this.onTap,
  });

  @override
  State<SearchYoutubeVideoCard> createState() => _SearchYoutubeVideoCardState();
}

class _SearchYoutubeVideoCardState extends State<SearchYoutubeVideoCard> {
  bool _focused = false;
  final FocusNode _node = FocusNode();

  @override
  void dispose() {
    _node.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final radius = BorderRadius.circular(12.0);
    return AnimatedScale(
      scale: _focused ? AppSizes.focusScale : 1.0,
      duration: const Duration(milliseconds: 140),
      child: InkWell(
        focusNode: _node,
        borderRadius: radius,
        onTap: widget.onTap,
        onFocusChange: (v) {
          if (_focused != v) setState(() => _focused = v);
          if (v && InputNav.keyboardMode.value) {
            Scrollable.ensureVisible(context, alignment: 0.15, duration: const Duration(milliseconds: 160));
          }
        },
        onHover: (v) {
          if (!InputNav.keyboardMode.value && v && !_node.hasFocus) _node.requestFocus();
        },
        child: SizedBox(
          width: widget.width,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: widget.width,
                height: widget.height,
                clipBehavior: Clip.antiAlias,
                decoration: BoxDecoration(
                  color: AppColors.backgroundCard,
                  borderRadius: radius,
                  border: Border.all(
                    color: _focused ? AppColors.accentBlue : AppColors.border,
                    width: _focused ? AppSizes.focusBorderWidth : 1.0,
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
                  color: _focused ? AppColors.textPrimary : AppColors.textSecondary,
                  fontWeight: _focused ? FontWeight.w600 : FontWeight.w400,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

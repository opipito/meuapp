import 'package:flutter/material.dart';
import '../controllers/player_controller.dart';
import '../theme/app_theme.dart';

class PlayerOsdOverlay extends StatelessWidget {
  final String title;
  final String? subtitle;
  final UnifiedPlayerController controller;
  final VoidCallback onBack;

  const PlayerOsdOverlay({
    super.key,
    required this.title,
    this.subtitle,
    required this.controller,
    required this.onBack,
  });

  String _fmt(Duration d) {
    final h = d.inHours;
    final m = d.inMinutes.remainder(60).toString().padLeft(2, '0');
    final s = d.inSeconds.remainder(60).toString().padLeft(2, '0');
    return h > 0 ? '$h:$m:$s' : '$m:$s';
  }

  @override
  Widget build(BuildContext context) {
    final totalMs = controller.duration.inMilliseconds;
    final posMs = controller.position.inMilliseconds;
    final progress = totalMs > 0 ? (posMs / totalMs).clamp(0.0, 1.0) : 0.0;

    return AnimatedOpacity(
      opacity: controller.showControls ? 1.0 : 0.0,
      duration: const Duration(milliseconds: 220),
      child: IgnorePointer(
        ignoring: !controller.showControls,
        child: Container(
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [Color(0xCC000000), Colors.transparent, Color(0xE6000000)],
              stops: [0.0, 0.45, 1.0],
            ),
          ),
          padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 24),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              _buildTopBar(),
              _buildBottomBar(progress),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildTopBar() {
    return Row(
      children: [
        IconButton(
          onPressed: onBack,
          icon: const Icon(Icons.arrow_back_rounded, color: Colors.white),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(title, style: AppTypography.rowTitle, maxLines: 1),
              if (subtitle != null && subtitle!.isNotEmpty)
                Text(subtitle!, style: AppTypography.synopsis, maxLines: 1),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildBottomBar(double progress) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        LinearProgressIndicator(
          value: progress,
          minHeight: 5,
          backgroundColor: Colors.white24,
          color: AppColors.accentBlue,
          borderRadius: BorderRadius.circular(4),
        ),
        const SizedBox(height: 12),
        Row(
          children: [
            IconButton(
              autofocus: true,
              onPressed: controller.togglePlay,
              icon: Icon(
                controller.isPlaying ? Icons.pause_rounded : Icons.play_arrow_rounded,
                color: Colors.white,
                size: 32,
              ),
            ),
            const SizedBox(width: 8),
            Text(
              '${_fmt(controller.position)} / ${_fmt(controller.duration)}',
              style: AppTypography.synopsis,
            ),
          ],
        ),
      ],
    );
  }
}


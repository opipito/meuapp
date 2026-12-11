import 'package:flutter/material.dart';
import '../controllers/player_controller.dart';
import '../theme/app_theme.dart';
import 'player_timeline_row.dart';

class PlayerOsdOverlay extends StatelessWidget {
  final String title;
  final String? subtitle;
  final UnifiedPlayerController controller;
  final VoidCallback onBack;
  final Duration? previewPosition;
  final bool timelineFocused;
  final VoidCallback? onAudio;
  final VoidCallback? onSubtitles;
  const PlayerOsdOverlay({
    super.key,
    required this.title,
    this.subtitle,
    required this.controller,
    required this.onBack,
    this.previewPosition,
    this.timelineFocused = false,
    this.onAudio,
    this.onSubtitles,
  });

  static const double _btnSize = 44;
  static const double _gap = 8;
  Widget _btn({
    required IconData icon,
    required VoidCallback? onPressed,
    bool primary = false,
    bool autofocus = false,
    double iconSize = 24,
  }) {
    final shape = RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(10),
    );
    return SizedBox(
      width: _btnSize,
      height: _btnSize,
      child: ClipRRect(
        borderRadius: BorderRadius.circular(10),
        child: IconButton(
          autofocus: autofocus,
          onPressed: onPressed,
          padding: EdgeInsets.zero,
          style: IconButton.styleFrom(shape: shape),
          icon: Icon(
            icon,
            size: iconSize,
            color: primary ? Colors.white : Colors.white70,
          ),
        ),
      ),
    );
  }
  Widget _buildTitleBlock() {
    final sub = subtitle?.trim() ?? '';
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: AppTypography.rowTitle,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
        if (sub.isNotEmpty)
          Text(
            sub,
            style: AppTypography.synopsis,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
      ],
    );
  }

  Widget _buildCenterControls() {
    final playIcon = controller.isPlaying
        ? Icons.pause_rounded
        : Icons.play_arrow_rounded;
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        _btn(
          icon: Icons.replay_10_rounded,
          onPressed: () =>
              controller.seekRelative(const Duration(seconds: -10)),
        ),
        const SizedBox(width: _gap),
        _btn(
          icon: playIcon,
          onPressed: controller.togglePlay,
          primary: true,
          autofocus: true,
          iconSize: 34,
        ),
        const SizedBox(width: _gap),
        _btn(
          icon: Icons.forward_10_rounded,
          onPressed: () =>
              controller.seekRelative(const Duration(seconds: 10)),
        ),
      ],
    );
  }
  Widget _buildRightActions() {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        _btn(icon: Icons.record_voice_over_rounded, onPressed: onAudio),
        const SizedBox(width: _gap),
        _btn(icon: Icons.subtitles_rounded, onPressed: onSubtitles),
        const SizedBox(width: _gap),
        _btn(icon: Icons.speed_rounded, onPressed: controller.cycleSpeed),
        const SizedBox(width: _gap),
        _btn(icon: Icons.fit_screen_rounded, onPressed: controller.cycleFit),
      ],
    );
  }

  Widget _buildBottomArea() {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        PlayerTimelineRow(
          position: controller.position,
          duration: controller.duration,
          previewPosition: previewPosition,
          focused: timelineFocused,
        ),
        const SizedBox(height: 14),
        FocusTraversalGroup(
          policy: OrderedTraversalPolicy(),
          child: Row(
            children: [
              Expanded(child: _buildTitleBlock()),
              _buildCenterControls(),
              Expanded(
                child: Align(
                  alignment: Alignment.centerRight,
                  child: _buildRightActions(),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
  @override
  Widget build(BuildContext ctx) {
    final visible = controller.showControls;
    return AnimatedOpacity(
      opacity: visible ? 1 : 0,
      duration: const Duration(milliseconds: 220),
      child: IgnorePointer(ignoring: !visible, child: _panel()),
    );
  }
  Widget _panel() {
    const stops = [Color(0x00000000), Color(0xE6000000)];
    final topRow = Align(alignment: Alignment.topLeft, child: _btn(icon: Icons.arrow_back_rounded, onPressed: onBack));
    final body = Column(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [topRow, _buildBottomArea()]);
    return Container(padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 24), decoration: const BoxDecoration(gradient: LinearGradient(begin: Alignment.topCenter, end: Alignment.bottomCenter, colors: stops)), child: body);
  }
}

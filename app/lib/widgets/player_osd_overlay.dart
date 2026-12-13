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
  final bool timelineOnly;
  final FocusNode? playFocusNode;
  final FocusNode? replayFocusNode;
  final VoidCallback? onAudio;
  final VoidCallback? onSubtitles;
  final VoidCallback? onSpeed;
  final VoidCallback? onFit;
  final ValueChanged<Duration>? onSeek;
  final ValueChanged<Duration>? onPreview;

    const PlayerOsdOverlay({
    super.key,
    required this.title,
    this.subtitle,
    required this.controller,
    required this.onBack,
    this.previewPosition,
    this.timelineFocused = false,
    this.timelineOnly = false,
    this.playFocusNode,
    this.replayFocusNode,
    this.onAudio,
    this.onSubtitles,
    this.onSpeed,
    this.onFit,
    this.onSeek,
    this.onPreview,
  });

  static const double _btnSize = 44;
  static const double _gap = 8;
  
    Widget _btn({
    required IconData icon, required VoidCallback? onPressed,
    FocusNode? focusNode, bool primary = false,
    bool autofocus = false, double iconSize = 24, double size = _btnSize,
  }) => SizedBox(
    width: size, height: size,
    child: IconButton(padding: EdgeInsets.zero, focusNode: focusNode, autofocus: autofocus, onPressed: onPressed,
      icon: Icon(icon, size: iconSize, color: primary ? Colors.white : Colors.white70)));
  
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

        Widget _buildCenterControls() => Row(mainAxisSize: MainAxisSize.min, children: [
    _btn(icon: Icons.replay_10_rounded, focusNode: replayFocusNode, onPressed: () => controller.seekRelative(const Duration(seconds: -10))),
    const SizedBox(width: _gap),
    _btn(icon: controller.isPlaying ? Icons.pause_rounded : Icons.play_arrow_rounded, onPressed: controller.togglePlay, focusNode: playFocusNode, primary: true, autofocus: true, iconSize: 34, size: 56),
    const SizedBox(width: _gap),
    _btn(icon: Icons.forward_10_rounded, onPressed: () => controller.seekRelative(const Duration(seconds: 10))),
  ]);

  Widget _buildRightActions() {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        _btn(icon: Icons.volume_up_outlined, onPressed: onAudio),
        const SizedBox(width: _gap),
        _btn(icon: Icons.subtitles_rounded, onPressed: onSubtitles),
        const SizedBox(width: _gap),
        _btn(icon: Icons.speed_rounded, onPressed: onSpeed ?? controller.cycleSpeed),
        const SizedBox(width: _gap),
        _btn(icon: Icons.aspect_ratio_rounded, onPressed: onFit ?? controller.cycleFit),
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
          buffered: controller.buffered,
          previewPosition: previewPosition,
          focused: timelineFocused,
          onSeek: onSeek,
          onPreview: onPreview,
        ),
        if (!timelineOnly) ...[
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
                    child: Transform.translate(
                      offset: const Offset(10, 0),
                      child: _buildRightActions(),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ] else
          const SizedBox(height: 70),
      ],
    );
  }
    @override
  Widget build(BuildContext ctx) {
    if (timelineOnly) return _panel();
    final visible = controller.showControls;
    return AnimatedOpacity(
      opacity: visible ? 1 : 0,
      duration: const Duration(milliseconds: 220),
      child: ExcludeFocus(
        excluding: !visible,
        child: IgnorePointer(ignoring: !visible, child: _panel()),
      ),
    );
  }

  Widget _panel() {
    const stops = [Color(0x00000000), Color(0xE6000000)];
    final topRow = timelineOnly
        ? const SizedBox.shrink()
        : Align(alignment: Alignment.topLeft, child: _btn(icon: Icons.arrow_back_rounded, onPressed: onBack));
    final body = Column(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        topRow,
        Expanded(
          child: GestureDetector(
            behavior: HitTestBehavior.translucent,
            onTap: controller.togglePlay,
          ),
        ),
        _buildBottomArea(),
      ],
    );
    return Container(padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 24), decoration: const BoxDecoration(gradient: LinearGradient(begin: Alignment.topCenter, end: Alignment.bottomCenter, colors: stops)), child: body);
  }
}

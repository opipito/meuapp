import 'package:flutter/material.dart';
import '../theme/app_theme.dart';
import '../utils/player_time_format.dart';

class PlayerTimelineRow extends StatelessWidget {
  final Duration position;
  final Duration duration;
  final Duration? previewPosition;
  final bool focused;

  const PlayerTimelineRow({
    super.key,
    required this.position,
    required this.duration,
    this.previewPosition,
    required this.focused,
  });

  double _ratio(Duration value) {
    final total = duration.inMilliseconds;
    if (total <= 0) return 0;
    return (value.inMilliseconds / total).clamp(0.0, 1.0);
  }
  @override
  Widget build(BuildContext context) {
    final active = previewPosition ?? position;
    final remaining = duration - active;
    final fill = _ratio(active);
    final accent = Theme.of(context).colorScheme.primary;
    return Row(
      children: [
        Text(formatSmartDuration(active)),
        const SizedBox(width: 12),
        Expanded(
          child: SizedBox(
            height: focused ? 6 : 4,
            child: ClipRRect(
              borderRadius: BorderRadius.circular(99),
              child: LinearProgressIndicator(
                value: fill,
                backgroundColor: Colors.white24,
                valueColor: AlwaysStoppedAnimation(accent),
              ),
            ),
          ),
        ),
        const SizedBox(width: 12),
        Text(formatSmartDuration(remaining)),
      ],
    );
  }
}

import 'package:flutter/material.dart';
import '../theme/app_theme.dart';
import '../utils/player_time_format.dart';

class PlayerTimelineRow extends StatelessWidget {
  final Duration position;
  final Duration duration;
  final Duration buffered;
  final Duration? previewPosition;
  final bool focused;
  final ValueChanged<Duration>? onSeek;
  final ValueChanged<Duration>? onPreview;

  const PlayerTimelineRow({
    super.key,
    required this.position,
    required this.duration,
    this.buffered = Duration.zero,
    this.previewPosition,
    required this.focused,
    this.onSeek,
    this.onPreview,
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
    final buf = _ratio(buffered);
    final accent = Theme.of(context).colorScheme.primary;
    final barH = focused ? 6.0 : 4.0;
    final dotSize = focused ? 12.0 : 10.0;
    return Row(
      children: [
        Text(formatSmartDuration(active)),
        const SizedBox(width: 12),
        Expanded(
          child: SizedBox(
            height: dotSize,
            child: LayoutBuilder(
              builder: (context, constraints) {
                final w = constraints.maxWidth;
                final dotLeft = (w * fill - dotSize / 2).clamp(0.0, (w - dotSize).clamp(0.0, w));
                Duration posAt(double dx) {
                  final r = w > 0 ? (dx / w).clamp(0.0, 1.0) : 0.0;
                  return Duration(milliseconds: (duration.inMilliseconds * r).round());
                }
                return GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  onTapDown: onSeek == null ? null : (d) => onSeek!(posAt(d.localPosition.dx)),
                  onHorizontalDragUpdate: onPreview == null ? null : (d) => onPreview!(posAt(d.localPosition.dx)),
                  child: Stack(
                  alignment: Alignment.centerLeft,
                  clipBehavior: Clip.none,
                  children: [
                    Container(
                      height: barH,
                      decoration: BoxDecoration(
                        color: Colors.white24,
                        borderRadius: BorderRadius.circular(99),
                      ),
                    ),
                    if (buf > 0)
                      Container(
                        width: w * buf,
                        height: barH,
                        decoration: BoxDecoration(
                          color: accent.withValues(alpha: 0.45),
                          borderRadius: BorderRadius.circular(99),
                        ),
                      ),
                    if (fill > 0)
                      Container(
                        width: w * fill,
                        height: barH,
                        decoration: BoxDecoration(
                          color: accent,
                          borderRadius: BorderRadius.circular(99),
                        ),
                      ),
                    Positioned(
                      left: dotLeft,
                      child: Container(
                        width: dotSize,
                        height: dotSize,
                        decoration: BoxDecoration(
                          color: accent,
                          shape: BoxShape.circle,
                        ),
                      ),
                    ),
                  ],
                ),
                );
              },
            ),
          ),
        ),
        const SizedBox(width: 12),
        Text(formatSmartDuration(remaining)),
      ],
    );
  }
}

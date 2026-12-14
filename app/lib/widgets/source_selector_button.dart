import 'package:flutter/material.dart' hide BadgeTheme;
import 'package:flutter/services.dart';
import '../theme/app_theme.dart';
import 'lang_flag_icon.dart';
import 'resolution_badge.dart';

class SourceSelectorButton extends StatefulWidget {
  final String title;
  final List<Map<String, dynamic>> streams;
  final int selectedIndex;
  final bool loading;
  final ValueChanged<int> onSelect;

  const SourceSelectorButton({
    super.key,
    this.title = '',
    required this.streams,
    required this.selectedIndex,
    required this.loading,
    required this.onSelect,
  });

  @override
  State<SourceSelectorButton> createState() => _SourceSelectorButtonState();
}

class _SourceSelectorButtonState extends State<SourceSelectorButton> {
  bool _focused = false;

  ResolutionBadge _badgeFor(String res) {
    switch (res) {
      case '2160p':
        return const ResolutionBadge(topText: '4K', bottomText: 'ULTRA HD', theme: BadgeTheme.holographic, width: 54);
      case '1440p':
        return const ResolutionBadge(topText: '2K', bottomText: 'QUAD HD', theme: BadgeTheme.gold, width: 54);
      case '1080p':
        return const ResolutionBadge(topText: '1080p', bottomText: 'FULL HD', theme: BadgeTheme.silver, width: 54);
      case '720p':
        return const ResolutionBadge(topText: '720p', bottomText: 'HD', theme: BadgeTheme.bronze, width: 54);
      default:
        return const ResolutionBadge(topText: 'SD', bottomText: 'VIDEO', theme: BadgeTheme.bronze, width: 54);
    }
  }
  Widget _langRow(String label, List<dynamic> codes) {
    final list = codes.map((e) => e.toString()).where((e) => e.isNotEmpty).toList();
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(label, style: const TextStyle(color: Colors.white70, fontSize: 11, fontWeight: FontWeight.w600)),
        const SizedBox(width: 5),
        if (list.isEmpty)
          const Text('—', style: TextStyle(color: Colors.white38, fontSize: 11))
        else
          ...list.map((c) => Padding(
                padding: const EdgeInsets.only(right: 4),
                child: ['pt', 'it', 'es', 'en', 'fr'].contains(c)
                    ? LangFlagIcon(code: c, width: 16)
                    : Text(c.toUpperCase(), style: const TextStyle(color: Colors.white, fontSize: 10, fontWeight: FontWeight.bold)),
              )),
      ],
    );
  }

  Future<void> _openPicker() async {
    if (widget.streams.isEmpty) return;
    final chosen = await showDialog<int>(
      context: context,
      builder: (ctx) => _SourceListDialog(
        title: widget.title,
        streams: widget.streams,
        selectedIndex: widget.selectedIndex,
        badgeBuilder: _badgeFor,
        langRowBuilder: _langRow,
      ),
    );
    if (chosen != null) widget.onSelect(chosen);
  }
  @override
  Widget build(BuildContext context) {
    final hasItems = widget.streams.isNotEmpty;
    final current = hasItems ? widget.streams[widget.selectedIndex.clamp(0, widget.streams.length - 1)] : null;
    final res = current?['resolution']?.toString() ?? 'unknown';
    final audios = (current?['audioLangs'] as List?) ?? const [];
    final subs = (current?['subtitleLangs'] as List?) ?? const [];

    return Focus(
      onFocusChange: (f) => setState(() => _focused = f),
      onKeyEvent: (_, ev) {
        if (ev is KeyDownEvent && (ev.logicalKey == LogicalKeyboardKey.enter || ev.logicalKey == LogicalKeyboardKey.select)) {
          _openPicker();
          return KeyEventResult.handled;
        }
        return KeyEventResult.ignored;
      },
      child: GestureDetector(
        onTap: _openPicker,
        child: Container(
          height: 54,
          padding: const EdgeInsets.symmetric(horizontal: 18),
          decoration: BoxDecoration(
            color: _focused ? Colors.white.withValues(alpha: 0.16) : Colors.white.withValues(alpha: 0.08),
            borderRadius: BorderRadius.circular(99),
            border: Border.all(
              color: _focused ? Theme.of(context).colorScheme.primary : Colors.transparent,
              width: 2,
            ),
          ),
          child: widget.loading && !hasItems
              ? const Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    SizedBox(width: 16, height: 16, child: CircularProgressIndicator(strokeWidth: 2)),
                    SizedBox(width: 10),
                    Text('Buscando fontes...', style: TextStyle(color: Colors.white70, fontSize: 13)),
                  ],
                )
              : !hasItems
                  ? const Row(mainAxisSize: MainAxisSize.min, children: [Text('Sem fontes', style: TextStyle(color: Colors.white54, fontSize: 13))])
                  : Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        _badgeFor(res),
                        const SizedBox(width: 10),
                        Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            _langRow('Idiomas:', audios),
                            const SizedBox(height: 3),
                            _langRow('Legendas:', subs),
                          ],
                        ),
                        const SizedBox(width: 8),
                        const Icon(Icons.keyboard_arrow_down_rounded, color: Colors.white70, size: 20),
                      ],
                    ),
        ),
      ),
    );
  }
}
class _SourceListDialog extends StatelessWidget {
  final String title;
  final List<Map<String, dynamic>> streams;
  final int selectedIndex;
  final ResolutionBadge Function(String) badgeBuilder;
  final Widget Function(String, List<dynamic>) langRowBuilder;

  const _SourceListDialog({
    required this.title,
    required this.streams,
    required this.selectedIndex,
    required this.badgeBuilder,
    required this.langRowBuilder,
  });

  @override
  Widget build(BuildContext context) {
    return Dialog(
      backgroundColor: const Color(0xFF14161D),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 640, maxHeight: 460),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text('Escolher Fonte', style: TextStyle(color: Colors.white, fontSize: 17, fontWeight: FontWeight.bold)),
              const SizedBox(height: 12),
              Expanded(
                child: ListView.separated(
                  itemCount: streams.length,
                  separatorBuilder: (_, __) => const SizedBox(height: 8),
                  itemBuilder: (ctx, i) {
                    final s = streams[i];
                    final active = i == selectedIndex;
                    final cached = s['cached'] == true || s['isDirectHttp'] == true || s['isOfficial'] == true;
                    final qual = (s['quality'] ?? '').toString();
                    final size = (s['sizeLabel'] ?? '').toString();
                    final addon = (s['addonName'] ?? s['source'] ?? '').toString();
                    final tags = [...(s['visualTags'] ?? []), ...(s['audioTags'] ?? [])].join(' • ');
                    final fileName = (s['title'] ?? s['name'] ?? 'Fonte').toString();
                    final line1 = qual.isNotEmpty ? '$qual • $fileName' : fileName;
                    final infoLeft = [
                      if (size.isNotEmpty) size,
                      if (addon.isNotEmpty) addon,
                      if (tags.isNotEmpty) tags,
                    ].join(' • ');
                    bool focused = false;
                    return StatefulBuilder(
                      builder: (_, setTile) => InkWell(
                        autofocus: active,
                        borderRadius: BorderRadius.circular(10),
                        onFocusChange: (v) => setTile(() => focused = v),
                        onTap: () => Navigator.of(ctx).pop(i),
                        child: Container(
                          padding: const EdgeInsets.all(10),
                          decoration: BoxDecoration(
                            color: focused
                                ? Colors.white.withValues(alpha: 0.14)
                                : (active ? Theme.of(context).colorScheme.primary.withValues(alpha: 0.16) : Colors.white.withValues(alpha: 0.05)),
                            borderRadius: BorderRadius.circular(10),
                            border: Border.all(
                              color: focused
                                  ? Colors.white
                                  : (active ? Theme.of(context).colorScheme.primary : Colors.white12),
                              width: 2,
                            ),
                          ),
                        child: Row(
                          children: [
                            badgeBuilder((s['resolution'] ?? 'unknown').toString()),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    line1,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: const TextStyle(color: Colors.white, fontSize: 13, fontWeight: FontWeight.w600),
                                  ),
                                  const SizedBox(height: 4),
                                  Wrap(
                                    spacing: 10,
                                    runSpacing: 4,
                                    children: [
                                      langRowBuilder('Idiomas:', (s['audioLangs'] as List?) ?? const []),
                                      langRowBuilder('Legendas:', (s['subtitleLangs'] as List?) ?? const []),
                                    ],
                                  ),
                                  const SizedBox(height: 4),
                                  Row(
                                    children: [
                                      Expanded(
                                        child: Text(
                                          infoLeft,
                                          style: const TextStyle(color: Colors.white60, fontSize: 11),
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                        ),
                                      ),
                                      const SizedBox(width: 8),
                                      Icon(
                                        Icons.check_rounded,
                                        size: 14,
                                        color: cached ? Colors.greenAccent : Colors.white60,
                                      ),
                                      const SizedBox(width: 4),
                                      Text(
                                        'PRONTO',
                                        style: TextStyle(
                                          color: cached ? Colors.greenAccent : Colors.white60,
                                          fontSize: 11,
                                          fontWeight: FontWeight.w600,
                                        ),
                                      ),
                                    ],
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    );
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

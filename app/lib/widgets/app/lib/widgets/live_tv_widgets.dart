import 'package:flutter/material.dart';
import '../theme/app_theme.dart';

String epgTitle(Map<String, dynamic> ch) {
  final epg = ch['epg'];
  if (epg is Map) {
    final now = epg['now'] ?? epg['current'];
    if (now is Map && (now['title'] ?? '').toString().isNotEmpty) {
      return now['title'].toString();
    }
    if ((epg['title'] ?? '').toString().isNotEmpty) return epg['title'].toString();
  }
  return 'Transmissão Ao Vivo';
}

String epgTime(Map<String, dynamic> ch) {
  final epg = ch['epg'];
  if (epg is Map) {
    final now = epg['now'] ?? epg['current'];
    if (now is Map) {
      final s = (now['start'] ?? '').toString();
      final e = (now['stop'] ?? now['end'] ?? '').toString();
      if (s.isNotEmpty && e.isNotEmpty) return '$s - $e';
    }
  }
  return 'AO VIVO';
}
class LiveTvCatalogRow extends StatelessWidget {
  final List<Map<String, dynamic>> catalogs;
  final String selectedId;
  final ValueChanged<String> onSelect;
  const LiveTvCatalogRow({super.key, required this.catalogs, required this.selectedId, required this.onSelect});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: AppScale.dp(context, 42),
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        padding: EdgeInsets.symmetric(horizontal: AppScale.dp(context, 20)),
        itemCount: catalogs.length,
        separatorBuilder: (_, _) => SizedBox(width: AppScale.dp(context, 8)),
        itemBuilder: (_, i) {
          final id = (catalogs[i]['id'] ?? '').toString();
          final active = id == selectedId;
          return ChoiceChip(
            label: Text((catalogs[i]['name'] ?? '').toString()),
            selected: active,
            onSelected: (_) => onSelect(id),
            selectedColor: AppColors.liveBlue,
            backgroundColor: AppColors.backgroundCard,
            labelStyle: TextStyle(color: AppColors.textPrimary, fontSize: AppScale.dp(context, 12)),
          );
        },
      ),
    );
  }
}
class LiveTvHeader extends StatelessWidget {
  final Map<String, dynamic> channel;
  final VoidCallback onPlay;
  const LiveTvHeader({super.key, required this.channel, required this.onPlay});

  @override
  Widget build(BuildContext context) {
    final logo = (channel['logo'] ?? channel['poster'] ?? '').toString();
    return Container(
      padding: EdgeInsets.all(AppScale.dp(context, 16)),
      color: AppColors.backgroundElevated,
      child: Row(
        children: [
          if (logo.isNotEmpty)
            Image.network(logo, width: AppScale.dp(context, 72), height: AppScale.dp(context, 72), errorBuilder: (_, _, _) => const Icon(Icons.tv)),
          SizedBox(width: AppScale.dp(context, 16)),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text((channel['name'] ?? '').toString(), style: AppTypography.cardTitle),
                Text('${epgTitle(channel)} • ${epgTime(channel)}', style: AppTypography.metadata),
              ],
            ),
          ),
          ElevatedButton.icon(onPressed: onPlay, icon: const Icon(Icons.play_arrow), label: const Text('Assistir')),
        ],
      ),
    );
  }
}
class LiveTvChannelTile extends StatelessWidget {
  final Map<String, dynamic> channel;
  final bool selected;
  final FocusNode focusNode;
  final VoidCallback onSelect;
  final VoidCallback onPlay;
  const LiveTvChannelTile({super.key, required this.channel, required this.selected, required this.focusNode, required this.onSelect, required this.onPlay});

  @override
  Widget build(BuildContext context) {
    return InkWell(
      focusNode: focusNode,
      onFocusChange: (f) { if (f) onSelect(); },
      onTap: () { onSelect(); onPlay(); },
      child: Container(
        padding: EdgeInsets.all(AppScale.dp(context, 12)),
        decoration: BoxDecoration(color: selected ? AppColors.liveBlue : AppColors.backgroundCard, borderRadius: BorderRadius.circular(8)),
        child: Text('${channel['name'] ?? ''}  •  ${epgTitle(channel)}', style: AppTypography.cardTitle, maxLines: 1, overflow: TextOverflow.ellipsis),
      ),
    );
  }
}

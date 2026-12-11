import 'package:flutter/material.dart';
import '../theme/app_theme.dart';

class TrackOption {
  final String id;
  final String label;
  final VoidCallback onSelect;

  const TrackOption({
    required this.id,
    required this.label,
    required this.onSelect,
  });
}

class PlayerTrackDialog extends StatelessWidget {
  final String title;
  final String selectedId;
  final List<TrackOption> options;

  const PlayerTrackDialog({
    super.key,
    required this.title,
    required this.selectedId,
    required this.options,
  });
  Widget _buildRow(BuildContext context, TrackOption opt, int index) {
    final active = opt.id == selectedId;
    final radius = BorderRadius.circular(10);
    return ClipRRect(
      borderRadius: radius,
      child: ListTile(
        autofocus: active || index == 0,
        shape: RoundedRectangleBorder(borderRadius: radius),
        title: Text(opt.label, style: AppTypography.rowTitle),
        trailing: active ? const Icon(Icons.check_rounded) : null,
        onTap: () {
          opt.onSelect();
          Navigator.of(context).pop();
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final body = options.isEmpty
        ? const Center(child: Text('Nenhuma faixa disponível.'))
        : ListView.builder(
            itemCount: options.length,
            itemBuilder: (ctx, i) => _buildRow(ctx, options[i], i),
          );
    return AlertDialog(
      backgroundColor: AppColors.backgroundElevated,
      title: Text(title, style: AppTypography.rowTitle),
      content: SizedBox(width: 360, height: 240, child: body),
    );
  }
}

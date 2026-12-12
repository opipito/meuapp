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
    return _TrackRow(
      label: opt.label,
      active: active,
      autofocus: active || index == 0,
      onTap: () {
        opt.onSelect();
        Navigator.of(context).pop();
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final body = options.isEmpty
        ? Center(child: Text('Nenhuma faixa disponível.', style: AppTypography.synopsis.copyWith(fontSize: 12)))
        : ListView.builder(
            padding: EdgeInsets.zero,
            itemCount: options.length,
            itemBuilder: (ctx, i) => _buildRow(ctx, options[i], i),
          );
    return Dialog(
      backgroundColor: Colors.transparent,
      insetPadding: EdgeInsets.zero,
      child: Stack(
        children: [
          Positioned.fill(
            child: GestureDetector(onTap: () => Navigator.of(context).pop()),
          ),
          Positioned(
            right: 32,
            bottom: 134,
            child: Container(
              width: 180,
              height: 135,
              padding: const EdgeInsets.fromLTRB(12, 10, 12, 8),
              decoration: BoxDecoration(
                color: AppColors.backgroundElevated,
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: Colors.white12),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: AppTypography.rowTitle.copyWith(
                      fontSize: 13,
                      decoration: TextDecoration.underline,
                      decorationColor: Colors.white,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Expanded(child: body),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _TrackRow extends StatefulWidget {
  final String label;
  final bool active;
  final bool autofocus;
  final VoidCallback onTap;

  const _TrackRow({
    required this.label,
    required this.active,
    required this.autofocus,
    required this.onTap,
  });

  @override
  State<_TrackRow> createState() => _TrackRowState();
}

class _TrackRowState extends State<_TrackRow> {
  bool _focused = false;

  @override
  Widget build(BuildContext context) {
    final radius = BorderRadius.circular(8);
    return InkWell(
      autofocus: widget.autofocus,
      borderRadius: radius,
      onFocusChange: (v) => setState(() => _focused = v),
      onTap: widget.onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 6),
        decoration: BoxDecoration(
          color: _focused ? Colors.white.withValues(alpha: 0.16) : Colors.transparent,
          borderRadius: radius,
          border: Border.all(
            color: _focused ? Colors.white54 : Colors.transparent,
            width: 1,
          ),
        ),
        child: Row(
          children: [
            SizedBox(
              width: 20,
              child: widget.active
                  ? const Icon(Icons.check_rounded, size: 15, color: Colors.white)
                  : null,
            ),
            Expanded(
              child: Text(
                widget.label,
                style: AppTypography.synopsis.copyWith(color: Colors.white, fontSize: 13),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

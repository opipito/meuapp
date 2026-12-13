import 'package:flutter/material.dart';
import '../screens/player_screen.dart';
import '../services/api_service.dart';
import '../theme/app_theme.dart';

class StreamPickerDialog extends StatefulWidget {
  final String title;
  final String? subtitle;
  final String? backdropUrl;
  final String? logoUrl;
  final String type;
  final String streamId;

  const StreamPickerDialog({
    super.key,
    required this.title,
    this.subtitle,
    this.backdropUrl,
    this.logoUrl,
    required this.type,
    required this.streamId,
  });

  @override
  State<StreamPickerDialog> createState() => _StreamPickerDialogState();
}
class _StreamPickerDialogState extends State<StreamPickerDialog> {
  bool _loading = true;
  List<Map<String, dynamic>> _streams = [];

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final res = await ApiService.getStreams(widget.type, widget.streamId);
    if (!mounted) return;
    final valid = res
        .where((s) => (s['url']?.toString().trim() ?? '').isNotEmpty)
        .toList();
    setState(() {
      _streams = valid;
      _loading = false;
    });
  }
    void _openPlayer(Map<String, dynamic> stream) {
    Navigator.of(context).pop();
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => PlayerScreen(
          title: widget.title,
          subtitle: widget.subtitle,
          backdropUrl: widget.backdropUrl,
          logoUrl: widget.logoUrl,
          streamUrl: stream['url'].toString(),
        ),
      ),
    );
  }

  Widget _buildEmptyState() {
    final shape = RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(10),
    );
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Text('Nenhuma fonte encontrada.'),
          const SizedBox(height: 12),
          OutlinedButton(
            autofocus: true,
            style: OutlinedButton.styleFrom(shape: shape),
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Fechar'),
          ),
        ],
      ),
    );
  }
    Widget _renderChoice(Map<String, dynamic> row, bool first) {
    final radius = BorderRadius.circular(10);
    return ClipRRect(
      borderRadius: radius,
      child: ListTile(
        autofocus: first,
        shape: RoundedRectangleBorder(borderRadius: radius),
        title: Text(row['name']?.toString() ?? ''),
        subtitle: Text(row['title']?.toString() ?? ''),
        onTap: () => _openPlayer(row),
      ),
    );
  }
   Widget _buildList() {
    return ListView.builder(
      itemCount: _streams.length,
      itemBuilder: (ctx, i) =>
          _renderChoice(_streams[i], i == 0),
    );
  }

  @override
  Widget build(BuildContext context) {
    final body = _loading
        ? const Center(
            child: CircularProgressIndicator(),
          )
        : (_streams.isEmpty
            ? _buildEmptyState()
            : _buildList());
    return AlertDialog(
      backgroundColor: AppColors.backgroundElevated,
      title: const Text(
        'Selecionar Fonte',
        style: AppTypography.rowTitle,
      ),
      content: SizedBox(
        width: 420,
        height: 260,
        child: body,
      ),
    );
  }
}

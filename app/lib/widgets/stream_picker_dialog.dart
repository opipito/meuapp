import 'package:flutter/material.dart';
import '../screens/player_screen.dart';
import '../services/api_service.dart';
import '../theme/app_theme.dart';

class StreamPickerDialog extends StatefulWidget {
  final String title;
  final String? subtitle;
  final String type;
  final String streamId;

  const StreamPickerDialog({
    super.key,
    required this.title,
    this.subtitle,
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
    setState(() {
      _streams = [
        ...res,
        {
          'name': 'Teste HLS • 1080p',
          'title': 'Big Buck Bunny (Stream de Teste do Player)',
          'url': 'https://mux.dev' '/x36xhzz/x36xhzz.m3u8',

        },
      ];
      _loading = false;
    });
  }

  void _openPlayer(Map<String, dynamic> stream) {
    Navigator.of(context).pop();
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => PlayerScreen(
          title: widget.title,
          subtitle: widget.subtitle ?? stream['name']?.toString(),
          streamUrl: stream['url'].toString(),
        ),
      ),
    );
  }
  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      backgroundColor: AppColors.backgroundElevated,
      title: const Text('Selecionar Fonte', style: AppTypography.rowTitle),
      content: SizedBox(
        width: 420,
        height: 260,
        child: _loading
            ? const Center(child: CircularProgressIndicator())
            : ListView.builder(
                itemCount: _streams.length,
                itemBuilder: (ctx, i) {
                  final s = _streams[i];
                  return ListTile(
                    autofocus: i == 0,
                    title: Text(s['name']?.toString() ?? ''),
                    subtitle: Text(s['title']?.toString() ?? ''),
                    onTap: () => _openPlayer(s),
                  );
                },
              ),
      ),
    );
  }
}

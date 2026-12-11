// Parte 1/3 - app/lib/screens/settings_screen.dart
import 'package:flutter/material.dart';
import '../services/api_service.dart';
import '../services/app_prefs.dart';
import '../theme/app_theme.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  Future<void> _editarAioStreams() async {
    final ctrl = TextEditingController(text: AppPrefs.aioStreamsUrl);
    final salvou = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: AppColors.backgroundElevated,
        title: const Text('Addon AIOStreams / TorBox'),
        content: SizedBox(
          width: 460,
          child: TextField(
            controller: ctrl,
            autofocus: true,
            decoration: const InputDecoration(
              labelText: 'URL do Manifesto (manifest.json)',
              hintText: 'https://.../manifest.json',
            ),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Cancelar'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Salvar'),
          ),
        ],
      ),
    );
// Parte 2/3 - app/lib/screens/settings_screen.dart
    if (salvou == true) {
      await AppPrefs.saveAioUrl(ctrl.text);
      ApiService.warmUpAddon();
      if (mounted) setState(() {});
    }
    ctrl.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final temAio = AppPrefs.aioStreamsUrl.isNotEmpty;
    return Scaffold(
      appBar: AppBar(
        backgroundColor: AppColors.background,
        title: const Text('Configurações'),
      ),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          _SettingsTile(
            icon: Icons.extension_rounded,
            title: 'Addon de Streams (AIOStreams / TorBox)',
            subtitle: temAio
                ? 'Configurado • Toque para alterar ou remover'
                : 'Não configurado • Usando .env do backend (se houver)',
            onTap: _editarAioStreams,
          ),
          const _SettingsTile(
            icon: Icons.dns_rounded,
            title: 'Servidor Backend',
            subtitle: 'http://localhost:3000 (local) • Vercel (nuvem)',
          ),

          const _SettingsTile(
            icon: Icons.cloud_sync_rounded,
            title: 'Sincronização',
            subtitle: 'Perfis e favoritos',
          ),
          const _SettingsTile(
            icon: Icons.play_circle_outline_rounded,
            title: 'Player',
            subtitle: 'Windows e Android',
          ),
        ],
      ),
    );
  }
}
class _SettingsTile extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback? onTap;

  const _SettingsTile({
    required this.icon,
    required this.title,
    required this.subtitle,
    this.onTap,
  });
  @override
  Widget build(BuildContext context) {
    return Card(
      color: AppColors.surface,
      margin: const EdgeInsets.only(bottom: 12),
      child: ListTile(
        onTap: onTap,
        leading: Icon(icon, color: AppColors.textPrimary),
        title: Text(title, style: AppTypography.cardTitle),
        subtitle: Text(subtitle, style: AppTypography.metadata),
      ),
    );
  }
}


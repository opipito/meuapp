import 'package:flutter/material.dart';
import '../theme/app_theme.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: AppColors.background,
        title: const Text('Configurações'),
      ),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: const [
          _SettingsTile(
            icon: Icons.dns_rounded,
            title: 'Servidor Backend',
            subtitle: 'http://localhost:3000 (local) • Vercel (nuvem)',
          ),
          _SettingsTile(
            icon: Icons.cloud_sync_rounded,
            title: 'Sincronização na Nuvem',
            subtitle: 'Perfis, Continue Assistindo, favoritos e bloqueios',
          ),
          _SettingsTile(
            icon: Icons.extension_rounded,
            title: 'Integrações',
            subtitle: 'TMDB, TorBox, Pluto TV, Plex e YouTube',
          ),
          _SettingsTile(
            icon: Icons.shield_rounded,
            title: 'Filtros de Conteúdo',
            subtitle: 'Bloqueio rígido ativo em catálogos, busca, pessoas e recomendações',
          ),
          _SettingsTile(
            icon: Icons.play_circle_outline_rounded,
            title: 'Reprodutor de Vídeo',
            subtitle: 'Windows: libmpv • Android / TV: ExoPlayer (Media3)',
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

  const _SettingsTile({
    required this.icon,
    required this.title,
    required this.subtitle,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      color: AppColors.surface,
      margin: const EdgeInsets.only(bottom: 12),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: const BorderSide(color: AppColors.border),
      ),
      child: ListTile(
        leading: Icon(icon, color: AppColors.textPrimary),
        title: Text(title, style: AppTypography.cardTitle),
        subtitle: Text(subtitle, style: AppTypography.metadata),
        trailing: const Icon(
          Icons.chevron_right_rounded,
          color: AppColors.textSecondary,
        ),
      ),
    );
  }
}

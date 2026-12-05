import 'package:flutter/material.dart';
import '../theme/app_theme.dart';
import 'settings_screen.dart';

class ProfilesScreen extends StatefulWidget {
  final String currentProfile;
  final ValueChanged<String> onSelectProfile;

  const ProfilesScreen({
    super.key,
    required this.currentProfile,
    required this.onSelectProfile,
  });

  @override
  State<ProfilesScreen> createState() => _ProfilesScreenState();
}

class _ProfilesScreenState extends State<ProfilesScreen> {
  bool _managing = false;
  final List<String> _profiles = ['Principal'];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: RadialGradient(
            center: Alignment(0, -0.35),
            radius: 1.1,
            colors: [AppColors.backgroundElevated, AppColors.background],
          ),
        ),
        child: SafeArea(
          child: Stack(
            children: [
              Positioned(
                top: 16,
                left: 16,
                child: IconButton(
                  icon: const Icon(
                    Icons.arrow_back_rounded,
                    color: AppColors.textPrimary,
                  ),
                  onPressed: () => Navigator.of(context).pop(),
                ),
              ),
              Center(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Text(
                      'MeuApp',
                      style: AppTypography.heroTitle,
                    ),
                    const SizedBox(height: 14),
                    const Text(
                      'Quem está assistindo?',
                      style: AppTypography.rowTitle,
                    ),
                    const SizedBox(height: 28),
                    Wrap(
                      spacing: 24,
                      runSpacing: 16,
                      alignment: WrapAlignment.center,
                      children: [
                        ..._profiles.map((name) {
                          return InkWell(
                            onTap: () {
                              if (!_managing) {
                                widget.onSelectProfile(name);
                                Navigator.of(context).pop();
                              }
                            },
                            borderRadius: BorderRadius.circular(16),
                            child: Column(
                              children: [
                                Stack(
                                  children: [
                                    Container(
                                      padding: const EdgeInsets.all(3),
                                      decoration: BoxDecoration(
                                        shape: BoxShape.circle,
                                        border: Border.all(
                                          color: name == widget.currentProfile
                                              ? AppColors.focusBorder
                                              : AppColors.border,
                                          width: AppSizes.focusBorderWidth,
                                        ),
                                      ),
                                      child: CircleAvatar(
                                        radius: 40,
                                        backgroundColor: AppColors.surfaceVariant,
                                        child: Text(
                                          name[0].toUpperCase(),
                                          style: const TextStyle(
                                            fontSize: 30,
                                            fontWeight: FontWeight.w600,
                                            color: AppColors.textPrimary,
                                          ),
                                        ),
                                      ),
                                    ),
                                    if (_managing)
                                      const Positioned(
                                        right: 0,
                                        bottom: 0,
                                        child: CircleAvatar(
                                          radius: 13,
                                          backgroundColor: AppColors.secondary,
                                          child: Icon(
                                            Icons.edit_rounded,
                                            size: 15,
                                            color: AppColors.onSecondary,
                                          ),
                                        ),
                                      ),
                                  ],
                                ),
                                const SizedBox(height: 10),
                                Text(name, style: AppTypography.cardTitle),
                              ],
                            ),
                          );
                        }),
                        if (_managing)
                          InkWell(
                            onTap: () {
                              setState(() {
                                _profiles.add('Perfil ${_profiles.length + 1}');
                              });
                            },
                            borderRadius: BorderRadius.circular(16),
                            child: Column(
                              children: [
                                Container(
                                  width: 86,
                                  height: 86,
                                  decoration: BoxDecoration(
                                    shape: BoxShape.circle,
                                    color: AppColors.surface,
                                    border: Border.all(color: AppColors.border),
                                  ),
                                  child: const Icon(
                                    Icons.add_rounded,
                                    size: 32,
                                    color: AppColors.textSecondary,
                                  ),
                                ),
                                const SizedBox(height: 10),
                                Text(
                                  'Adicionar perfil',
                                  style: AppTypography.cardTitle.copyWith(
                                    color: AppColors.textSecondary,
                                  ),
                                ),
                              ],
                            ),
                          ),
                      ],
                    ),
                    const SizedBox(height: 30),
                    OutlinedButton(
                      onPressed: () => setState(() => _managing = !_managing),
                      style: OutlinedButton.styleFrom(
                        foregroundColor: AppColors.textPrimary,
                        side: const BorderSide(color: AppColors.border),
                        padding: const EdgeInsets.symmetric(
                          horizontal: 26,
                          vertical: 12,
                        ),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(24),
                        ),
                      ),
                      child: Text(_managing ? 'Concluído' : 'Gerenciar perfis'),
                    ),
                    const SizedBox(height: 12),
                    OutlinedButton.icon(
                      onPressed: () {
                        Navigator.of(context).push(
                          MaterialPageRoute(
                            builder: (_) => const SettingsScreen(),
                          ),
                        );
                      },
                      icon: const Icon(Icons.settings_rounded, size: 18),
                      label: const Text('Configurações'),
                      style: OutlinedButton.styleFrom(
                        foregroundColor: AppColors.textPrimary,
                        side: const BorderSide(color: AppColors.border),
                        padding: const EdgeInsets.symmetric(
                          horizontal: 26,
                          vertical: 12,
                        ),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(24),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

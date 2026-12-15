import 'package:flutter/material.dart';
import '../theme/app_theme.dart';

class _DemoChannel {
  final String name;
  final String program;
  final String time;
  final String description;

  const _DemoChannel(this.name, this.program, this.time, this.description);
}

const List<_DemoChannel> _demoChannels = [
  _DemoChannel('TV Cultura', 'Jornal da Cultura', '10:00 - 11:00', 'Notícias, análises e debates ao vivo.'),
  _DemoChannel('SBT', 'Programa Ao Vivo', '10:00 - 12:00', 'Transmissão ao vivo da programação SBT.'),
  _DemoChannel('Cine Sucessos', 'Filme em Exibição', '09:30 - 11:30', 'Grandes sucessos do cinema na Pluto TV.'),
  _DemoChannel('MasterChef', 'MasterChef Brasil', '10:00 - 11:30', 'Desafios gastronômicos na cozinha.'),
  _DemoChannel('Turma da Mônica', 'Aventuras no Limoeiro', '10:00 - 10:30', 'Animação clássica para toda a família.'),
  _DemoChannel('YouTube 24h', 'Live 24h Selecionada', 'AO VIVO', 'Canal ao vivo do YouTube escolhido por você.'),
];

class LiveTvScreen extends StatefulWidget {
  final FocusNode? contentFocusNode;
  const LiveTvScreen({super.key, this.contentFocusNode});

  @override
  State<LiveTvScreen> createState() => _LiveTvScreenState();
}

class _LiveTvScreenState extends State<LiveTvScreen> {
  int _selectedChannel = 0;
  late final List<FocusNode> _channelNodes = List.generate(_demoChannels.length, (_) => FocusNode());

  @override
void initState() {
  super.initState();
  widget.contentFocusNode?.addListener(_onParentFocus);
  _focusCurrentChannel();
}

@override
void dispose() {
  widget.contentFocusNode?.removeListener(_onParentFocus);
  for (final n in _channelNodes) {
    n.dispose();
  }
  super.dispose();
}

void _onParentFocus() {
  if (widget.contentFocusNode?.hasPrimaryFocus == true) {
    _focusCurrentChannel();
  }
}

void _focusCurrentChannel() {
  WidgetsBinding.instance.addPostFrameCallback((_) {
    if (mounted && _channelNodes[_selectedChannel].canRequestFocus) {
      _channelNodes[_selectedChannel].requestFocus();
    }
  });
}

  @override
  Widget build(BuildContext context) {
    final isMobile = MediaQuery.of(context).size.width < 680;
    final current = _demoChannels[_selectedChannel];

    if (isMobile) {
      return _buildMobileLayout(current);
    }
    return _buildDesktopTvLayout(current);
  }

  Widget _buildDesktopTvLayout(_DemoChannel current) {
    return Column(
      children: [
        Container(
          padding: const EdgeInsets.fromLTRB(24, 20, 24, 18),
          decoration: const BoxDecoration(
            color: AppColors.backgroundElevated,
            border: Border(bottom: BorderSide(color: AppColors.border)),
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 90,
                height: 120,
                decoration: BoxDecoration(
                  color: AppColors.backgroundCard,
                  borderRadius: BorderRadius.circular(AppSizes.posterRadius),
                  border: Border.all(color: AppColors.border),
                ),
                child: const Icon(
                  Icons.tv_rounded,
                  color: AppColors.textSecondary,
                  size: 36,
                ),
              ),
              const SizedBox(width: 20),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Text(
                          current.name,
                          style: AppTypography.cardTitle,
                        ),
                        const SizedBox(width: 10),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 7,
                            vertical: 2,
                          ),
                          decoration: BoxDecoration(
                            color: AppColors.liveBadge,
                            borderRadius: BorderRadius.circular(4),
                          ),
                          child: const Text('LIVE', style: AppTypography.badge),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Text(current.program, style: AppTypography.rowTitle),
                    const SizedBox(height: 4),
                    Text(current.time, style: AppTypography.metadata),
                    const SizedBox(height: 10),
                    Text(
                      current.description,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: AppTypography.synopsis,
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 20),
              Container(
                width: AppSizes.continueWatchingWidth,
                height: AppSizes.continueWatchingHeight,
                decoration: BoxDecoration(
                  color: Colors.black,
                  borderRadius:
                      BorderRadius.circular(AppSizes.continueWatchingRadius),
                  border: Border.all(color: AppColors.border),
                ),
                child: Stack(
                  children: [
                    const Center(
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            Icons.play_circle_fill_rounded,
                            color: AppColors.textSecondary,
                            size: 40,
                          ),
                          SizedBox(height: 6),
                          Text('Preview ao Vivo', style: AppTypography.metadata),
                        ],
                      ),
                    ),
                    Positioned(
                      top: 8,
                      right: 8,
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 6,
                          vertical: 2,
                        ),
                        decoration: BoxDecoration(
                          color: AppColors.background.withValues(alpha: 0.75),
                          borderRadius: BorderRadius.circular(4),
                        ),
                        child: Text(
                          'AO VIVO',
                          style: AppTypography.badge.copyWith(
                            color: AppColors.liveBadge,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        Container(
          height: 38,
          padding: const EdgeInsets.symmetric(horizontal: 20),
          color: AppColors.background,
          child: const Row(
            children: [
              SizedBox(
                width: 130,
                child: Text(
                  'Hoje',
                  style: TextStyle(
                    fontFamily: AppTypography.fontFamily,
                    color: AppColors.textPrimary,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
              Expanded(
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text('10:00', style: AppTypography.metadata),
                    Text('10:30', style: AppTypography.metadata),
                    Text('11:00', style: AppTypography.metadata),
                    Text('11:30', style: AppTypography.metadata),
                  ],
                ),
              ),
            ],
          ),
        ),
        Expanded(
          child: ListView.separated(
            padding: const EdgeInsets.fromLTRB(16, 4, 16, 16),
            itemCount: _demoChannels.length,
            separatorBuilder: (_, _) => const SizedBox(height: 6),
            itemBuilder: (_, index) {
              final ch = _demoChannels[index];
              final isSelected = index == _selectedChannel;
              return InkWell(
                onTap: () => setState(() => _selectedChannel = index),
                borderRadius: BorderRadius.circular(8),
                focusNode: _channelNodes[index],
                onFocusChange: (f) {if (f && _selectedChannel != index) {setState(() => _selectedChannel = index);}},
                child: Row(
                  children: [
                    Container(
                      width: 124,
                      height: 54,
                      alignment: Alignment.centerLeft,
                      padding: const EdgeInsets.symmetric(horizontal: 12),
                      decoration: BoxDecoration(
                        color: AppColors.surface,
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(
                          color: isSelected
                              ? AppColors.liveBlue
                              : AppColors.border,
                          width: isSelected ? AppSizes.focusBorderWidth : 1.0,
                        ),
                      ),
                      child: Text(
                        ch.name,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: AppTypography.cardTitle.copyWith(fontSize: 13),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Container(
                        height: 54,
                        alignment: Alignment.centerLeft,
                        padding: const EdgeInsets.symmetric(horizontal: 14),
                        decoration: BoxDecoration(
                          color: isSelected
                              ? AppColors.liveBlue
                              : AppColors.backgroundCard,
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Text(
                          '${ch.program}  •  ${ch.time}',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontFamily: AppTypography.fontFamily,
                            color: AppColors.textPrimary,
                            fontWeight:
                                isSelected ? FontWeight.w600 : FontWeight.normal,
                            fontSize: 13,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              );
            },
          ),
        ),
      ],
    );
  }

  Widget _buildMobileLayout(_DemoChannel current) {
    return Column(
      children: [
        Container(
          padding: const EdgeInsets.all(14),
          color: AppColors.backgroundElevated,
          child: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(current.name, style: AppTypography.metadata),
                    const SizedBox(height: 4),
                    Text(current.program, style: AppTypography.cardTitle),
                    Text(current.time, style: AppTypography.metadata),
                  ],
                ),
              ),
              Container(
                width: 120,
                height: 68,
                decoration: BoxDecoration(
                  color: Colors.black,
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: AppColors.border),
                ),
                child: const Icon(
                  Icons.play_circle_fill_rounded,
                  color: AppColors.textSecondary,
                  size: 30,
                ),
              ),
            ],
          ),
        ),
        Expanded(
          child: ListView.separated(
            padding: const EdgeInsets.all(12),
            itemCount: _demoChannels.length,
            separatorBuilder: (_, _) => const SizedBox(height: 8),
            itemBuilder: (_, index) {
              final ch = _demoChannels[index];
              final isSelected = index == _selectedChannel;
              return InkWell(
                onTap: () => setState(() => _selectedChannel = index),
                borderRadius: BorderRadius.circular(10),
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 14,
                    vertical: 14,
                  ),
                  decoration: BoxDecoration(
                    color: isSelected
                        ? AppColors.liveBlue
                        : AppColors.backgroundCard,
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Row(
                    children: [
                      Expanded(
                        child: Text(
                          '${ch.name} • ${ch.program}',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(color: AppColors.textPrimary),
                        ),
                      ),
                      const Icon(
                        Icons.star_border_rounded,
                        color: AppColors.textSecondary,
                        size: 20,
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
        ),
      ],
    );
  }
}

import 'package:flutter/material.dart';
import '../controllers/search_controller.dart';
import '../services/api_service.dart';
import '../theme/app_theme.dart';
import '../widgets/poster_card.dart';
import '../widgets/search_bar_section.dart';
import '../widgets/search_cards.dart';
import 'meta_details_screen.dart';

class SearchDiscoverScreen extends StatefulWidget {
  const SearchDiscoverScreen({super.key});

  @override
  State<SearchDiscoverScreen> createState() => _SearchDiscoverScreenState();
}

class _SearchDiscoverScreenState extends State<SearchDiscoverScreen> {
  final SearchDiscoverController _ctrl = SearchDiscoverController();

  @override
  void initState() {
    super.initState();
    _ctrl.addListener(_onChanged);
    _ctrl.loadPopularInitial();
  }

  void _onChanged() {
    if (mounted) setState(() {});
  }

  @override
  void dispose() {
    _ctrl.removeListener(_onChanged);
    _ctrl.dispose();
    super.dispose();
  }

    void _openDetail(MediaItem item) {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => MetaDetailsScreen(type: item.type, id: item.id),
      ),
    );
  }
  Widget _buildSectionTitle(String title) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Text(title, style: AppTypography.rowTitle),
    );
  }

  Widget _buildInitialDiscovery() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildSectionTitle('Canais em Destaque'),
        SizedBox(
          height: 132,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            itemCount: SearchDiscoverController.fixedYoutubeHandles.length,
            separatorBuilder: (_, _) => const SizedBox(width: 14),
            itemBuilder: (_, i) {
              final handle = SearchDiscoverController.fixedYoutubeHandles[i];
              return SearchCircleEntityCard(
                name: handle,
                imageUrl: null,
                onTap: () {
                  _ctrl.textController.text = handle;
                  _ctrl.executeSearch(handle);
                },
              );
            },
          ),
        ),

        const SizedBox(height: 24),
        if (_ctrl.popularFallback.isNotEmpty) ...[
          _buildSectionTitle('Em Alta no Catálogo'),
          SizedBox(
            height: 255,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              itemCount: _ctrl.popularFallback.length,
              separatorBuilder: (_, _) => const SizedBox(width: 14),
              itemBuilder: (_, i) {
                                final item = _ctrl.popularFallback[i];
                return PosterCard(
                  imageUrl: item.poster,
                  backdropUrl: item.background,
                  logoUrl: item.logo,
                  title: item.name,
                  onTap: () => _openDetail(item),
                );
              },
            ),
          ),
        ],
      ],
    );
  }

  Widget _buildCatalogSection() {
    if (_ctrl.catalogResults.isEmpty) return const SizedBox.shrink();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildSectionTitle('Resultados no Catálogo'),
        SizedBox(
          height: 255,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            itemCount: _ctrl.catalogResults.length,
            separatorBuilder: (_, _) => const SizedBox(width: 14),
            itemBuilder: (_, i) {
              final raw = _ctrl.catalogResults[i];
              final kind = (raw['kind'] ?? 'media').toString();
              if (kind != 'media') {
                return SearchCircleEntityCard(
                  name: (raw['name'] ?? '').toString(),
                  imageUrl: raw['image']?.toString(),
                  onTap: () {
                    final q = (raw['name'] ?? '').toString();
                    _ctrl.textController.text = q;
                    _ctrl.executeSearch(q);
                  },
                );
              }
                            final item = MediaItem.fromJson(raw);
              return PosterCard(
                imageUrl: item.poster,
                backdropUrl: item.background,
                logoUrl: item.logo,
                title: item.name,
                onTap: () => _openDetail(item),
              );
            },
          ),
        ),
        const SizedBox(height: 24),
      ],
    );
  }
  Widget _buildYoutubeSection() {
    if (_ctrl.youtubeResults.isEmpty) return const SizedBox.shrink();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildSectionTitle('Vídeos e Canais no YouTube'),
        SizedBox(
          height: 175,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            itemCount: _ctrl.youtubeResults.length,
            separatorBuilder: (_, _) => const SizedBox(width: 14),
            itemBuilder: (_, i) {
              final yt = _ctrl.youtubeResults[i];
              return SearchYoutubeVideoCard(
                title: (yt['title'] ?? '').toString(),
                thumbnail: yt['thumbnail']?.toString(),
                onTap: () => _openDetail(MediaItem(
                  id: (yt['videoId'] ?? yt['id'] ?? '').toString(),
                  type: 'youtube',
                  name: (yt['title'] ?? '').toString(),
                  poster: yt['thumbnail']?.toString(),
                )),
              );
            },
          ),
        ),
        const SizedBox(height: 24),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final noResults = _ctrl.hasQuery &&
        !_ctrl.searching &&
        _ctrl.catalogResults.isEmpty &&
        _ctrl.youtubeResults.isEmpty;

    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(24, 24, 24, 40),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SearchBarSection(controller: _ctrl),
          const SizedBox(height: 24),
          if (_ctrl.searching)
            const Center(child: Padding(padding: EdgeInsets.all(32), child: CircularProgressIndicator()))
          else if (!_ctrl.hasQuery)
            _buildInitialDiscovery()
          else if (noResults)
            const Padding(
              padding: EdgeInsets.only(top: 32),
              child: Text('Nenhum resultado encontrado.', style: AppTypography.synopsis),
            )
          else ...[
            _buildCatalogSection(),
            _buildYoutubeSection(),
          ],
        ],
      ),
    );
  }
}

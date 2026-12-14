import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../services/api_service.dart';
import '../theme/app_theme.dart';
import '../widgets/details_hero_stage.dart';
import '../widgets/details_stages_view.dart';
import '../widgets/stream_picker_dialog.dart';
import 'player_screen.dart';


class MetaDetailsScreen extends StatefulWidget {
  final String type;
  final String id;
  const MetaDetailsScreen({super.key, required this.type, required this.id});

  @override
  State<MetaDetailsScreen> createState() => _MetaDetailsScreenState();
}
class _MetaDetailsScreenState extends State<MetaDetailsScreen> {
  bool _loading = true;
  Map<String, dynamic>? _meta;
  int _stage = 0;
  int _selectedSeason = 1;
  bool _isFavorite = false;
  bool _isWatched = false;
  List<Map<String, dynamic>> _streams = [];
  int _selectedStreamIndex = 0;
  bool _loadingStreams = false;


  @override
  void initState() {
    super.initState();
    _loadMeta();
  }
  Future<void> _loadMeta() async {
    setState(() => _loading = true);
    final data = await ApiService.getMeta(widget.type, widget.id);
    if (!mounted) return;
    final seasons = (data?['seasons'] as List<dynamic>? ?? []);
    final first = seasons.isNotEmpty
        ? ((seasons.first['seasonNumber'] as num?)?.toInt() ?? 1)
        : 1;
    setState(() {
      _meta = data;
      _selectedSeason = first;
      _loading = false;
      _preloadStreams(data, first);
    });
  }
  Future<void> _preloadStreams(Map<String, dynamic>? data, int season) async {
    if (data == null) return;
    final isSeries = widget.type == 'series' || widget.type == 'tv';
    final baseId = (data['imdbId'] ?? widget.id).toString();
    if (!baseId.startsWith('tt')) return;
    setState(() {
      _loadingStreams = true;
      _selectedStreamIndex = 0;
    });
    final list = await ApiService.getStreams(
      isSeries ? 'series' : 'movie',
      isSeries ? '$baseId:$season:1' : baseId,
      origLang: (data['originalLanguage'] ?? 'en').toString(),
    );
    if (!mounted) return;
    setState(() {
      _streams = list;
      _loadingStreams = false;
    });
  }

  void _setStage(int next, int maxStage) {
    final target = next.clamp(0, maxStage);
    if (target != _stage) setState(() => _stage = target);
  }

  KeyEventResult _handleKey(FocusNode node, KeyEvent event, int maxStage, bool hasStage2) {
    if (event is! KeyDownEvent) return KeyEventResult.ignored;
    final key = event.logicalKey;
    if (key == LogicalKeyboardKey.escape || key == LogicalKeyboardKey.goBack) {
      if (_stage > 0) {
        _setStage(_stage - 1, maxStage);
      } else {
        Navigator.of(context).pop();
      }
      return KeyEventResult.handled;
    }
    if (key == LogicalKeyboardKey.arrowDown) {
      if (_stage == 0) {
        _setStage(hasStage2 ? 1 : 2, maxStage);
        return KeyEventResult.handled;
      }
      if (_stage == 1 && maxStage >= 2) {
        final moved = FocusScope.of(context).focusInDirection(TraversalDirection.down);
        if (!moved) _setStage(2, maxStage);
        return KeyEventResult.handled;
      }
    }
    if (key == LogicalKeyboardKey.arrowUp) {
      if (_stage == 2) {
        _setStage(hasStage2 ? 1 : 0, maxStage);
        return KeyEventResult.handled;
      }
      if (_stage == 1) {
        final moved = FocusScope.of(context).focusInDirection(TraversalDirection.up);
        if (!moved) _setStage(0, maxStage);
        return KeyEventResult.handled;
      }
    }
    return KeyEventResult.ignored;
  }
  @override
  Widget build(BuildContext context) {
    if (_loading) {
      return const Scaffold(
        body: Center(child: CircularProgressIndicator(color: AppColors.secondary)),
      );
    }
    if (_meta == null) {
      return Scaffold(
        appBar: AppBar(backgroundColor: AppColors.background),
        body: Center(
          child: OutlinedButton(onPressed: _loadMeta, child: const Text('Tentar novamente')),
        ),
      );
    }
    final meta = _meta!;
    final isSeries = widget.type == 'series' || widget.type == 'tv';
    final w = MediaQuery.of(context).size.width;
    final isCompact = w < 680;
    final pad = isCompact ? AppSpacing.screenHorizontalCompact : AppSpacing.screenHorizontal;

    final hasStage2 = (isSeries && (meta['seasons'] as List? ?? []).isNotEmpty) ||
        (meta['networks'] as List? ?? []).isNotEmpty ||
        (meta['studios'] as List? ?? []).isNotEmpty ||
        (meta['cast'] as List? ?? []).isNotEmpty ||
        (!isSeries && meta['collection'] != null);
    final recs = (meta['recommendations'] as List<dynamic>? ?? []);
    final maxStage = recs.isNotEmpty ? 2 : (hasStage2 ? 1 : 0);

    Future<void> _playSelected({int? ep}) async {
      if (_streams.isEmpty) {
        final baseId = (meta['imdbId'] ?? widget.id).toString();
        final sub = (isSeries && ep != null) ? 'T$_selectedSeason:E$ep' : null;
        showDialog<void>(
          context: context,
          builder: (_) => StreamPickerDialog(
            title: (meta['name'] ?? '').toString(),
            subtitle: sub,
            backdropUrl: meta['background']?.toString(),
            logoUrl: meta['logo']?.toString(),
            type: isSeries ? 'series' : 'movie',
            streamId: isSeries ? '$baseId:$_selectedSeason:${ep ?? 1}' : baseId,
          ),
        );
        return;
      }
      final idx = _selectedStreamIndex.clamp(0, _streams.length - 1);
      final chosen = Map<String, dynamic>.from(_streams[idx]);
      String url = (chosen['url'] ?? '').toString();
      if (url.isEmpty && chosen['needsResolve'] == true) {
        final res = await ApiService.resolveStream(
          hash: chosen['infoHash']?.toString(),
          magnet: chosen['magnet']?.toString(),
          season: isSeries ? _selectedSeason : null,
          episode: isSeries ? (ep ?? 1) : null,
        );
        if (!mounted) return;
        url = (res['url'] ?? '').toString();
        if (url.isEmpty) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text((res['message'] ?? 'Aguardando cache no TorBox.').toString())),
          );
          return;
        }
        setState(() => _streams[idx]['url'] = url);
      }
      if (!mounted || url.isEmpty) return;
      final sub = (isSeries && ep != null) ? 'T$_selectedSeason:E$ep' : null;
      Navigator.of(context).push(
        MaterialPageRoute(
          builder: (_) => PlayerScreen(
            streamUrl: url,
            title: (meta['name'] ?? '').toString(),
            subtitle: sub,
            backdropUrl: meta['background']?.toString(),
            logoUrl: meta['logo']?.toString(),
          ),
        ),
      );
    }

    void openPicker({int? ep, String? epName}) {
      final baseId = (meta['imdbId'] ?? widget.id).toString();
      final sub = (isSeries && ep != null)
          ? 'T$_selectedSeason:E$ep${(epName ?? '').isNotEmpty ? ' • $epName' : ''}'
          : null;
      showDialog(
        context: context,
        builder: (_) => StreamPickerDialog(
          title: (meta['name'] ?? '').toString(),
          subtitle: sub,
          backdropUrl: meta['background']?.toString(),
          logoUrl: meta['logo']?.toString(),
          type: isSeries ? 'series' : 'movie',
          streamId: isSeries ? '$baseId:$_selectedSeason:${ep ?? 1}' : baseId,
        ),
      );
    }

    return Scaffold(
      backgroundColor: AppColors.background,
      body: Stack(
        fit: StackFit.expand,
        children: [
          _buildBackdrop(meta['background'] as String?),
          Positioned.fill(
            child: SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                SizedBox(
                  width: MediaQuery.of(context).size.width,
                  height: MediaQuery.of(context).size.height,
                  child: DetailsHeroStage(
                    meta: meta,
                    isSeries: isSeries,
                    horizontalPad: pad,
                    isCompact: isCompact,
                    isFavorite: _isFavorite,
                    isWatched: _isWatched,
                    streams: _streams,
                    selectedStreamIndex: _selectedStreamIndex,
                    loadingStreams: _loadingStreams,
                    onSelectStream: (i) => setState(() => _selectedStreamIndex = i),
                    onPlay: () => _playSelected(ep: isSeries ? 1 : null),
                    onToggleFavorite: () => setState(() => _isFavorite = !_isFavorite),
                    onToggleWatched: () => setState(() => _isWatched = !_isWatched),
                  ),
                ),
                if (hasStage2)
                  SizedBox(
                    width: MediaQuery.of(context).size.width,
                    height: 520,
                    child: DetailsStageTwo(
                      meta: meta,
                      isSeries: isSeries,
                      selectedSeason: _selectedSeason,
                      horizontalPad: pad,
                      onReachTop: () {},
                      onReachBottom: () {},
                      onSelectSeason: (s) => setState(() => _selectedSeason = s),
                      onSelectEpisode: (ep) {
                        final n = (ep['episode'] as num?)?.toInt() ?? 1;
                        final t = (ep['name'] ?? ep['title'] ?? '').toString();
                        openPicker(ep: n, epName: t);
                      },
                    ),
                  ),
                if (recs.isNotEmpty)
                  SizedBox(
                    width: MediaQuery.of(context).size.width,
                    height: 300,
                    child: DetailsStageThree(
                      recommendations: recs,
                      mediaType: widget.type,
                      horizontalPad: pad,
                    ),
                  ),
                const SizedBox(height: 40),
              ],
            ),
          ),
          ),
          Positioned(
            top: 14,
            left: 16,
            child: SafeArea(
              child: IconButton(
                icon: const Icon(Icons.arrow_back_rounded, color: Colors.white),
                onPressed: () => Navigator.of(context).pop(),
              ),
            ),
          ),
        ],
      ),
    );
  }
  Widget _buildBackdrop(String? url) {
    if (url == null || url.isEmpty) return const SizedBox.shrink();
    return Stack(
      fit: StackFit.expand,
      children: [
        Image.network(url, fit: BoxFit.cover, alignment: Alignment.topCenter),
        const DecoratedBox(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.centerRight,
              end: Alignment.centerLeft,
              stops: [0.0, 0.55, 1.0],
              colors: [Colors.transparent, Color(0x66000000), Color(0xCC0C0C0E)],
            ),
          ),
        ),
            const DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  stops: [0.35, 1.0],
                  colors: [Colors.transparent, AppColors.background],
                ),
              ),
            ),
          ],
    );
  }
}

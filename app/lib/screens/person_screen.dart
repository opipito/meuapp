import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import '../services/api_service.dart';
import '../theme/app_theme.dart';
import '../widgets/poster_card.dart';
import 'meta_details_screen.dart';

class PersonScreen extends StatefulWidget {
  final String personId;
  final String personName;
  final bool isCompany;

  const PersonScreen({
    super.key,
    required this.personId,
    required this.personName,
    this.isCompany = false,
  });

  @override
  State<PersonScreen> createState() => _PersonScreenState();
}

class _PersonScreenState extends State<PersonScreen> {
  bool _loading = true;
  bool _bioExpanded = false;
  Map<String, dynamic>? _person;

  @override
  void initState() {
    super.initState();
    _loadPerson();
  }

  Future<void> _loadPerson() async {
    setState(() => _loading = true);
    try {
      final cleanId = widget.personId.replaceFirst('tmdb-person:', '');
      final uri = Uri.parse('${ApiService.baseUrl}/api/meta/person/$cleanId');
      final res = await http.get(uri).timeout(const Duration(seconds: 12));
      if (!mounted) return;
      if (res.statusCode == 200) {
        final data = jsonDecode(res.body) as Map<String, dynamic>;
        setState(() {
          _person = data['person'] as Map<String, dynamic>?;
          _loading = false;
        });
        return;
      }
    } catch (_) {}
    if (!mounted) return;
    setState(() => _loading = false);
  }

    @override
  Widget build(BuildContext context) {
    final pad = AppSpacing.side(context);
    if (_loading) {
      return const Scaffold(
        body: Center(child: CircularProgressIndicator(color: AppColors.secondary)),
      );
    }
    final p = _person;
    final name = '${p?['name'] ?? widget.personName}';
    final photo = p?['photo'] as String?;
    final sub = [
      if (p?['knownFor'] != null) '${p!['knownFor']}',
      if (p?['birthSummary'] != null) '${p!['birthSummary']}',
      if (p?['creditsSummary'] != null) '${p!['creditsSummary']}',
    ].join(' • ');
    final bio = '${p?['biography'] ?? 'Biografia indisponível em português.'}';
    final seen = <String>{};
    final works = (p?['filmography'] as List<dynamic>? ?? [])
        .cast<Map<String, dynamic>>()
        .where((e) => seen.add('${e['type'] ?? 'movie'}:${e['id'] ?? ''}'))
        .toList();
    final photoW = widget.isCompany ? AppScale.dp(context, 110) : (AppSizes.posterW(context) * 1.15).roundToDouble();
    final photoH = widget.isCompany ? photoW : (photoW * AppSizes.posterRatio).roundToDouble();

    return Scaffold(
      body: SafeArea(
        child: ListView(
          padding: EdgeInsets.symmetric(horizontal: pad, vertical: AppScale.dp(context, 24)),
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _buildAvatar(photo, name, photoW, photoH),
                SizedBox(width: AppScale.dp(context, 28)),
                Expanded(child: _buildBioBlock(name, sub, bio)),
              ],
            ),
            SizedBox(height: AppSpacing.rowGap(context)),
            _buildWorksSection(works),
          ],
        ),
      ),
    );
  }
  Widget _buildAvatar(String? photo, String name, double w, double h) {
    final rad = BorderRadius.circular(AppSizes.wideRadius);
    return Container(
      width: w,
      height: h,
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        color: AppColors.backgroundElevated,
        borderRadius: rad,
        border: Border.all(color: AppColors.border),
      ),
      child: (photo != null && photo.isNotEmpty)
          ? Image.network(photo, fit: widget.isCompany ? BoxFit.contain : BoxFit.cover)
          : Center(child: Text(name.isNotEmpty ? name[0].toUpperCase() : '?', style: AppTypography.heroTitle)),
    );
  }
  Widget _buildBioBlock(String name, String sub, String bio) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(name, style: AppTypography.heroTitle),
        if (sub.isNotEmpty) ...[
          const SizedBox(height: 6),
          Text(sub, style: AppTypography.synopsis),
        ],
        const SizedBox(height: 12),
        Text(bio, maxLines: _bioExpanded ? null : 5, style: AppTypography.synopsis),
      ],
    );
  }
  Widget _buildWorksSection(List<Map<String, dynamic>> works) {
    final title = widget.isCompany ? 'Produções' : 'Filmografia';
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Text(title, style: AppTypography.rowTitle),
            const SizedBox(width: 10),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
              decoration: BoxDecoration(
                color: AppColors.backgroundElevated,
                borderRadius: BorderRadius.circular(6),
              ),
              child: Text('${works.length}', style: AppTypography.badge),
            ),
          ],
        ),
        SizedBox(height: AppSpacing.headerBottom(context)),
        if (widget.isCompany)
          Wrap(
            spacing: AppSpacing.gap(context),
            runSpacing: AppSpacing.gap(context),
            children: works.map(_buildCard).toList(),
          )
        else
          SizedBox(
            height: AppSizes.posterH(context) + 8,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              itemCount: works.length,
              separatorBuilder: (_, _) => SizedBox(width: AppSpacing.gap(context)),
              itemBuilder: (_, i) => _buildCard(works[i]),
            ),
          ),
      ],
    );
  }
  Widget _buildCard(Map<String, dynamic> item) {
    final id = '${item['id'] ?? ''}';
    final type = '${item['type'] ?? 'movie'}';
    return PosterCard(
      imageUrl: item['poster'] as String?,
      backdropUrl: item['background'] as String?,
      title: item['name'] as String?,
      expandAfterDelay: !widget.isCompany,
      onTap: () {
        if (id.isNotEmpty) {
          Navigator.of(context).push(
            MaterialPageRoute(
              builder: (_) => MetaDetailsScreen(type: type, id: id),
            ),
          );
        }
      },
    );
  }
}


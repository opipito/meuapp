import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../controllers/search_controller.dart';
import '../theme/app_theme.dart';

class SearchBarSection extends StatelessWidget {
  final SearchDiscoverController controller;

  const SearchBarSection({super.key, required this.controller});

  KeyEventResult _handleSearchKey(FocusNode node, KeyEvent event) {
    if (event is! KeyDownEvent || !controller.showSuggestions) {
      return KeyEventResult.ignored;
    }
    if (event.logicalKey == LogicalKeyboardKey.arrowDown) {
      controller.moveSuggestion(1);
      return KeyEventResult.handled;
    }
    if (event.logicalKey == LogicalKeyboardKey.arrowUp) {
      controller.moveSuggestion(-1);
      return KeyEventResult.handled;
    }

    if (event.logicalKey == LogicalKeyboardKey.enter &&
        controller.highlightedSuggestion >= 0) {
      controller.applyHighlightedSuggestion();
      return KeyEventResult.handled;
    }
    return KeyEventResult.ignored;
  }

  @override
  Widget build(BuildContext context) {
    final hasQuery = controller.hasQuery;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        FocusTraversalGroup(
          policy: OrderedTraversalPolicy(),
          child: Row(
            children: [
              Expanded(
                child: Focus(
                  onKeyEvent: _handleSearchKey,
                  child: TextField(
                    controller: controller.textController,
                    onChanged: controller.onQueryChanged,
                    onSubmitted: controller.executeSearch,
                    style: const TextStyle(color: AppColors.textPrimary),
                    decoration: InputDecoration(
                      hintText: 'Pesquisar filmes, séries, canais, atores...',
                      hintStyle: const TextStyle(color: AppColors.textSecondary),
                      prefixIcon: const Icon(Icons.search_rounded, color: AppColors.textSecondary),
                      suffixIcon: hasQuery
                          ? IconButton(
                              icon: const Icon(Icons.close_rounded, color: AppColors.textSecondary),
                              onPressed: () {
                                controller.textController.clear();
                                controller.onQueryChanged('');
                              },
                            )
                          : null,
                      filled: true,
                      fillColor: AppColors.surface,
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide: const BorderSide(color: AppColors.border),
                      ),
                      enabledBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide: const BorderSide(color: AppColors.border),
                      ),
                      focusedBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide: const BorderSide(color: AppColors.focusBorder, width: 2),
                      ),
                    ),
                  ),
                ),
              ),
                            const SizedBox(width: 12),
              Container(
                decoration: BoxDecoration(
                  color: AppColors.surface,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: AppColors.border),
                ),
                child: PopupMenuButton<String>(
                  initialValue: controller.selectedFilter,
                  color: AppColors.backgroundElevated,
                  onSelected: controller.setFilter,
                  itemBuilder: (_) => SearchDiscoverController.filters
                      .map((f) => PopupMenuItem(value: f, child: Text(f)))
                      .toList(),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
                    child: Row(
                      children: [
                        Text(controller.selectedFilter, style: AppTypography.cardTitle),
                        const SizedBox(width: 6),
                        const Icon(Icons.keyboard_arrow_down_rounded, color: AppColors.textSecondary),
                      ],
                    ),
                  ),
                ),
                              ),
            ],
          ),
        ),
                if (controller.showSuggestions && controller.suggestions.isNotEmpty)
          Container(
            margin: const EdgeInsets.only(top: 6),
            decoration: BoxDecoration(
              color: AppColors.backgroundElevated,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: AppColors.border),
            ),
            child: Column(
              children: List.generate(controller.suggestions.length, (i) {
                final text = controller.suggestions[i]['text'].toString();
                final active = i == controller.highlightedSuggestion;
                return InkWell(
                  onTap: () {
                    controller.textController.text = text;
                    controller.executeSearch(text);
                  },
                  child: Container(
                    width: double.infinity,
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 11),
                    color: active ? AppColors.focusBackground : Colors.transparent,
                    child: Text(
                      text,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppTypography.synopsis,
                    ),
                  ),
                );
              }),
            ),
          ),
      ],
    );
  }
}


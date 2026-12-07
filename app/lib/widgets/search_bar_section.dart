import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../controllers/search_controller.dart';
import '../theme/app_theme.dart';

class SearchBarSection extends StatefulWidget {
  final SearchDiscoverController controller;
  final FocusNode searchFocusNode;
  final FocusNode filterFocusNode;
  final VoidCallback? onMoveDown;
  final VoidCallback? onMoveLeftFromStart;

  const SearchBarSection({
    super.key,
    required this.controller,
    required this.searchFocusNode,
    required this.filterFocusNode,
    this.onMoveDown,
    this.onMoveLeftFromStart,
  });

  @override
  State<SearchBarSection> createState() => _SearchBarSectionState();
}
class _SearchBarSectionState extends State<SearchBarSection> {
  final GlobalKey<PopupMenuButtonState<String>> _menuKey = GlobalKey();
  bool _filterFocused = false;

  KeyEventResult _handleSearchKey(FocusNode node, KeyEvent event) {
    if (event is! KeyDownEvent) return KeyEventResult.ignored;
    final key = event.logicalKey;
    final c = widget.controller;
    if (c.showSuggestions && c.suggestions.isNotEmpty) {
      if (key == LogicalKeyboardKey.arrowDown) {
        c.moveSuggestion(1);
        return KeyEventResult.handled;
      }
      if (key == LogicalKeyboardKey.arrowUp) {
        c.moveSuggestion(-1);
        return KeyEventResult.handled;
      }
      if (key == LogicalKeyboardKey.enter && c.highlightedSuggestion >= 0) {
        c.applyHighlightedSuggestion();
        return KeyEventResult.handled;
      }
    }
    if (key == LogicalKeyboardKey.arrowDown) {
      widget.onMoveDown?.call();
      return KeyEventResult.handled;
    }
    if (key == LogicalKeyboardKey.arrowRight &&
        c.textController.selection.baseOffset >= c.textController.text.length) {
      widget.filterFocusNode.requestFocus();
      return KeyEventResult.handled;
    }
    if (key == LogicalKeyboardKey.arrowLeft &&
        c.textController.selection.baseOffset <= 0) {
      widget.onMoveLeftFromStart?.call();
      return KeyEventResult.handled;
    }
    return KeyEventResult.ignored;
  }
  KeyEventResult _handleFilterKey(FocusNode node, KeyEvent event) {
    if (event is! KeyDownEvent) return KeyEventResult.ignored;
    final key = event.logicalKey;
    if (key == LogicalKeyboardKey.arrowLeft) {
      widget.searchFocusNode.requestFocus();
      return KeyEventResult.handled;
    }
    if (key == LogicalKeyboardKey.arrowDown) {
      widget.onMoveDown?.call();
      return KeyEventResult.handled;
    }
    if (key == LogicalKeyboardKey.enter ||
        key == LogicalKeyboardKey.select ||
        key == LogicalKeyboardKey.space) {
      _menuKey.currentState?.showButtonMenu();
      return KeyEventResult.handled;
    }
    return KeyEventResult.ignored;
  }
  Widget _buildTopRow(SearchDiscoverController c) {
    return Row(
      children: [
        Expanded(
          child: Focus(
            skipTraversal: true,
            onKeyEvent: _handleSearchKey,
            child: TextField(
              focusNode: widget.searchFocusNode,
              autofocus: true,
              controller: c.textController,
              onChanged: c.onQueryChanged,
              onSubmitted: c.executeSearch,
              style: const TextStyle(color: AppColors.textPrimary),
              decoration: _inputDecoration(c),
            ),
          ),
        ),
        const SizedBox(width: 12),
        _buildFilterButton(c),
      ],
    );
  }
  Widget _buildSearchBox(SearchDiscoverController c) {
    final focused = widget.searchFocusNode.hasFocus;
    return Container(
      height: 50,
      padding: const EdgeInsets.symmetric(horizontal: 14),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: focused ? AppColors.focusBorder : AppColors.border,
          width: focused ? 2 : 1,
        ),
      ),
      child: Row(
        children: [
          const Icon(Icons.search_rounded, color: AppColors.textSecondary),
          const SizedBox(width: 10),
          Expanded(child: _buildTextField(c)),
          if (c.hasQuery) _buildClearBtn(c),
        ],
      ),
    );
  }
  Widget _buildTextField(SearchDiscoverController c) {
    return TextField(
      focusNode: widget.searchFocusNode,
      autofocus: true,
      controller: c.textController,
      onChanged: c.onQueryChanged,
      onSubmitted: c.executeSearch,
      style: const TextStyle(color: AppColors.textPrimary),
      decoration: const InputDecoration.collapsed(
        hintText: 'Pesquisar filmes, séries, canais, atores...',
        hintStyle: TextStyle(color: AppColors.textSecondary),
      ),
    );
  }
  Widget _buildClearBtn(SearchDiscoverController c) {
    return IconButton(
      icon: const Icon(Icons.close_rounded, color: AppColors.textSecondary),
      onPressed: () {
        c.textController.clear();
        c.onQueryChanged('');
      },
    );
  }
  Widget _buildFilterButton(SearchDiscoverController c) {
    return Focus(
      focusNode: widget.filterFocusNode,
      onFocusChange: (f) => setState(() => _filterFocused = f),
      onKeyEvent: _handleFilterKey,
      child: Container(
        height: 50,
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: _filterFocused ? AppColors.focusBorder : AppColors.border,
            width: _filterFocused ? 2 : 1,
          ),
        ),
        child: _buildPopupMenu(c),
      ),
    );
  }
  Widget _buildPopupMenu(SearchDiscoverController c) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 14),
      child: DropdownButtonHideUnderline(
        child: DropdownButton<String>(
          value: c.selectedFilter,
          dropdownColor: AppColors.backgroundElevated,
          icon: const Icon(
            Icons.keyboard_arrow_down_rounded,
            color: AppColors.textSecondary,
          ),
          style: AppTypography.cardTitle,
          onChanged: (v) {
            if (v != null) c.setFilter(v);
          },
          items: SearchDiscoverController.filters
              .map((f) => DropdownMenuItem(value: f, child: Text(f)))
              .toList(),
        ),
      ),
    );
  }
  Widget _buildSuggestions(SearchDiscoverController c) {
    if (c.suggestions.isEmpty) return const SizedBox.shrink();
    return Container(
      margin: const EdgeInsets.only(top: 6),
      decoration: BoxDecoration(
        color: AppColors.backgroundElevated,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        children: [
          for (int i = 0; i < c.suggestions.length; i++)
            _suggestionTile(c, i),
        ],
      ),
    );
  }
  Widget _suggestionTile(SearchDiscoverController c, int index) {
    final label = '${c.suggestions[index]['text']}';
    final selected = index == c.highlightedSuggestion;
    return GestureDetector(
      onTap: () {
        c.textController.text = label;
        c.executeSearch(label);
      },
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 11),
        color: selected ? AppColors.focusBackground : Colors.transparent,
        child: Text(label, maxLines: 1, overflow: TextOverflow.ellipsis),
      ),
    );
  }
}

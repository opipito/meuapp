import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../theme/app_theme.dart';

class NavItemData {
  final String label;
  final IconData icon;

  const NavItemData(this.label, this.icon);
}

const List<NavItemData> appNavItems = [
  NavItemData('Pesquisar', Icons.search_rounded),
  NavItemData('Início', Icons.home_rounded),
  NavItemData('Catálogo', Icons.collections_bookmark_rounded),
  NavItemData('Ao Vivo', Icons.live_tv_rounded),
  NavItemData('Favoritos', Icons.bookmarks_rounded),
];

class SidebarNavController extends ChangeNotifier {
  bool _tvDrawerOpen = false;
  int _focusedRow = 2; // 0 = Perfil, 1..5 = appNavItems (2 = Início/casinha)

  bool get tvDrawerOpen => _tvDrawerOpen;
  int get focusedRow => _focusedRow;

  void openAtHome() {
    _tvDrawerOpen = true;
    _focusedRow = 2;
    notifyListeners();
  }

  void close() {
    if (!_tvDrawerOpen) return;
    _tvDrawerOpen = false;
    notifyListeners();
  }

  void moveUp() {
    if (_focusedRow > 0) {
      _focusedRow--;
      notifyListeners();
    }
  }

  void moveDown() {
    if (_focusedRow < appNavItems.length) {
      _focusedRow++;
      notifyListeners();
    }
  }
}

class SidebarNav extends StatefulWidget {
  final int selectedIndex;
  final ValueChanged<int> onSelect;
  final String profileName;
  final VoidCallback onOpenProfiles;
  final bool isTvMode;
  final SidebarNavController controller;
  final VoidCallback onExitRight;

  const SidebarNav({
    super.key,
    required this.selectedIndex,
    required this.onSelect,
    required this.profileName,
    required this.onOpenProfiles,
    required this.isTvMode,
    required this.controller,
    required this.onExitRight,
  });

  @override
  State<SidebarNav> createState() => _SidebarNavState();
}

class _SidebarNavState extends State<SidebarNav> {
  bool _hovered = false;
  int? _mouseHoverRow;
  final FocusNode _drawerFocusNode = FocusNode();

  @override
  void initState() {
    super.initState();
    widget.controller.addListener(_onControllerChanged);
  }

  @override
  void didUpdateWidget(covariant SidebarNav oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.controller != widget.controller) {
      oldWidget.controller.removeListener(_onControllerChanged);
      widget.controller.addListener(_onControllerChanged);
    }
    if (widget.isTvMode && _hovered) {
      _hovered = false;
    }
  }

  @override
  void dispose() {
    widget.controller.removeListener(_onControllerChanged);
    _drawerFocusNode.dispose();
    super.dispose();
  }

  void _onControllerChanged() {
    if (!mounted) return;
    setState(() {});
    if (widget.controller.tvDrawerOpen) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted && _drawerFocusNode.canRequestFocus) {
          _drawerFocusNode.requestFocus();
        }
      });
    }
  }

  KeyEventResult _handleDrawerKey(FocusNode node, KeyEvent event) {
    if (event is! KeyDownEvent) return KeyEventResult.ignored;

    final key = event.logicalKey;
    if (key == LogicalKeyboardKey.arrowUp) {
      widget.controller.moveUp();
      return KeyEventResult.handled;
    }
    if (key == LogicalKeyboardKey.arrowDown) {
      widget.controller.moveDown();
      return KeyEventResult.handled;
    }
    if (key == LogicalKeyboardKey.arrowLeft) {
      return KeyEventResult.handled;
    }
    if (key == LogicalKeyboardKey.arrowRight) {
      widget.controller.close();
      widget.onExitRight();
      return KeyEventResult.handled;
    }
    if (key == LogicalKeyboardKey.enter ||
        key == LogicalKeyboardKey.select ||
        key == LogicalKeyboardKey.space) {
      final row = widget.controller.focusedRow;
      widget.controller.close();
      if (row == 0) {
        widget.onOpenProfiles();
      } else {
        widget.onSelect(row - 1);
        widget.onExitRight();
      }
      return KeyEventResult.handled;
    }
    return KeyEventResult.ignored;
  }

  Widget _buildProfileItem({
    required bool showExpanded,
    required bool isFocused,
  }) {
    return MouseRegion(
      cursor: SystemMouseCursors.click,
      onEnter: widget.isTvMode
          ? null
          : (_) => setState(() => _mouseHoverRow = 0),
      child: GestureDetector(
        onTap: () {
          widget.controller.close();
          widget.onOpenProfiles();
        },
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 6, horizontal: 6),
          decoration: BoxDecoration(
            color: isFocused ? AppColors.focusBackground : Colors.transparent,
            borderRadius: BorderRadius.circular(24),
            border: Border.all(
              color: isFocused ? AppColors.accentBlue : Colors.transparent,
              width: AppSizes.focusBorderWidth,
            ),
          ),
          child: Row(
            mainAxisAlignment: showExpanded
                ? MainAxisAlignment.start
                : MainAxisAlignment.center,
            children: [
              CircleAvatar(
                radius: 17,
                backgroundColor: AppColors.surfaceVariant,
                child: Text(
                  widget.profileName.isNotEmpty
                      ? widget.profileName[0].toUpperCase()
                      : 'P',
                  style: const TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.w600,
                    fontSize: 14,
                  ),
                ),
              ),
              if (showExpanded) ...[
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    widget.profileName,
                    overflow: TextOverflow.ellipsis,
                    style: AppTypography.cardTitle.copyWith(fontSize: 14),
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final bool isDrawerOpen = widget.controller.tvDrawerOpen;

    final double targetWidth;
    final bool showExpanded;

    if (widget.isTvMode) {
      targetWidth = isDrawerOpen ? AppSizes.sidebarExpandedWidth : 0.0;
      showExpanded = isDrawerOpen;
    } else {
      showExpanded = _hovered || isDrawerOpen;
      targetWidth = showExpanded
          ? AppSizes.sidebarExpandedWidth
          : AppSizes.sidebarCollapsedWidth;
    }

    return Focus(
      focusNode: _drawerFocusNode,
      onKeyEvent: _handleDrawerKey,
      child: MouseRegion(
        onEnter: widget.isTvMode
            ? null
            : (_) => setState(() => _hovered = true),
        onExit: widget.isTvMode
            ? null
            : (_) => setState(() {
                  _hovered = false;
                  _mouseHoverRow = null;
                }),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 170),
          curve: Curves.easeOutCubic,
          width: targetWidth,
          clipBehavior: Clip.hardEdge,
          decoration: BoxDecoration(
            color: AppColors.background,
            border: targetWidth > 0
                ? const Border(
                    right: BorderSide(color: AppColors.border, width: 0.7),
                  )
                : null,
          ),
          child: targetWidth == 0
              ? const SizedBox.shrink()
              : OverflowBox(
                  minWidth: targetWidth,
                  maxWidth: targetWidth,
                  alignment: Alignment.centerLeft,
                  child: Padding(
                  padding: const EdgeInsets.symmetric(
                    vertical: 20,
                    horizontal: 10,
                  ),
                  child: Column(
                    children: [
                      _buildProfileItem(
                        showExpanded: showExpanded,
                        isFocused: (isDrawerOpen &&
                                widget.controller.focusedRow == 0) ||
                            (!widget.isTvMode && _mouseHoverRow == 0),
                      ),
                      Expanded(
                        child: Center(
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: List.generate(appNavItems.length, (index) {
                              final item = appNavItems[index];
                              final isSelected = widget.selectedIndex == index;
                              final rowIdx = index + 1;
                              final isFocused = (isDrawerOpen &&
                                      widget.controller.focusedRow == rowIdx) ||
                                  (!widget.isTvMode &&
                                      _mouseHoverRow == rowIdx);

                              return Padding(
                                padding:
                                    const EdgeInsets.symmetric(vertical: 4),
                                child: MouseRegion(
                                  cursor: SystemMouseCursors.click,
                                  onEnter: widget.isTvMode
                                      ? null
                                      : (_) => setState(
                                          () => _mouseHoverRow = rowIdx),
                                  child: GestureDetector(
                                    onTap: () {
                                      widget.controller.close();
                                      widget.onSelect(index);
                                    },
                                    child: Container(
                                      height: AppSizes.sidebarItemHeight,
                                      padding: EdgeInsets.symmetric(
                                        horizontal: showExpanded ? 12 : 0,
                                      ),
                                      decoration: BoxDecoration(
                                        color: isFocused
                                            ? AppColors.focusBackground
: Colors.transparent,
borderRadius:
BorderRadius.circular(26),
border: Border.all(
  color: isFocused ? AppColors.accentBlue : Colors.transparent,
  width: AppSizes.focusBorderWidth,
),
),
child: Row(
mainAxisAlignment: showExpanded
? MainAxisAlignment.start
: MainAxisAlignment.center,
children: [
Container(
width:
AppSizes.sidebarActiveCircle,
height:
AppSizes.sidebarActiveCircle,
decoration: BoxDecoration(
color: isSelected
? AppColors.accentBlue
: Colors.transparent,
shape: BoxShape.circle,
),
child: Icon(
item.icon,
size: AppSizes.sidebarIconSize,
color: isSelected
? Colors.white
: Colors.white70,
),
),
if (showExpanded) ...[
const SizedBox(width: 12),
Expanded(
child: Text(
item.label,
overflow:
TextOverflow.ellipsis,
style: TextStyle(
fontFamily: AppTypography
.fontFamily,
color: isSelected
? Colors.white
: AppColors.textSecondary,
fontSize: 14,
fontWeight: isSelected
? FontWeight.w600
: FontWeight.normal,
),
),
),
],
],
),
),
),
),
);
}),
),
),
),
],
),
),
),
),
),
);
}
}
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../theme/app_theme.dart';
import '../utils/input_nav.dart';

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
  NavItemData('Salvos', Icons.bookmarks_rounded),
];

class SidebarNavController extends ChangeNotifier {
  bool _tvDrawerOpen = false;
  int _focusedRow = 2; // 0 = Perfil, 1..5 = appNavItems (2 = Início/casinha)

  bool get tvDrawerOpen => _tvDrawerOpen;
  int get focusedRow => _focusedRow;

  void openAtHome({bool withFocus = true}) {
  _tvDrawerOpen = true;
  _focusedRow = withFocus ? 2 : -1;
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
  final SidebarNavController controller;
  final VoidCallback onExitRight;

  const SidebarNav({
    super.key,
    required this.selectedIndex,
    required this.onSelect,
    required this.profileName,
    required this.onOpenProfiles,
    required this.controller,
    required this.onExitRight,
  });

  @override
  State<SidebarNav> createState() => _SidebarNavState();
}

class _SidebarNavState extends State<SidebarNav> {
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
    if (key == LogicalKeyboardKey.arrowUp || key == LogicalKeyboardKey.numpad8) {
      widget.controller.moveUp();
      return KeyEventResult.handled;
    }
    if (key == LogicalKeyboardKey.arrowDown || key == LogicalKeyboardKey.numpad2) {
      widget.controller.moveDown();
      return KeyEventResult.handled;
    }
    if (key == LogicalKeyboardKey.arrowLeft || key == LogicalKeyboardKey.numpad4) {
      return KeyEventResult.handled;
    }
    if (key == LogicalKeyboardKey.arrowRight || key == LogicalKeyboardKey.numpad6) {
      widget.controller.close();
      widget.onExitRight();
      return KeyEventResult.handled;
    }
    if (InputNav.isSelect(key)) {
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
    required bool isFocused,
  }) {
    return MouseRegion(
      cursor: SystemMouseCursors.click,
      onEnter: (_) => setState(() => _mouseHoverRow = 0),
      child: GestureDetector(
        onTap: () {
          widget.controller.close();
          widget.onOpenProfiles();
        },
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 6, horizontal: 6),
          decoration: BoxDecoration(
            color: isFocused ? AppColors.focusBackground : Colors.transparent,
            borderRadius: BorderRadius.circular(AppSizes.posterRadius),
            border: Border.all(
              color: isFocused ? AppColors.accentBlue : Colors.transparent,
              width: AppSizes.focusBorderWidth,
            ),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.start,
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
                    fontWeight: FontWeight.w500,
                    fontSize: 14,
                  ),
                ),
              ),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    widget.profileName,
                    overflow: TextOverflow.ellipsis,
                    style: AppTypography.rowTitle,
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final bool isDrawerOpen = widget.controller.tvDrawerOpen;

    final open = widget.controller.tvDrawerOpen;
    final w = open ? AppScale.dp(context, AppSizes.sidebarWidth) : 0.0;
    final itemH = AppScale.dp(context, 46.0);
    final circleSize = AppScale.dp(context, 38.0);
    final iconSize = AppScale.dp(context, 22.0);


    return Focus(
      focusNode: _drawerFocusNode,
      onKeyEvent: _handleDrawerKey,
      child: MouseRegion(
        onExit: (_) {
          setState(() => _mouseHoverRow = null);
          widget.controller.close();
         },

        child: AnimatedContainer(
          duration: const Duration(milliseconds: 170),
          curve: Curves.easeOutCubic,
          width: w,
          clipBehavior: Clip.hardEdge,
          decoration: BoxDecoration(
            color: AppColors.background,
            border: w > 0
                ? const Border(
                    right: BorderSide(color: AppColors.border, width: 0.7),
                  )
                : null,
          ),
          child: w == 0
              ? const SizedBox.shrink()
              : OverflowBox(
                  minWidth: w,
                  maxWidth: w,
                  alignment: Alignment.centerLeft,
                  child: Padding(
                  padding: const EdgeInsets.symmetric(
                    vertical: 20,
                    horizontal: 10,
                  ),
                  child: Column(
                    children: [
                      _buildProfileItem(
                        isFocused: (isDrawerOpen && widget.controller.focusedRow == 0) || _mouseHoverRow == 0
                      ),
                      Expanded(
                        child: Center(
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: List.generate(appNavItems.length, (index) {
                              final item = appNavItems[index];
                              final isSelected = widget.selectedIndex == index;
                              final rowIdx = index + 1;
                              final isFocused = (isDrawerOpen && widget.controller.focusedRow == rowIdx) || _mouseHoverRow == rowIdx;

                              return Padding(
                                padding:
                                    const EdgeInsets.symmetric(vertical: 4),
                                child: MouseRegion(
                                  cursor: SystemMouseCursors.click,
                                  onEnter: (_) => setState(() => _mouseHoverRow = rowIdx),
                                  child: GestureDetector(
                                    onTap: () {
                                      widget.controller.close();
                                      widget.onSelect(index);
                                    },
                                    child: Container(
                                      height: itemH,
                                      padding: const EdgeInsets.symmetric(horizontal: 12),
                                      decoration: BoxDecoration(
                                        color: isFocused
                                            ? AppColors.focusBackground
: Colors.transparent,
borderRadius: BorderRadius.circular(AppSizes.posterRadius),
border: Border.all(
  color: isFocused ? AppColors.accentBlue : Colors.transparent,
  width: AppSizes.focusBorderWidth,
),
),
child: Row(
mainAxisAlignment: MainAxisAlignment.start,
children: [
Container(
width:
circleSize,
height:
circleSize,
decoration: BoxDecoration(
color: isSelected
? AppColors.accentBlue
: Colors.transparent,
shape: BoxShape.circle,
),
child: Icon(
item.icon,
size: iconSize,
color: AppColors.textPrimary,
),
),
const SizedBox(width: 12),
Expanded(
child: Text(
item.label,
overflow: TextOverflow.ellipsis,
style: AppTypography.rowTitle,
),
),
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
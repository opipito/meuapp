import 'dart:io';
import 'dart:ui';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:media_kit/media_kit.dart';
import 'package:window_manager/window_manager.dart';
import 'theme/app_theme.dart';
import 'widgets/sidebar_nav.dart';
import 'widgets/app_startup_splash.dart';
import 'screens/home_screen.dart';
import 'screens/search_discover_screen.dart';
import 'screens/catalog_screen.dart';
import 'screens/live_tv_screen.dart';
import 'screens/library_screen.dart';
import 'screens/profiles_screen.dart';
import 'services/api_service.dart';
import 'services/app_prefs.dart';
import 'utils/input_nav.dart';


bool get isWindowsDesktop => !kIsWeb && Platform.isWindows;

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await AppPrefs.load();
  ApiService.warmUpAddon();
  if (isWindowsDesktop) {
    MediaKit.ensureInitialized();
    await windowManager.ensureInitialized();
  }
  runApp(const MeuApp());
}

class MeuApp extends StatelessWidget {
  const MeuApp({super.key});

  static final GlobalKey<NavigatorState> navigatorKey =
      GlobalKey<NavigatorState>();

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      navigatorKey: navigatorKey,
      title: 'MeuApp',
      debugShowCheckedModeBanner: false,
      scrollBehavior: const MaterialScrollBehavior().copyWith(
        dragDevices: {
          PointerDeviceKind.touch,
          PointerDeviceKind.mouse,
          PointerDeviceKind.trackpad,
          PointerDeviceKind.stylus,
        },
      ),
      shortcuts: <ShortcutActivator, Intent>{
        ...WidgetsApp.defaultShortcuts,
        const SingleActivator(LogicalKeyboardKey.numpad4): const DirectionalFocusIntent(TraversalDirection.left),
        const SingleActivator(LogicalKeyboardKey.numpad8): const DirectionalFocusIntent(TraversalDirection.up),
        const SingleActivator(LogicalKeyboardKey.numpad6): const DirectionalFocusIntent(TraversalDirection.right),
        const SingleActivator(LogicalKeyboardKey.numpad2): const DirectionalFocusIntent(TraversalDirection.down),
      },
      theme: AppTheme.darkTheme,
      builder: (context, child) {
        return Focus(
          onKeyEvent: (node, event) {
            if (event is KeyDownEvent &&
                event.logicalKey == LogicalKeyboardKey.escape) {
              final nav = navigatorKey.currentState;
              if (nav != null && nav.canPop()) {
                nav.maybePop();
                return KeyEventResult.handled;
              }
            }
            return KeyEventResult.ignored;
          },
          child: child ?? const SizedBox.shrink(),
        );
      },
          home: const AppStartupSplash(child: AppShell()),
    );
  }
}

class AppShell extends StatefulWidget {
  const AppShell({super.key});

  @override
  State<AppShell> createState() => _AppShellState();
}

class _AppShellState extends State<AppShell> {
  // 0: Pesquisar, 1: Início (padrão), 2: Catálogo, 3: Ao Vivo, 4: Favoritos
  int _selectedIndex = 1;
  String _currentProfile = 'Principal';

  bool _isFullScreen = false;
    bool _hideCursor = false;
  final SidebarNavController _sidebarController = SidebarNavController();
  final FocusNode _pageFocusNode = FocusNode();

  @override
  void dispose() {
    _sidebarController.dispose();
    _pageFocusNode.dispose();
    super.dispose();
  }

  Future<void> _toggleFullScreen() async {
    if (!isWindowsDesktop) return;
    final next = !_isFullScreen;
    await windowManager.setFullScreen(next);
    if (!mounted) return;
    setState(() => _isFullScreen = next);
    _focusCurrentPage();
  }

  void _openSidebarAtHome() => _sidebarController.openAtHome();

  void _focusCurrentPage() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      if (_pageFocusNode.canRequestFocus) {
        _pageFocusNode.requestFocus();
      } else {
        FocusScope.of(context).nextFocus();
      }
    });
  }

  void _openProfiles() {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => ProfilesScreen(
          currentProfile: _currentProfile,
          onSelectProfile: (name) => setState(() => _currentProfile = name),
        ),
      ),
    );
  }

  Future<void> _handleBackOrEscape() async {
    if (_selectedIndex != 1) {
      _sidebarController.close();
      setState(() => _selectedIndex = 1);
      _focusCurrentPage();
      return;
    }

    final shouldExit = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: AppColors.backgroundElevated,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
          side: const BorderSide(color: AppColors.border),
        ),
        title: const Text(
          'Sair do MeuApp?',
          style: AppTypography.rowTitle,
        ),
        content: const Text(
          'Deseja realmente fechar o aplicativo?',
          style: AppTypography.synopsis,
        ),
        actions: [
          TextButton(
            autofocus: true,
            onPressed: () => Navigator.of(ctx).pop(false),
            child: const Text(
              'Cancelar',
              style: TextStyle(color: AppColors.textPrimary),
            ),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.accentBlue,
              foregroundColor: Colors.white,
            ),
            onPressed: () => Navigator.of(ctx).pop(true),
            child: const Text('Sair'),
          ),
        ],
      ),
    );

    if (shouldExit == true) {
      if (isWindowsDesktop) {
        await windowManager.close();
      } else {
        SystemNavigator.pop();
      }
    }
  }

        Widget _buildActivePage() {
    switch (_selectedIndex) {
      case 0:
        return SearchDiscoverScreen(
          isTvMode: true,
          onOpenSidebar: _openSidebarAtHome,
          contentFocusNode: _pageFocusNode,
        );
      case 2:
        return const CatalogScreen();
      case 3:
        return const LiveTvScreen();
      default:
        return const LibraryScreen();
    }
  }
  void _onMouseMove(PointerEvent e, double w) {
    InputNav.lastPointerPos = e.position;
    if (_hideCursor) {
      setState(() => _hideCursor = false);
      if (!InputNav.isPlayerActive) {
        FocusManager.instance.primaryFocus?.unfocus();
      }
    }
    if (!_sidebarController.tvDrawerOpen && e.position.dx <= w * 0.05) {
      _sidebarController.openAtHome();
    }
  }
  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;
    final isMobile = screenWidth < 680;
    final shell = isMobile ? _buildMobileShell() : _buildDesktopTvShell();

    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) _handleBackOrEscape();
      },
            child: CallbackShortcuts(
        bindings: {
          const SingleActivator(LogicalKeyboardKey.escape): _handleBackOrEscape,
        },
        child: Focus(
          onKeyEvent: _onShellKey,
          child: MouseRegion(
            cursor: _hideCursor ? SystemMouseCursors.none : MouseCursor.defer,
            onHover: (e) => _onMouseMove(e, screenWidth),
            child: shell,
          ),
        ),
      ),
    );
  }
  KeyEventResult _onShellKey(FocusNode node, KeyEvent event) {
    if (event is KeyDownEvent) {
      final k = event.logicalKey;
      if (InputNav.isDirection(k)) {
        if (!_hideCursor) {
          setState(() => _hideCursor = true);
        }
        final hasFocus = FocusManager.instance.primaryFocus != null;
        if (!InputNav.isPlayerActive) {
          if (!hasFocus) {
            if (InputNav.focusNearest(context)) {
              return KeyEventResult.handled;
            }
          }
          if (InputNav.isLeft(k)) {
            if (_selectedIndex != 1) {
              if (!_sidebarController.tvDrawerOpen) {
                _openSidebarAtHome();
                return KeyEventResult.handled;
              }
            }
          }
        }
      }
    }
    return KeyEventResult.ignored;
  }
  
  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;
    final isMobile = screenWidth < 680;
    final bool effectiveTvMode =
        _isFullScreen || _tvInteractionMode || (!isWindowsDesktop && !isMobile);

    final Widget shell = isMobile
        ? _buildMobileShell(effectiveTvMode)
        : _buildDesktopTvShell(effectiveTvMode);

    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) {
          _handleBackOrEscape();
        }
      },
      child: CallbackShortcuts(
        bindings: {
          const SingleActivator(LogicalKeyboardKey.escape): _handleBackOrEscape,
        },
        child: Focus(
          onKeyEvent: (node, event) {
            if (event is KeyDownEvent) {
              final k = event.logicalKey;
              if (k == LogicalKeyboardKey.arrowUp ||
                  k == LogicalKeyboardKey.arrowDown ||
                  k == LogicalKeyboardKey.arrowLeft ||
                  k == LogicalKeyboardKey.arrowRight) {
                if (!_tvInteractionMode) {
                  setState(() => _tvInteractionMode = true);
                }
                if (k == LogicalKeyboardKey.arrowLeft &&
                    _selectedIndex != 1 &&
                    !_sidebarController.tvDrawerOpen) {
                  _openSidebarAtHome();
                  return KeyEventResult.handled;
                }
              }
            }
            return KeyEventResult.ignored;
          },
          child: Listener(
            onPointerHover: (event) {
              if (!_isFullScreen &&
                  !_sidebarController.tvDrawerOpen && 
                  event.position.dx <= screenWidth * 0.05) {
                _sidebarController.openAtHome();
              }
            },
            child: shell,
          ),
        ),
      ),
    );
  }

  Widget _buildMobileShell(bool effectiveTvMode) {
    final mobileNavIndex = _selectedIndex >= 1 ? _selectedIndex - 1 : 0;

    return Scaffold(
      appBar: AppBar(
        backgroundColor: AppColors.background,
        elevation: 0,
        title: Text(
          appNavItems[_selectedIndex].label,
          style: AppTypography.rowTitle.copyWith(fontSize: 20),
        ),
        actions: [
          IconButton(
            icon: const Icon(
              Icons.search_rounded,
              color: AppColors.textPrimary,
            ),
            onPressed: () => setState(() => _selectedIndex = 0),
          ),
          Padding(
            padding: const EdgeInsets.only(right: 12),
            child: InkWell(
              onTap: _openProfiles,
              borderRadius: BorderRadius.circular(18),
              child: CircleAvatar(
                radius: 15,
                backgroundColor: AppColors.surfaceVariant,
                child: Text(
                  _currentProfile.isNotEmpty
                      ? _currentProfile[0].toUpperCase()
                      : 'P',
                  style: const TextStyle(
                    color: AppColors.textPrimary,
                    fontWeight: FontWeight.w600,
                    fontSize: 12,
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
      body: _buildActivePage(effectiveTvMode),
      bottomNavigationBar: NavigationBar(
        backgroundColor: AppColors.surface,
        selectedIndex: mobileNavIndex,
        onDestinationSelected: (i) => setState(() => _selectedIndex = i + 1),
        destinations: appNavItems.sublist(1).map((item) {
          return NavigationDestination(
            icon: Icon(item.icon),
            label: item.label,
          );
        }).toList(),
      ),
    );
  }

  Widget _buildDesktopTvShell(bool effectiveTvMode) {
    return Scaffold(
      body: Stack(
        children: [
          Positioned.fill(
            child: Focus(
              focusNode: _pageFocusNode,
              child: _buildActivePage(effectiveTvMode),
            ),
          ),
          Positioned(
            left: 0,
            top: 0,
            bottom: 0,
            child: SidebarNav(
              selectedIndex: _selectedIndex,
              onSelect: (i) {
                setState(() => _selectedIndex = i);
                _focusCurrentPage();
              },
              profileName: _currentProfile,
              onOpenProfiles: _openProfiles,
              controller: _sidebarController,
              onExitRight: _focusCurrentPage,
            ),
          ),
        ],
      ),
    );
}
}
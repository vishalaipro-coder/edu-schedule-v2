import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../core/theme/theme_extensions.dart';
import '../../core/services/auth_service.dart';
import '../../app_router.dart';

/// The main app shell with the custom Stitch-style bottom navigation bar.
/// Wraps all tabbed screens with a consistent bottom nav.
class AppShell extends ConsumerWidget {
  final Widget child;

  const AppShell({super.key, required this.child});

  static const _adminTabs = [
    _NavTab(
      icon: Icons.home,
      filledIcon: Icons.home,
      label: 'HOME',
      route: AppRoutes.dashboard,
    ),
    _NavTab(
      icon: Icons.grid_view,
      filledIcon: Icons.grid_view,
      label: 'SCHEDULE',
      route: AppRoutes.timetable,
    ),
    _NavTab(
      icon: Icons.swap_horiz,
      filledIcon: Icons.swap_horiz,
      label: 'SUBS',
      route: AppRoutes.substitution,
    ),
    _NavTab(
      icon: Icons.groups_outlined,
      filledIcon: Icons.groups,
      label: 'FACULTY',
      route: AppRoutes.faculty,
    ),
    _NavTab(
      icon: Icons.analytics_outlined,
      filledIcon: Icons.analytics,
      label: 'REPORTS',
      route: AppRoutes.reports,
    ),
    _NavTab(
      icon: Icons.settings_outlined,
      filledIcon: Icons.settings,
      label: 'SETTINGS',
      route: AppRoutes.settings,
    ),
  ];

  static const _teacherTabs = [
    _NavTab(
      icon: Icons.home,
      filledIcon: Icons.home,
      label: 'HOME',
      route: AppRoutes.dashboard,
    ),
    _NavTab(
      icon: Icons.grid_view,
      filledIcon: Icons.grid_view,
      label: 'SCHEDULE',
      route: AppRoutes.timetable,
    ),
    _NavTab(
      icon: Icons.event_note_outlined,
      filledIcon: Icons.event_note,
      label: 'LEAVES',
      route: AppRoutes.leaves,
    ),
    _NavTab(
      icon: Icons.settings_outlined,
      filledIcon: Icons.settings,
      label: 'SETTINGS',
      route: AppRoutes.settings,
    ),
  ];

  int _currentIndex(BuildContext context, List<_NavTab> tabs) {
    final location = GoRouterState.of(context).uri.path;
    for (int i = 0; i < tabs.length; i++) {
      if (location == tabs[i].route) return i;
    }
    return 0;
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = context.eduTheme;
    final userAsync = ref.watch(currentUserProvider);

    // Default to teacher tabs while loading or if not an admin
    final tabs = userAsync.valueOrNull?.role == 'admin'
        ? _adminTabs
        : _teacherTabs;
    final currentIdx = _currentIndex(context, tabs);

    return Scaffold(
      backgroundColor: theme.background,
      body: child,
      extendBody: true,
      bottomNavigationBar: Container(
        decoration: BoxDecoration(
          color: theme.surfaceContainerLow,
          borderRadius: BorderRadius.only(
            topLeft: Radius.circular(theme.bottomNavRadius),
            topRight: Radius.circular(theme.bottomNavRadius),
          ),
        ),
        child: SafeArea(
          top: false,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: List.generate(tabs.length, (i) {
                final tab = tabs[i];
                final isActive = i == currentIdx;

                return GestureDetector(
                  onTap: () {
                    if (!isActive) context.go(tab.route);
                  },
                  behavior: HitTestBehavior.opaque,
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 200),
                    padding: EdgeInsets.symmetric(
                      horizontal: isActive ? 16 : 8,
                      vertical: 8,
                    ),
                    decoration: isActive
                        ? BoxDecoration(
                            color: theme.surfaceContainerHigh,
                            borderRadius: BorderRadius.circular(9999),
                          )
                        : null,
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          isActive ? tab.filledIcon : tab.icon,
                          color: isActive
                              ? theme.onSurface
                              : theme.onSurfaceVariant.withValues(alpha: 0.6),
                          size: 24,
                        ),
                        const SizedBox(height: 2),
                        Text(
                          tab.label,
                          style: TextStyle(
                            fontFamily: 'Manrope',
                            fontSize: 10,
                            fontWeight: FontWeight.w500,
                            letterSpacing: 0.5,
                            color: isActive
                                ? theme.onSurface
                                : theme.onSurfaceVariant.withValues(alpha: 0.6),
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              }),
            ),
          ),
        ),
      ),
    );
  }
}

class _NavTab {
  final IconData icon;
  final IconData filledIcon;
  final String label;
  final String route;

  const _NavTab({
    required this.icon,
    required this.filledIcon,
    required this.label,
    required this.route,
  });
}

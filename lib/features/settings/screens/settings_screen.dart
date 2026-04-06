import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../core/theme/theme_extensions.dart';
import '../../../core/theme/theme_provider.dart';
import '../../../core/theme/edu_theme_data.dart';
import '../../../core/services/auth_service.dart';
import '../../../core/services/premium_service.dart';
import '../../../shared/widgets/glass_app_bar.dart';
import '../../../app_router.dart';
import '../../dashboard/providers/dashboard_providers.dart';

/// Settings screen — theme switching, school config, premium, and account.
class SettingsScreen extends ConsumerWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = context.eduTheme;
    final premium = ref.watch(premiumServiceProvider);
    final schoolAsync = ref.watch(schoolStreamProvider);
    final userAsync = ref.watch(currentUserProvider);

    return Scaffold(
      backgroundColor: theme.background,
      body: CustomScrollView(
        slivers: [
          SliverPersistentHeader(
            pinned: true,
            delegate: _SettingsAppBarDelegate(theme: theme),
          ),

          SliverPadding(
            padding: const EdgeInsets.fromLTRB(24, 16, 24, 120),
            sliver: SliverList(
              delegate: SliverChildListDelegate([
                // ─── Account Info Card ───
                userAsync.when(
                  data: (user) => Container(
                    padding: const EdgeInsets.all(24),
                    decoration: BoxDecoration(
                      color: theme.surfaceContainer,
                      borderRadius: BorderRadius.circular(theme.cardRadius),
                    ),
                    child: Row(
                      children: [
                        CircleAvatar(
                          radius: 28,
                          backgroundColor: theme.surfaceContainerHigh,
                          child: Text(
                            user?.name.isNotEmpty == true
                                ? user!.name[0].toUpperCase()
                                : '?',
                            style: TextStyle(
                              fontSize: 24,
                              fontWeight: FontWeight.w800,
                              color: theme.primary,
                            ),
                          ),
                        ),
                        const SizedBox(width: 16),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                user?.name ?? 'User',
                                style: TextStyle(
                                  fontSize: 18,
                                  fontWeight: FontWeight.w700,
                                  color: theme.onSurface,
                                ),
                              ),
                              Text(
                                user?.email ?? '',
                                style: TextStyle(
                                  fontSize: 13,
                                  color: theme.onSurfaceVariant,
                                ),
                              ),
                              const SizedBox(height: 4),
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 10,
                                  vertical: 4,
                                ),
                                decoration: BoxDecoration(
                                  color: theme.primary.withValues(alpha: 0.15),
                                  borderRadius: BorderRadius.circular(9999),
                                ),
                                child: Text(
                                  (user?.role ?? 'user').toUpperCase(),
                                  style: TextStyle(
                                    fontSize: 10,
                                    fontWeight: FontWeight.w700,
                                    color: theme.primary,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                  loading: () => const SizedBox(height: 80),
                  error: (_, __) => const SizedBox(height: 80),
                ),

                const SizedBox(height: 32),

                // ─── Theme Selector ───
                _SectionHeader(theme: theme, title: 'APPEARANCE'),
                const SizedBox(height: 12),
                Container(
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    color: theme.surfaceContainer,
                    borderRadius: BorderRadius.circular(theme.cardRadius),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Theme',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                          color: theme.onSurface,
                        ),
                      ),
                      const SizedBox(height: 16),
                      Row(
                        children: [
                          _ThemeOption(
                            theme: theme,
                            label: 'Dark',
                            isSelected:
                                ref.read(themeProvider.notifier).currentType ==
                                EduThemeType.dark,
                            color: const Color(0xFF1C1B1B),
                            onTap: () => ref
                                .read(themeProvider.notifier)
                                .setTheme(EduThemeType.dark),
                          ),
                          const SizedBox(width: 12),
                          _ThemeOption(
                            theme: theme,
                            label: 'Light',
                            isSelected:
                                ref.read(themeProvider.notifier).currentType ==
                                EduThemeType.light,
                            color: const Color(0xFFF5F0EB),
                            onTap: () => ref
                                .read(themeProvider.notifier)
                                .setTheme(EduThemeType.light),
                          ),
                          const SizedBox(width: 12),
                          _ThemeOption(
                            theme: theme,
                            label: 'Green',
                            isSelected:
                                ref.read(themeProvider.notifier).currentType ==
                                EduThemeType.green,
                            color: const Color(0xFF0A2F1F),
                            onTap: () => ref
                                .read(themeProvider.notifier)
                                .setTheme(EduThemeType.green),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 32),

                // ─── Institution Config ───
                _SectionHeader(theme: theme, title: 'INSTITUTION'),
                const SizedBox(height: 12),

                schoolAsync.when(
                  data: (school) {
                    if (school == null) {
                      return const SizedBox();
                    }
                    return Column(
                      children: [
                        _SettingsItem(
                          theme: theme,
                          icon: Icons.account_balance,
                          title: school.name,
                          subtitle: 'Institution name',
                        ),
                        const SizedBox(height: 8),
                        GestureDetector(
                          onTap: () => context.push(AppRoutes.classDetail),
                          child: _SettingsItem(
                            theme: theme,
                            icon: Icons.qr_code_2,
                            title: 'Join Code: ${school.joinCode}',
                            subtitle: 'Share with faculty to join',
                            trailing: Icon(
                              Icons.chevron_right,
                              color: theme.onSurfaceVariant,
                              size: 20,
                            ),
                          ),
                        ),
                        const SizedBox(height: 8),
                        _SettingsItem(
                          theme: theme,
                          icon: Icons.calendar_today,
                          title: '${school.config.daysOfWeek.length} Day Week',
                          subtitle:
                              '${school.config.maxPeriodsPerDay} periods per day',
                        ),
                      ],
                    );
                  },
                  loading: () => const SizedBox(height: 80),
                  error: (_, __) => const SizedBox(height: 80),
                ),

                const SizedBox(height: 32),

                // ─── Premium Section ───
                _SectionHeader(theme: theme, title: 'SUBSCRIPTION'),
                const SizedBox(height: 12),
                Container(
                  padding: const EdgeInsets.all(24),
                  decoration: BoxDecoration(
                    gradient: premium.isPremium ? theme.accentGradient : null,
                    color: premium.isPremium ? null : theme.surfaceContainer,
                    borderRadius: BorderRadius.circular(theme.cardRadius),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Icon(
                            premium.isPremium ? Icons.diamond : Icons.lock,
                            color: premium.isPremium
                                ? theme.onPrimary
                                : theme.primary,
                            size: 24,
                          ),
                          const SizedBox(width: 12),
                          Text(
                            premium.isPremium ? 'Premium Active' : 'Free Plan',
                            style: TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.w700,
                              color: premium.isPremium
                                  ? theme.onPrimary
                                  : theme.onSurface,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      Text(
                        premium.isPremium
                            ? 'All features unlocked. Thank you!'
                            : 'Upgrade to unlock AI insights, drag-and-drop timetable, bulk CSV import, and more.',
                        style: TextStyle(
                          fontSize: 14,
                          color: premium.isPremium
                              ? theme.onPrimary.withValues(alpha: 0.8)
                              : theme.onSurfaceVariant,
                        ),
                      ),
                      if (!premium.isPremium) ...[
                        const SizedBox(height: 16),
                        GestureDetector(
                          onTap: () {
                            // Will be connected to in-app purchase later
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(
                                content: const Text(
                                  'Coming soon! In-app purchase integration.',
                                ),
                                backgroundColor: theme.surfaceContainer,
                                behavior: SnackBarBehavior.floating,
                              ),
                            );
                          },
                          child: Container(
                            width: double.infinity,
                            padding: const EdgeInsets.symmetric(vertical: 14),
                            decoration: BoxDecoration(
                              gradient: theme.accentGradient,
                              borderRadius: BorderRadius.circular(
                                theme.cardRadius,
                              ),
                            ),
                            child: Center(
                              child: Text(
                                'UPGRADE TO PREMIUM',
                                style: TextStyle(
                                  fontSize: 12,
                                  fontWeight: FontWeight.w700,
                                  letterSpacing: 2.0,
                                  color: theme.onPrimary,
                                ),
                              ),
                            ),
                          ),
                        ),
                      ],
                    ],
                  ),
                ),

                const SizedBox(height: 32),

                // ─── System ───
                _SectionHeader(theme: theme, title: 'SYSTEM & LOGS'),
                const SizedBox(height: 12),
                GestureDetector(
                  onTap: () => context.push(AppRoutes.auditLog),
                  child: _SettingsItem(
                    theme: theme,
                    icon: Icons.history,
                    title: 'Audit Log',
                    subtitle:
                        'View recent system automated assignments and actions',
                    trailing: Icon(
                      Icons.chevron_right,
                      color: theme.onSurfaceVariant,
                      size: 20,
                    ),
                  ),
                ),
                const SizedBox(height: 32),

                // ─── Danger Zone ───
                _SectionHeader(theme: theme, title: 'ACCOUNT'),
                const SizedBox(height: 12),
                GestureDetector(
                  onTap: () async {
                    final confirmed = await showDialog<bool>(
                      context: context,
                      builder: (ctx) => AlertDialog(
                        backgroundColor: theme.surfaceContainer,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(theme.cardRadius),
                        ),
                        title: Text(
                          'Sign Out',
                          style: TextStyle(color: theme.onSurface),
                        ),
                        content: Text(
                          'Are you sure you want to sign out?',
                          style: TextStyle(color: theme.onSurfaceVariant),
                        ),
                        actions: [
                          TextButton(
                            onPressed: () => Navigator.of(ctx).pop(false),
                            child: Text(
                              'Cancel',
                              style: TextStyle(color: theme.onSurfaceVariant),
                            ),
                          ),
                          TextButton(
                            onPressed: () => Navigator.of(ctx).pop(true),
                            child: Text(
                              'Sign Out',
                              style: TextStyle(color: theme.error),
                            ),
                          ),
                        ],
                      ),
                    );

                    if (confirmed == true) {
                      await ref.read(authServiceProvider).signOut();
                      if (context.mounted) {
                        context.go(AppRoutes.welcome);
                      }
                    }
                  },
                  child: Container(
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      color: theme.errorContainer.withValues(alpha: 0.1),
                      borderRadius: BorderRadius.circular(theme.cardRadius),
                      border: Border.all(
                        color: theme.error.withValues(alpha: 0.2),
                      ),
                    ),
                    child: Row(
                      children: [
                        Icon(Icons.logout, color: theme.error, size: 20),
                        const SizedBox(width: 16),
                        Text(
                          'Sign Out',
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w600,
                            color: theme.error,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ]),
            ),
          ),
        ],
      ),
    );
  }
}

// ─── Helper Widgets ───

class _SectionHeader extends StatelessWidget {
  final dynamic theme;
  final String title;
  const _SectionHeader({required this.theme, required this.title});

  @override
  Widget build(BuildContext context) {
    return Text(
      title,
      style: TextStyle(
        fontSize: 10,
        fontWeight: FontWeight.w800,
        letterSpacing: 2.0,
        color: theme.onSurfaceVariant,
      ),
    );
  }
}

class _ThemeOption extends StatelessWidget {
  final dynamic theme;
  final String label;
  final bool isSelected;
  final Color color;
  final VoidCallback onTap;

  const _ThemeOption({
    required this.theme,
    required this.label,
    required this.isSelected,
    required this.color,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: GestureDetector(
        onTap: onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: isSelected
                ? theme.surfaceContainerHigh
                : theme.surfaceContainerLow,
            borderRadius: BorderRadius.circular(16),
            border: isSelected
                ? Border.all(color: theme.primary, width: 2)
                : null,
          ),
          child: Column(
            children: [
              Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  color: color,
                  shape: BoxShape.circle,
                  border: Border.all(
                    color: theme.outlineVariant.withValues(alpha: 0.3),
                    width: 2,
                  ),
                ),
              ),
              const SizedBox(height: 8),
              Text(
                label,
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
                  color: isSelected ? theme.primary : theme.onSurfaceVariant,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _SettingsItem extends StatelessWidget {
  final dynamic theme;
  final IconData icon;
  final String title;
  final String subtitle;
  final Widget? trailing;

  const _SettingsItem({
    required this.theme,
    required this.icon,
    required this.title,
    required this.subtitle,
    this.trailing,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: theme.surfaceContainer,
        borderRadius: BorderRadius.circular(theme.cardRadius),
      ),
      child: Row(
        children: [
          Icon(icon, size: 22, color: theme.primary),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: TextStyle(
                    fontWeight: FontWeight.w600,
                    color: theme.onSurface,
                  ),
                ),
                Text(
                  subtitle,
                  style: TextStyle(fontSize: 12, color: theme.onSurfaceVariant),
                ),
              ],
            ),
          ),
          if (trailing != null) trailing!,
        ],
      ),
    );
  }
}

class _SettingsAppBarDelegate extends SliverPersistentHeaderDelegate {
  final dynamic theme;
  _SettingsAppBarDelegate({required this.theme});

  @override
  double get maxExtent => 100;
  @override
  double get minExtent => 100;

  @override
  Widget build(
    BuildContext context,
    double shrinkOffset,
    bool overlapsContent,
  ) {
    return GlassAppBar(
      title: 'Settings',
      leadingIcon: Icons.settings,
      actions: [const NotificationBell()],
    );
  }

  @override
  bool shouldRebuild(covariant SliverPersistentHeaderDelegate oldDelegate) =>
      true;
}

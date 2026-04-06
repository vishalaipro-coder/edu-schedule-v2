import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../core/theme/theme_extensions.dart';
import '../../../shared/widgets/glass_app_bar.dart';
import '../../../core/services/auth_service.dart';
import '../../../app_router.dart';
import '../providers/dashboard_providers.dart';
import '../../substitution/providers/substitution_providers.dart';
import '../../leaves/providers/leave_providers.dart';

/// Admin Dashboard — wired to live Firestore data.
class DashboardScreen extends ConsumerWidget {
  const DashboardScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = context.eduTheme;
    final schoolAsync = ref.watch(schoolStreamProvider);
    final teachersAsync = ref.watch(teachersStreamProvider);
    final pendingLeavesAsync = ref.watch(pendingLeavesStreamProvider);
    final unassignedSubsAsync = ref.watch(unassignedSubstitutionsProvider);
    final userAsync = ref.watch(currentUserProvider);

    return Scaffold(
      backgroundColor: theme.background,
      body: CustomScrollView(
        slivers: [
          // ─── Glass App Bar ───
          SliverPersistentHeader(
            pinned: true,
            delegate: _DashAppBarDelegate(theme: theme),
          ),

          // ─── Greeting ───
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(24, 16, 24, 0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  userAsync.when(
                    data: (user) => Text(
                      'Welcome, ${user?.name ?? "Admin"} 👋',
                      style: TextStyle(
                        fontSize: 28,
                        fontWeight: FontWeight.w800,
                        letterSpacing: -0.02 * 28,
                        color: theme.onSurface,
                      ),
                    ),
                    loading: () => Text(
                      'Welcome...',
                      style: TextStyle(
                        fontSize: 28,
                        fontWeight: FontWeight.w800,
                        color: theme.onSurface,
                      ),
                    ),
                    error: (_, __) => const SizedBox(),
                  ),
                  const SizedBox(height: 4),
                  schoolAsync.when(
                    data: (school) => Text(
                      school?.name ?? 'Your Institution',
                      style: TextStyle(
                        fontSize: 14,
                        color: theme.onSurfaceVariant,
                      ),
                    ),
                    loading: () => const SizedBox(),
                    error: (_, __) => const SizedBox(),
                  ),
                ],
              ),
            ),
          ),

          // ─── Bento Analytics Grid ───
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(24, 24, 24, 0),
            sliver: SliverToBoxAdapter(
              child: Column(
                children: [
                  // Row 1: Faculty + Pending Leaves
                  Row(
                    children: [
                      Expanded(
                        child: teachersAsync.when(
                          data: (teachers) => _BentoCard(
                            theme: theme,
                            label: 'TOTAL FACULTY',
                            value: '${teachers.length}',
                            icon: Icons.groups,
                            subtext:
                                '${teachers.where((t) => t.status == "active").length} active',
                          ),
                          loading: () => _BentoCard(
                            theme: theme,
                            label: 'TOTAL FACULTY',
                            value: '—',
                            icon: Icons.groups,
                          ),
                          error: (_, __) => _BentoCard(
                            theme: theme,
                            label: 'TOTAL FACULTY',
                            value: '!',
                            icon: Icons.groups,
                          ),
                        ),
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        child: pendingLeavesAsync.when(
                          data: (leaves) => _BentoCard(
                            theme: theme,
                            label: 'PENDING LEAVES',
                            value: '${leaves.length}',
                            icon: Icons.event_busy,
                            highlight: leaves.isNotEmpty,
                            subtext: leaves.isNotEmpty
                                ? 'Requires attention'
                                : 'All clear',
                          ),
                          loading: () => _BentoCard(
                            theme: theme,
                            label: 'PENDING LEAVES',
                            value: '—',
                            icon: Icons.event_busy,
                          ),
                          error: (_, __) => _BentoCard(
                            theme: theme,
                            label: 'PENDING LEAVES',
                            value: '!',
                            icon: Icons.event_busy,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),

                  // Row 2: Unassigned Substitutions + Periods
                  Row(
                    children: [
                      Expanded(
                        child: unassignedSubsAsync.when(
                          data: (subs) => _BentoCard(
                            theme: theme,
                            label: 'OPEN SLOTS',
                            value: '${subs.length}',
                            icon: Icons.swap_horiz,
                            highlight: subs.isNotEmpty,
                            subtext: subs.isNotEmpty
                                ? 'Needs substitutes'
                                : 'All assigned',
                          ),
                          loading: () => _BentoCard(
                            theme: theme,
                            label: 'OPEN SLOTS',
                            value: '—',
                            icon: Icons.swap_horiz,
                          ),
                          error: (_, __) => _BentoCard(
                            theme: theme,
                            label: 'OPEN SLOTS',
                            value: '!',
                            icon: Icons.swap_horiz,
                          ),
                        ),
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        child: schoolAsync.when(
                          data: (school) => _BentoCard(
                            theme: theme,
                            label: 'PERIODS/DAY',
                            value: '${school?.config.maxPeriodsPerDay ?? 8}',
                            icon: Icons.access_time,
                            subtext:
                                '${school?.config.daysOfWeek.length ?? 5} day week',
                          ),
                          loading: () => _BentoCard(
                            theme: theme,
                            label: 'PERIODS/DAY',
                            value: '—',
                            icon: Icons.access_time,
                          ),
                          error: (_, __) => _BentoCard(
                            theme: theme,
                            label: 'PERIODS/DAY',
                            value: '!',
                            icon: Icons.access_time,
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),

          // ─── Quick Actions ───
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(24, 32, 24, 12),
              child: Text(
                'Quick Actions',
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.w700,
                  color: theme.onSurface,
                ),
              ),
            ),
          ),

          SliverPadding(
            padding: const EdgeInsets.symmetric(horizontal: 24),
            sliver: SliverToBoxAdapter(
              child: Row(
                children: [
                  _QuickAction(
                    theme: theme,
                    icon: Icons.person_add,
                    label: 'Add Faculty',
                    onTap: () => context.go(AppRoutes.faculty),
                  ),
                  const SizedBox(width: 12),
                  _QuickAction(
                    theme: theme,
                    icon: Icons.event_note,
                    label: 'Manage Leaves',
                    onTap: () => context.push(AppRoutes.leaves),
                  ),
                  const SizedBox(width: 12),
                  _QuickAction(
                    theme: theme,
                    icon: Icons.qr_code_2,
                    label: 'Share QR',
                    onTap: () => context.push(AppRoutes.classDetail),
                  ),
                ],
              ),
            ),
          ),

          // ─── Pending Leave Alerts ───
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(24, 32, 24, 12),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'Pending Approvals',
                    style: TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.w700,
                      color: theme.onSurface,
                    ),
                  ),
                  GestureDetector(
                    onTap: () => context.push(AppRoutes.leaves),
                    child: Text(
                      'VIEW ALL',
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                        letterSpacing: 1.0,
                        color: theme.primary,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),

          pendingLeavesAsync.when(
            loading: () => const SliverToBoxAdapter(
              child: Center(
                child: Padding(
                  padding: EdgeInsets.all(32),
                  child: CircularProgressIndicator(),
                ),
              ),
            ),
            error: (_, __) => const SliverToBoxAdapter(child: SizedBox()),
            data: (leaves) {
              if (leaves.isEmpty) {
                return SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 24,
                      vertical: 16,
                    ),
                    child: Container(
                      padding: const EdgeInsets.all(24),
                      decoration: BoxDecoration(
                        color: theme.surfaceContainer,
                        borderRadius: BorderRadius.circular(theme.cardRadius),
                      ),
                      child: Row(
                        children: [
                          Icon(
                            Icons.check_circle,
                            color: theme.primary,
                            size: 24,
                          ),
                          const SizedBox(width: 16),
                          Text(
                            'No pending approvals',
                            style: TextStyle(
                              color: theme.onSurfaceVariant,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                );
              }

              return SliverPadding(
                padding: const EdgeInsets.symmetric(horizontal: 24),
                sliver: SliverList.builder(
                  itemCount: leaves.length > 3 ? 3 : leaves.length,
                  itemBuilder: (context, index) {
                    final leave = leaves[index];
                    return Padding(
                      padding: const EdgeInsets.only(bottom: 8),
                      child: Container(
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: theme.surfaceContainer,
                          borderRadius: BorderRadius.circular(theme.cardRadius),
                        ),
                        child: Row(
                          children: [
                            CircleAvatar(
                              radius: 20,
                              backgroundColor: theme.surfaceContainerHigh,
                              child: Text(
                                leave.teacherName.isNotEmpty
                                    ? leave.teacherName[0]
                                    : '?',
                                style: TextStyle(
                                  fontWeight: FontWeight.w700,
                                  color: theme.primary,
                                ),
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    leave.teacherName,
                                    style: TextStyle(
                                      fontWeight: FontWeight.w600,
                                      color: theme.onSurface,
                                    ),
                                  ),
                                  Text(
                                    leave.reason,
                                    style: TextStyle(
                                      fontSize: 13,
                                      color: theme.onSurfaceVariant,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 12,
                                vertical: 6,
                              ),
                              decoration: BoxDecoration(
                                color: theme.error.withValues(alpha: 0.15),
                                borderRadius: BorderRadius.circular(9999),
                              ),
                              child: Text(
                                'PENDING',
                                style: TextStyle(
                                  fontSize: 10,
                                  fontWeight: FontWeight.w700,
                                  color: theme.error,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                ),
              );
            },
          ),

          // ─── System Insights ───
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(24, 32, 24, 12),
              child: Text(
                'System Insights',
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.w700,
                  color: theme.onSurface,
                ),
              ),
            ),
          ),

          SliverPadding(
            padding: const EdgeInsets.fromLTRB(24, 0, 24, 120),
            sliver: SliverToBoxAdapter(
              child: Container(
                padding: const EdgeInsets.all(24),
                decoration: BoxDecoration(
                  color: theme.surfaceContainerLow,
                  borderRadius: BorderRadius.circular(theme.cardRadius),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          'INFRASTRUCTURE STATUS',
                          style: TextStyle(
                            fontSize: 10,
                            fontWeight: FontWeight.w700,
                            letterSpacing: 2.0,
                            color: theme.onSurfaceVariant,
                          ),
                        ),
                        Row(
                          children: [
                            Container(
                              width: 8,
                              height: 8,
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                color: theme.primary,
                              ),
                            ),
                            const SizedBox(width: 6),
                            Text(
                              'ONLINE',
                              style: TextStyle(
                                fontSize: 10,
                                fontWeight: FontWeight.w700,
                                color: theme.primary,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    _InsightRow(
                      theme: theme,
                      label: 'Firebase Auth',
                      value: 'Connected',
                    ),
                    const SizedBox(height: 8),
                    _InsightRow(
                      theme: theme,
                      label: 'Cloud Firestore',
                      value: 'Syncing',
                    ),
                    const SizedBox(height: 8),
                    _InsightRow(
                      theme: theme,
                      label: 'Substitution Engine',
                      value: 'Ready',
                    ),
                    const SizedBox(height: 8),
                    schoolAsync.when(
                      data: (school) => _InsightRow(
                        theme: theme,
                        label: 'Join Code',
                        value: school?.joinCode ?? '—',
                      ),
                      loading: () => _InsightRow(
                        theme: theme,
                        label: 'Join Code',
                        value: 'Loading...',
                      ),
                      error: (_, __) => _InsightRow(
                        theme: theme,
                        label: 'Join Code',
                        value: 'Error',
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// ─── Helper Widgets ───

class _BentoCard extends StatelessWidget {
  final dynamic theme;
  final String label;
  final String value;
  final IconData icon;
  final bool highlight;
  final String? subtext;

  const _BentoCard({
    required this.theme,
    required this.label,
    required this.value,
    required this.icon,
    this.highlight = false,
    this.subtext,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: theme.surfaceContainer,
        borderRadius: BorderRadius.circular(theme.cardRadius),
        border: highlight
            ? Border.all(color: theme.error.withValues(alpha: 0.3), width: 1)
            : null,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(
            icon,
            size: 28,
            color: highlight ? theme.error : theme.onSurfaceVariant,
          ),
          const SizedBox(height: 16),
          Text(
            label,
            style: TextStyle(
              fontSize: 10,
              fontWeight: FontWeight.w700,
              letterSpacing: 1.0,
              color: theme.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            value,
            style: TextStyle(
              fontSize: 36,
              fontWeight: FontWeight.w800,
              letterSpacing: -0.02 * 36,
              color: highlight ? theme.error : theme.onSurface,
            ),
          ),
          if (subtext != null) ...[
            const SizedBox(height: 4),
            Text(
              subtext!,
              style: TextStyle(fontSize: 12, color: theme.onSurfaceVariant),
            ),
          ],
        ],
      ),
    );
  }
}

class _QuickAction extends StatelessWidget {
  final dynamic theme;
  final IconData icon;
  final String label;
  final VoidCallback? onTap;

  const _QuickAction({
    required this.theme,
    required this.icon,
    required this.label,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: GestureDetector(
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 20),
          decoration: BoxDecoration(
            color: theme.surfaceContainerLow,
            borderRadius: BorderRadius.circular(theme.cardRadius),
          ),
          child: Column(
            children: [
              Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                  color: theme.surfaceContainerHigh,
                  shape: BoxShape.circle,
                ),
                child: Icon(icon, color: theme.primary, size: 22),
              ),
              const SizedBox(height: 10),
              Text(
                label,
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  color: theme.onSurface,
                ),
                textAlign: TextAlign.center,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _InsightRow extends StatelessWidget {
  final dynamic theme;
  final String label;
  final String value;

  const _InsightRow({
    required this.theme,
    required this.label,
    required this.value,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(label, style: TextStyle(fontSize: 14, color: theme.onSurface)),
        Row(
          children: [
            Container(
              width: 6,
              height: 6,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: theme.primary,
              ),
            ),
            const SizedBox(width: 8),
            Text(
              value,
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w600,
                color: theme.primary,
              ),
            ),
          ],
        ),
      ],
    );
  }
}

class _DashAppBarDelegate extends SliverPersistentHeaderDelegate {
  final dynamic theme;
  _DashAppBarDelegate({required this.theme});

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
      title: 'EduSchedule',
      leadingIcon: Icons.account_balance,
      actions: [const NotificationBell()],
    );
  }

  @override
  bool shouldRebuild(covariant SliverPersistentHeaderDelegate oldDelegate) =>
      true;
}

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/theme/theme_extensions.dart';
import '../../../shared/widgets/glass_app_bar.dart';
import '../../../shared/models/models.dart';
import '../../../app_router.dart';
import '../providers/faculty_providers.dart';
import 'package:go_router/go_router.dart';
import '../widgets/faculty_form_modal.dart';

/// Faculty Directory screen — now wired to live Firestore data.
class FacultyScreen extends ConsumerWidget {
  const FacultyScreen({super.key});

  void _showAddModal(BuildContext context) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => const FacultyFormModal(),
    );
  }

  void _showEditModal(BuildContext context, Teacher teacher) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => FacultyFormModal(existingTeacher: teacher),
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = context.eduTheme;
    final teachersAsync = ref.watch(facultyListProvider);

    return Scaffold(
      backgroundColor: theme.background,
      body: CustomScrollView(
        slivers: [
          // ─── Glass App Bar ───
          SliverPersistentHeader(
            pinned: true,
            delegate: _FacultyAppBarDelegate(theme: theme),
          ),

          // ─── Editorial Header ───
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(24, 16, 24, 0),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'ACADEMIC STAFF',
                        style: TextStyle(
                          fontSize: 10,
                          fontWeight: FontWeight.w700,
                          letterSpacing: 1.0,
                          color: theme.onSurfaceVariant,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        'The Registry',
                        style: TextStyle(
                          fontSize: 40,
                          fontWeight: FontWeight.w800,
                          letterSpacing: -0.02 * 40,
                          color: theme.onSurface,
                        ),
                      ),
                    ],
                  ),
                  GestureDetector(
                    onTap: () => _showAddModal(context),
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 24,
                        vertical: 12,
                      ),
                      decoration: BoxDecoration(
                        gradient: theme.accentGradient,
                        borderRadius: BorderRadius.circular(theme.cardRadius),
                        boxShadow: [
                          BoxShadow(
                            color: theme.shadowColor,
                            blurRadius: 16,
                            offset: const Offset(0, 8),
                          ),
                        ],
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(Icons.add, size: 16, color: theme.onPrimary),
                          const SizedBox(width: 6),
                          Text(
                            'NEW STAFF',
                            style: TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w700,
                              color: theme.onPrimary,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),

          // ─── Faculty Overview Stats ───
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(24, 24, 24, 0),
            sliver: SliverToBoxAdapter(
              child: teachersAsync.when(
                loading: () => _buildStatsCard(theme, 0, 0, 0),
                error: (_, __) => _buildStatsCard(theme, 0, 0, 0),
                data: (teachers) {
                  final active = teachers
                      .where((t) => t.status == 'active')
                      .length;
                  final onLeave = teachers
                      .where((t) => t.status == 'on_leave')
                      .length;
                  return _buildStatsCard(
                    theme,
                    teachers.length,
                    active,
                    onLeave,
                  );
                },
              ),
            ),
          ),

          // ─── Faculty List ───
          teachersAsync.when(
            loading: () => const SliverToBoxAdapter(
              child: Center(
                child: Padding(
                  padding: EdgeInsets.all(64),
                  child: CircularProgressIndicator(),
                ),
              ),
            ),
            error: (e, _) => SliverToBoxAdapter(
              child: Center(
                child: Padding(
                  padding: const EdgeInsets.all(64),
                  child: Text('Error: $e'),
                ),
              ),
            ),
            data: (teachers) {
              if (teachers.isEmpty) {
                return SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.all(64),
                    child: Center(
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            Icons.groups,
                            size: 64,
                            color: theme.onSurfaceVariant.withValues(
                              alpha: 0.3,
                            ),
                          ),
                          const SizedBox(height: 16),
                          Text(
                            'No Faculty Added Yet',
                            style: TextStyle(
                              fontSize: 20,
                              fontWeight: FontWeight.w700,
                              color: theme.onSurface,
                            ),
                          ),
                          const SizedBox(height: 8),
                          Text(
                            'Tap "NEW STAFF" to add your first educator.',
                            style: TextStyle(color: theme.onSurfaceVariant),
                          ),
                        ],
                      ),
                    ),
                  ),
                );
              }

              // Featured card for the first teacher
              return SliverPadding(
                padding: const EdgeInsets.fromLTRB(24, 16, 24, 120),
                sliver: SliverList.builder(
                  itemCount: teachers.length,
                  itemBuilder: (context, index) {
                    final teacher = teachers[index];
                    if (index == 0) {
                      return Padding(
                        padding: const EdgeInsets.only(bottom: 16),
                        child: _FeaturedFacultyCard(
                          theme: theme,
                          teacher: teacher,
                          onEdit: () => _showEditModal(context, teacher),
                        ),
                      );
                    }
                    return Padding(
                      padding: const EdgeInsets.only(bottom: 12),
                      child: _FacultyListItem(
                        theme: theme,
                        teacher: teacher,
                        onTap: () => _showEditModal(context, teacher),
                      ),
                    );
                  },
                ),
              );
            },
          ),
        ],
      ),
    );
  }

  Widget _buildStatsCard(dynamic theme, int total, int active, int onLeave) {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: theme.surfaceContainerLow,
        borderRadius: BorderRadius.circular(theme.cardRadius),
        border: Border(
          left: BorderSide(
            color: theme.primary.withValues(alpha: 0.2),
            width: 4,
          ),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(Icons.analytics, size: 36, color: theme.primary),
          const SizedBox(height: 16),
          Text(
            'FACULTY OVERVIEW',
            style: TextStyle(
              fontSize: 10,
              fontWeight: FontWeight.w700,
              letterSpacing: 2.0,
              color: theme.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: 16),
          _StatRow(theme: theme, label: 'Total Educators', value: '$total'),
          const SizedBox(height: 12),
          _StatRow(
            theme: theme,
            label: 'Active',
            value: '$active',
            valueColor: theme.primary,
          ),
          const SizedBox(height: 12),
          _StatRow(
            theme: theme,
            label: 'On Leave',
            value: '$onLeave',
            valueColor: theme.error,
          ),
          const SizedBox(height: 24),
          ClipRRect(
            borderRadius: BorderRadius.circular(9999),
            child: LinearProgressIndicator(
              value: total > 0 ? active / total : 0,
              minHeight: 8,
              backgroundColor: theme.surfaceContainerHighest,
              valueColor: AlwaysStoppedAnimation<Color>(theme.primary),
            ),
          ),
          const SizedBox(height: 8),
          Text(
            total > 0
                ? 'AVAILABILITY: ${((active / total) * 100).toInt()}%'
                : 'NO FACULTY DATA',
            style: TextStyle(
              fontSize: 10,
              letterSpacing: -0.02 * 10,
              color: theme.onSurfaceVariant,
            ),
          ),
        ],
      ),
    );
  }
}

class _FeaturedFacultyCard extends StatelessWidget {
  final dynamic theme;
  final Teacher teacher;
  final VoidCallback onEdit;

  const _FeaturedFacultyCard({
    required this.theme,
    required this.teacher,
    required this.onEdit,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onEdit,
      child: Container(
        padding: const EdgeInsets.all(32),
        decoration: BoxDecoration(
          color: theme.surfaceContainer,
          borderRadius: BorderRadius.circular(theme.cardRadius),
        ),
        child: Stack(
          children: [
            Positioned(
              top: 0,
              right: 0,
              child: Opacity(
                opacity: 0.1,
                child: Icon(Icons.science, size: 80, color: theme.onSurface),
              ),
            ),
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  width: 80,
                  height: 80,
                  decoration: BoxDecoration(
                    color: theme.surfaceContainerHigh,
                    borderRadius: BorderRadius.circular(theme.cardRadius),
                  ),
                  child: Center(
                    child: Text(
                      teacher.name.isNotEmpty
                          ? teacher.name[0].toUpperCase()
                          : '?',
                      style: TextStyle(
                        fontSize: 32,
                        fontWeight: FontWeight.w800,
                        color: theme.primary,
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 24),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        teacher.department?.toUpperCase() ?? 'FACULTY',
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w700,
                          letterSpacing: 2.0,
                          color: theme.primary,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        teacher.name,
                        style: TextStyle(
                          fontSize: 28,
                          fontWeight: FontWeight.w700,
                          color: theme.onSurface,
                        ),
                      ),
                      Text(
                        teacher.subjects.join(', '),
                        style: TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w500,
                          color: theme.onSurfaceVariant,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      const SizedBox(height: 16),
                      Row(
                        children: [
                          _MiniStat(
                            theme: theme,
                            label: 'MAX LOAD',
                            value: '${teacher.maxPeriodsPerWeek} / week',
                          ),
                          const SizedBox(width: 24),
                          _MiniStat(
                            theme: theme,
                            label: 'STATUS',
                            value: teacher.status == 'active'
                                ? 'Active'
                                : 'On Leave',
                            dotColor: teacher.status == 'active'
                                ? theme.primary
                                : theme.error,
                          ),
                        ],
                      ),
                      const SizedBox(height: 16),
                      Row(
                        children: [
                          _ChipButton(
                            label: 'EDIT PROFILE',
                            theme: theme,
                            onTap: onEdit,
                          ),
                          const SizedBox(width: 8),
                          _ChipButton(label: 'SCHEDULE', theme: theme),
                        ],
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _FacultyListItem extends StatelessWidget {
  final dynamic theme;
  final Teacher teacher;
  final VoidCallback onTap;

  const _FacultyListItem({
    required this.theme,
    required this.teacher,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: theme.surfaceContainer,
          borderRadius: BorderRadius.circular(theme.cardRadius),
        ),
        child: Row(
          children: [
            CircleAvatar(
              radius: 24,
              backgroundColor: theme.surfaceContainerHigh,
              child: Text(
                teacher.name.isNotEmpty ? teacher.name[0].toUpperCase() : '?',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w700,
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
                    teacher.name,
                    style: TextStyle(
                      fontWeight: FontWeight.w700,
                      color: theme.onSurface,
                      fontSize: 16,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    teacher.subjects.join(', '),
                    style: TextStyle(
                      fontSize: 13,
                      color: theme.onSurfaceVariant,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ),
            ),
            // Status indicator
            Container(
              width: 8,
              height: 8,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: teacher.status == 'active' ? theme.primary : theme.error,
              ),
            ),
            const SizedBox(width: 12),
            Icon(Icons.chevron_right, color: theme.outlineVariant, size: 20),
          ],
        ),
      ),
    );
  }
}

class _MiniStat extends StatelessWidget {
  final dynamic theme;
  final String label;
  final String value;
  final Color? dotColor;

  const _MiniStat({
    required this.theme,
    required this.label,
    required this.value,
    this.dotColor,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: TextStyle(
            fontSize: 10,
            letterSpacing: 1.0,
            color: theme.onSurfaceVariant,
          ),
        ),
        const SizedBox(height: 4),
        dotColor != null
            ? Row(
                children: [
                  Container(
                    width: 8,
                    height: 8,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: dotColor,
                    ),
                  ),
                  const SizedBox(width: 6),
                  Text(
                    value,
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w700,
                      color: dotColor,
                    ),
                  ),
                ],
              )
            : Text(
                value,
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w700,
                  color: theme.onSurface,
                ),
              ),
      ],
    );
  }
}

class _ChipButton extends StatelessWidget {
  final String label;
  final dynamic theme;
  final VoidCallback? onTap;

  const _ChipButton({required this.label, required this.theme, this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        decoration: BoxDecoration(
          color: theme.surfaceContainerHigh,
          borderRadius: BorderRadius.circular(9999),
        ),
        child: Text(
          label,
          style: TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.w700,
            color: theme.onSurface,
          ),
        ),
      ),
    );
  }
}

class _StatRow extends StatelessWidget {
  final dynamic theme;
  final String label;
  final String value;
  final Color? valueColor;

  const _StatRow({
    required this.theme,
    required this.label,
    required this.value,
    this.valueColor,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(label, style: TextStyle(fontSize: 14, color: theme.onSurface)),
        Text(
          value,
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.w700,
            color: valueColor ?? theme.onSurface,
          ),
        ),
      ],
    );
  }
}

class _FacultyAppBarDelegate extends SliverPersistentHeaderDelegate {
  final dynamic theme;
  _FacultyAppBarDelegate({required this.theme});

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
      title: 'Faculty',
      leadingIcon: Icons.account_balance,
      actions: [
        IconButton(
          onPressed: () => context.push(AppRoutes.facultyBulkImport),
          icon: Icon(Icons.upload_file_outlined, color: theme.primary, size: 20),
          tooltip: 'Bulk Import CSV',
        ),
        const NotificationBell(),
      ],
    );
  }

  @override
  bool shouldRebuild(covariant SliverPersistentHeaderDelegate oldDelegate) =>
      true;
}

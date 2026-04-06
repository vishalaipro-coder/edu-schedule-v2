import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/theme/theme_extensions.dart';
import '../../../core/services/firestore_service.dart';
import '../../../shared/widgets/glass_app_bar.dart';
import '../../../shared/models/models.dart';
import '../../dashboard/providers/dashboard_providers.dart';
import '../providers/substitution_providers.dart';
import '../engine/substitution_engine.dart';

/// Substitution Engine screen — wired to live Firestore data.
class SubstitutionScreen extends ConsumerStatefulWidget {
  const SubstitutionScreen({super.key});

  @override
  ConsumerState<SubstitutionScreen> createState() => _SubstitutionScreenState();
}

class _SubstitutionScreenState extends ConsumerState<SubstitutionScreen> {
  DateTime _selectedDate = DateTime(
    DateTime.now().year,
    DateTime.now().month,
    DateTime.now().day,
  );

  bool _isSameDay(DateTime a, DateTime b) {
    return a.year == b.year && a.month == b.month && a.day == b.day;
  }

  @override
  Widget build(BuildContext context) {
    final theme = context.eduTheme;
    final substitutionsAsync = ref.watch(substitutionsStreamProvider);
    final teachersAsync = ref.watch(teachersStreamProvider);

    return Scaffold(
      backgroundColor: theme.background,
      body: CustomScrollView(
        slivers: [
          SliverPersistentHeader(
            pinned: true,
            delegate: _SubAppBarDelegate(theme: theme),
          ),

          // ─── Header with Auto-Assign Button ───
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
                        'SUBSTITUTION ENGINE',
                        style: TextStyle(
                          fontSize: 10,
                          fontWeight: FontWeight.w700,
                          letterSpacing: 1.0,
                          color: theme.onSurfaceVariant,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Row(
                        children: [
                          Text(
                            'Assignments',
                            style: TextStyle(
                              fontSize: 32,
                              fontWeight: FontWeight.w800,
                              letterSpacing: -0.02 * 32,
                              color: theme.onSurface,
                            ),
                          ),
                          const SizedBox(width: 12),
                          GestureDetector(
                            onTap: () async {
                              final date = await showDatePicker(
                                context: context,
                                initialDate: _selectedDate,
                                firstDate: DateTime.now().subtract(
                                  const Duration(days: 30),
                                ),
                                lastDate: DateTime.now().add(
                                  const Duration(days: 90),
                                ),
                              );
                              if (date != null) {
                                setState(() => _selectedDate = date);
                              }
                            },
                            child: Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 12,
                                vertical: 6,
                              ),
                              decoration: BoxDecoration(
                                color: theme.surfaceContainerHigh,
                                borderRadius: BorderRadius.circular(8),
                              ),
                              child: Row(
                                children: [
                                  Icon(
                                    Icons.calendar_today,
                                    size: 14,
                                    color: theme.primary,
                                  ),
                                  const SizedBox(width: 6),
                                  Text(
                                    '${_selectedDate.day}/${_selectedDate.month}/${_selectedDate.year}',
                                    style: TextStyle(
                                      fontSize: 12,
                                      fontWeight: FontWeight.w600,
                                      color: theme.onSurface,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                  // Batch Auto-Assign button
                  GestureDetector(
                    onTap: () => _batchAutoAssign(context, ref),
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 20,
                        vertical: 12,
                      ),
                      decoration: BoxDecoration(
                        gradient: theme.accentGradient,
                        borderRadius: BorderRadius.circular(theme.cardRadius),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            Icons.auto_awesome,
                            size: 16,
                            color: theme.onPrimary,
                          ),
                          const SizedBox(width: 8),
                          Text(
                            'AUTO-ASSIGN ALL',
                            style: TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.w700,
                              letterSpacing: 1.0,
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

          // ─── Stats Bar ───
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(24, 24, 24, 0),
            sliver: SliverToBoxAdapter(
              child: substitutionsAsync.when(
                loading: () => _StatsBar(
                  theme: theme,
                  total: 0,
                  assigned: 0,
                  unassigned: 0,
                ),
                error: (_, __) => _StatsBar(
                  theme: theme,
                  total: 0,
                  assigned: 0,
                  unassigned: 0,
                ),
                data: (allSubs) {
                  final subs = allSubs
                      .where((s) => _isSameDay(s.date, _selectedDate))
                      .toList();
                  final assigned = subs
                      .where((s) => s.status == 'assigned')
                      .length;
                  final unassigned = subs
                      .where((s) => s.status == 'unassigned')
                      .length;
                  return _StatsBar(
                    theme: theme,
                    total: subs.length,
                    assigned: assigned,
                    unassigned: unassigned,
                  );
                },
              ),
            ),
          ),

          // ─── Candidates Overlay (Draggable Base) ───
          SliverToBoxAdapter(
            child: teachersAsync.when(
              data: (teachers) => _CandidateTray(
                theme: theme,
                teachers: teachers,
              ),
              loading: () => const SizedBox(height: 90),
              error: (_, __) => const SizedBox(height: 90),
            ),
          ),

          // ─── Unassigned Section ───
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(24, 32, 24, 12),
              child: Text(
                'Open Slots',
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.w700,
                  color: theme.onSurface,
                ),
              ),
            ),
          ),

          substitutionsAsync.when(
            loading: () => const SliverToBoxAdapter(
              child: Center(
                child: Padding(
                  padding: EdgeInsets.all(32),
                  child: CircularProgressIndicator(),
                ),
              ),
            ),
            error: (e, _) =>
                SliverToBoxAdapter(child: Center(child: Text('Error: $e'))),
            data: (allSubs) {
              final subs = allSubs
                  .where((s) => _isSameDay(s.date, _selectedDate))
                  .toList();

              final unassigned = subs
                  .where((s) => s.status == 'unassigned')
                  .toList();
              final assigned = subs
                  .where((s) => s.status == 'assigned')
                  .toList();
              final teachers = teachersAsync.valueOrNull ?? [];

              final teacherNames = <String, String>{};
              for (final t in teachers) {
                teacherNames[t.id] = t.name;
              }

              if (unassigned.isEmpty && assigned.isEmpty) {
                return SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.all(64),
                    child: Center(
                      child: Column(
                        children: [
                          Icon(
                            Icons.check_circle,
                            size: 64,
                            color: theme.primary.withValues(alpha: 0.3),
                          ),
                          const SizedBox(height: 16),
                          Text(
                            'No Substitutions Required',
                            style: TextStyle(
                              fontSize: 20,
                              fontWeight: FontWeight.w700,
                              color: theme.onSurface,
                            ),
                          ),
                          const SizedBox(height: 8),
                          Text(
                            'Substitution slots will appear here when leaves are approved.',
                            style: TextStyle(color: theme.onSurfaceVariant),
                            textAlign: TextAlign.center,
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
                  itemCount: unassigned.length + 1 + assigned.length,
                  itemBuilder: (context, index) {
                    // Unassigned slots
                    if (index < unassigned.length) {
                      final slot = unassigned[index];
                      return _SubstitutionCard(
                        theme: theme,
                        slot: slot,
                        teacherNames: teacherNames,
                        isAssigned: false,
                        onAssign: () =>
                            _showAssignModal(context, ref, slot, teachers),
                        onDrop: (t) => _performDirectAssignment(ref, slot, t),
                      );
                    }

                    // Section header
                    if (index == unassigned.length) {
                      if (assigned.isEmpty) {
                        return const SizedBox();
                      }
                      return Padding(
                        padding: const EdgeInsets.only(top: 24, bottom: 12),
                        child: Text(
                          'Assigned',
                          style: TextStyle(
                            fontSize: 20,
                            fontWeight: FontWeight.w700,
                            color: theme.onSurface,
                          ),
                        ),
                      );
                    }

                    // Assigned slots
                    final assignedIdx = index - unassigned.length - 1;
                    final slot = assigned[assignedIdx];
                    return _SubstitutionCard(
                      theme: theme,
                      slot: slot,
                      teacherNames: teacherNames,
                      isAssigned: true,
                      onAssign: () =>
                          _showAssignModal(context, ref, slot, teachers),
                      onDrop: (t) => _performDirectAssignment(ref, slot, t),
                    );
                  },
                ),
              );
            },
          ),

          // Bottom padding
          const SliverToBoxAdapter(child: SizedBox(height: 120)),
        ],
      ),
    );
  }

  Future<void> _batchAutoAssign(BuildContext context, WidgetRef ref) async {
    final schoolId = ref.read(currentSchoolIdProvider);
    if (schoolId == null) return;

    final theme = context.eduTheme;
    final teachers = ref.read(teachersStreamProvider).valueOrNull ?? [];
    final subs = ref.read(substitutionsStreamProvider).valueOrNull ?? [];
    final unassigned = subs
        .where(
          (s) => s.status == 'unassigned' && _isSameDay(s.date, _selectedDate),
        )
        .toList();

    if (unassigned.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: const Text('No open slots to assign.'),
          backgroundColor: theme.surfaceContainer,
          behavior: SnackBarBehavior.floating,
        ),
      );
      return;
    }

    // Show loading dialog
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (ctx) => Center(
        child: Container(
          padding: const EdgeInsets.all(32),
          decoration: BoxDecoration(
            color: theme.surfaceContainerLow,
            borderRadius: BorderRadius.circular(theme.cardRadius),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              CircularProgressIndicator(color: theme.primary),
              const SizedBox(height: 16),
              Text(
                'Auto-assigning ${unassigned.length} slots...',
                style: TextStyle(
                  color: theme.onSurface,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
        ),
      ),
    );

    final engine = ref.read(substitutionEngineProvider);
    final result = await engine.batchAutoAssign(
      schoolId: schoolId,
      unassignedSlots: unassigned,
      allTeachers: teachers,
    );

    if (context.mounted) {
      Navigator.of(context).pop(); // Close loading dialog
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            '✓ ${result.assigned} assigned, ${result.failed} unresolved',
          ),
          backgroundColor: theme.primary,
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
        ),
      );
    }
  }

  Future<void> _performDirectAssignment(
      WidgetRef ref, SubstitutionEntry slot, Teacher teacher) async {
    try {
      await ref.read(firestoreServiceProvider).assignSubstitute(
            slot.schoolId,
            slot.id,
            teacher.id,
            'Manual drag-and-drop assignment',
          );
    } catch (e) {
      // Error handling...
    }
  }

  void _showAssignModal(
    BuildContext context,
    WidgetRef ref,
    SubstitutionEntry slot,
    List<Teacher> teachers,
  ) async {
    final theme = context.eduTheme;
    final schoolId = ref.read(currentSchoolIdProvider);
    if (schoolId == null) return;

    final engine = ref.read(substitutionEngineProvider);

    // Find candidates
    final candidates = await engine.findCandidates(
      schoolId: schoolId,
      slot: slot,
      allTeachers: teachers,
    );

    if (!context.mounted) return;

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) => Container(
        decoration: BoxDecoration(
          color: theme.surfaceContainerLow,
          borderRadius: const BorderRadius.vertical(top: Radius.circular(32)),
        ),
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Center(
              child: Container(
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: theme.outlineVariant.withValues(alpha: 0.3),
                  borderRadius: BorderRadius.circular(9999),
                ),
              ),
            ),
            const SizedBox(height: 24),
            Text(
              'Assign Substitute',
              style: TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.w800,
                color: theme.onSurface,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              '${slot.subjectId} • ${slot.classId} • ${slot.periodId}',
              style: TextStyle(fontSize: 14, color: theme.onSurfaceVariant),
            ),
            const SizedBox(height: 24),

            if (candidates.isEmpty)
              Container(
                padding: const EdgeInsets.all(24),
                decoration: BoxDecoration(
                  color: theme.errorContainer.withValues(alpha: 0.15),
                  borderRadius: BorderRadius.circular(theme.cardRadius),
                ),
                child: Row(
                  children: [
                    Icon(Icons.warning, color: theme.error),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        'No eligible substitutes found. All candidates are either busy, lack subject expertise, or are at max load.',
                        style: TextStyle(fontSize: 13, color: theme.error),
                      ),
                    ),
                  ],
                ),
              )
            else ...[
              Text(
                '${candidates.length} ELIGIBLE CANDIDATES',
                style: TextStyle(
                  fontSize: 10,
                  fontWeight: FontWeight.w700,
                  letterSpacing: 2.0,
                  color: theme.onSurfaceVariant,
                ),
              ),
              const SizedBox(height: 12),
              ...candidates
                  .take(5)
                  .map(
                    (c) => Padding(
                      padding: const EdgeInsets.only(bottom: 8),
                      child: GestureDetector(
                        onTap: () async {
                          await ref
                              .read(firestoreServiceProvider)
                              .assignSubstitute(
                                schoolId,
                                slot.id,
                                c.teacher.id,
                                c.reason,
                              );
                          if (ctx.mounted) Navigator.of(ctx).pop();
                        },
                        child: Container(
                          padding: const EdgeInsets.all(16),
                          decoration: BoxDecoration(
                            color: theme.surfaceContainer,
                            borderRadius: BorderRadius.circular(
                              theme.cardRadius,
                            ),
                          ),
                          child: Row(
                            children: [
                              CircleAvatar(
                                radius: 22,
                                backgroundColor: theme.surfaceContainerHigh,
                                child: Text(
                                  c.teacher.name[0],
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
                                      c.teacher.name,
                                      style: TextStyle(
                                        fontWeight: FontWeight.w600,
                                        color: theme.onSurface,
                                      ),
                                    ),
                                    const SizedBox(height: 2),
                                    // Load bar
                                    Row(
                                      children: [
                                        Expanded(
                                          child: ClipRRect(
                                            borderRadius: BorderRadius.circular(
                                              9999,
                                            ),
                                            child: LinearProgressIndicator(
                                              value: c.loadFraction,
                                              minHeight: 4,
                                              backgroundColor:
                                                  theme.surfaceContainerHighest,
                                              valueColor:
                                                  AlwaysStoppedAnimation<Color>(
                                                    c.loadFraction < 0.5
                                                        ? theme.primary
                                                        : c.loadFraction < 0.8
                                                        ? Colors.orange
                                                        : theme.error,
                                                  ),
                                            ),
                                          ),
                                        ),
                                        const SizedBox(width: 8),
                                        Text(
                                          '${c.weeklyLoad}/${c.maxLoad}',
                                          style: TextStyle(
                                            fontSize: 11,
                                            fontWeight: FontWeight.w600,
                                            color: theme.onSurfaceVariant,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ],
                                ),
                              ),
                              const SizedBox(width: 12),
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 16,
                                  vertical: 8,
                                ),
                                decoration: BoxDecoration(
                                  color: theme.primary,
                                  borderRadius: BorderRadius.circular(9999),
                                ),
                                child: Text(
                                  'ASSIGN',
                                  style: TextStyle(
                                    fontSize: 10,
                                    fontWeight: FontWeight.w700,
                                    color: theme.onPrimary,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
            ],
          ],
        ),
      ),
    );
  }
}

// ─── Helper Widgets ───

class _StatsBar extends StatelessWidget {
  final dynamic theme;
  final int total;
  final int assigned;
  final int unassigned;

  const _StatsBar({
    required this.theme,
    required this.total,
    required this.assigned,
    required this.unassigned,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: theme.surfaceContainer,
        borderRadius: BorderRadius.circular(theme.cardRadius),
      ),
      child: Row(
        children: [
          _Stat(theme, 'Total', '$total'),
          Container(
            width: 1,
            height: 32,
            margin: const EdgeInsets.symmetric(horizontal: 16),
            color: theme.outlineVariant.withValues(alpha: 0.2),
          ),
          _Stat(theme, 'Assigned', '$assigned', color: theme.primary),
          Container(
            width: 1,
            height: 32,
            margin: const EdgeInsets.symmetric(horizontal: 16),
            color: theme.outlineVariant.withValues(alpha: 0.2),
          ),
          _Stat(
            theme,
            'Open',
            '$unassigned',
            color: unassigned > 0 ? theme.error : theme.primary,
          ),
          const Spacer(),
          if (total > 0)
            SizedBox(
              width: 48,
              height: 48,
              child: Stack(
                alignment: Alignment.center,
                children: [
                  CircularProgressIndicator(
                    value: assigned / total,
                    strokeWidth: 4,
                    backgroundColor: theme.surfaceContainerHighest,
                    valueColor: AlwaysStoppedAnimation<Color>(theme.primary),
                  ),
                  Text(
                    '${((assigned / total) * 100).toInt()}%',
                    style: TextStyle(
                      fontSize: 10,
                      fontWeight: FontWeight.w700,
                      color: theme.onSurface,
                    ),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }

  Widget _Stat(dynamic theme, String label, String value, {Color? color}) {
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
        Text(
          value,
          style: TextStyle(
            fontSize: 24,
            fontWeight: FontWeight.w800,
            color: color ?? theme.onSurface,
          ),
        ),
      ],
    );
  }
}

class _SubstitutionCard extends StatelessWidget {
  final dynamic theme;
  final SubstitutionEntry slot;
  final Map<String, String> teacherNames;
  final bool isAssigned;
  final VoidCallback? onAssign;
  final Function(Teacher)? onDrop;

  const _SubstitutionCard({
    required this.theme,
    required this.slot,
    required this.teacherNames,
    required this.isAssigned,
    this.onAssign,
    this.onDrop,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: theme.surfaceContainer,
          borderRadius: BorderRadius.circular(theme.cardRadius),
          border: !isAssigned
              ? Border.all(color: theme.error.withValues(alpha: 0.2), width: 1)
              : null,
        ),
        child: Row(
          children: [
            // Status dot
            Container(
              width: 10,
              height: 10,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: isAssigned ? theme.primary : theme.error,
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    '${slot.subjectId} — ${slot.classId}',
                    style: TextStyle(
                      fontWeight: FontWeight.w700,
                      color: theme.onSurface,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    '${slot.dayOfWeek[0].toUpperCase()}${slot.dayOfWeek.substring(1)} • ${slot.periodId} • Absent: ${teacherNames[slot.absentTeacherId] ?? slot.absentTeacherId}',
                    style: TextStyle(
                      fontSize: 12,
                      color: theme.onSurfaceVariant,
                    ),
                  ),
                  if (isAssigned && slot.assignedTeacherId != null) ...[
                    const SizedBox(height: 4),
                    Row(
                      children: [
                        Icon(Icons.person, size: 14, color: theme.primary),
                        const SizedBox(width: 4),
                        Text(
                          teacherNames[slot.assignedTeacherId] ??
                              slot.assignedTeacherId!,
                          style: TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w600,
                            color: theme.primary,
                          ),
                        ),
                      ],
                    ),
                  ],
                ],
              ),
            ),
            if (onAssign != null)
              DragTarget<Teacher>(
                onWillAccept: (data) => data != null,
                onAccept: (teacher) {
                  if (onDrop != null) onDrop!(teacher);
                },
                builder: (ctx, candidateData, rejectedData) {
                  final isHovering = candidateData.isNotEmpty;
                  return GestureDetector(
                    onTap: onAssign,
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 200),
                      padding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 8,
                      ),
                      decoration: BoxDecoration(
                        color: isHovering 
                          ? theme.primary.withValues(alpha: 0.8)
                          : (isAssigned ? theme.surfaceContainerHighest : theme.primary),
                        borderRadius: BorderRadius.circular(9999),
                        border: isAssigned 
                          ? Border.all(color: theme.outlineVariant)
                          : null,
                        boxShadow: isHovering ? [
                          BoxShadow(color: theme.primary.withValues(alpha: 0.4), blurRadius: 12)
                        ] : null,
                      ),
                      child: Text(
                        isAssigned ? 'REASSIGN' : 'ASSIGN',
                        style: TextStyle(
                          fontSize: 10,
                          fontWeight: FontWeight.w700,
                          color: isAssigned ? theme.onSurface : theme.onPrimary,
                        ),
                      ),
                    ),
                  );
                },
              ),
          ],
        ),
      ),
    );
  }
}

class _SubAppBarDelegate extends SliverPersistentHeaderDelegate {
  final dynamic theme;
  _SubAppBarDelegate({required this.theme});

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
      title: 'Substitution',
      leadingIcon: Icons.swap_horiz,
      actions: [const NotificationBell()],
    );
  }

  @override
  bool shouldRebuild(covariant SliverPersistentHeaderDelegate oldDelegate) =>
      true;
}

class _CandidateTray extends StatelessWidget {
  final dynamic theme;
  final List<Teacher> teachers;

  const _CandidateTray({required this.theme, required this.teachers});

  @override
  Widget build(BuildContext context) {
    // Show only a subset of teachers as "Ready to Substitute"
    final candidates = teachers.take(10).toList();

    return Container(
      height: 90,
      margin: const EdgeInsets.fromLTRB(24, 0, 0, 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'AVAILABLE CANDIDATES',
            style: TextStyle(
              fontSize: 10,
              fontWeight: FontWeight.w800,
              letterSpacing: 1.5,
              color: theme.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: 12),
          Expanded(
            child: ListView.builder(
              scrollDirection: Axis.horizontal,
              itemCount: candidates.length,
              itemBuilder: (ctx, idx) {
                final teacher = candidates[idx];
                return Padding(
                  padding: const EdgeInsets.only(right: 12),
                  child: Draggable<Teacher>(
                    data: teacher,
                    feedback: Material(
                      color: Colors.transparent,
                      child: _CandidateChip(theme: theme, teacher: teacher, isDragging: true),
                    ),
                    childWhenDragging: Opacity(
                      opacity: 0.3,
                      child: _CandidateChip(theme: theme, teacher: teacher),
                    ),
                    child: _CandidateChip(theme: theme, teacher: teacher),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

class _CandidateChip extends StatelessWidget {
  final dynamic theme;
  final Teacher teacher;
  final bool isDragging;

  const _CandidateChip({
    required this.theme, 
    required this.teacher, 
    this.isDragging = false,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
      decoration: BoxDecoration(
        color: theme.surfaceContainerHigh,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: theme.outlineVariant.withValues(alpha: 0.3),
        ),
        boxShadow: isDragging ? [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.3),
            blurRadius: 20,
            offset: const Offset(0, 10),
          )
        ] : null,
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          CircleAvatar(
            radius: 10,
            backgroundColor: theme.primary.withValues(alpha: 0.15),
            child: Text(
              teacher.name[0],
              style: TextStyle(fontSize: 10, fontWeight: FontWeight.bold, color: theme.primary),
            ),
          ),
          const SizedBox(width: 10),
          Text(
            teacher.name,
            style: TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w600,
              color: theme.onSurface,
            ),
          ),
        ],
      ),
    );
  }
}

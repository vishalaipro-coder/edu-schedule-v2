import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import '../../../core/theme/theme_extensions.dart';
import '../../../core/services/auth_service.dart';
import '../../../shared/widgets/glass_app_bar.dart';
import '../../../shared/models/models.dart';
import '../providers/leave_providers.dart';
import '../../dashboard/providers/dashboard_providers.dart';

/// Leave Management screen — wired to live Firestore data.
class LeaveScreen extends ConsumerWidget {
  const LeaveScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = context.eduTheme;
    final allLeavesAsync = ref.watch(allLeavesStreamProvider);
    final pendingLeavesAsync = ref.watch(pendingLeavesStreamProvider);

    return Scaffold(
      backgroundColor: theme.background,
      floatingActionButton: FloatingActionButton(
        onPressed: () => _showSubmitLeaveDialog(context, ref),
        backgroundColor: theme.primary,
        child: Icon(Icons.add, color: theme.onPrimary),
      ),
      body: CustomScrollView(
        slivers: [
          SliverPersistentHeader(
            pinned: true,
            delegate: _LeaveAppBarDelegate(theme: theme),
          ),

          // ─── Hero Summary ───
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(24, 16, 24, 0),
            sliver: SliverToBoxAdapter(
              child: allLeavesAsync.when(
                loading: () => _buildSummaryCard(theme, 0, 0, 0),
                error: (_, __) => _buildSummaryCard(theme, 0, 0, 0),
                data: (leaves) {
                  final total = leaves.length;
                  final approved = leaves
                      .where((l) => l.status == 'approved')
                      .length;
                  final pending = leaves
                      .where((l) => l.status == 'pending')
                      .length;
                  return _buildSummaryCard(theme, total, approved, pending);
                },
              ),
            ),
          ),

          // ─── Pending Approvals Header ───
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(24, 32, 24, 12),
              child: Text(
                'Pending Approvals',
                style: TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.w700,
                  letterSpacing: -0.02 * 24,
                  color: theme.onSurface,
                ),
              ),
            ),
          ),

          // ─── Pending Requests ───
          pendingLeavesAsync.when(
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
            data: (pending) {
              if (pending.isEmpty) {
                return SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.all(48),
                    child: Center(
                      child: Column(
                        children: [
                          Icon(
                            Icons.check_circle,
                            size: 48,
                            color: theme.primary.withValues(alpha: 0.3),
                          ),
                          const SizedBox(height: 12),
                          Text(
                            'All Caught Up',
                            style: TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.w700,
                              color: theme.onSurface,
                            ),
                          ),
                          Text(
                            'No pending leave requests.',
                            style: TextStyle(color: theme.onSurfaceVariant),
                          ),
                        ],
                      ),
                    ),
                  ),
                );
              }

              return SliverPadding(
                padding: const EdgeInsets.fromLTRB(24, 0, 24, 16),
                sliver: SliverList.builder(
                  itemCount: pending.length,
                  itemBuilder: (context, index) {
                    final leave = pending[index];
                    return _LeaveRequestCard(
                      theme: theme,
                      leave: leave,
                      onApprove: () async {
                        final user = ref.read(currentUserProvider).value;
                        if (user != null) {
                          await ref
                              .read(leaveNotifierProvider.notifier)
                              .approveLeave(leave: leave, approvedBy: user.uid);
                        }
                        if (context.mounted) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              content: Text(
                                'Leave approved. Substitution slots generated.',
                              ),
                              backgroundColor: theme.primary,
                              behavior: SnackBarBehavior.floating,
                            ),
                          );
                        }
                      },
                      onReject: () async {
                        await ref
                            .read(leaveNotifierProvider.notifier)
                            .rejectLeave(leave.id);
                      },
                    );
                  },
                ),
              );
            },
          ),

          // ─── All Leaves History ───
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(24, 16, 24, 12),
              child: Text(
                'Leave History',
                style: TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.w700,
                  letterSpacing: -0.02 * 24,
                  color: theme.onSurface,
                ),
              ),
            ),
          ),

          allLeavesAsync.when(
            loading: () => const SliverToBoxAdapter(child: SizedBox()),
            error: (_, __) => const SliverToBoxAdapter(child: SizedBox()),
            data: (allLeaves) {
              final nonPending = allLeaves
                  .where((l) => l.status != 'pending')
                  .toList();
              if (nonPending.isEmpty) {
                return SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.all(32),
                    child: Center(
                      child: Text(
                        'No leave history yet.',
                        style: TextStyle(color: theme.onSurfaceVariant),
                      ),
                    ),
                  ),
                );
              }

              return SliverPadding(
                padding: const EdgeInsets.fromLTRB(24, 0, 24, 120),
                sliver: SliverList.builder(
                  itemCount: nonPending.length,
                  itemBuilder: (context, index) {
                    final leave = nonPending[index];
                    return Container(
                      margin: const EdgeInsets.only(bottom: 8),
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
                                  '${leave.reason} • ${DateFormat('MMM d').format(leave.date)}',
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
                              vertical: 4,
                            ),
                            decoration: BoxDecoration(
                              color: leave.status == 'approved'
                                  ? theme.primary.withValues(alpha: 0.15)
                                  : theme.error.withValues(alpha: 0.15),
                              borderRadius: BorderRadius.circular(9999),
                            ),
                            child: Text(
                              leave.status.toUpperCase(),
                              style: TextStyle(
                                fontSize: 10,
                                fontWeight: FontWeight.w700,
                                color: leave.status == 'approved'
                                    ? theme.primary
                                    : theme.error,
                              ),
                            ),
                          ),
                        ],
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

  Widget _buildSummaryCard(
    dynamic theme,
    int total,
    int approved,
    int pending,
  ) {
    return Row(
      children: [
        Expanded(
          flex: 3,
          child: Container(
            padding: const EdgeInsets.all(32),
            decoration: BoxDecoration(
              color: theme.surfaceContainerLow,
              borderRadius: BorderRadius.circular(theme.cardRadius),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'TOTAL REQUESTS',
                  style: TextStyle(
                    fontSize: 10,
                    fontWeight: FontWeight.w500,
                    letterSpacing: 0.5,
                    color: theme.onSurfaceVariant,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  '$total',
                  style: TextStyle(
                    fontSize: 48,
                    fontWeight: FontWeight.w800,
                    color: theme.onSurface,
                  ),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          flex: 2,
          child: Column(
            children: [
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: theme.surfaceContainer,
                  borderRadius: BorderRadius.circular(theme.cardRadius),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'PENDING',
                      style: TextStyle(
                        fontSize: 10,
                        letterSpacing: 0.5,
                        color: theme.onSurfaceVariant,
                      ),
                    ),
                    Text(
                      '$pending',
                      style: TextStyle(
                        fontSize: 28,
                        fontWeight: FontWeight.w700,
                        color: theme.error,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 12),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: theme.surfaceContainer,
                  borderRadius: BorderRadius.circular(theme.cardRadius),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'APPROVED',
                      style: TextStyle(
                        fontSize: 10,
                        letterSpacing: 0.5,
                        color: theme.onSurfaceVariant,
                      ),
                    ),
                    Text(
                      '$approved',
                      style: TextStyle(
                        fontSize: 28,
                        fontWeight: FontWeight.w700,
                        color: theme.primary,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  void _showSubmitLeaveDialog(BuildContext context, WidgetRef ref) {
    final theme = context.eduTheme;
    final teachersAsync = ref.read(teachersStreamProvider);

    final teachers = teachersAsync.valueOrNull ?? [];
    Teacher? selectedTeacher;
    DateTime selectedDate = DateTime.now().add(const Duration(days: 1));
    String reason = 'medical';

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setSheetState) => Container(
          decoration: BoxDecoration(
            color: theme.surfaceContainerLow,
            borderRadius: const BorderRadius.vertical(top: Radius.circular(32)),
          ),
          padding: EdgeInsets.fromLTRB(
            32,
            24,
            32,
            MediaQuery.of(ctx).viewInsets.bottom + 32,
          ),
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
                'Submit Leave Request',
                style: TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.w800,
                  color: theme.onSurface,
                ),
              ),
              const SizedBox(height: 24),

              // Teacher dropdown
              Text(
                'TEACHER',
                style: TextStyle(
                  fontSize: 10,
                  fontWeight: FontWeight.w700,
                  letterSpacing: 2.0,
                  color: theme.onSurfaceVariant,
                ),
              ),
              const SizedBox(height: 8),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                decoration: BoxDecoration(
                  color: theme.surfaceContainerHighest,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: DropdownButtonHideUnderline(
                  child: DropdownButton<Teacher>(
                    value: selectedTeacher,
                    isExpanded: true,
                    hint: Text(
                      'Select teacher',
                      style: TextStyle(color: theme.onSurfaceVariant),
                    ),
                    dropdownColor: theme.surfaceContainer,
                    items: teachers
                        .map(
                          (t) => DropdownMenuItem(
                            value: t,
                            child: Text(
                              t.name,
                              style: TextStyle(color: theme.onSurface),
                            ),
                          ),
                        )
                        .toList(),
                    onChanged: (t) => setSheetState(() => selectedTeacher = t),
                  ),
                ),
              ),
              const SizedBox(height: 20),

              // Date picker
              Text(
                'DATE',
                style: TextStyle(
                  fontSize: 10,
                  fontWeight: FontWeight.w700,
                  letterSpacing: 2.0,
                  color: theme.onSurfaceVariant,
                ),
              ),
              const SizedBox(height: 8),
              GestureDetector(
                onTap: () async {
                  final picked = await showDatePicker(
                    context: ctx,
                    initialDate: selectedDate,
                    firstDate: DateTime.now(),
                    lastDate: DateTime.now().add(const Duration(days: 365)),
                  );
                  if (picked != null) {
                    setSheetState(() => selectedDate = picked);
                  }
                },
                child: Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: theme.surfaceContainerHighest,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Row(
                    children: [
                      Icon(
                        Icons.calendar_today,
                        size: 20,
                        color: theme.primary,
                      ),
                      const SizedBox(width: 12),
                      Text(
                        DateFormat('EEEE, MMM d, y').format(selectedDate),
                        style: TextStyle(
                          color: theme.onSurface,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 20),

              // Reason
              Text(
                'REASON',
                style: TextStyle(
                  fontSize: 10,
                  fontWeight: FontWeight.w700,
                  letterSpacing: 2.0,
                  color: theme.onSurfaceVariant,
                ),
              ),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                children: ['medical', 'personal', 'conference', 'other']
                    .map(
                      (r) => GestureDetector(
                        onTap: () => setSheetState(() => reason = r),
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 16,
                            vertical: 10,
                          ),
                          decoration: BoxDecoration(
                            color: reason == r
                                ? theme.primary
                                : theme.surfaceContainerHigh,
                            borderRadius: BorderRadius.circular(9999),
                          ),
                          child: Text(
                            r.toUpperCase(),
                            style: TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w700,
                              color: reason == r
                                  ? theme.onPrimary
                                  : theme.onSurfaceVariant,
                            ),
                          ),
                        ),
                      ),
                    )
                    .toList(),
              ),
              const SizedBox(height: 32),

              // Submit
              GestureDetector(
                onTap: () async {
                  if (selectedTeacher == null) return;
                  await ref
                      .read(leaveNotifierProvider.notifier)
                      .submitLeave(
                        teacherId: selectedTeacher!.id,
                        teacherName: selectedTeacher!.name,
                        date: selectedDate,
                        reason: reason,
                      );
                  if (ctx.mounted) Navigator.of(ctx).pop();
                },
                child: Container(
                  width: double.infinity,
                  padding: const EdgeInsets.symmetric(vertical: 18),
                  decoration: BoxDecoration(
                    gradient: theme.accentGradient,
                    borderRadius: BorderRadius.circular(theme.cardRadius),
                  ),
                  child: Center(
                    child: Text(
                      'SUBMIT REQUEST',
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
          ),
        ),
      ),
    );
  }
}

class _LeaveRequestCard extends StatelessWidget {
  final dynamic theme;
  final LeaveRequest leave;
  final VoidCallback onApprove;
  final VoidCallback onReject;

  const _LeaveRequestCard({
    required this.theme,
    required this.leave,
    required this.onApprove,
    required this.onReject,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Container(
        padding: const EdgeInsets.all(24),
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
                leave.teacherName.isNotEmpty ? leave.teacherName[0] : '?',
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
                    leave.teacherName,
                    style: TextStyle(
                      fontWeight: FontWeight.w700,
                      color: theme.onSurface,
                    ),
                  ),
                  Text(
                    '${leave.reason} • ${DateFormat('MMM d').format(leave.date)}',
                    style: TextStyle(
                      fontSize: 14,
                      color: theme.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
            ),
            // Reject
            GestureDetector(
              onTap: onReject,
              child: Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: theme.errorContainer.withValues(alpha: 0.2),
                ),
                child: Icon(Icons.close, color: theme.error, size: 20),
              ),
            ),
            const SizedBox(width: 12),
            // Approve
            GestureDetector(
              onTap: onApprove,
              child: Container(
                height: 44,
                padding: const EdgeInsets.symmetric(horizontal: 20),
                decoration: BoxDecoration(
                  color: theme.primary,
                  borderRadius: BorderRadius.circular(9999),
                ),
                child: Row(
                  children: [
                    Icon(Icons.check, size: 16, color: theme.onPrimary),
                    const SizedBox(width: 6),
                    Text(
                      'Approve',
                      style: TextStyle(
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
    );
  }
}

class _LeaveAppBarDelegate extends SliverPersistentHeaderDelegate {
  final dynamic theme;
  _LeaveAppBarDelegate({required this.theme});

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
      title: 'Leaves',
      leadingIcon: Icons.account_balance,
      actions: [const NotificationBell()],
    );
  }

  @override
  bool shouldRebuild(covariant SliverPersistentHeaderDelegate oldDelegate) =>
      true;
}

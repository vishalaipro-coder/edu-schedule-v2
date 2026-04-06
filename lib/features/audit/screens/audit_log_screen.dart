import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import '../../../core/theme/theme_extensions.dart';
import '../../../core/services/firestore_service.dart';
import '../../../shared/models/models.dart';
import '../../dashboard/providers/dashboard_providers.dart';

/// Audit Log provider
final auditLogStreamProvider = StreamProvider<List<AuditEntry>>((ref) {
  final schoolId = ref.watch(currentSchoolIdProvider);
  if (schoolId == null) return Stream.value([]);
  return ref.watch(firestoreServiceProvider).auditLogStream(schoolId);
});

/// Audit Log screen — shows chronological system actions.
class AuditLogScreen extends ConsumerWidget {
  const AuditLogScreen({super.key});

  static const _actionIcons = <String, IconData>{
    'leave_approved': Icons.check_circle,
    'leave_rejected': Icons.cancel,
    'substitution_auto_assigned': Icons.auto_awesome,
    'substitution_manual_assigned': Icons.person_add,
    'teacher_added': Icons.person_add,
    'teacher_removed': Icons.person_remove,
    'timetable_updated': Icons.edit_calendar,
  };

  static const _actionLabels = <String, String>{
    'leave_approved': 'Leave Approved',
    'leave_rejected': 'Leave Rejected',
    'substitution_auto_assigned': 'Auto-Assigned Substitute',
    'substitution_manual_assigned': 'Manual Assignment',
    'teacher_added': 'Teacher Added',
    'teacher_removed': 'Teacher Removed',
    'timetable_updated': 'Timetable Updated',
  };

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = context.eduTheme;
    final auditAsync = ref.watch(auditLogStreamProvider);

    return Scaffold(
      backgroundColor: theme.background,
      appBar: AppBar(
        backgroundColor: theme.surfaceVariant.withValues(
          alpha: theme.glassOpacity,
        ),
        title: Text(
          'Audit Log',
          style: TextStyle(
            color: theme.onSurface,
            fontWeight: FontWeight.w800,
            fontSize: 18,
          ),
        ),
        leading: IconButton(
          icon: Icon(Icons.arrow_back, color: theme.onSurface),
          onPressed: () => Navigator.of(context).pop(),
        ),
      ),
      body: auditAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => Center(child: Text('Error: $e')),
        data: (entries) {
          if (entries.isEmpty) {
            return Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    Icons.history,
                    size: 64,
                    color: theme.onSurfaceVariant.withValues(alpha: 0.3),
                  ),
                  const SizedBox(height: 16),
                  Text(
                    'No Activity Yet',
                    style: TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.w700,
                      color: theme.onSurface,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'System actions will appear here.',
                    style: TextStyle(color: theme.onSurfaceVariant),
                  ),
                ],
              ),
            );
          }

          return ListView.builder(
            padding: const EdgeInsets.all(24),
            itemCount: entries.length,
            itemBuilder: (context, index) {
              final entry = entries[index];
              final icon = _actionIcons[entry.action] ?? Icons.info;
              final label = _actionLabels[entry.action] ?? entry.action;
              final isAutoAction = entry.adminId == 'system';

              return Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: theme.surfaceContainer,
                    borderRadius: BorderRadius.circular(theme.cardRadius),
                  ),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Timeline indicator
                      Column(
                        children: [
                          Container(
                            width: 40,
                            height: 40,
                            decoration: BoxDecoration(
                              color: isAutoAction
                                  ? theme.primary.withValues(alpha: 0.15)
                                  : theme.surfaceContainerHigh,
                              shape: BoxShape.circle,
                            ),
                            child: Icon(
                              icon,
                              size: 20,
                              color: isAutoAction
                                  ? theme.primary
                                  : theme.onSurfaceVariant,
                            ),
                          ),
                          if (index < entries.length - 1)
                            Container(
                              width: 2,
                              height: 20,
                              color: theme.outlineVariant.withValues(
                                alpha: 0.15,
                              ),
                            ),
                        ],
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Text(
                                  label,
                                  style: TextStyle(
                                    fontWeight: FontWeight.w600,
                                    color: theme.onSurface,
                                  ),
                                ),
                                Text(
                                  DateFormat(
                                    'MMM d, h:mm a',
                                  ).format(entry.timestamp),
                                  style: TextStyle(
                                    fontSize: 11,
                                    color: theme.onSurfaceVariant,
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 4),
                            if (isAutoAction)
                              Row(
                                children: [
                                  Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 8,
                                      vertical: 2,
                                    ),
                                    decoration: BoxDecoration(
                                      color: theme.primary.withValues(
                                        alpha: 0.1,
                                      ),
                                      borderRadius: BorderRadius.circular(9999),
                                    ),
                                    child: Text(
                                      'SYSTEM',
                                      style: TextStyle(
                                        fontSize: 9,
                                        fontWeight: FontWeight.w700,
                                        letterSpacing: 1.0,
                                        color: theme.primary,
                                      ),
                                    ),
                                  ),
                                  const SizedBox(width: 8),
                                ],
                              ),
                            if (entry.details.isNotEmpty) ...[
                              const SizedBox(height: 6),
                              ...entry.details.entries
                                  .where(
                                    (e) =>
                                        e.key != 'reason' && e.key != 'slotId',
                                  )
                                  .take(3)
                                  .map(
                                    (e) => Text(
                                      '${_humanize(e.key)}: ${e.value}',
                                      style: TextStyle(
                                        fontSize: 12,
                                        color: theme.onSurfaceVariant,
                                      ),
                                    ),
                                  ),
                            ],
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }

  String _humanize(String key) {
    return key
        .replaceAllMapped(RegExp(r'([A-Z])'), (m) => ' ${m.group(1)}')
        .replaceAll('_', ' ')
        .trim()
        .split(' ')
        .map(
          (w) => w.isNotEmpty ? '${w[0].toUpperCase()}${w.substring(1)}' : '',
        )
        .join(' ');
  }
}

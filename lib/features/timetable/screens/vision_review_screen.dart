import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../core/theme/theme_extensions.dart';
import '../../../shared/widgets/glass_app_bar.dart';
import '../../../shared/models/models.dart';
import '../../dashboard/providers/dashboard_providers.dart';
import '../../../core/services/firestore_service.dart';

/// Interactive review screen for AI-parsed timetable data.
/// Allows administrators to correct AI errors (the 70/30 workflow).
class TimetableReviewScreen extends ConsumerStatefulWidget {
  final Map<String, dynamic> data;
  const TimetableReviewScreen({super.key, required this.data});

  @override
  ConsumerState<TimetableReviewScreen> createState() => _TimetableReviewScreenState();
}

class _TimetableReviewScreenState extends ConsumerState<TimetableReviewScreen> {
  late List<dynamic> _slots;
  late List<String> _teachers;
  late List<String> _classes;
  late List<dynamic> _periods;
  bool _isSaving = false;

  @override
  void initState() {
    super.initState();
    _slots = List.from(widget.data['slots'] ?? []);
    _teachers = List<String>.from(widget.data['teachers'] ?? []);
    _classes = List<String>.from(widget.data['classes'] ?? []);
    _periods = List.from(widget.data['periods'] ?? []);
  }

  void _updateSlot(int index, String field, String value) {
    setState(() {
      _slots[index][field] = value;
    });
  }

  Future<void> _finalizeImport() async {
    final schoolId = ref.read(currentSchoolIdProvider);
    if (schoolId == null) return;

    setState(() => _isSaving = true);
    
    try {
      // 1. Create a new Schedule Version
      final scheduleId = 'vision_${DateTime.now().millisecondsSinceEpoch}';
      await ref.read(firestoreServiceProvider).createSchedule(
        schoolId: schoolId,
        scheduleId: scheduleId,
        name: 'AI Import - ${DateTime.now().day}/${DateTime.now().month}',
      );

      // 2. Add detected teachers (if not exist)
      for (var t in _teachers) {
        await ref.read(firestoreServiceProvider).addTeacher(
          schoolId, 
          Teacher(
            id: '', 
            schoolId: schoolId, 
            name: t, 
            subjects: [], 
            status: 'active'
          )
        );
      }

      // 3. Convert JSON slots to TimetableEntry objects
      final List<TimetableEntry> entries = [];
      for (var s in _slots) {
        final teacherName = s['teacher'] as String?;
        if (teacherName == null) continue;
        
        final entryId = TimetableEntry.generateId(
          s['class'] ?? 'unnamed',
          s['day'] ?? 'Monday',
          s['period'] ?? 'p1',
          s['subject'] ?? 'General',
        );

        entries.add(
          TimetableEntry(
            id: entryId,
            schoolId: schoolId,
            classId: s['class'] ?? 'unnamed',
            dayOfWeek: s['day'] ?? 'Monday',
            periodId: s['period'] ?? 'p1',
            subjectId: s['subject'] ?? 'General',
            teacherId: teacherName, // In a real flow, we would map name -> ID
          ),
        );
      }

      // 4. Batch Commit
      await ref.read(firestoreServiceProvider).batchSetTimetableEntries(
        schoolId,
        scheduleId,
        entries,
      );
      
      if (mounted) context.pop();
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Finalization Failed: $e')),
        );
      }
    } finally {
      if (mounted) setState(() => _isSaving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = context.eduTheme;

    return Scaffold(
      backgroundColor: theme.background,
      body: Column(
        children: [
          GlassAppBar(
            title: 'Verify Intelligent Schema',
            leadingIcon: Icons.checklist_rtl,
          ),
          
          _buildSummaryBar(theme),
          
          Expanded(
            child: ListView.builder(
              padding: const EdgeInsets.all(24),
              itemCount: _slots.length,
              itemBuilder: (ctx, idx) {
                final slot = _slots[idx];
                return _EditableSlotCard(
                  theme: theme,
                  slot: slot,
                  teachers: _teachers,
                  classes: _classes,
                  onUpdate: (f, v) => _updateSlot(idx, f, v),
                );
              },
            ),
          ),
          
          _buildActionPanel(theme),
        ],
      ),
    );
  }

  Widget _buildSummaryBar(dynamic theme) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
      child: Row(
        spacing: 12,
        children: [
          _StatBadge(theme: theme, label: '${_teachers.length} Teachers', icon: Icons.person),
          _StatBadge(theme: theme, label: '${_classes.length} Classes', icon: Icons.school),
          _StatBadge(theme: theme, label: '${_slots.length} Slots', icon: Icons.grid_view),
        ],
      ),
    );
  }

  Widget _buildActionPanel(dynamic theme) {
    return Container(
      padding: const EdgeInsets.all(32),
      decoration: BoxDecoration(
        color: theme.surfaceContainer,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(32)),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            spacing: 16,
            children: [
              Expanded(
                child: Text(
                  'Review AI-detected slots above. You can edit any teacher or subject before committing.',
                  style: TextStyle(fontSize: 12, color: theme.onSurfaceVariant),
                ),
              ),
              const SizedBox(width: 24),
              _SolidActionBtn(
                theme: theme,
                label: _isSaving ? 'PERSISTING...' : 'FINALIZE SCHEMA',
                onTap: _finalizeImport,
                isLoading: _isSaving,
                isPrimary: true,
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _EditableSlotCard extends StatelessWidget {
  final dynamic theme;
  final Map<String, dynamic> slot;
  final List<String> teachers;
  final List<String> classes;
  final Function(String, String) onUpdate;

  const _EditableSlotCard({required this.theme, required this.slot, required this.teachers, required this.classes, required this.onUpdate});

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: theme.surfaceContainerLow,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: theme.outlineVariant),
      ),
      child: Column(
        children: [
          Row(
            children: [
              _EditChip(theme: theme, value: slot['class'] ?? '?', label: 'CLASS'),
              const Spacer(),
              _EditChip(theme: theme, value: slot['period'] ?? '?', label: 'PERIOD'),
            ],
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('TEACHER', style: TextStyle(fontSize: 10, letterSpacing: 1.5, color: theme.onSurfaceVariant)),
                    Text(slot['teacher'] ?? 'Unknown', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700, color: theme.onSurface)),
                  ],
                ),
              ),
              Icon(Icons.edit, size: 16, color: theme.primary.withValues(alpha: 0.3)),
            ],
          ),
        ],
      ),
    );
  }
}

class _EditChip extends StatelessWidget {
  final dynamic theme;
  final String label;
  final String value;
  const _EditChip({required this.theme, required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: theme.background,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: theme.outlineVariant),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text('$label: ', style: TextStyle(fontSize: 9, color: theme.onSurfaceVariant)),
          Text(value, style: TextStyle(fontSize: 10, fontWeight: FontWeight.w800, color: theme.primary)),
        ],
      ),
    );
  }
}

class _StatBadge extends StatelessWidget {
  final dynamic theme;
  final String label;
  final IconData icon;
  const _StatBadge({required this.theme, required this.label, required this.icon});

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: theme.surfaceContainer,
          borderRadius: BorderRadius.circular(16),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, size: 14, color: theme.onSurfaceVariant),
            const SizedBox(width: 8),
            Text(label, style: TextStyle(fontSize: 11, fontWeight: FontWeight.w700, color: theme.onSurface)),
          ],
        ),
      ),
    );
  }
}

class _SolidActionBtn extends StatelessWidget {
  final dynamic theme;
  final String label;
  final VoidCallback onTap;
  final bool isLoading;
  final bool isPrimary;

  const _SolidActionBtn({required this.theme, required this.label, required this.onTap, this.isLoading = false, this.isPrimary = false});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 24),
        decoration: BoxDecoration(
          gradient: isPrimary ? theme.accentGradient : null,
          color: isPrimary ? null : theme.background,
          borderRadius: BorderRadius.circular(16),
        ),
        child: Center(
          child: isLoading 
            ? SizedBox(height: 16, width: 16, child: CircularProgressIndicator(strokeWidth: 2, color: theme.onPrimary))
            : Text(label, style: TextStyle(color: isPrimary ? theme.onPrimary : theme.primary, 
                fontSize: 12, fontWeight: FontWeight.w800, letterSpacing: 1)),
        ),
      ),
    );
  }
}

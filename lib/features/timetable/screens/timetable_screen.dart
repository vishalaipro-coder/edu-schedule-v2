import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/theme/theme_extensions.dart';
import '../../../core/services/firestore_service.dart';
import '../../../shared/widgets/glass_app_bar.dart';
import '../../../shared/models/models.dart';
import '../../dashboard/providers/dashboard_providers.dart';
import '../providers/timetable_providers.dart';

/// Timetable Matrix screen — wired to live Firestore data.
class TimetableScreen extends ConsumerStatefulWidget {
  const TimetableScreen({super.key});

  @override
  ConsumerState<TimetableScreen> createState() => _TimetableScreenState();
}

class _TimetableScreenState extends ConsumerState<TimetableScreen> {
  String _selectedFilter = 'All Classes';
  String? _selectedClassId;
  String? _selectedTeacherId;
  final List<String> _filters = ['All Classes', 'By Teacher'];

  @override
  Widget build(BuildContext context) {
    final theme = context.eduTheme;
    final schoolAsync = ref.watch(schoolStreamProvider);
    final timetableAsync = ref.watch(timetableStreamProvider);
    final teachersAsync = ref.watch(teachersStreamProvider);

    return Scaffold(
      backgroundColor: theme.background,
      floatingActionButton: FloatingActionButton(
        onPressed: () => _showAddEntryModal(context, ref),
        backgroundColor: theme.primary,
        child: Icon(Icons.add, color: theme.onPrimary),
      ),
      body: CustomScrollView(
        slivers: [
          SliverPersistentHeader(
            pinned: true,
            delegate: _TimetableAppBarDelegate(
              theme: theme,
              filters: _filters,
              selected: _selectedFilter,
              onFilterChanged: (f) => setState(() => _selectedFilter = f),
            ),
          ),

          // ─── Timetable Content ───
          schoolAsync.when(
            loading: () => const SliverFillRemaining(
              child: Center(child: CircularProgressIndicator()),
            ),
            error: (e, _) =>
                SliverFillRemaining(child: Center(child: Text('Error: $e'))),
            data: (school) {
              if (school == null) {
                return const SliverFillRemaining(
                  child: Center(child: Text('No school data')),
                );
              }

              final periods = school.periods.where((p) => !p.isBreak).toList();
              final days = school.config.daysOfWeek;

              return timetableAsync.when(
                loading: () => const SliverFillRemaining(
                  child: Center(child: CircularProgressIndicator()),
                ),
                error: (e, _) => SliverFillRemaining(
                  child: Center(child: Text('Error: $e')),
                ),
                data: (entries) {
                  // Derive available classes and teachers
                  final availableClasses =
                      entries
                          .map((e) => e.classId)
                          .where((c) => c.isNotEmpty)
                          .toSet()
                          .toList()
                        ..sort();
                  final availableTeachers =
                      entries
                          .map((e) => e.teacherId)
                          .where((t) => t.isNotEmpty)
                          .toSet()
                          .toList()
                        ..sort();

                  final activeClassId =
                      _selectedClassId ??
                      (availableClasses.isNotEmpty
                          ? availableClasses.first
                          : null);
                  final activeTeacherId =
                      _selectedTeacherId ??
                      (availableTeachers.isNotEmpty
                          ? availableTeachers.first
                          : null);

                  // Filter entries based on the current selection mode
                  final isTeacherMode = _selectedFilter == 'By Teacher';
                  final filteredEntries = entries.where((e) {
                    if (isTeacherMode) {
                      return e.teacherId == activeTeacherId;
                    } else {
                      return e.classId == activeClassId;
                    }
                  }).toList();

                  // Build a lookup map: "${day}_${periodId}" → List<TimetableEntry>
                  final entryMap = <String, List<TimetableEntry>>{};
                  for (final e in filteredEntries) {
                    final key = '${e.dayOfWeek}_${e.periodId}';
                    entryMap[key] = (entryMap[key] ?? [])..add(e);
                  }

                  // Get teacher name mapping
                  final teachers = teachersAsync.valueOrNull ?? [];
                  final teacherNames = <String, String>{};
                  for (final t in teachers) {
                    teacherNames[t.id] = t.name;
                  }

                  return SliverToBoxAdapter(
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(24, 8, 24, 120),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          // ── Selector Dropdown ──
                          if (isTeacherMode && availableTeachers.isNotEmpty)
                            DropdownButton<String>(
                              value: activeTeacherId,
                              isExpanded: true,
                              dropdownColor: theme.surfaceContainerHigh,
                              items: availableTeachers
                                  .map(
                                    (tId) => DropdownMenuItem(
                                      value: tId,
                                      child: Text(
                                        teacherNames[tId] ?? tId,
                                        style: TextStyle(
                                          color: theme.onSurface,
                                        ),
                                      ),
                                    ),
                                  )
                                  .toList(),
                              onChanged: (val) {
                                if (val != null)
                                  setState(() => _selectedTeacherId = val);
                              },
                            )
                          else if (!isTeacherMode &&
                              availableClasses.isNotEmpty)
                            DropdownButton<String>(
                              value: activeClassId,
                              isExpanded: true,
                              dropdownColor: theme.surfaceContainerHigh,
                              items: availableClasses
                                  .map(
                                    (cId) => DropdownMenuItem(
                                      value: cId,
                                      child: Text(
                                        'Class: $cId',
                                        style: TextStyle(
                                          color: theme.onSurface,
                                        ),
                                      ),
                                    ),
                                  )
                                  .toList(),
                              onChanged: (val) {
                                if (val != null)
                                  setState(() => _selectedClassId = val);
                              },
                            ),
                          const SizedBox(height: 16),

                          // ── Timetable Matrix ──
                          SingleChildScrollView(
                            scrollDirection: Axis.horizontal,
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                // ── Header Row (Days) ──
                                Row(
                                  children: [
                                    // Period label column
                                    SizedBox(
                                      width: 80,
                                      height: 48,
                                      child: Center(
                                        child: Text(
                                          'Period',
                                          style: TextStyle(
                                            fontSize: 12,
                                            fontWeight: FontWeight.w700,
                                            color: theme.onSurfaceVariant,
                                          ),
                                        ),
                                      ),
                                    ),
                                    ...days.map(
                                      (day) => Container(
                                        width: 140,
                                        height: 48,
                                        alignment: Alignment.center,
                                        margin: const EdgeInsets.only(left: 4),
                                        decoration: BoxDecoration(
                                          color: theme.surfaceContainerHigh,
                                          borderRadius: BorderRadius.circular(
                                            12,
                                          ),
                                        ),
                                        child: Text(
                                          day[0].toUpperCase() +
                                              day.substring(1, 3),
                                          style: TextStyle(
                                            fontSize: 14,
                                            fontWeight: FontWeight.w700,
                                            color: theme.onSurface,
                                          ),
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 4),

                                // ── Period Rows ──
                                ...periods.asMap().entries.map((periodEntry) {
                                  final period = periodEntry.value;

                                  return Padding(
                                    padding: const EdgeInsets.only(bottom: 4),
                                    child: Row(
                                      children: [
                                        // Period label
                                        SizedBox(
                                          width: 80,
                                          height: 80,
                                          child: Column(
                                            mainAxisAlignment:
                                                MainAxisAlignment.center,
                                            children: [
                                              Text(
                                                period.name.replaceAll(
                                                  'Period ',
                                                  'P',
                                                ),
                                                style: TextStyle(
                                                  fontSize: 14,
                                                  fontWeight: FontWeight.w700,
                                                  color: theme.onSurface,
                                                ),
                                              ),
                                              Text(
                                                '${period.startTime}\n${period.endTime}',
                                                textAlign: TextAlign.center,
                                                style: TextStyle(
                                                  fontSize: 10,
                                                  color: theme.onSurfaceVariant,
                                                ),
                                              ),
                                            ],
                                          ),
                                        ),

                                        // Day cells
                                        ...days.map((day) {
                                          final key = '${day}_${period.id}';
                                          final cellEntries =
                                              entryMap[key] ?? [];

                                          return GestureDetector(
                                            onTap: () {
                                              if (cellEntries.isNotEmpty) {
                                                _showEditEntryModal(
                                                  context,
                                                  ref,
                                                  cellEntries.first,
                                                  teachers,
                                                );
                                              } else {
                                                _showAddEntryForSlot(
                                                  context,
                                                  ref,
                                                  day,
                                                  period.id,
                                                  teachers,
                                                );
                                              }
                                            },
                                            child: Container(
                                              width: 140,
                                              height: 80,
                                              margin: const EdgeInsets.only(
                                                left: 4,
                                              ),
                                              padding: const EdgeInsets.all(4),
                                              decoration: BoxDecoration(
                                                color: cellEntries.isNotEmpty
                                                    ? theme.surfaceContainer
                                                    : theme.surfaceContainerLow
                                                          .withValues(
                                                            alpha: 0.5,
                                                          ),
                                                borderRadius:
                                                    BorderRadius.circular(12),
                                                border: cellEntries.isEmpty
                                                    ? Border.all(
                                                        color: theme
                                                            .outlineVariant
                                                            .withValues(
                                                              alpha: 0.15,
                                                            ),
                                                        style:
                                                            BorderStyle.solid,
                                                      )
                                                    : null,
                                              ),
                                              child: cellEntries.isNotEmpty
                                                  ? ListView.builder(
                                                      itemCount:
                                                          cellEntries.length,
                                                      physics:
                                                          const NeverScrollableScrollPhysics(),
                                                      itemBuilder: (ctx, idx) {
                                                        final entry =
                                                            cellEntries[idx];
                                                        return Container(
                                                          margin:
                                                              const EdgeInsets.only(
                                                                bottom: 2,
                                                              ),
                                                          padding:
                                                              const EdgeInsets.all(
                                                                4,
                                                              ),
                                                          decoration: BoxDecoration(
                                                            color: theme
                                                                .surfaceContainerHigh,
                                                            borderRadius:
                                                                BorderRadius.circular(
                                                                  8,
                                                                ),
                                                          ),
                                                          child: Column(
                                                            crossAxisAlignment:
                                                                CrossAxisAlignment
                                                                    .start,
                                                            mainAxisSize:
                                                                MainAxisSize
                                                                    .min,
                                                            children: [
                                                              Text(
                                                                entry.subjectId,
                                                                style: TextStyle(
                                                                  fontSize: 12,
                                                                  fontWeight:
                                                                      FontWeight
                                                                          .bold,
                                                                  color: theme
                                                                      .onSurface,
                                                                ),
                                                                maxLines: 1,
                                                                overflow:
                                                                    TextOverflow
                                                                        .ellipsis,
                                                              ),
                                                              Text(
                                                                isTeacherMode
                                                                    ? entry
                                                                          .classId
                                                                    : (teacherNames[entry
                                                                              .teacherId] ??
                                                                          entry
                                                                              .teacherId),
                                                                style: TextStyle(
                                                                  fontSize: 10,
                                                                  color: theme
                                                                      .onSurfaceVariant,
                                                                ),
                                                                maxLines: 1,
                                                                overflow:
                                                                    TextOverflow
                                                                        .ellipsis,
                                                              ),
                                                            ],
                                                          ),
                                                        );
                                                      },
                                                    )
                                                  : Center(
                                                      child: Icon(
                                                        Icons
                                                            .add_circle_outline,
                                                        size: 20,
                                                        color: theme
                                                            .outlineVariant
                                                            .withValues(
                                                              alpha: 0.4,
                                                            ),
                                                      ),
                                                    ),
                                            ),
                                          );
                                        }),
                                      ],
                                    ),
                                  );
                                }),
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
        ],
      ),
    );
  }

  // ─── Add Entry Modal ───
  void _showAddEntryModal(BuildContext context, WidgetRef ref) {
    final schoolAsync = ref.read(schoolStreamProvider);
    final school = schoolAsync.valueOrNull;
    if (school == null) return;

    final periods = school.periods.where((p) => !p.isBreak).toList();
    final days = school.config.daysOfWeek;
    final teachers = ref.read(teachersStreamProvider).valueOrNull ?? [];

    _showEntryForm(
      context: context,
      ref: ref,
      title: 'Add Timetable Entry',
      days: days,
      periods: periods,
      teachers: teachers,
    );
  }

  void _showAddEntryForSlot(
    BuildContext context,
    WidgetRef ref,
    String day,
    String periodId,
    List<Teacher> teachers,
  ) {
    final schoolAsync = ref.read(schoolStreamProvider);
    final school = schoolAsync.valueOrNull;
    if (school == null) return;

    final periods = school.periods.where((p) => !p.isBreak).toList();
    final days = school.config.daysOfWeek;

    _showEntryForm(
      context: context,
      ref: ref,
      title: 'Add Entry',
      days: days,
      periods: periods,
      teachers: teachers,
      presetDay: day,
      presetPeriod: periodId,
    );
  }

  void _showEditEntryModal(
    BuildContext context,
    WidgetRef ref,
    TimetableEntry entry,
    List<Teacher> teachers,
  ) {
    final theme = context.eduTheme;

    showModalBottomSheet(
      context: context,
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
              'Entry Details',
              style: TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.w800,
                color: theme.onSurface,
              ),
            ),
            const SizedBox(height: 24),
            _DetailRow(theme, 'Subject', entry.subjectId),
            _DetailRow(
              theme,
              'Teacher',
              teachers
                      .where((t) => t.id == entry.teacherId)
                      .firstOrNull
                      ?.name ??
                  entry.teacherId,
            ),
            _DetailRow(theme, 'Class', entry.classId),
            _DetailRow(
              theme,
              'Day',
              entry.dayOfWeek[0].toUpperCase() + entry.dayOfWeek.substring(1),
            ),
            _DetailRow(theme, 'Period', entry.periodId),
            if (entry.room != null) _DetailRow(theme, 'Room', entry.room!),
            const SizedBox(height: 24),
            // Delete button
            GestureDetector(
              onTap: () async {
                final schoolId = ref.read(currentSchoolIdProvider);
                if (schoolId != null) {
                  await ref
                      .read(firestoreServiceProvider)
                      .deleteTimetableEntry(schoolId, entry.id);
                }
                if (ctx.mounted) Navigator.of(ctx).pop();
              },
              child: Container(
                width: double.infinity,
                padding: const EdgeInsets.symmetric(vertical: 16),
                decoration: BoxDecoration(
                  color: theme.errorContainer.withValues(alpha: 0.15),
                  borderRadius: BorderRadius.circular(theme.cardRadius),
                ),
                child: Center(
                  child: Text(
                    'DELETE ENTRY',
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                      letterSpacing: 2.0,
                      color: theme.error,
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _DetailRow(dynamic theme, String label, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: TextStyle(fontSize: 14, color: theme.onSurfaceVariant),
          ),
          Text(
            value,
            style: TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w600,
              color: theme.onSurface,
            ),
          ),
        ],
      ),
    );
  }

  void _showEntryForm({
    required BuildContext context,
    required WidgetRef ref,
    required String title,
    required List<String> days,
    required List<Period> periods,
    required List<Teacher> teachers,
    String? presetDay,
    String? presetPeriod,
  }) {
    final theme = context.eduTheme;
    String selectedDay = presetDay ?? days.first;
    String selectedPeriod = presetPeriod ?? periods.first.id;
    Teacher? selectedTeacher;
    final classController = TextEditingController();
    final subjectController = TextEditingController();
    final roomController = TextEditingController();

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
          child: SingleChildScrollView(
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
                  title,
                  style: TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.w800,
                    color: theme.onSurface,
                  ),
                ),
                const SizedBox(height: 24),

                // Day selector
                _SheetLabel(theme, 'DAY'),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 8,
                  children: days
                      .map(
                        (d) => GestureDetector(
                          onTap: () => setSheetState(() => selectedDay = d),
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 16,
                              vertical: 10,
                            ),
                            decoration: BoxDecoration(
                              color: selectedDay == d
                                  ? theme.primary
                                  : theme.surfaceContainerHigh,
                              borderRadius: BorderRadius.circular(9999),
                            ),
                            child: Text(
                              d[0].toUpperCase() + d.substring(1, 3),
                              style: TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.w700,
                                color: selectedDay == d
                                    ? theme.onPrimary
                                    : theme.onSurfaceVariant,
                              ),
                            ),
                          ),
                        ),
                      )
                      .toList(),
                ),
                const SizedBox(height: 20),

                // Period selector
                _SheetLabel(theme, 'PERIOD'),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 8,
                  children: periods
                      .map(
                        (p) => GestureDetector(
                          onTap: () =>
                              setSheetState(() => selectedPeriod = p.id),
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 16,
                              vertical: 10,
                            ),
                            decoration: BoxDecoration(
                              color: selectedPeriod == p.id
                                  ? theme.primary
                                  : theme.surfaceContainerHigh,
                              borderRadius: BorderRadius.circular(9999),
                            ),
                            child: Text(
                              p.name.replaceAll('Period ', 'P'),
                              style: TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.w700,
                                color: selectedPeriod == p.id
                                    ? theme.onPrimary
                                    : theme.onSurfaceVariant,
                              ),
                            ),
                          ),
                        ),
                      )
                      .toList(),
                ),
                const SizedBox(height: 20),

                // Class ID
                _SheetLabel(theme, 'CLASS'),
                const SizedBox(height: 8),
                _SheetField(theme, classController, '10-A'),
                const SizedBox(height: 20),

                // Subject
                _SheetLabel(theme, 'SUBJECT'),
                const SizedBox(height: 8),
                _SheetField(theme, subjectController, 'Physics'),
                const SizedBox(height: 20),

                // Teacher
                _SheetLabel(theme, 'TEACHER'),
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
                      onChanged: (t) =>
                          setSheetState(() => selectedTeacher = t),
                    ),
                  ),
                ),
                const SizedBox(height: 20),

                // Room (optional)
                _SheetLabel(theme, 'ROOM (optional)'),
                const SizedBox(height: 8),
                _SheetField(theme, roomController, 'Lab 3'),
                const SizedBox(height: 32),

                // Save button
                GestureDetector(
                  onTap: () async {
                    if (classController.text.isEmpty ||
                        subjectController.text.isEmpty ||
                        selectedTeacher == null) {
                      return;
                    }

                    final schoolId = ref.read(currentSchoolIdProvider);
                    if (schoolId == null) return;

                    final classId = classController.text.trim();
                    final subjectId = subjectController.text.trim();
                    final entryId = TimetableEntry.generateId(
                      classId,
                      selectedDay,
                      selectedPeriod,
                      subjectId,
                    );

                    await ref
                        .read(firestoreServiceProvider)
                        .setTimetableEntry(
                          schoolId,
                          TimetableEntry(
                            id: entryId,
                            schoolId: schoolId,
                            classId: classId,
                            dayOfWeek: selectedDay,
                            periodId: selectedPeriod,
                            subjectId: subjectController.text.trim(),
                            teacherId: selectedTeacher!.id,
                            room: roomController.text.isNotEmpty
                                ? roomController.text.trim()
                                : null,
                          ),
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
                        'SAVE ENTRY',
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
      ),
    );
  }

  Widget _SheetLabel(dynamic theme, String label) {
    return Text(
      label,
      style: TextStyle(
        fontSize: 10,
        fontWeight: FontWeight.w700,
        letterSpacing: 2.0,
        color: theme.onSurfaceVariant,
      ),
    );
  }

  Widget _SheetField(
    dynamic theme,
    TextEditingController controller,
    String hint,
  ) {
    return TextFormField(
      controller: controller,
      style: TextStyle(color: theme.onSurface),
      decoration: InputDecoration(
        hintText: hint,
        hintStyle: TextStyle(
          color: theme.onSurfaceVariant.withValues(alpha: 0.4),
        ),
      ),
    );
  }
}

class _TimetableAppBarDelegate extends SliverPersistentHeaderDelegate {
  final dynamic theme;
  final List<String> filters;
  final String selected;
  final ValueChanged<String> onFilterChanged;

  _TimetableAppBarDelegate({
    required this.theme,
    required this.filters,
    required this.selected,
    required this.onFilterChanged,
  });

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
      title: 'Timetable',
      leadingIcon: Icons.calendar_view_week,
      actions: [
        IconButton(
          icon: Icon(Icons.auto_awesome, color: theme.primary),
          onPressed: () => context.push(AppRoutes.vision),
          tooltip: 'AI Scan Timetable',
        ),
        const NotificationBell(),
      ],
    );
  }

  @override
  bool shouldRebuild(covariant SliverPersistentHeaderDelegate oldDelegate) =>
      true;
}

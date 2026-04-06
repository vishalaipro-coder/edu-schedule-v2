import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/theme/theme_extensions.dart';
import '../../../shared/models/models.dart';

/// Step 2 of institution creation — configure the academic schedule.
/// Admin selects: days of week (1-7), number of periods, break positions, timings.
class ScheduleConfigScreen extends ConsumerStatefulWidget {
  final String schoolName;
  final String adminName;
  final String email;
  final String password;

  const ScheduleConfigScreen({
    super.key,
    required this.schoolName,
    required this.adminName,
    required this.email,
    required this.password,
  });

  @override
  ConsumerState<ScheduleConfigScreen> createState() =>
      _ScheduleConfigScreenState();
}

class _ScheduleConfigScreenState extends ConsumerState<ScheduleConfigScreen> {
  // ─── Configuration State ───
  int _numDays = 5;
  int _numPeriods = 8;
  TimeOfDay _schoolStart = const TimeOfDay(hour: 8, minute: 0);
  int _periodDurationMinutes = 40;
  int _breakDurationMinutes = 20;

  // Which days are selected
  final List<bool> _daysSelected = [
    true, true, true, true, true, false, false, // Mon-Fri default
  ];
  static const _dayLabels = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];

  // Which slots are breaks (index into generated periods)
  final Set<int> _breakSlots = {};

  // Custom period list (generated or manually edited)
  List<_PeriodConfig> _periods = [];

  @override
  void initState() {
    super.initState();
    _regeneratePeriods();
  }

  void _regeneratePeriods() {
    final periods = <_PeriodConfig>[];
    var currentTime = _schoolStart;
    int periodNumber = 0;

    for (int i = 0; i < _numPeriods + _breakSlots.length; i++) {
      final isBreak = _breakSlots.contains(i);
      final duration = isBreak ? _breakDurationMinutes : _periodDurationMinutes;

      final startMinutes = currentTime.hour * 60 + currentTime.minute;
      final endMinutes = startMinutes + duration;

      if (isBreak) {
        periods.add(
          _PeriodConfig(
            id: 'break_$i',
            name: periodNumber == 4 ? 'Lunch' : 'Recess',
            startTime: _formatTime(currentTime),
            endTime: _formatTimeFromMinutes(endMinutes),
            isBreak: true,
            durationMinutes: duration,
          ),
        );
      } else {
        periodNumber++;
        periods.add(
          _PeriodConfig(
            id: 'period_$periodNumber',
            name: 'Period $periodNumber',
            startTime: _formatTime(currentTime),
            endTime: _formatTimeFromMinutes(endMinutes),
            isBreak: false,
            durationMinutes: duration,
          ),
        );
      }

      currentTime = TimeOfDay(hour: endMinutes ~/ 60, minute: endMinutes % 60);
    }

    setState(() => _periods = periods);
  }

  String _formatTime(TimeOfDay t) =>
      '${t.hour.toString().padLeft(2, '0')}:${t.minute.toString().padLeft(2, '0')}';

  String _formatTimeFromMinutes(int totalMinutes) {
    final h = totalMinutes ~/ 60;
    final m = totalMinutes % 60;
    return '${h.toString().padLeft(2, '0')}:${m.toString().padLeft(2, '0')}';
  }

  /// Convert to the Period models used by Firestore.
  List<Period> _toPeriodModels() {
    return _periods
        .map(
          (p) => Period(
            id: p.id,
            name: p.name,
            startTime: p.startTime,
            endTime: p.endTime,
            isBreak: p.isBreak,
          ),
        )
        .toList();
  }

  /// Get selected day names.
  List<String> _selectedDays() {
    final days = <String>[];
    final fullNames = [
      'monday',
      'tuesday',
      'wednesday',
      'thursday',
      'friday',
      'saturday',
      'sunday',
    ];
    for (int i = 0; i < 7; i++) {
      if (_daysSelected[i]) days.add(fullNames[i]);
    }
    return days;
  }

  @override
  Widget build(BuildContext context) {
    final theme = context.eduTheme;

    return Scaffold(
      backgroundColor: theme.background,
      body: SafeArea(
        child: Column(
          children: [
            // ─── Header ───
            Padding(
              padding: const EdgeInsets.fromLTRB(24, 16, 24, 0),
              child: Row(
                children: [
                  GestureDetector(
                    onTap: () => Navigator.of(context).pop(),
                    child: Container(
                      width: 40,
                      height: 40,
                      decoration: BoxDecoration(
                        color: theme.surfaceContainer,
                        shape: BoxShape.circle,
                      ),
                      child: Icon(
                        Icons.arrow_back,
                        color: theme.onSurface,
                        size: 20,
                      ),
                    ),
                  ),
                  const SizedBox(width: 16),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'STEP 2 OF 2',
                        style: TextStyle(
                          fontSize: 10,
                          fontWeight: FontWeight.w700,
                          letterSpacing: 2.0,
                          color: theme.primary,
                        ),
                      ),
                      Text(
                        'Schedule Configuration',
                        style: TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.w800,
                          color: theme.onSurface,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),

            // ─── Content ───
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(24),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // ── Days of Week ──
                    _SectionLabel(theme: theme, label: 'WORKING DAYS'),
                    const SizedBox(height: 12),
                    Text(
                      'Select the days your institution operates.',
                      style: TextStyle(
                        fontSize: 13,
                        color: theme.onSurfaceVariant,
                      ),
                    ),
                    const SizedBox(height: 16),
                    Wrap(
                      spacing: 8,
                      children: List.generate(7, (i) {
                        final selected = _daysSelected[i];
                        return GestureDetector(
                          onTap: () {
                            setState(
                              () => _daysSelected[i] = !_daysSelected[i],
                            );
                            _numDays = _daysSelected.where((d) => d).length;
                          },
                          child: AnimatedContainer(
                            duration: const Duration(milliseconds: 200),
                            width: 48,
                            height: 48,
                            decoration: BoxDecoration(
                              color: selected
                                  ? theme.primary
                                  : theme.surfaceContainerHigh,
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: Center(
                              child: Text(
                                _dayLabels[i],
                                style: TextStyle(
                                  fontSize: 12,
                                  fontWeight: FontWeight.w700,
                                  color: selected
                                      ? theme.onPrimary
                                      : theme.onSurfaceVariant,
                                ),
                              ),
                            ),
                          ),
                        );
                      }),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      '$_numDays days selected',
                      style: TextStyle(
                        fontSize: 12,
                        color: theme.primary,
                        fontWeight: FontWeight.w600,
                      ),
                    ),

                    const SizedBox(height: 32),

                    // ── Number of Periods ──
                    _SectionLabel(theme: theme, label: 'PERIODS PER DAY'),
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        _StepperButton(
                          theme: theme,
                          icon: Icons.remove,
                          onTap: () {
                            if (_numPeriods > 1) {
                              setState(() => _numPeriods--);
                              _breakSlots.removeWhere((i) => i >= _numPeriods);
                              _regeneratePeriods();
                            }
                          },
                        ),
                        Expanded(
                          child: Center(
                            child: Text(
                              '$_numPeriods',
                              style: TextStyle(
                                fontSize: 48,
                                fontWeight: FontWeight.w800,
                                color: theme.onSurface,
                              ),
                            ),
                          ),
                        ),
                        _StepperButton(
                          theme: theme,
                          icon: Icons.add,
                          onTap: () {
                            if (_numPeriods < 12) {
                              setState(() => _numPeriods++);
                              _regeneratePeriods();
                            }
                          },
                        ),
                      ],
                    ),

                    const SizedBox(height: 32),

                    // ── School Start Time ──
                    _SectionLabel(theme: theme, label: 'SCHOOL START TIME'),
                    const SizedBox(height: 12),
                    GestureDetector(
                      onTap: () async {
                        final picked = await showTimePicker(
                          context: context,
                          initialTime: _schoolStart,
                        );
                        if (picked != null) {
                          setState(() => _schoolStart = picked);
                          _regeneratePeriods();
                        }
                      },
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 24,
                          vertical: 16,
                        ),
                        decoration: BoxDecoration(
                          color: theme.surfaceContainerHighest,
                          borderRadius: BorderRadius.circular(theme.cardRadius),
                        ),
                        child: Row(
                          children: [
                            Icon(
                              Icons.access_time,
                              color: theme.primary,
                              size: 24,
                            ),
                            const SizedBox(width: 16),
                            Text(
                              _formatTime(_schoolStart),
                              style: TextStyle(
                                fontSize: 24,
                                fontWeight: FontWeight.w700,
                                fontFamily: 'monospace',
                                color: theme.onSurface,
                              ),
                            ),
                            const Spacer(),
                            Text(
                              'TAP TO CHANGE',
                              style: TextStyle(
                                fontSize: 10,
                                fontWeight: FontWeight.w700,
                                letterSpacing: 1.0,
                                color: theme.onSurfaceVariant,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),

                    const SizedBox(height: 32),

                    // ── Period Duration ──
                    _SectionLabel(
                      theme: theme,
                      label: 'PERIOD DURATION (minutes)',
                    ),
                    const SizedBox(height: 12),
                    _DurationSlider(
                      theme: theme,
                      value: _periodDurationMinutes,
                      min: 25,
                      max: 60,
                      onChanged: (v) {
                        setState(() => _periodDurationMinutes = v);
                        _regeneratePeriods();
                      },
                    ),

                    const SizedBox(height: 24),

                    // ── Break Duration ──
                    _SectionLabel(
                      theme: theme,
                      label: 'BREAK DURATION (minutes)',
                    ),
                    const SizedBox(height: 12),
                    _DurationSlider(
                      theme: theme,
                      value: _breakDurationMinutes,
                      min: 5,
                      max: 45,
                      onChanged: (v) {
                        setState(() => _breakDurationMinutes = v);
                        _regeneratePeriods();
                      },
                    ),

                    const SizedBox(height: 32),

                    // ── Generated Schedule Preview ──
                    _SectionLabel(theme: theme, label: 'SCHEDULE PREVIEW'),
                    const SizedBox(height: 4),
                    Text(
                      'Tap a row to insert or remove a break AFTER that period.',
                      style: TextStyle(
                        fontSize: 12,
                        color: theme.onSurfaceVariant,
                      ),
                    ),
                    const SizedBox(height: 16),

                    ...List.generate(_periods.length, (i) {
                      final p = _periods[i];
                      return GestureDetector(
                        onTap: () {
                          if (p.isBreak) {
                            // Remove break
                            setState(() => _breakSlots.remove(i));
                          } else {
                            // Insert break after this period
                            setState(() => _breakSlots.add(i + 1));
                          }
                          _regeneratePeriods();
                        },
                        child: Container(
                          margin: const EdgeInsets.only(bottom: 4),
                          padding: const EdgeInsets.symmetric(
                            horizontal: 20,
                            vertical: 14,
                          ),
                          decoration: BoxDecoration(
                            color: p.isBreak
                                ? theme.surfaceContainerHigh.withValues(
                                    alpha: 0.6,
                                  )
                                : theme.surfaceContainer,
                            borderRadius: BorderRadius.circular(12),
                            border: p.isBreak
                                ? Border.all(
                                    color: theme.outlineVariant.withValues(
                                      alpha: 0.2,
                                    ),
                                    style: BorderStyle.solid,
                                  )
                                : null,
                          ),
                          child: Row(
                            children: [
                              // Color bar
                              Container(
                                width: 4,
                                height: 28,
                                decoration: BoxDecoration(
                                  color: p.isBreak
                                      ? theme.outlineVariant
                                      : theme.primary,
                                  borderRadius: BorderRadius.circular(2),
                                ),
                              ),
                              const SizedBox(width: 16),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      p.name,
                                      style: TextStyle(
                                        fontSize: 14,
                                        fontWeight: p.isBreak
                                            ? FontWeight.w400
                                            : FontWeight.w600,
                                        fontStyle: p.isBreak
                                            ? FontStyle.italic
                                            : FontStyle.normal,
                                        color: p.isBreak
                                            ? theme.onSurfaceVariant
                                            : theme.onSurface,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              Text(
                                '${p.startTime} — ${p.endTime}',
                                style: TextStyle(
                                  fontSize: 12,
                                  fontFamily: 'monospace',
                                  color: theme.onSurfaceVariant,
                                ),
                              ),
                              const SizedBox(width: 12),
                              Text(
                                '${p.durationMinutes}m',
                                style: TextStyle(
                                  fontSize: 12,
                                  fontWeight: FontWeight.w700,
                                  color: theme.primary,
                                ),
                              ),
                              if (p.isBreak) ...[
                                const SizedBox(width: 8),
                                Icon(Icons.close, size: 16, color: theme.error),
                              ],
                            ],
                          ),
                        ),
                      );
                    }),

                    const SizedBox(height: 12),
                    Text(
                      'School ends at ${_periods.isNotEmpty ? _periods.last.endTime : "—"}',
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                        color: theme.primary,
                      ),
                    ),
                  ],
                ),
              ),
            ),

            // ─── Bottom CTA ───
            Container(
              padding: const EdgeInsets.fromLTRB(24, 16, 24, 24),
              decoration: BoxDecoration(
                color: theme.surfaceContainerLow,
                borderRadius: const BorderRadius.vertical(
                  top: Radius.circular(32),
                ),
              ),
              child: SafeArea(
                top: false,
                child: GestureDetector(
                  onTap: () {
                    // Return the configuration to the parent screen
                    Navigator.of(context).pop(
                      ScheduleResult(
                        periods: _toPeriodModels(),
                        daysOfWeek: _selectedDays(),
                        maxPeriodsPerDay: _numPeriods,
                      ),
                    );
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
                        'CONFIRM SCHEDULE',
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
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ─── Helper Widgets ───

class _SectionLabel extends StatelessWidget {
  final dynamic theme;
  final String label;
  const _SectionLabel({required this.theme, required this.label});

  @override
  Widget build(BuildContext context) {
    return Text(
      label,
      style: TextStyle(
        fontSize: 10,
        fontWeight: FontWeight.w800,
        letterSpacing: 2.0,
        color: theme.onSurfaceVariant,
      ),
    );
  }
}

class _StepperButton extends StatelessWidget {
  final dynamic theme;
  final IconData icon;
  final VoidCallback onTap;
  const _StepperButton({
    required this.theme,
    required this.icon,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 56,
        height: 56,
        decoration: BoxDecoration(
          color: theme.surfaceContainerHigh,
          borderRadius: BorderRadius.circular(16),
        ),
        child: Icon(icon, color: theme.primary, size: 28),
      ),
    );
  }
}

class _DurationSlider extends StatelessWidget {
  final dynamic theme;
  final int value;
  final int min;
  final int max;
  final ValueChanged<int> onChanged;

  const _DurationSlider({
    required this.theme,
    required this.value,
    required this.min,
    required this.max,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Text(
          '${min}m',
          style: TextStyle(fontSize: 12, color: theme.onSurfaceVariant),
        ),
        Expanded(
          child: SliderTheme(
            data: SliderThemeData(
              activeTrackColor: theme.primary,
              inactiveTrackColor: theme.surfaceContainerHighest,
              thumbColor: theme.primary,
              overlayColor: theme.primary.withValues(alpha: 0.1),
              trackHeight: 4,
              thumbShape: const RoundSliderThumbShape(enabledThumbRadius: 10),
            ),
            child: Slider(
              value: value.toDouble(),
              min: min.toDouble(),
              max: max.toDouble(),
              divisions: max - min,
              label: '${value}m',
              onChanged: (v) => onChanged(v.round()),
            ),
          ),
        ),
        Text(
          '${max}m',
          style: TextStyle(fontSize: 12, color: theme.onSurfaceVariant),
        ),
        const SizedBox(width: 16),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          decoration: BoxDecoration(
            color: theme.surfaceContainerHigh,
            borderRadius: BorderRadius.circular(9999),
          ),
          child: Text(
            '${value} min',
            style: TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w700,
              color: theme.onSurface,
            ),
          ),
        ),
      ],
    );
  }
}

// ─── Data Classes ───

class _PeriodConfig {
  final String id;
  final String name;
  final String startTime;
  final String endTime;
  final bool isBreak;
  final int durationMinutes;

  const _PeriodConfig({
    required this.id,
    required this.name,
    required this.startTime,
    required this.endTime,
    required this.isBreak,
    required this.durationMinutes,
  });
}

/// Result returned to the Create Institution screen.
class ScheduleResult {
  final List<Period> periods;
  final List<String> daysOfWeek;
  final int maxPeriodsPerDay;

  const ScheduleResult({
    required this.periods,
    required this.daysOfWeek,
    required this.maxPeriodsPerDay,
  });
}

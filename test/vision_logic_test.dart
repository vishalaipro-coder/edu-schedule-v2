import 'package:flutter_test/flutter_test.dart';
import 'package:edu_schedule_flutter/shared/models/models.dart';

void main() {
  group('ADVANCED_SUITE: Multi-Timetable & Vision Logic Verification', () {
    
    test('M1: ScheduleVersion Model Integrity (Firestore Mapping)', () {
      final now = DateTime.now();
      final schedule = ScheduleVersion(
        id: 'summer_v1',
        name: 'Summer Schedule',
        isActive: true,
        createdAt: now,
      );

      final data = schedule.toFirestore();
      expect(data['name'], 'Summer Schedule');
      expect(data['isActive'], true);
    });

    test('M2: SubstitutionEntry Schedule-Awareness', () {
      final sub = SubstitutionEntry(
        id: 'sub_1',
        schoolId: 'school_A',
        scheduleId: 'summer_v1',
        leaveId: 'leave_1',
        absentTeacherId: 'T1',
        classId: '10A',
        dayOfWeek: 'Monday',
        periodId: 'p1',
        subjectId: 'Math',
        createdAt: DateTime.now(),
        date: DateTime.now(),
      );

      expect(sub.scheduleId, 'summer_v1');
      
      final copy = sub.copyWith(scheduleId: 'winter_v2');
      expect(copy.scheduleId, 'winter_v2');
      expect(copy.absentTeacherId, 'T1'); // Preserve other data
    });

    test('V4: Vision Batch Logic - JSON Schema Check', () {
      // SimulatingGemini output mapping to our model
      final Map<String, dynamic> mockAIResult = {
        'teachers': ['Mr. John', 'Ms. Sarah'],
        'classes': ['10A', '11B'],
        'slots': [
          {'teacher': 'Mr. John', 'class': '10A', 'period': 'p1', 'subject': 'Math', 'day': 'Monday'}
        ]
      };

      final List<dynamic> slots = mockAIResult['slots'];
      final firstSlot = slots[0];
      
      final entryId = TimetableEntry.generateId(
        firstSlot['class'], 
        firstSlot['day'], 
        firstSlot['period'], 
        firstSlot['subject']
      );

      expect(entryId.contains('10A'), true);
      expect(entryId.contains('Monday'), true);
    });
  });
}

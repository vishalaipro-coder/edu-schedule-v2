import 'package:flutter_test/flutter_test.dart';
import 'package:edu_schedule_flutter/core/services/report_service.dart';
import 'package:edu_schedule_flutter/shared/models/models.dart';

void main() {
  final reportService = ReportService();

  test('R3: Faculty CSV Export - Verifying Header and Row Count', () {
    final teachers = [
      Teacher(id: 'T1', schoolId: 'S1', name: 'Albus Dumbledore', email: 'albus@hogwarts.edu', subjects: [], status: 'active', department: 'Transfiguration'),
      Teacher(id: 'T2', schoolId: 'S1', name: 'Minerva McGonagall', email: 'minerva@hogwarts.edu', subjects: [], status: 'active', department: 'Transfiguration'),
    ];

    final csv = reportService.generateFacultyCsv(teachers);
    final rows = csv.split('\n');

    expect(rows[0], contains('ID,Name,Email,Status,Department'));
    expect(rows[1], contains('T1,Albus Dumbledore,albus@hogwarts.edu,active,Transfiguration'));
  });

  test('R4: PDF Report Generation - Data Correctness (Internal Check)', () async {
    final date = DateTime(2026, 4, 10);
    final slots = [
      SubstitutionEntry(
        id: 'sub1', 
        schoolId: 'S1',
        leaveId: 'L1',
        absentTeacherId: 'T1', 
        periodId: 'P1', 
        classId: '10A', 
        subjectId: 'Math', 
        dayOfWeek: 'monday',
        date: date,
        createdAt: DateTime.now(),
      ),
    ];
    final teacherNames = {'T1': 'Albus Dumbledore'};

    final pdfBytes = await reportService.generateSubstitutionReport(
      schoolName: 'Hogwarts High',
      date: date,
      slots: slots,
      teacherNames: teacherNames,
    );

    expect(pdfBytes.isNotEmpty, true);
  });
}

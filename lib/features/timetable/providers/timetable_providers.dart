import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/services/firestore_service.dart';
import '../../../shared/models/models.dart';
import '../../dashboard/providers/dashboard_providers.dart';

/// Stream of all timetable entries for the current school.
final timetableStreamProvider = StreamProvider<List<TimetableEntry>>((ref) {
  final schoolId = ref.watch(currentSchoolIdProvider);
  if (schoolId == null) return Stream.value([]);
  return ref.watch(firestoreServiceProvider).timetableStream(schoolId);
});

/// Stream of timetable entries filtered by class.
final classTimetableProvider =
    StreamProvider.family<List<TimetableEntry>, String>((ref, classId) {
      final schoolId = ref.watch(currentSchoolIdProvider);
      if (schoolId == null) return Stream.value([]);
      return ref
          .watch(firestoreServiceProvider)
          .classTimetableStream(schoolId, classId);
    });

/// Stream of timetable entries filtered by teacher.
final teacherTimetableProvider =
    StreamProvider.family<List<TimetableEntry>, String>((ref, teacherId) {
      final schoolId = ref.watch(currentSchoolIdProvider);
      if (schoolId == null) return Stream.value([]);
      return ref
          .watch(firestoreServiceProvider)
          .teacherTimetableStream(schoolId, teacherId);
    });

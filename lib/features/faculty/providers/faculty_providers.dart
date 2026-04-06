import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/services/firestore_service.dart';
import '../../../shared/models/models.dart';
import '../../dashboard/providers/dashboard_providers.dart';

/// Stream of all teachers for the current school.
final facultyListProvider = StreamProvider<List<Teacher>>((ref) {
  final schoolId = ref.watch(currentSchoolIdProvider);
  if (schoolId == null) return Stream.value([]);
  return ref.watch(firestoreServiceProvider).teachersStream(schoolId);
});

/// Currently selected teacher for editing.
final selectedTeacherProvider = StateProvider<Teacher?>((ref) => null);

/// Faculty CRUD operations notifier.
class FacultyNotifier extends StateNotifier<AsyncValue<void>> {
  final FirestoreService _firestore;
  final String? _schoolId;

  FacultyNotifier(this._firestore, this._schoolId)
    : super(const AsyncValue.data(null));

  Future<String?> addTeacher({
    required String name,
    required String email,
    required List<String> subjects,
    required String department,
    int maxPeriodsPerWeek = 30,
  }) async {
    if (_schoolId == null) return null;
    state = const AsyncValue.loading();
    try {
      final teacher = Teacher(
        id: '',
        schoolId: _schoolId,
        name: name,
        email: email,
        subjects: subjects,
        department: department,
        maxPeriodsPerWeek: maxPeriodsPerWeek,
        status: 'active',
      );
      final id = await _firestore.addTeacher(_schoolId, teacher);
      state = const AsyncValue.data(null);
      return id;
    } catch (e, st) {
      state = AsyncValue.error(e, st);
      return null;
    }
  }

  Future<void> updateTeacher(Teacher teacher) async {
    if (_schoolId == null) return;
    state = const AsyncValue.loading();
    try {
      await _firestore.updateTeacher(_schoolId, teacher);
      state = const AsyncValue.data(null);
    } catch (e, st) {
      state = AsyncValue.error(e, st);
    }
  }

  Future<void> deleteTeacher(String teacherId) async {
    if (_schoolId == null) return;
    state = const AsyncValue.loading();
    try {
      await _firestore.deleteTeacher(_schoolId, teacherId);
      state = const AsyncValue.data(null);
    } catch (e, st) {
      state = AsyncValue.error(e, st);
    }
  }
}

final facultyNotifierProvider =
    StateNotifierProvider<FacultyNotifier, AsyncValue<void>>((ref) {
      final firestore = ref.watch(firestoreServiceProvider);
      final schoolId = ref.watch(currentSchoolIdProvider);
      return FacultyNotifier(firestore, schoolId);
    });

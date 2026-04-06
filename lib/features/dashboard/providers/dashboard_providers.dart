import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/services/firestore_service.dart';
import '../../../core/services/auth_service.dart';
import '../../../shared/models/models.dart';

/// Provider for the current user's school ID.
final currentSchoolIdProvider = Provider<String?>((ref) {
  final user = ref.watch(currentUserProvider);
  return user.whenOrNull(data: (u) => u?.schoolId);
});

/// Stream of teachers for the current school.
final teachersStreamProvider = StreamProvider<List<Teacher>>((ref) {
  final schoolId = ref.watch(currentSchoolIdProvider);
  if (schoolId == null) return Stream.value([]);
  return ref.watch(firestoreServiceProvider).teachersStream(schoolId);
});

/// Stream of the school doc.
final schoolStreamProvider = StreamProvider<School?>((ref) {
  final schoolId = ref.watch(currentSchoolIdProvider);
  if (schoolId == null) return Stream.value(null);
  return ref.watch(firestoreServiceProvider).schoolStream(schoolId);
});

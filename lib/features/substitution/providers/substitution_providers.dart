import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/services/firestore_service.dart';
import '../../../shared/models/models.dart';
import '../../dashboard/providers/dashboard_providers.dart';

/// Stream of all substitution entries.
final substitutionsStreamProvider = StreamProvider<List<SubstitutionEntry>>((
  ref,
) {
  final schoolId = ref.watch(currentSchoolIdProvider);
  if (schoolId == null) return Stream.value([]);
  return ref.watch(firestoreServiceProvider).substitutionsStream(schoolId);
});

/// Stream of unassigned substitution entries only.
final unassignedSubstitutionsProvider = StreamProvider<List<SubstitutionEntry>>(
  (ref) {
    final schoolId = ref.watch(currentSchoolIdProvider);
    if (schoolId == null) return Stream.value([]);
    return ref
        .watch(firestoreServiceProvider)
        .unassignedSubstitutionsStream(schoolId);
  },
);

/// Stream of pending leave requests.
final pendingLeavesProvider = StreamProvider<List<LeaveRequest>>((ref) {
  final schoolId = ref.watch(currentSchoolIdProvider);
  if (schoolId == null) return Stream.value([]);
  return ref.watch(firestoreServiceProvider).pendingLeavesStream(schoolId);
});

/// Stream of all leave requests.
final allLeavesProvider = StreamProvider<List<LeaveRequest>>((ref) {
  final schoolId = ref.watch(currentSchoolIdProvider);
  if (schoolId == null) return Stream.value([]);
  return ref.watch(firestoreServiceProvider).leavesStream(schoolId);
});

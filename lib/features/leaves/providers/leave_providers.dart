import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import '../../../core/services/firestore_service.dart';
import '../../../shared/models/models.dart';
import '../../dashboard/providers/dashboard_providers.dart';
import '../../substitution/engine/substitution_engine.dart';

/// Leave management notifier — handles the full flow:
/// 1. Teacher submits leave
/// 2. Admin approves leave
/// 3. System generates substitution slots automatically
class LeaveNotifier extends StateNotifier<AsyncValue<void>> {
  final FirestoreService _firestore;
  final SubstitutionEngine _engine;
  final String? _schoolId;

  LeaveNotifier(this._firestore, this._engine, this._schoolId)
    : super(const AsyncValue.data(null));

  /// Submit a new leave request.
  Future<void> submitLeave({
    required String teacherId,
    required String teacherName,
    required DateTime date,
    required String reason,
    String? lessonPlanUrl,
  }) async {
    if (_schoolId == null) return;
    state = const AsyncValue.loading();
    try {
      await _firestore.createLeave(
        _schoolId,
        LeaveRequest(
          id: '',
          schoolId: _schoolId,
          teacherId: teacherId,
          teacherName: teacherName,
          date: date,
          reason: reason,
          lessonPlanUrl: lessonPlanUrl,
          createdAt: DateTime.now(),
        ),
      );
      state = const AsyncValue.data(null);
    } catch (e, st) {
      state = AsyncValue.error(e, st);
    }
  }

  /// Approve a leave request AND trigger substitution slot generation.
  /// This is the critical flow that connects leaves → substitutions.
  Future<void> approveLeave({
    required LeaveRequest leave,
    required String approvedBy,
  }) async {
    if (_schoolId == null) return;
    state = const AsyncValue.loading();
    try {
      // 1. Update leave status to approved
      await _firestore.approveLeave(_schoolId, leave.id, approvedBy);

      // 2. Determine the day of week from the leave date
      final dayOfWeek = DateFormat('EEEE').format(leave.date).toLowerCase();

      // 3. Generate substitution slots for ALL periods the absent teacher has
      await _engine.generateSlots(
        schoolId: _schoolId,
        leave: leave,
        dayOfWeek: dayOfWeek,
      );

      // 4. Log the audit
      await _firestore.addAuditEntry(
        _schoolId,
        AuditEntry(
          id: '',
          schoolId: _schoolId,
          adminId: approvedBy,
          action: 'leave_approved',
          details: {
            'leaveId': leave.id,
            'teacherId': leave.teacherId,
            'teacherName': leave.teacherName,
            'date': leave.date.toIso8601String(),
            'reason': leave.reason,
          },
          timestamp: DateTime.now(),
        ),
      );

      state = const AsyncValue.data(null);
    } catch (e, st) {
      state = AsyncValue.error(e, st);
    }
  }

  /// Reject a leave request.
  Future<void> rejectLeave(String leaveId) async {
    if (_schoolId == null) return;
    state = const AsyncValue.loading();
    try {
      await _firestore.rejectLeave(_schoolId, leaveId);
      state = const AsyncValue.data(null);
    } catch (e, st) {
      state = AsyncValue.error(e, st);
    }
  }
}

final leaveNotifierProvider =
    StateNotifierProvider<LeaveNotifier, AsyncValue<void>>((ref) {
      final firestore = ref.watch(firestoreServiceProvider);
      final engine = ref.watch(substitutionEngineProvider);
      final schoolId = ref.watch(currentSchoolIdProvider);
      return LeaveNotifier(firestore, engine, schoolId);
    });

/// Stream of all leave requests.
final allLeavesStreamProvider = StreamProvider<List<LeaveRequest>>((ref) {
  final schoolId = ref.watch(currentSchoolIdProvider);
  if (schoolId == null) return Stream.value([]);
  return ref.watch(firestoreServiceProvider).leavesStream(schoolId);
});

/// Stream of pending leave requests.
final pendingLeavesStreamProvider = StreamProvider<List<LeaveRequest>>((ref) {
  final schoolId = ref.watch(currentSchoolIdProvider);
  if (schoolId == null) return Stream.value([]);
  return ref.watch(firestoreServiceProvider).pendingLeavesStream(schoolId);
});

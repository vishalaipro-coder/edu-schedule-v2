import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../shared/models/models.dart';

/// Firestore service for all school data operations.
/// Every query is scoped to a schoolId (critical guardrail).
class FirestoreService {
  final FirebaseFirestore _db;

  FirestoreService({FirebaseFirestore? db})
    : _db = db ?? FirebaseFirestore.instance;

  // ═══════════════════════════════════════════════════════════════
  // SCHOOL
  // ═══════════════════════════════════════════════════════════════

  /// Get school by ID
  Future<School?> getSchool(String schoolId) async {
    final doc = await _db.collection('schools').doc(schoolId).get();
    return doc.exists ? School.fromFirestore(doc) : null;
  }

  /// Stream of school data
  Stream<School?> schoolStream(String schoolId) {
    return _db
        .collection('schools')
        .doc(schoolId)
        .snapshots()
        .map((doc) => doc.exists ? School.fromFirestore(doc) : null);
  }

  /// Update school periods
  Future<void> updatePeriods(String schoolId, List<Period> periods) async {
    await _db.collection('schools').doc(schoolId).update({
      'periods': periods.map((p) => p.toMap()).toList(),
    });
  }

  // ═══════════════════════════════════════════════════════════════
  // TEACHERS
  // ═══════════════════════════════════════════════════════════════

  /// Stream of all teachers for a school
  Stream<List<Teacher>> teachersStream(String schoolId) {
    return _db
        .collection('schools')
        .doc(schoolId)
        .collection('teachers')
        .orderBy('name')
        .snapshots()
        .map(
          (snap) => snap.docs.map((doc) => Teacher.fromFirestore(doc)).toList(),
        );
  }

  /// Get a single teacher
  Future<Teacher?> getTeacher(String schoolId, String teacherId) async {
    final doc = await _db
        .collection('schools')
        .doc(schoolId)
        .collection('teachers')
        .doc(teacherId)
        .get();
    return doc.exists ? Teacher.fromFirestore(doc) : null;
  }

  /// Add a new teacher
  Future<String> addTeacher(String schoolId, Teacher teacher) async {
    final ref = await _db
        .collection('schools')
        .doc(schoolId)
        .collection('teachers')
        .add(teacher.toFirestore());
    return ref.id;
  }

  /// Update teacher
  Future<void> updateTeacher(String schoolId, Teacher teacher) async {
    await _db
        .collection('schools')
        .doc(schoolId)
        .collection('teachers')
        .doc(teacher.id)
        .update(teacher.toFirestore());
  }

  /// Delete teacher
  Future<void> deleteTeacher(String schoolId, String teacherId) async {
    await _db
        .collection('schools')
        .doc(schoolId)
        .collection('teachers')
        .doc(teacherId)
        .delete();
  }

  // ═══════════════════════════════════════════════════════════════
  // TIMETABLE
  // ═══════════════════════════════════════════════════════════════

  /// Stream of all timetable entries for a school.
  Stream<List<TimetableEntry>> timetableStream(String schoolId) {
    return _db
        .collection('schools')
        .doc(schoolId)
        .collection('timetable')
        .snapshots()
        .map(
          (snap) => snap.docs
              .map((doc) => TimetableEntry.fromFirestore(doc))
              .toList(),
        );
  }

  /// Get timetable entries for a specific class.
  Stream<List<TimetableEntry>> classTimetableStream(
    String schoolId,
    String classId,
  ) {
    return _db
        .collection('schools')
        .doc(schoolId)
        .collection('timetable')
        .where('classId', isEqualTo: classId)
        .snapshots()
        .map(
          (snap) => snap.docs
              .map((doc) => TimetableEntry.fromFirestore(doc))
              .toList(),
        );
  }

  /// Get timetable entries for a specific teacher.
  Stream<List<TimetableEntry>> teacherTimetableStream(
    String schoolId,
    String teacherId,
  ) {
    return _db
        .collection('schools')
        .doc(schoolId)
        .collection('timetable')
        .where('teacherId', isEqualTo: teacherId)
        .snapshots()
        .map(
          (snap) => snap.docs
              .map((doc) => TimetableEntry.fromFirestore(doc))
              .toList(),
        );
  }

  /// Set a timetable entry (uses deterministic ID to prevent duplicates).
  Future<void> setTimetableEntry(String schoolId, TimetableEntry entry) async {
    await _db
        .collection('schools')
        .doc(schoolId)
        .collection('timetable')
        .doc(entry.id) // Deterministic ID!
        .set(entry.toFirestore());
  }

  /// Batch set multiple timetable entries for a specific schedule version.
  Future<void> batchSetTimetableEntries(
    String schoolId,
    String scheduleId,
    List<TimetableEntry> entries,
  ) async {
    final batch = _db.batch();
    for (var entry in entries) {
      final ref = _db
          .collection('schools')
          .doc(schoolId)
          .collection('schedules')
          .doc(scheduleId)
          .collection('entries')
          .doc(entry.id);
      batch.set(ref, entry.toFirestore());
    }
    await batch.commit();
  }

  /// Delete a timetable entry.
  Future<void> deleteTimetableEntry(String schoolId, String entryId) async {
    await _db
        .collection('schools')
        .doc(schoolId)
        .collection('timetable')
        .doc(entryId)
        .delete();
  }

  /// Clear all timetable entries for a school (Undo All).
  Future<void> clearTimetable(String schoolId) async {
    final batch = _db.batch();
    final snap = await _db
        .collection('schools')
        .doc(schoolId)
        .collection('timetable')
        .get();
    for (final doc in snap.docs) {
      batch.delete(doc.reference);
    }
    await batch.commit();
  }

  // ═══════════════════════════════════════════════════════════════
  // LEAVES
  // ═══════════════════════════════════════════════════════════════

  /// Stream of leave requests for a school.
  Stream<List<LeaveRequest>> leavesStream(String schoolId) {
    return _db
        .collection('schools')
        .doc(schoolId)
        .collection('leaves')
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map(
          (snap) =>
              snap.docs.map((doc) => LeaveRequest.fromFirestore(doc)).toList(),
        );
  }

  /// Stream of pending leave requests.
  Stream<List<LeaveRequest>> pendingLeavesStream(String schoolId) {
    return _db
        .collection('schools')
        .doc(schoolId)
        .collection('leaves')
        .where('status', isEqualTo: 'pending')
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map(
          (snap) =>
              snap.docs.map((doc) => LeaveRequest.fromFirestore(doc)).toList(),
        );
  }

  /// Create a leave request.
  Future<String> createLeave(String schoolId, LeaveRequest leave) async {
    final ref = await _db
        .collection('schools')
        .doc(schoolId)
        .collection('leaves')
        .add(leave.toFirestore());
    return ref.id;
  }

  /// Approve a leave request (and trigger substitution generation).
  Future<void> approveLeave(
    String schoolId,
    String leaveId,
    String approvedBy,
  ) async {
    await _db
        .collection('schools')
        .doc(schoolId)
        .collection('leaves')
        .doc(leaveId)
        .update({'status': 'approved', 'approvedBy': approvedBy});
  }

  /// Reject a leave request.
  Future<void> rejectLeave(String schoolId, String leaveId) async {
    await _db
        .collection('schools')
        .doc(schoolId)
        .collection('leaves')
        .doc(leaveId)
        .update({'status': 'rejected'});
  }

  // ═══════════════════════════════════════════════════════════════
  // SUBSTITUTIONS
  // ═══════════════════════════════════════════════════════════════

  /// Stream of substitution entries for a school.
  Stream<List<SubstitutionEntry>> substitutionsStream(String schoolId) {
    return _db
        .collection('schools')
        .doc(schoolId)
        .collection('substitutions')
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map(
          (snap) => snap.docs
              .map((doc) => SubstitutionEntry.fromFirestore(doc))
              .toList(),
        );
  }

  /// Stream of unassigned substitutions.
  Stream<List<SubstitutionEntry>> unassignedSubstitutionsStream(
    String schoolId,
  ) {
    return _db
        .collection('schools')
        .doc(schoolId)
        .collection('substitutions')
        .where('status', isEqualTo: 'unassigned')
        .snapshots()
        .map(
          (snap) => snap.docs
              .map((doc) => SubstitutionEntry.fromFirestore(doc))
              .toList(),
        );
  }

  /// Create substitution entries for a leave.
  Future<void> createSubstitutionEntries(
    String schoolId,
    List<SubstitutionEntry> entries,
  ) async {
    final batch = _db.batch();
    for (final entry in entries) {
      final ref = _db
          .collection('schools')
          .doc(schoolId)
          .collection('substitutions')
          .doc();
      batch.set(ref, entry.toFirestore());
    }
    await batch.commit();
  }

  /// Assign a substitute teacher to a substitution entry.
  Future<void> assignSubstitute(
    String schoolId,
    String subId,
    String teacherId,
    String reason,
  ) async {
    await _db
        .collection('schools')
        .doc(schoolId)
        .collection('substitutions')
        .doc(subId)
        .update({
          'assignedTeacherId': teacherId,
          'status': 'assigned',
          'assignmentReason': reason,
        });
  }

  // ═══════════════════════════════════════════════════════════════
  // AUDIT LOG
  // ═══════════════════════════════════════════════════════════════

  /// Add an audit log entry.
  Future<void> addAuditEntry(String schoolId, AuditEntry entry) async {
    await _db
        .collection('schools')
        .doc(schoolId)
        .collection('audit_log')
        .add(entry.toFirestore());
  }

  /// Stream of recent audit logs.
  Stream<List<AuditEntry>> auditLogStream(String schoolId, {int limit = 50}) {
    return _db
        .collection('schools')
        .doc(schoolId)
        .collection('audit_log')
        .orderBy('timestamp', descending: true)
        .limit(limit)
        .snapshots()
        .map(
          (snap) =>
              snap.docs.map((doc) => AuditEntry.fromFirestore(doc)).toList(),
        );
  }

  // ═══════════════════════════════════════════════════════════════
  // HELPER: Get teacher's current weekly load
  // ═══════════════════════════════════════════════════════════════

  /// Count how many periods a teacher currently has assigned this week.
  Future<int> getTeacherWeeklyLoad(String schoolId, String teacherId) async {
    final snap = await _db
        .collection('schools')
        .doc(schoolId)
        .collection('timetable')
        .where('teacherId', isEqualTo: teacherId)
        .get();
    return snap.docs.length;
  }

  /// Get all timetable entries for a teacher on a specific day.
  Future<List<TimetableEntry>> getTeacherDaySchedule(
    String schoolId,
    String teacherId,
    String dayOfWeek,
  ) async {
    final snap = await _db
        .collection('schools')
        .doc(schoolId)
        .collection('timetable')
        .where('teacherId', isEqualTo: teacherId)
        .where('dayOfWeek', isEqualTo: dayOfWeek)
        .get();
    return snap.docs.map((doc) => TimetableEntry.fromFirestore(doc)).toList();
  }

  /// Get ALL timetable entries for the school.
  Future<List<TimetableEntry>> getSchoolTimetable(String schoolId) async {
    final snap = await _db
        .collection('schools')
        .doc(schoolId)
        .collection('timetable')
        .get();
    return snap.docs.map((doc) => TimetableEntry.fromFirestore(doc)).toList();
  }

  /// Get ALL substitutions for the school.
  Future<List<SubstitutionEntry>> getSchoolSubstitutions(
    String schoolId,
  ) async {
    final snap = await _db
        .collection('schools')
        .doc(schoolId)
        .collection('substitutions')
        .get();
    return snap.docs
        .map((doc) => SubstitutionEntry.fromFirestore(doc))
        .toList();
  }

  // ═══════════════════════════════════════════════════════════════
  // USERS
  // ═══════════════════════════════════════════════════════════════

  // ═══════════════════════════════════════════════════════════════
  // MULTI-TENANCY & INVITATIONS
  // ═══════════════════════════════════════════════════════════════

  /// Create a new named timetable version.
  Future<void> createSchedule({
    required String schoolId,
    required String scheduleId,
    required String name,
  }) async {
    final schedule = ScheduleVersion(
      id: scheduleId,
      name: name,
      createdAt: DateTime.now(),
      isActive: false,
    );
    
    await _db
        .collection('schools')
        .doc(schoolId)
        .collection('schedules')
        .doc(scheduleId)
        .set(schedule.toFirestore());
  }

  /// Resolve a unique 6-digit invite code to a School ID.
  Future<String?> resolveInviteCode(String code) async {
    final snap = await _db
        .collection('invite_codes')
        .where('code', isEqualTo: code.toUpperCase())
        .where('active', isEqualTo: true)
        .limit(1)
        .get();
        
    if (snap.docs.isEmpty) return null;
    return snap.docs.first.data()['schoolId'] as String?;
  }

  /// Join a school using a verified invite code.
  Future<void> joinSchool(String uid, String schoolId, String role) async {
    // 1. Update user document
    await _db.collection('users').doc(uid).update({
      'schoolId': schoolId,
      'role': role,
    });
    
    // 2. Add as a teacher/admin in the school's sub-collection for registry
    // This is the referential link that 'hardens' the tenant membership.
    await _db.collection('schools').doc(schoolId).collection('teachers').doc(uid).set({
      'uid': uid,
      'role': role,
      'joinedAt': FieldValue.serverTimestamp(),
    }, SetOptions(merge: true));
  }

  /// Update FCM Token for a user
  Future<void> updateUserFcmToken(String uid, String token) async {
    await _db.collection('users').doc(uid).update({'fcmToken': token});
  }
}

/// Provider for [FirestoreService].
final firestoreServiceProvider = Provider<FirestoreService>(
  (ref) => FirestoreService(),
);

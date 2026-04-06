import 'dart:math';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../shared/models/models.dart';

/// Firebase Authentication + Firestore user management service.
class AuthService {
  final FirebaseAuth _auth;
  final FirebaseFirestore _firestore;

  AuthService({FirebaseAuth? auth, FirebaseFirestore? firestore})
    : _auth = auth ?? FirebaseAuth.instance,
      _firestore = firestore ?? FirebaseFirestore.instance;

  /// Current Firebase user stream.
  Stream<User?> get authStateChanges => _auth.authStateChanges();

  /// Current user ID.
  String? get currentUserId => _auth.currentUser?.uid;

  /// Register a new admin and create their school.
  Future<AppUser> registerAdmin({
    required String email,
    required String password,
    required String name,
    required String schoolName,
  }) async {
    // 1. Create Firebase Auth user
    final credential = await _auth.createUserWithEmailAndPassword(
      email: email,
      password: password,
    );
    final uid = credential.user!.uid;

    // 2. Generate a unique join code for the school
    final joinCode = _generateJoinCode();

    // 3. Create school document
    final schoolRef = _firestore.collection('schools').doc();
    final school = School(
      id: schoolRef.id,
      name: schoolName,
      adminUid: uid,
      joinCode: joinCode,
      periods: _defaultPeriods(),
      config: const SchoolConfig(),
      createdAt: DateTime.now(),
    );
    await schoolRef.set(school.toFirestore());

    // 4. Create user document
    final user = AppUser(
      uid: uid,
      name: name,
      email: email,
      role: 'admin',
      schoolId: schoolRef.id,
      status: 'active',
      createdAt: DateTime.now(),
    );
    await _firestore.collection('users').doc(uid).set(user.toFirestore());

    return user;
  }

  /// Register a teacher/staff who joins via code.
  Future<AppUser> registerTeacher({
    required String email,
    required String password,
    required String name,
    required String joinCode,
  }) async {
    // 1. Find school by join code
    final schoolQuery = await _firestore
        .collection('schools')
        .where('joinCode', isEqualTo: joinCode)
        .limit(1)
        .get();

    if (schoolQuery.docs.isEmpty) {
      throw Exception('Invalid join code. No institution found.');
    }

    final schoolId = schoolQuery.docs.first.id;

    // 2. Create Firebase Auth user
    final credential = await _auth.createUserWithEmailAndPassword(
      email: email,
      password: password,
    );
    final uid = credential.user!.uid;

    // 3. Create user document (pending approval)
    final user = AppUser(
      uid: uid,
      name: name,
      email: email,
      role: 'teacher',
      schoolId: schoolId,
      status: 'pending_approval',
      createdAt: DateTime.now(),
    );
    await _firestore.collection('users').doc(uid).set(user.toFirestore());

    return user;
  }

  /// Sign in with email and password.
  Future<AppUser> signIn({
    required String email,
    required String password,
  }) async {
    final credential = await _auth.signInWithEmailAndPassword(
      email: email,
      password: password,
    );
    final uid = credential.user!.uid;

    final userDoc = await _firestore.collection('users').doc(uid).get();
    if (!userDoc.exists) {
      throw Exception('User profile not found. Please register first.');
    }

    return AppUser.fromFirestore(userDoc);
  }

  /// Sign out.
  Future<void> signOut() async {
    await _auth.signOut();
  }

  /// Get current user's AppUser profile.
  Future<AppUser?> getCurrentUser() async {
    final uid = currentUserId;
    if (uid == null) return null;

    final doc = await _firestore.collection('users').doc(uid).get();
    if (!doc.exists) return null;

    return AppUser.fromFirestore(doc);
  }

  /// Stream of the current user's profile.
  Stream<AppUser?> userStream() {
    final uid = currentUserId;
    if (uid == null) return Stream.value(null);

    return _firestore
        .collection('users')
        .doc(uid)
        .snapshots()
        .map((doc) => doc.exists ? AppUser.fromFirestore(doc) : null);
  }

  /// Approve a pending user (admin action).
  Future<void> approveUser(String userId) async {
    await _firestore.collection('users').doc(userId).update({
      'status': 'active',
    });
  }

  /// Reject/block a pending user (admin action).
  Future<void> rejectUser(String userId) async {
    await _firestore.collection('users').doc(userId).update({
      'status': 'blocked',
    });
  }

  /// Get all pending approval users for a school.
  Stream<List<AppUser>> pendingUsersStream(String schoolId) {
    return _firestore
        .collection('users')
        .where('schoolId', isEqualTo: schoolId)
        .where('status', isEqualTo: 'pending_approval')
        .snapshots()
        .map(
          (snap) => snap.docs.map((doc) => AppUser.fromFirestore(doc)).toList(),
        );
  }

  /// Generate a random 6-digit join code.
  String _generateJoinCode() {
    final rng = Random();
    return (100000 + rng.nextInt(900000)).toString();
  }

  /// Default 8-period school day.
  List<Period> _defaultPeriods() {
    return [
      const Period(
        id: 'period_1',
        name: 'Period 1',
        startTime: '08:00',
        endTime: '08:40',
      ),
      const Period(
        id: 'period_2',
        name: 'Period 2',
        startTime: '08:40',
        endTime: '09:20',
      ),
      const Period(
        id: 'period_3',
        name: 'Period 3',
        startTime: '09:20',
        endTime: '10:00',
      ),
      const Period(
        id: 'recess',
        name: 'Recess',
        startTime: '10:00',
        endTime: '10:20',
        isBreak: true,
      ),
      const Period(
        id: 'period_4',
        name: 'Period 4',
        startTime: '10:20',
        endTime: '11:00',
      ),
      const Period(
        id: 'period_5',
        name: 'Period 5',
        startTime: '11:00',
        endTime: '11:40',
      ),
      const Period(
        id: 'lunch',
        name: 'Lunch',
        startTime: '11:40',
        endTime: '12:20',
        isBreak: true,
      ),
      const Period(
        id: 'period_6',
        name: 'Period 6',
        startTime: '12:20',
        endTime: '13:00',
      ),
      const Period(
        id: 'period_7',
        name: 'Period 7',
        startTime: '13:00',
        endTime: '13:40',
      ),
      const Period(
        id: 'period_8',
        name: 'Period 8',
        startTime: '13:40',
        endTime: '14:20',
      ),
    ];
  }

  /// Register admin with custom schedule configuration from the wizard.
  Future<AppUser> registerAdminWithConfig({
    required String email,
    required String password,
    required String name,
    required String schoolName,
    required List<Period> periods,
    required List<String> daysOfWeek,
    required int maxPeriodsPerDay,
  }) async {
    // 1. Create Firebase Auth user
    final credential = await _auth.createUserWithEmailAndPassword(
      email: email,
      password: password,
    );
    final uid = credential.user!.uid;

    // 2. Generate a unique join code for the school
    final joinCode = _generateJoinCode();

    // 3. Create school document with custom config
    final schoolRef = _firestore.collection('schools').doc();
    final school = School(
      id: schoolRef.id,
      name: schoolName,
      adminUid: uid,
      joinCode: joinCode,
      periods: periods,
      config: SchoolConfig(
        maxPeriodsPerDay: maxPeriodsPerDay,
        daysOfWeek: daysOfWeek,
      ),
      createdAt: DateTime.now(),
    );
    await schoolRef.set(school.toFirestore());

    // 4. Create user document
    final user = AppUser(
      uid: uid,
      name: name,
      email: email,
      role: 'admin',
      schoolId: schoolRef.id,
      status: 'active',
      createdAt: DateTime.now(),
    );
    await _firestore.collection('users').doc(uid).set(user.toFirestore());

    return user;
  }
}

/// Provider for [AuthService].
final authServiceProvider = Provider<AuthService>((ref) => AuthService());

/// Stream provider for auth state.
final authStateProvider = StreamProvider<User?>((ref) {
  return ref.watch(authServiceProvider).authStateChanges;
});

/// Stream provider for current user profile.
final currentUserProvider = StreamProvider<AppUser?>((ref) {
  final authState = ref.watch(authStateProvider);
  return authState.when(
    data: (user) {
      if (user == null) return Stream.value(null);
      return ref.watch(authServiceProvider).userStream();
    },
    loading: () => Stream.value(null),
    error: (_, __) => Stream.value(null),
  );
});

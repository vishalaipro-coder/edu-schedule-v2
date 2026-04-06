import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter/foundation.dart';
import 'firebase_options.dart';
import 'shared/models/models.dart';
import 'core/services/firestore_service.dart';
import 'features/substitution/engine/substitution_engine.dart';
import 'dart:math';
import 'package:intl/intl.dart';
import 'dart:io' show exit;

const String SCHOOL_ID = 'stitch-regional-high';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
  
  // print("🔑 Signing in anonymously...");
  // await FirebaseAuth.instance.signInAnonymously();
  
  final db = FirebaseFirestore.instance;
  final firestoreService = FirestoreService(db: db);
  final engine = SubstitutionEngine(firestoreService);

  print("🚨 Starting Absence Simulation (Stress Level: Extreme)...");

  // 1. Fetch live teachers
  final teachersSnap = await db.collection('schools').doc(SCHOOL_ID).collection('teachers').get();
  final teachers = teachersSnap.docs.map((d) => Teacher.fromFirestore(d)).toList();
  print("📋 Total Teachers available: ${teachers.length}");

  // 2. Select 40 random teachers to be absent today
  final random = Random();
  teachers.shuffle(random);
  final absentTeachers = teachers.take(40).toList();
  print("❌ Selected ${absentTeachers.length} teachers for absence.");

  final today = DateTime.now();
  final dayName = DateFormat('EEEE').format(today).toLowerCase();

  // 3. Create approved leave requests and generate slots
  for (final teacher in absentTeachers) {
    final leaveId = 'STRESS_${teacher.id}_${today.day}';
    final leave = LeaveRequest(
      id: leaveId,
      schoolId: SCHOOL_ID,
      teacherId: teacher.id,
      teacherName: teacher.name,
      date: today,
      reason: 'Stress Test Absence',
      status: 'approved',
      createdAt: DateTime.now(),
    );

    await db.collection('schools').doc(SCHOOL_ID).collection('leaves').doc(leaveId).set(leave.toFirestore());

    // Trigger slot generation
    await engine.generateSlots(
      schoolId: SCHOOL_ID,
      leave: leave,
      dayOfWeek: dayName,
    );
    print("  Generated slots for ${teacher.name}...");
  }

  print("⚡ Running batch auto-assignment for all generated slots...");
  
  // Fetch unassigned slots
  final slotsSnap = await db.collection('schools')
      .doc(SCHOOL_ID)
      .collection('substitutions')
      .where('status', isEqualTo: 'unassigned')
      .get();
  final unassignedSlots = slotsSnap.docs.map((d) => SubstitutionEntry.fromFirestore(d)).toList();
  print("🔍 Found ${unassignedSlots.length} unassigned slots.");

  final batchResult = await engine.batchAutoAssign(
    schoolId: SCHOOL_ID,
    unassignedSlots: unassignedSlots,
    allTeachers: teachers,
  );
  
  print("📊 Simulation Results:");
  print("  Total Slots: ${batchResult.totalSlots}");
  print("  Successfully Assigned: ${batchResult.assigned}");
  print("  Failed/Pending: ${batchResult.failed}");
  print("  Success Rate: ${(batchResult.successRate * 100).toStringAsFixed(1)}%");

  print("✅ ABSENCE SIMULATION COMPLETE!");
  
  if (!kIsWeb) {
    exit(0);
  } else {
    print("🌐 Running on web, please close the tab manually.");
  }
}

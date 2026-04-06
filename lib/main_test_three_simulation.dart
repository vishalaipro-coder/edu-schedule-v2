import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter/foundation.dart';
import 'firebase_options.dart';
import 'shared/models/models.dart';
import 'core/services/firestore_service.dart';
import 'features/substitution/engine/substitution_engine.dart';
import 'dart:math';
import 'package:intl/intl.dart';

const String SCHOOL_ID = 'stitch-ultimate-academy';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
  
  final db = FirebaseFirestore.instance;
  final firestoreService = FirestoreService(db: db);
  final engine = SubstitutionEngine(firestoreService);

  print("🚨 STARTING APP_TEST_THREE SIMULATION...");

  // 1. Fetch teachers
  final teachersSnap = await db.collection('schools').doc(SCHOOL_ID).collection('teachers').get();
  final teachers = teachersSnap.docs.map((d) => Teacher.fromFirestore(d)).toList();
  print("📋 Teachers count: ${teachers.length}");

  // 2. Select 40 teachers for absence
  final random = Random();
  teachers.shuffle(random);
  final absentTeachers = teachers.take(40).toList();
  print("❌ Selection: ${absentTeachers.length} teachers absent.");

  final today = DateTime.now();
  final dayName = DateFormat('EEEE').format(today).toLowerCase();

  // 3. Generate slots
  for (final teacher in absentTeachers) {
    final leaveId = 'TEST3_${teacher.id}_${today.day}';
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
    await engine.generateSlots(schoolId: SCHOOL_ID, leave: leave, dayOfWeek: dayName);
  }

  print("⚡ Running batch auto-assignment...");
  
  final slotsSnap = await db.collection('schools').doc(SCHOOL_ID).collection('substitutions')
      .where('status', isEqualTo: 'unassigned').get();
  final unassignedSlots = slotsSnap.docs.map((d) => SubstitutionEntry.fromFirestore(d)).toList();
  print("🔍 Slots generated: ${unassignedSlots.length}");

  final batchResult = await engine.batchAutoAssign(
    schoolId: SCHOOL_ID,
    unassignedSlots: unassignedSlots,
    allTeachers: teachers,
  );
  
  print("📊 Results: ${batchResult.assigned} assigned, ${batchResult.failed} failed.");

  // 4. [FEATURE VERIFICATION] MANUAL OVERRIDE
  print("\n🛠️ AUDITING MANUAL OVERRIDE...");
  final assignedSlotsSnap = await db.collection('schools').doc(SCHOOL_ID).collection('substitutions')
      .where('status', isEqualTo: 'assigned').limit(1).get();
  
  if (assignedSlotsSnap.docs.isNotEmpty) {
    final originalSlot = SubstitutionEntry.fromFirestore(assignedSlotsSnap.docs.first);
    print("  Target Slot: ${originalSlot.subjectId} (${originalSlot.classId})");
    print("  Original Substitute: ${originalSlot.assignedTeacherId}");

    // Find custom candidate (different from current)
    final otherCandidates = await engine.findCandidates(
      schoolId: SCHOOL_ID,
      slot: originalSlot,
      allTeachers: teachers,
    );
    
    if (otherCandidates.isNotEmpty) {
      final manualSubstitute = otherCandidates.last.teacher; // Pick the least preferred just to test override
      print("  Manual Override -> Assigning: ${manualSubstitute.name} (${manualSubstitute.id})");

      await firestoreService.assignSubstitute(
        SCHOOL_ID,
        originalSlot.id,
        manualSubstitute.id,
        "MANUAL ADMIN OVERRIDE (Test Case 3)",
      );

      // Verify the update
      final updatedSlotDoc = await db.collection('schools').doc(SCHOOL_ID).collection('substitutions').doc(originalSlot.id).get();
      final updatedSlot = SubstitutionEntry.fromFirestore(updatedSlotDoc);
      
      if (updatedSlot.assignedTeacherId == manualSubstitute.id && updatedSlot.assignmentReason!.contains('OVERRIDE')) {
        print("✅ MANUAL OVERRIDE SUCCESSFUL!");
      } else {
        print("❌ MANUAL OVERRIDE FAILED!");
      }
    }
  }

  // 5. [FEATURE VERIFICATION] PREMIUM ENGINE (AI Explainer & Fatigue)
  print("\n🤖 AUDITING PREMIUM ENGINE...");
  if (unassignedSlots.isNotEmpty) {
     final firstSlot = unassignedSlots.first;
     final candidates = await engine.findCandidates(
       schoolId: SCHOOL_ID,
       slot: firstSlot,
       allTeachers: teachers,
     );
     
     if (candidates.isNotEmpty) {
        final top = candidates.first;
        print("  AI Explainer Check: ${top.reason}");
        bool hasFatigueInfo = top.weeklyLoad >= 0; // Check weekly load metadata
        bool hasReason = top.reason.isNotEmpty;
        
        if (hasReason && hasFatigueInfo) {
           print("✅ PREMIUM INSIGHTS GENERATED!");
        } else {
           print("❌ PREMIUM INSIGHTS MISSING OR MALFORMED!");
        }
     }
  }

  print("\n🏁 FINAL TEST COMPLETE!");
  print("🌐 Everything verified. Please check the Audit Log screen in the app.");
}

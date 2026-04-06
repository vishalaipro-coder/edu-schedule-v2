import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter/foundation.dart';
import 'firebase_options.dart';
import 'shared/models/models.dart';
import 'dart:math';

const String SCHOOL_ID = 'stitch-ultimate-academy';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
  
  final db = FirebaseFirestore.instance;

  print("🚀 INITIALIZING APP_TEST_THREE SEEDER...");
  print("🏫 Target: $SCHOOL_ID (Ultimate Academy)");

  try {
    // 1. Create School Doc with PREMIUM tier
    await db.collection('schools').doc(SCHOOL_ID).set({
      'name': 'Stitch Ultimate Academy',
      'premiumTier': 'premium',
      'createdAt': FieldValue.serverTimestamp(),
      'features': {
        'aiBestFitExplainer': true,
        'predictiveFatigueMonitoring': true,
        'bulkCsvImporter': true,
      }
    });
    print("✅ School doc created.");

    // 2. Create 80 Faculty Members across 12 subjects
    final subjects = ['Mathematics', 'Physics', 'Chemistry', 'Biology', 'English', 'History', 'Geography', 'Art', 'PE', 'Computer Science', 'Economics', 'Business Studies'];
    final teachers = <Teacher>[];
    
    for (int i = 1; i <= 80; i++) {
      final mainSubject = subjects[i % subjects.length];
      final secondSubject = subjects[(i + 1) % subjects.length];
      
      final t = Teacher(
        id: 'T$i',
        schoolId: SCHOOL_ID,
        name: 'Faculty $i',
        email: 'teacher$i@ultimate.edu',
        subjects: [mainSubject, secondSubject],
        status: 'active',
        maxPeriodsPerWeek: 25 + (i % 5), // 25 to 29
        charges: [],
      );
      teachers.add(t);
      
      await db.collection('schools').doc(SCHOOL_ID).collection('teachers').doc(t.id).set(t.toFirestore());
      if (i % 20 == 0) print("  Created $i teachers...");
    }

    // 3. Create 30 Classes (6-10: 4 sections, 11-12: 5 sections)
    final classIds = <String>[];
    for (int grade = 6; grade <= 10; grade++) {
      for (String section in ['A', 'B', 'C', 'D']) {
        classIds.add('$grade-$section');
      }
    }
    for (int grade = 11; grade <= 12; grade++) {
      for (String section in ['A', 'B', 'C', 'D', 'E']) {
        classIds.add('$grade-$section');
      }
    }

    for (final cid in classIds) {
      await db.collection('schools').doc(SCHOOL_ID).collection('classes').doc(cid).set({
        'id': cid,
        'schoolId': SCHOOL_ID,
        'name': 'Class $cid',
      });
    }
    print("📚 Created ${classIds.length} classes.");

    // 4. Generate Timetable (1,440 slots)
    // Day-based distribution
    final days = ['monday', 'tuesday', 'wednesday', 'thursday', 'friday', 'saturday'];
    final periods = List.generate(8, (index) => 'period_${index + 1}');

    int totalSlots = 0;
    WriteBatch batch = db.batch();
    int entriesInBatch = 0;

    for (final cid in classIds) {
      for (final day in days) {
        for (final period in periods) {
          final subjectIdx = (classIds.indexOf(cid) + days.indexOf(day) + periods.indexOf(period)) % subjects.length;
          final subject = subjects[subjectIdx];
          
          final eligibleTeachers = teachers.where((t) => t.subjects.contains(subject)).toList();
          final teacher = eligibleTeachers[totalSlots % eligibleTeachers.length];

          final entry = TimetableEntry(
            id: TimetableEntry.generateId(cid, day, period, subject),
            schoolId: SCHOOL_ID,
            classId: cid,
            dayOfWeek: day,
            periodId: period,
            subjectId: subject,
            teacherId: teacher.id,
          );

          batch.set(
            db.collection('schools').doc(SCHOOL_ID).collection('timetable').doc(entry.id),
            entry.toFirestore(),
          );

          totalSlots++;
          entriesInBatch++;

          if (entriesInBatch >= 400) {
            await batch.commit();
            batch = db.batch(); // <--- RESET BATCH
            entriesInBatch = 0;
            print("  Committed $totalSlots slots...");
          }
        }
      }
    }

    if (entriesInBatch > 0) await batch.commit();
    print("✅ SEEDING COMPLETE! Total Slots: $totalSlots");
  } catch (e) {
    print("❌ ERROR DURING SEEDING: $e");
  }
}

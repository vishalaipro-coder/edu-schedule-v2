import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter/foundation.dart';
import 'firebase_options.dart';
import 'shared/models/models.dart';
import 'dart:math';
import 'dart:io' show exit;

const String SCHOOL_ID = 'stitch-regional-high';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
  
  // print("🔑 Signing in anonymously...");
  // await FirebaseAuth.instance.signInAnonymously();
  
  final db = FirebaseFirestore.instance;

  print("🚀 Starting Stress Seeding Phase...");

  // 1. Seed School
  print("🏫 Seeding School...");
  final periods = [
    Period(id: 'p1', name: 'Period 1', startTime: '08:00', endTime: '08:45', isBreak: false),
    Period(id: 'p2', name: 'Period 2', startTime: '08:45', endTime: '09:30', isBreak: false),
    Period(id: 'p3', name: 'Period 3', startTime: '09:30', endTime: '10:15', isBreak: false),
    Period(id: 'p4', name: 'Period 4', startTime: '10:15', endTime: '11:00', isBreak: false),
    Period(id: 'lunch', name: 'Lunch', startTime: '11:00', endTime: '12:00', isBreak: true),
    Period(id: 'p5', name: 'Period 5', startTime: '12:00', endTime: '12:45', isBreak: false),
    Period(id: 'p6', name: 'Period 6', startTime: '12:45', endTime: '13:30', isBreak: false),
    Period(id: 'p7', name: 'Period 7', startTime: '13:30', endTime: '14:15', isBreak: false),
    Period(id: 'p8', name: 'Period 8', startTime: '14:15', endTime: '15:00', isBreak: false),
  ];

  await db.collection('schools').doc(SCHOOL_ID).set({
    'name': 'Stitch Regional High School',
    'adminUid': 'admin_stress_test',
    'joinCode': '123456',
    'periods': periods.map((p) => p.toMap()).toList(),
    'config': {
      'maxPeriodsPerDay': 8,
      'defaultMaxTeacherLoad': 30,
      'daysOfWeek': ['monday', 'tuesday', 'wednesday', 'thursday', 'friday', 'saturday'],
      'enableAutoSubstitution': true,
      'enableFatigueMonitoring': true,
    },
    'createdAt': FieldValue.serverTimestamp(),
  });

  // 2. Seed 70 Faculty Members
  print("👨‍🏫 Seeding 70 Faculty Members...");
  final subjectsPool = [
    'Mathematics', 'English', 'Physics', 'Chemistry', 'Biology', 
    'History', 'Geography', 'Computer Science', 'Physical Education', 
    'Art', 'French', 'Economics'
  ];
  
  final teachers = <Teacher>[];
  for (int i = 1; i <= 70; i++) {
    final mainSub = subjectsPool[(i - 1) % subjectsPool.length];
    final teacher = Teacher(
      id: 'T$i',
      name: 'Teacher $i',
      email: 'teacher_$i@stitch.edu',
      subjects: [mainSub],
      maxPeriodsPerWeek: (mainSub == 'Physical Education' || mainSub == 'Art') ? 25 : 30,
      status: 'active',
      schoolId: SCHOOL_ID,
    );
    if (i % 3 == 0) teacher.subjects.add(subjectsPool[i % subjectsPool.length]);
    
    await db.collection('schools').doc(SCHOOL_ID).collection('teachers').doc(teacher.id).set(teacher.toFirestore());
    teachers.add(teacher);
    if (i % 10 == 0) print("  Added $i teachers...");
  }

  // 3. Seed 28 Classes (6th to 12th, A-D sections)
  print("🏫 Seeding 28 Classes...");
  final classes = <String>[];
  for (int grade = 6; grade <= 12; grade++) {
    for (var section in ['A', 'B', 'C', 'D']) {
      classes.add('$grade-$section');
    }
  }

  // 4. Dense Timetable (8 periods/day, 6 days/week)
  print("📅 Seeding Dense Timetable (~1300 entries)...");
  final days = ['monday', 'tuesday', 'wednesday', 'thursday', 'friday', 'saturday'];
  final pids = ['p1', 'p2', 'p3', 'p4', 'p5', 'p6', 'p7', 'p8'];
  
  final random = Random();
  WriteBatch batch = db.batch();
  int count = 0;

  for (final cid in classes) {
    for (final day in days) {
      for (final pid in pids) {
        final teacher = teachers[random.nextInt(teachers.length)];
        final entryId = '${cid}_${day}_${pid}_${teacher.subjects[0]}';
        final entryRef = db.collection('schools').doc(SCHOOL_ID).collection('timetable').doc(entryId);
        
        batch.set(entryRef, {
          'schoolId': SCHOOL_ID,
          'classId': cid,
          'dayOfWeek': day,
          'periodId': pid,
          'subjectId': teacher.subjects[0],
          'teacherId': teacher.id,
        });
        
        count++;
        if (count >= 450) {
          await batch.commit();
          batch = db.batch();
          count = 0;
          print("  Committed batch (450 entries)...");
        }
      }
    }
  }

  // Add the 2nd part of the split class manually
  final splitEntryRef = db.collection('schools').doc(SCHOOL_ID).collection('timetable').doc('11-A_wednesday_p4_Physical_Education');
  await splitEntryRef.set({
    'schoolId': SCHOOL_ID,
    'classId': '11-A',
    'dayOfWeek': 'wednesday',
    'periodId': 'p4',
    'subjectId': 'Physical Education',
    'teacherId': 'T9', // Randomly pick T9 as PE teacher
  });

  await batch.commit();
  print("✅ STRESS TEST SEEDING COMPLETE!");
  
  if (!kIsWeb) {
    exit(0);
  } else {
    print("🌐 Running on web, please close the tab manually.");
  }
}

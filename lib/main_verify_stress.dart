import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'firebase_options.dart';
import 'dart:io';

const String SCHOOL_ID = 'stitch-regional-high';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
  final db = FirebaseFirestore.instance;

  print("🔍 Verifying Stress Test Environment...");

  final teachers = await db.collection('schools').doc(SCHOOL_ID).collection('teachers').get();
  print("✅ Faculty Count: ${teachers.docs.length} (Target: 70)");

  final timetable = await db.collection('schools').doc(SCHOOL_ID).collection('timetable').get();
  print("✅ Timetable Entries: ${timetable.docs.length}");

  final classes = timetable.docs.map((d) => d.data()['classId']).toSet();
  print("✅ Active Classes: ${classes.length} (Target: 28)");

  // Check split class
  final splitCS = await db.collection('schools').doc(SCHOOL_ID).collection('timetable').doc('11-A_wednesday_p4_Computer_Science').get();
  final splitPE = await db.collection('schools').doc(SCHOOL_ID).collection('timetable').doc('11-A_wednesday_p4_Physical_Education').get();

  if (splitCS.exists && splitPE.exists) {
    print("✅ Split Class Logic Verified (11-A Wed P4: CS and PE)");
  } else {
    print("❌ Split Class Logic LOST in Seeding!");
  }

  exit(0);
}

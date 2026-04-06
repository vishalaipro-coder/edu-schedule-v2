const admin = require('firebase-admin');
const { getFirestore } = require('firebase-admin/firestore');

// Initialize Admin SDK
// It should pick up credentials from the environment or CLI login
admin.initializeApp({
  projectId: 'eduschedule-flutter'
});

const db = getFirestore();
const SCHOOL_ID = 'stitch-regional-high';

async function seed() {
  console.log("🚀 Node Seeder: Starting...");

  // 1. School
  const schoolRef = db.collection('schools').doc(SCHOOL_ID);
  const periods = [];
  for (let i = 1; i <= 8; i++) {
    periods.push({
      id: `p${i}`,
      name: `Period ${i}`,
      startTime: `${8+i}:00`,
      endTime: `${8+i}:45`,
      isBreak: false
    });
  }
  periods.splice(4, 0, { id: 'lunch', name: 'Lunch', startTime: '12:00', endTime: '13:00', isBreak: true });

  await schoolRef.set({
    name: 'Stitch Regional High School',
    adminUid: 'admin_stress_test',
    joinCode: '123456',
    periods: periods,
    config: {
      maxPeriodsPerDay: 8,
      defaultMaxTeacherLoad: 30,
      daysOfWeek: ['monday', 'tuesday', 'wednesday', 'thursday', 'friday', 'saturday'],
      enableAutoSubstitution: true,
      enableFatigueMonitoring: true
    },
    createdAt: admin.firestore.FieldValue.serverTimestamp()
  });

  // 2. Faculty (70)
  const subjectsPool = [
    'Mathematics', 'English', 'Physics', 'Chemistry', 'Biology', 
    'History', 'Geography', 'Computer Science', 'Physical Education', 
    'Art', 'French', 'Economics'
  ];
  
  const teachers = [];
  for (let i = 1; i <= 70; i++) {
    const mainSub = subjectsPool[(i-1) % subjectsPool.length];
    const teacher = {
      id: `T${i}`,
      name: `Teacher ${i}`,
      email: `teacher_${i}@stitch.edu`,
      subjects: [mainSub],
      maxPeriodsPerWeek: (mainSub === 'Physical Education' || mainSub === 'Art') ? 25 : 30,
      status: 'active',
      schoolId: SCHOOL_ID,
      charges: []
    };
    if (i % 3 === 0) teacher.subjects.push(subjectsPool[i % subjectsPool.length]);
    
    await schoolRef.collection('teachers').doc(teacher.id).set(teacher);
    teachers.push(teacher);
  }

  // 3. Timetable
  const classes = [];
  for (let g = 6; g <= 12; g++) {
    ['A', 'B', 'C', 'D'].forEach(s => classes.push(`${g}-${s}`));
  }
  const days = ['monday', 'tuesday', 'wednesday', 'thursday', 'friday', 'saturday'];
  const pids = ['p1', 'p2', 'p3', 'p4', 'p5', 'p6', 'p7', 'p8'];

  let batch = db.batch();
  let count = 0;

  for (const cid of classes) {
    for (const day of days) {
      for (const pid of pids) {
        const teacher = teachers[Math.floor(Math.random() * teachers.length)];
        const entryId = `${cid}_${day}_${pid}_${teacher.subjects[0]}`;
        const entryRef = schoolRef.collection('timetable').doc(entryId);
        
        batch.set(entryRef, {
          schoolId: SCHOOL_ID,
          classId: cid,
          dayOfWeek: day,
          periodId: pid,
          subjectId: teacher.subjects[0],
          teacherId: teacher.id
        });
        
        count++;
        if (count >= 400) {
          await batch.commit();
          batch = db.batch();
          count = 0;
          console.log("Committed batch...");
        }
      }
    }
  }
  
  await batch.commit();
  console.log("✅ Seeding Complete.");
}

seed().catch(err => {
  console.error(err);
  process.exit(1);
});

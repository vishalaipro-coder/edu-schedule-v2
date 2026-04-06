import firebase_admin
from firebase_admin import credentials, firestore
import random
import time

# Use the project ID from env or hardcode
PROJECT_ID = 'eduschedule-flutter'
SCHOOL_ID = 'stitch-regional-high'

# Initialize with ADC (Application Default Credentials)
# This usually works if run in local terminal where gcloud is logged in.
try:
    firebase_admin.initialize_app(options={'projectId': PROJECT_ID})
except:
    pass

db = firestore.client()

def seed_school():
    print("Seeding school config...")
    school_ref = db.collection('schools').document(SCHOOL_ID)
    
    periods = [
        {'id': f'p{i}', 'name': f'Period {i}', 'startTime': f'{8+i:02d}:00', 'endTime': f'{8+i:02d}:45', 'isBreak': False}
        for i in range(1, 9)
    ]
    periods.insert(4, {'id': 'lunch', 'name': 'Lunch', 'startTime': '12:00', 'endTime': '13:00', 'isBreak': True})

    school_data = {
        'name': 'Stitch Regional High School',
        'adminUid': 'admin_stress_test',
        'joinCode': '123456',
        'periods': periods,
        'config': {
            'maxPeriodsPerDay': 8,
            'defaultMaxTeacherLoad': 30,
            'daysOfWeek': ['monday', 'tuesday', 'wednesday', 'thursday', 'friday', 'saturday'],
            'enableAutoSubstitution': True,
            'enableFatigueMonitoring': True
        },
        'createdAt': firestore.SERVER_TIMESTAMP
    }
    school_ref.set(school_data)
    return school_ref

def seed_faculty(n=70):
    print(f"Seeding {n} faculty members...")
    subjects_pool = [
        'Mathematics', 'English', 'Physics', 'Chemistry', 'Biology', 
        'History', 'Geography', 'Computer Science', 'Physical Education', 
        'Art', 'French', 'Economics'
    ]
    
    teacher_ids = []
    
    for i in range(n):
        name = f"Teacher_{i+1:02d}"
        main_subject = subjects_pool[i % len(subjects_pool)]
        # Some teachers have 2 subjects
        subjects = [main_subject]
        if i % 3 == 0:
            subjects.append(subjects_pool[(i+1) % len(subjects_pool)])
            
        teacher_data = {
            'schoolId': SCHOOL_ID,
            'name': name,
            'email': f'teacher_{i+1}@stitch.edu',
            'subjects': subjects,
            'maxPeriodsPerWeek': 25 if 'PE' in main_subject or 'Art' in main_subject else 30,
            'status': 'active',
            'charges': [],
            'department': 'Core Academia'
        }
        
        # Add some random 'fixed duties' for 10% of teachers
        if i % 10 == 0:
            teacher_data['charges'] = [{
                'name': 'Assembly Supervision',
                'fixedPeriods': [{'dayOfWeek': 'monday', 'periodId': 'p1'}]
            }]
            
        ref = db.collection('schools').document(SCHOOL_ID).collection('teachers').add(teacher_data)
        teacher_ids.append((ref[1].id, subjects))
        
    return teacher_ids

def seed_timetable(teacher_info):
    print("Seeding timetable (28 classes)...")
    classes = [f"{grade}-{sec}" for grade in range(6, 13) for sec in ['A', 'B', 'C', 'D']]
    days = ['monday', 'tuesday', 'wednesday', 'thursday', 'friday', 'saturday']
    periods = [f'p{i}' for i in range(1, 9)]
    
    batch = db.batch()
    count = 0
    
    # 1. SPECIAL CASE: Split Class for 11-A, Wednesday, P4 (CS and PE)
    cs_teachers = [t[0] for t in teacher_info if 'Computer Science' in t[1]]
    pe_teachers = [t[0] for t in teacher_info if 'Physical Education' in t[1]]
    
    if cs_teachers and pe_teachers:
        # CS Entry
        cs_entry_id = f"11-A_wednesday_p4_Computer_Science"
        ref_cs = db.collection('schools').document(SCHOOL_ID).collection('timetable').document(cs_entry_id)
        batch.set(ref_cs, {
            'schoolId': SCHOOL_ID, 'classId': '11-A', 'dayOfWeek': 'wednesday', 'periodId': 'p4',
            'subjectId': 'Computer Science', 'teacherId': cs_teachers[0]
        })
        # PE Entry
        pe_entry_id = f"11-A_wednesday_p4_Physical_Education"
        ref_pe = db.collection('schools').document(SCHOOL_ID).collection('timetable').document(pe_entry_id)
        batch.set(ref_pe, {
            'schoolId': SCHOOL_ID, 'classId': '11-A', 'dayOfWeek': 'wednesday', 'periodId': 'p4',
            'subjectId': 'Physical Education', 'teacherId': pe_teachers[0]
        })
        count += 2

    # 2. Randomly populate the rest
    for class_id in classes:
        # Check if 11-A split case was handled
        for day in days:
            for period in periods:
                if class_id == '11-A' and day == 'wednesday' and period == 'p4':
                    continue # Skip as we already did it
                
                # Pick a random teacher for this slot
                t_id, t_subs = random.choice(teacher_info)
                batch.set(db.collection('schools').document(SCHOOL_ID).collection('timetable').document(f"{class_id}_{day}_{period}_{t_subs[0]}"), {
                    'schoolId': SCHOOL_ID,
                    'classId': class_id,
                    'dayOfWeek': day,
                    'periodId': period,
                    'subjectId': t_subs[0],
                    'teacherId': t_id
                })
                count += 1
                
                if count >= 400: # Firestore batch limit is 500
                    batch.commit()
                    batch = db.batch()
                    count = 0
                    print(f"Committed batch of 400. Progressing...")
    
    batch.commit()
    print("Timetable seeding complete.")

if __name__ == "__main__":
    start = time.time()
    seed_school()
    teachers = seed_faculty()
    seed_timetable(teachers)
    print(f"Total time elapsed: {time.time() - start:.2f}s")

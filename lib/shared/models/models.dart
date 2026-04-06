import 'package:cloud_firestore/cloud_firestore.dart';

/// Represents a user in the system.
class AppUser {
  final String uid;
  final String name;
  final String email;
  final String role; // 'admin', 'teacher', 'viewer'
  final String? schoolId;
  final String? facultyId; // Links to teacher doc if role is 'teacher'
  final String status; // 'active', 'pending_approval', 'blocked'
  final String? fcmToken; // Firebase Cloud Messaging Token
  final DateTime createdAt;

  const AppUser({
    required this.uid,
    required this.name,
    required this.email,
    required this.role,
    this.schoolId,
    this.facultyId,
    this.status = 'active',
    this.fcmToken,
    required this.createdAt,
  });

  factory AppUser.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    return AppUser(
      uid: doc.id,
      name: data['name'] ?? '',
      email: data['email'] ?? '',
      role: data['role'] ?? 'viewer',
      schoolId: data['schoolId'],
      facultyId: data['facultyId'],
      status: data['status'] ?? 'active',
      fcmToken: data['fcmToken'],
      createdAt: (data['createdAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
    );
  }

  Map<String, dynamic> toFirestore() => {
    'name': name,
    'email': email,
    'role': role,
    'schoolId': schoolId,
    'facultyId': facultyId,
    'status': status,
    if (fcmToken != null) 'fcmToken': fcmToken,
    'createdAt': Timestamp.fromDate(createdAt),
  };

  AppUser copyWith({
    String? name,
    String? email,
    String? role,
    String? schoolId,
    String? facultyId,
    String? status,
    String? fcmToken,
  }) => AppUser(
    uid: uid,
    name: name ?? this.name,
    email: email ?? this.email,
    role: role ?? this.role,
    schoolId: schoolId ?? this.schoolId,
    facultyId: facultyId ?? this.facultyId,
    status: status ?? this.status,
    fcmToken: fcmToken ?? this.fcmToken,
    createdAt: createdAt,
  );
}

/// Represents a school/institution.
class School {
  final String id;
  final String name;
  final String adminUid;
  final String joinCode; // 6-digit code for teachers to join
  final List<Period> periods;
  final SchoolConfig config;
  final String activeScheduleId;
  final DateTime createdAt;

  const School({
    required this.id,
    required this.name,
    required this.adminUid,
    required this.joinCode,
    required this.periods,
    required this.config,
    this.activeScheduleId = 'default',
    required this.createdAt,
  });

  factory School.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    return School(
      id: doc.id,
      name: data['name'] ?? '',
      adminUid: data['adminUid'] ?? '',
      joinCode: data['joinCode'] ?? '',
      periods:
          (data['periods'] as List<dynamic>?)
              ?.map((p) => Period.fromMap(p as Map<String, dynamic>))
              .toList() ??
          [],
      config: SchoolConfig.fromMap(
        data['config'] as Map<String, dynamic>? ?? {},
      ),
      activeScheduleId: data['activeScheduleId'] ?? 'default',
      createdAt: (data['createdAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
    );
  }

  Map<String, dynamic> toFirestore() => {
    'name': name,
    'adminUid': adminUid,
    'joinCode': joinCode,
    'periods': periods.map((p) => p.toMap()).toList(),
    'config': config.toMap(),
    'activeScheduleId': activeScheduleId,
    'createdAt': Timestamp.fromDate(createdAt),
  };
}

/// A single period in the school day.
class Period {
  final String id; // e.g., 'period_1', 'period_2'
  final String name; // e.g., 'Period 1', 'Lunch'
  final String startTime; // 'HH:mm'
  final String endTime; // 'HH:mm'
  final bool isBreak; // true for lunch/recess
  final String? shiftName; // 'morning', 'evening' for split sessions

  const Period({
    required this.id,
    required this.name,
    required this.startTime,
    required this.endTime,
    this.isBreak = false,
    this.shiftName,
  });

  factory Period.fromMap(Map<String, dynamic> map) => Period(
    id: map['id'] ?? '',
    name: map['name'] ?? '',
    startTime: map['startTime'] ?? '',
    endTime: map['endTime'] ?? '',
    isBreak: map['isBreak'] ?? false,
    shiftName: map['shiftName'],
  );

  Map<String, dynamic> toMap() => {
    'id': id,
    'name': name,
    'startTime': startTime,
    'endTime': endTime,
    'isBreak': isBreak,
    'shiftName': shiftName,
  };
}

/// School-level configuration.
class SchoolConfig {
  final int maxPeriodsPerDay;
  final int defaultMaxTeacherLoad; // max periods per week
  final bool enableAutoSubstitution;
  final bool enableFatigueMonitoring;
  final List<String> daysOfWeek; // ['monday', 'tuesday', ...]

  const SchoolConfig({
    this.maxPeriodsPerDay = 8,
    this.defaultMaxTeacherLoad = 30,
    this.enableAutoSubstitution = true,
    this.enableFatigueMonitoring = true,
    this.daysOfWeek = const [
      'monday',
      'tuesday',
      'wednesday',
      'thursday',
      'friday',
    ],
  });

  factory SchoolConfig.fromMap(Map<String, dynamic> map) => SchoolConfig(
    maxPeriodsPerDay: map['maxPeriodsPerDay'] ?? 8,
    defaultMaxTeacherLoad: map['defaultMaxTeacherLoad'] ?? 30,
    enableAutoSubstitution: map['enableAutoSubstitution'] ?? true,
    enableFatigueMonitoring: map['enableFatigueMonitoring'] ?? true,
    daysOfWeek:
        (map['daysOfWeek'] as List<dynamic>?)
            ?.map((d) => d.toString())
            .toList() ??
        const ['monday', 'tuesday', 'wednesday', 'thursday', 'friday'],
  );

  Map<String, dynamic> toMap() => {
    'maxPeriodsPerDay': maxPeriodsPerDay,
    'defaultMaxTeacherLoad': defaultMaxTeacherLoad,
    'enableAutoSubstitution': enableAutoSubstitution,
    'enableFatigueMonitoring': enableFatigueMonitoring,
    'daysOfWeek': daysOfWeek,
  };
}

/// Represents a teacher/faculty member.
class Teacher {
  final String id;
  final String schoolId;
  final String name;
  final String? email;
  final List<String> subjects; // Subject IDs this teacher can teach
  final List<Charge> charges; // Fixed duties (e.g. "Assembly Duty")
  final int maxPeriodsPerWeek;
  final String status; // 'active', 'on_leave', 'inactive'
  final String? avatarUrl;
  final String? department;

  const Teacher({
    required this.id,
    required this.schoolId,
    required this.name,
    this.email,
    required this.subjects,
    this.charges = const [],
    this.maxPeriodsPerWeek = 30,
    this.status = 'active',
    this.avatarUrl,
    this.department,
  });

  factory Teacher.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    return Teacher(
      id: doc.id,
      schoolId: data['schoolId'] ?? '',
      name: data['name'] ?? '',
      email: data['email'],
      subjects:
          (data['subjects'] as List<dynamic>?)
              ?.map((s) => s.toString())
              .toList() ??
          [],
      charges:
          (data['charges'] as List<dynamic>?)
              ?.map((c) => Charge.fromMap(c as Map<String, dynamic>))
              .toList() ??
          [],
      maxPeriodsPerWeek: data['maxPeriodsPerWeek'] ?? 30,
      status: data['status'] ?? 'active',
      avatarUrl: data['avatarUrl'],
      department: data['department'],
    );
  }

  Map<String, dynamic> toFirestore() => {
    'schoolId': schoolId,
    'name': name,
    'email': email,
    'subjects': subjects,
    'charges': charges.map((c) => c.toMap()).toList(),
    'maxPeriodsPerWeek': maxPeriodsPerWeek,
    'status': status,
    'avatarUrl': avatarUrl,
    'department': department,
  };

  Teacher copyWith({
    String? name,
    String? email,
    List<String>? subjects,
    List<Charge>? charges,
    int? maxPeriodsPerWeek,
    String? status,
    String? avatarUrl,
    String? department,
  }) => Teacher(
    id: id,
    schoolId: schoolId,
    name: name ?? this.name,
    email: email ?? this.email,
    subjects: subjects ?? this.subjects,
    charges: charges ?? this.charges,
    maxPeriodsPerWeek: maxPeriodsPerWeek ?? this.maxPeriodsPerWeek,
    status: status ?? this.status,
    avatarUrl: avatarUrl ?? this.avatarUrl,
    department: department ?? this.department,
  );
}

/// A fixed duty or charge assigned to a teacher.
class Charge {
  final String name; // e.g., "Assembly Duty"
  final List<FixedPeriod> fixedPeriods; // When this duty occurs

  const Charge({required this.name, this.fixedPeriods = const []});

  factory Charge.fromMap(Map<String, dynamic> map) => Charge(
    name: map['name'] ?? '',
    fixedPeriods:
        (map['fixedPeriods'] as List<dynamic>?)
            ?.map((fp) => FixedPeriod.fromMap(fp as Map<String, dynamic>))
            .toList() ??
        [],
  );

  Map<String, dynamic> toMap() => {
    'name': name,
    'fixedPeriods': fixedPeriods.map((fp) => fp.toMap()).toList(),
  };
}

/// Defines when a fixed duty occurs (day + period).
class FixedPeriod {
  final String dayOfWeek; // 'monday', 'tuesday', etc.
  final String periodId; // 'period_1', 'period_2', etc.

  const FixedPeriod({required this.dayOfWeek, required this.periodId});

  factory FixedPeriod.fromMap(Map<String, dynamic> map) => FixedPeriod(
    dayOfWeek: map['dayOfWeek'] ?? '',
    periodId: map['periodId'] ?? '',
  );

  Map<String, dynamic> toMap() => {
    'dayOfWeek': dayOfWeek,
    'periodId': periodId,
  };
}

/// A single timetable entry.
/// Document ID is DETERMINISTIC: `${classId}_${dayOfWeek}_${periodId}_${subjectId}`
class TimetableEntry {
  final String id; // Deterministic: ${classId}_${day}_${periodId}_${subjectId}
  final String schoolId;
  final String classId; // e.g., '10-A', '11-B'
  final String dayOfWeek;
  final String periodId;
  final String subjectId;
  final String teacherId;
  final String? room;

  const TimetableEntry({
    required this.id,
    required this.schoolId,
    required this.classId,
    required this.dayOfWeek,
    required this.periodId,
    required this.subjectId,
    required this.teacherId,
    this.room,
  });

  /// Generates the deterministic document ID.
  static String generateId(
    String classId,
    String dayOfWeek,
    String periodId,
    String subjectId,
  ) => '${classId}_${dayOfWeek}_${periodId}_$subjectId';

  factory TimetableEntry.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    return TimetableEntry(
      id: doc.id,
      schoolId: data['schoolId'] ?? '',
      classId: data['classId'] ?? '',
      dayOfWeek: data['dayOfWeek'] ?? '',
      periodId: data['periodId'] ?? '',
      subjectId: data['subjectId'] ?? '',
      teacherId: data['teacherId'] ?? '',
      room: data['room'],
    );
  }

  Map<String, dynamic> toFirestore() => {
    'schoolId': schoolId,
    'classId': classId,
    'dayOfWeek': dayOfWeek,
    'periodId': periodId,
    'subjectId': subjectId,
    'teacherId': teacherId,
    'room': room,
  };
}

/// A leave request from a teacher.
class LeaveRequest {
  final String id;
  final String schoolId;
  final String teacherId;
  final String teacherName;
  final DateTime date;
  final String reason; // 'medical', 'personal', 'conference', etc.
  final String status; // 'pending', 'approved', 'rejected'
  final String? approvedBy;
  final String? lessonPlanUrl;
  final DateTime createdAt;

  const LeaveRequest({
    required this.id,
    required this.schoolId,
    required this.teacherId,
    required this.teacherName,
    required this.date,
    required this.reason,
    this.status = 'pending',
    this.approvedBy,
    this.lessonPlanUrl,
    required this.createdAt,
  });

  factory LeaveRequest.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    return LeaveRequest(
      id: doc.id,
      schoolId: data['schoolId'] ?? '',
      teacherId: data['teacherId'] ?? '',
      teacherName: data['teacherName'] ?? '',
      date: (data['date'] as Timestamp).toDate(),
      reason: data['reason'] ?? '',
      status: data['status'] ?? 'pending',
      approvedBy: data['approvedBy'],
      lessonPlanUrl: data['lessonPlanUrl'],
      createdAt: (data['createdAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
    );
  }

  Map<String, dynamic> toFirestore() => {
    'schoolId': schoolId,
    'teacherId': teacherId,
    'teacherName': teacherName,
    'date': Timestamp.fromDate(date),
    'reason': reason,
    'status': status,
    'approvedBy': approvedBy,
    'lessonPlanUrl': lessonPlanUrl,
    'createdAt': Timestamp.fromDate(createdAt),
  };
}

/// A substitution assignment for a single period.
class SubstitutionEntry {
  final String id;
  final String schoolId;
  final String scheduleId; // Reference to the specific timetable version
  final String leaveId;
  final String absentTeacherId;
  final String classId;
  final String dayOfWeek;
  final String periodId;
  final String subjectId;
  final String? assignedTeacherId;
  final String status; // 'unassigned', 'assigned', 'combined_class'
  final String? assignmentReason; // AI explanation
  final DateTime createdAt;
  final DateTime date; // The specific date for this substitution

  const SubstitutionEntry({
    required this.id,
    required this.schoolId,
    required this.scheduleId,
    required this.leaveId,
    required this.absentTeacherId,
    required this.classId,
    required this.dayOfWeek,
    required this.periodId,
    required this.subjectId,
    this.assignedTeacherId,
    this.status = 'unassigned',
    this.assignmentReason,
    required this.createdAt,
    required this.date,
  });

  factory SubstitutionEntry.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    final createdAtDt =
        (data['createdAt'] as Timestamp?)?.toDate() ?? DateTime.now();
    return SubstitutionEntry(
      id: doc.id,
      schoolId: data['schoolId'] ?? '',
      scheduleId: data['scheduleId'] ?? 'default',
      leaveId: data['leaveId'] ?? '',
      absentTeacherId: data['absentTeacherId'] ?? '',
      classId: data['classId'] ?? '',
      dayOfWeek: data['dayOfWeek'] ?? '',
      periodId: data['periodId'] ?? '',
      subjectId: data['subjectId'] ?? '',
      assignedTeacherId: data['assignedTeacherId'],
      status: data['status'] ?? 'unassigned',
      assignmentReason: data['assignmentReason'],
      createdAt: createdAtDt,
      date: (data['date'] as Timestamp?)?.toDate() ?? createdAtDt,
    );
  }

  Map<String, dynamic> toFirestore() => {
    'schoolId': schoolId,
    'scheduleId': scheduleId,
    'leaveId': leaveId,
    'absentTeacherId': absentTeacherId,
    'classId': classId,
    'dayOfWeek': dayOfWeek,
    'periodId': periodId,
    'subjectId': subjectId,
    'assignedTeacherId': assignedTeacherId,
    'status': status,
    'assignmentReason': assignmentReason,
    'createdAt': Timestamp.fromDate(createdAt),
    'date': Timestamp.fromDate(date),
  };

  SubstitutionEntry copyWith({
    String? assignedTeacherId,
    String? status,
    String? assignmentReason,
    String? scheduleId,
  }) => SubstitutionEntry(
    id: id,
    schoolId: schoolId,
    scheduleId: scheduleId ?? this.scheduleId,
    leaveId: leaveId,
    absentTeacherId: absentTeacherId,
    classId: classId,
    dayOfWeek: dayOfWeek,
    periodId: periodId,
    subjectId: subjectId,
    assignedTeacherId: assignedTeacherId ?? this.assignedTeacherId,
    status: status ?? this.status,
    assignmentReason: assignmentReason ?? this.assignmentReason,
    createdAt: createdAt,
    date: date,
  );
}

/// Represents a distinct timetable version (e.g., 'Summer Schedule').
class ScheduleVersion {
  final String id;
  final String name;
  final bool isActive;
  final DateTime createdAt;

  const ScheduleVersion({
    required this.id,
    required this.name,
    this.isActive = false,
    required this.createdAt,
  });

  factory ScheduleVersion.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    return ScheduleVersion(
      id: doc.id,
      name: data['name'] ?? 'Untitled Schedule',
      isActive: data['isActive'] ?? false,
      createdAt: (data['createdAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
    );
  }

  Map<String, dynamic> toFirestore() => {
    'name': name,
    'isActive': isActive,
    'createdAt': Timestamp.fromDate(createdAt),
  };
}

/// An audit log entry for admin actions.
class AuditEntry {
  final String id;
  final String schoolId;
  final String adminId;
  final String action; // 'substitution_assigned', 'leave_approved', etc.
  final Map<String, dynamic> details;
  final DateTime timestamp;

  const AuditEntry({
    required this.id,
    required this.schoolId,
    required this.adminId,
    required this.action,
    this.details = const {},
    required this.timestamp,
  });

  factory AuditEntry.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    return AuditEntry(
      id: doc.id,
      schoolId: data['schoolId'] ?? '',
      adminId: data['adminId'] ?? '',
      action: data['action'] ?? '',
      details: data['details'] as Map<String, dynamic>? ?? {},
      timestamp: (data['timestamp'] as Timestamp?)?.toDate() ?? DateTime.now(),
    );
  }

  Map<String, dynamic> toFirestore() => {
    'schoolId': schoolId,
    'adminId': adminId,
    'action': action,
    'details': details,
    'timestamp': Timestamp.fromDate(timestamp),
  };
}

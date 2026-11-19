import 'dart:convert';

String _s(dynamic v) {
  if (v == null) return '';
  final t = v.toString().trim();
  return (t == 'null' || t == 'N/A' || t == 'Not Assigned' || t == '-') ? '' : t;
}

String _pick(Map<String, dynamic> json, List<String> keys) {
  for (final k in keys) {
    final v = _s(json[k]);
    if (v.isNotEmpty) return v;
  }
  return '';
}

String _parseSkills(dynamic raw) {
  if (raw == null) return '';
  if (raw is List) {
    return raw.map((e) => e.toString().trim()).where((e) => e.isNotEmpty).join(', ');
  }
  final s = _s(raw).trim();
  if (s.isEmpty || s == '[]' || s == '{}') return '';
  if (s.startsWith('[') && s.endsWith(']')) {
    try {
      final decoded = jsonDecode(s);
      if (decoded is List) {
        return decoded.map((e) => e.toString().trim()).where((e) => e.isNotEmpty).join(', ');
      }
    } catch (_) {}
  }
  return s;
}

int _i(dynamic v) => int.tryParse(v?.toString() ?? '') ?? (double.tryParse(v?.toString() ?? '')?.round() ?? 0);

String _cap(String v) => v.isEmpty ? v : '${v[0].toUpperCase()}${v.substring(1)}';

class InstituteDashboardStats {
  final int totalStudents;
  final int activeStudents;
  final int placementEligible;
  final String placementPercentage;
  final int ongoingDrives;
  final int partnerCompanies;
  final int placedStudents;
  final int totalCourses;
  final int offersReceived;
  final int applicationsSubmitted;
  final List<Map<String, dynamic>> recentDrives;
  final List<Map<String, dynamic>> recentActivities;

  const InstituteDashboardStats({
    this.totalStudents = 0,
    this.activeStudents = 0,
    this.placementEligible = 0,
    this.placementPercentage = '0%',
    this.ongoingDrives = 0,
    this.partnerCompanies = 0,
    this.placedStudents = 0,
    this.totalCourses = 0,
    this.offersReceived = 0,
    this.applicationsSubmitted = 0,
    this.recentDrives = const [],
    this.recentActivities = const [],
  });

  factory InstituteDashboardStats.fromJson(Map<String, dynamic> json) {
    final data = json['data'] is Map ? Map<String, dynamic>.from(json['data']) : json;
    final summary = data['summary'] is Map ? Map<String, dynamic>.from(data['summary']) : data;
    var pct = _pick(summary, ['placement_percentage', 'placement_rate']);
    if (pct.isEmpty) pct = '0';
    if (!pct.endsWith('%')) pct = '$pct%';
    return InstituteDashboardStats(
      totalStudents: _i(summary['total_students']),
      activeStudents: _i(summary['activated_students'] ?? summary['active_students']),
      placementEligible: _i(summary['eligible_for_placement'] ?? summary['placement_eligible']),
      placementPercentage: pct,
      ongoingDrives: _i(summary['active_campus_drives'] ?? summary['ongoing_drives']),
      partnerCompanies: _i(summary['partner_companies']),
      placedStudents: _i(summary['placed_students']),
      totalCourses: _i(summary['total_courses']),
      offersReceived: _i(summary['offers_received']),
      applicationsSubmitted: _i(summary['applications_submitted']),
      recentActivities: data['recent_activities'] is List
          ? (data['recent_activities'] as List).whereType<Map>().map((e) => Map<String, dynamic>.from(e)).toList()
          : const [],
    );
  }
}

class InstituteStudent {
  final String id;
  final String userId;
  final String studentUniqueId;
  final String name;
  final String email;
  final String phone;
  final String rollNo;
  final String department;
  final String course;
  final String courseId;
  final String batch;
  final String batchId;
  final String sectionId;
  final String passingYear;
  final String cgpa;
  final String placementStatus;
  final String status;
  final String accountStatus;
  final String gender;
  final String dob;
  final String location;
  final String skills;
  final bool isActivated;

  const InstituteStudent({
    required this.id,
    this.userId = '',
    this.studentUniqueId = '',
    required this.name,
    required this.email,
    this.phone = '',
    this.rollNo = '',
    this.department = '',
    this.course = '',
    this.courseId = '',
    this.batch = '',
    this.batchId = '',
    this.sectionId = '',
    this.passingYear = '',
    this.cgpa = '',
    this.placementStatus = '',
    this.status = 'Enrolled',
    this.accountStatus = 'Active',
    this.gender = '',
    this.dob = '',
    this.location = '',
    this.skills = '',
    this.isActivated = false,
  });

  factory InstituteStudent.fromJson(Map<String, dynamic> json) {
    final activity = json['activity'] is Map ? Map<String, dynamic>.from(json['activity']) : <String, dynamic>{};
    final name = _pick(json, ['name', 'student_name', 'full_name']);
    return InstituteStudent(
      id: _pick(json, ['student_id', 'id']),
      userId: _pick(json, ['user_id']),
      studentUniqueId: _pick(json, ['student_unique_id', 'unique_id']),
      name: name.isEmpty ? 'Student' : name,
      email: _pick(json, ['email']),
      phone: _pick(json, ['phone', 'mobile', 'phone_number']),
      rollNo: _pick(json, ['enrollment_number', 'roll_no', 'enrollment_no']),
      department: _pick(json, ['department', 'department_name', 'trade']),
      course: _pick(json, ['course', 'course_name', 'course_title']),
      courseId: _pick(json, ['course_id']),
      batch: _pick(json, ['batch', 'batch_name']),
      batchId: _pick(json, ['batch_id']),
      sectionId: _pick(json, ['section_id']),
      passingYear: _pick(json, ['passing_year', 'graduation_year']),
      cgpa: _pick(json, ['cgpa', 'percentage']),
      placementStatus: _cap(_pick({...activity, ...json}, ['placement_status'])),
      status: _cap(_pick(json, ['status']).toLowerCase()).isEmpty ? 'Enrolled' : _cap(_pick(json, ['status']).toLowerCase()),
      accountStatus: _pick(json, ['account_status', 'user_status']).isEmpty ? 'Active' : _cap(_pick(json, ['account_status', 'user_status']).toLowerCase()),
      gender: _pick(json, ['gender']).toLowerCase(),
      dob: _pick(json, ['dob']),
      location: _pick(json, ['location']),
      skills: _parseSkills(json['skills']),
      isActivated: json['is_activated'] == true || json['is_activated'] == 1,
    );
  }
}

class AcademicDepartment {
  final String id;
  final String name;
  final String code;
  final String hod;
  final int courses;
  final int students;
  final String status;
  final String financialYear;

  const AcademicDepartment({
    required this.id,
    required this.name,
    this.code = '',
    this.hod = '',
    this.courses = 0,
    this.students = 0,
    this.status = 'Active',
    this.financialYear = '',
  });

  factory AcademicDepartment.fromJson(Map<String, dynamic> json) {
    return AcademicDepartment(
      id: _pick(json, ['id', 'category_id']),
      name: _pick(json, ['department_name', 'name', 'category_name', 'department']),
      code: _pick(json, ['code']),
      hod: _pick(json, ['hod', 'hod_name']),
      courses: _i(json['courses']),
      students: _i(json['students']),
      status: _pick(json, ['status']).isEmpty ? 'Active' : _cap(_pick(json, ['status']).toLowerCase()),
      financialYear: _pick(json, ['financial_year']),
    );
  }
}

class AcademicCourse {
  final String id;
  final String name;
  final String duration;
  final String description;
  final String categoryId;
  final String categoryName;
  final String mode;
  final String status;
  final String startDate;
  final String endDate;
  final int batchLimit;
  final String courseCode;
  final String financialYear;

  const AcademicCourse({
    required this.id,
    required this.name,
    this.duration = '',
    this.description = '',
    this.categoryId = '',
    this.categoryName = '',
    this.mode = 'offline',
    this.status = 'active',
    this.startDate = '',
    this.endDate = '',
    this.batchLimit = 50,
    this.courseCode = '',
    this.financialYear = '',
  });

  factory AcademicCourse.fromJson(Map<String, dynamic> json) {
    String date(String k) {
      final v = _pick(json, [k]);
      return v.length >= 10 ? v.substring(0, 10) : v;
    }

    return AcademicCourse(
      id: _pick(json, ['id', 'course_id']),
      name: _pick(json, ['title', 'name', 'course_name', 'course_title']),
      duration: _pick(json, ['duration']),
      description: _pick(json, ['description']),
      categoryId: _pick(json, ['category_id', 'department_id']),
      categoryName: _pick(json, ['category_name', 'department_name', 'category']),
      mode: _pick(json, ['mode']).isEmpty ? 'offline' : _pick(json, ['mode']).toLowerCase(),
      status: _pick(json, ['status']).isEmpty ? 'active' : _pick(json, ['status']).toLowerCase(),
      startDate: date('course_start_date'),
      endDate: date('course_end_date'),
      batchLimit: _i(json['batch_limit']) == 0 ? 50 : _i(json['batch_limit']),
      courseCode: _pick(json, ['course_code']),
      financialYear: _pick(json, ['financial_year']),
    );
  }
}

class AcademicBatch {
  final String id;
  final String name;
  final String courseId;
  final String courseTitle;
  final String timeSlot;
  final String startDate;
  final String endDate;
  final int studentCount;
  final String department;
  final String instructorName;

  const AcademicBatch({
    required this.id,
    required this.name,
    this.courseId = '',
    this.courseTitle = '',
    this.timeSlot = '',
    this.startDate = '',
    this.endDate = '',
    this.studentCount = 0,
    this.department = '',
    this.instructorName = '',
  });

  factory AcademicBatch.fromJson(Map<String, dynamic> json) {
    String date(String k) {
      final v = _pick(json, [k]);
      return v.length >= 10 ? v.substring(0, 10) : v;
    }

    return AcademicBatch(
      id: _pick(json, ['batch_id', 'id']),
      name: _pick(json, ['batch_name', 'name']),
      courseId: _pick(json, ['course_id']),
      courseTitle: _pick(json, ['course_title', 'course_name']),
      timeSlot: _pick(json, ['batch_time_slot']),
      startDate: date('start_date'),
      endDate: date('end_date'),
      studentCount: _i(json['student_count']),
      department: _pick(json, ['department']),
      instructorName: _pick(json, ['instructor_name']),
    );
  }
}

class PlacementRecord {
  final String id;
  final String studentId;
  final String studentName;
  final String companyName;
  final String jobRole;
  final String packageLpa;
  final String location;
  final String joiningDate;
  final String status;
  final String source;
  final String notes;
  final String course;
  final String batch;

  const PlacementRecord({
    required this.id,
    required this.studentId,
    required this.studentName,
    required this.companyName,
    this.jobRole = '',
    this.packageLpa = '',
    this.location = '',
    this.joiningDate = '',
    this.status = 'Offered',
    this.source = 'manual',
    this.notes = '',
    this.course = '',
    this.batch = '',
  });

  factory PlacementRecord.fromJson(Map<String, dynamic> json) {
    final student = _pick(json, ['student_name', 'student']);
    final company = _pick(json, ['company_name', 'company']);
    final joining = _pick(json, ['joining_date', 'joining']);
    return PlacementRecord(
      id: _pick(json, ['id']),
      studentId: _pick(json, ['student_id']),
      studentName: student.isEmpty ? 'Student' : student,
      companyName: company.isEmpty ? 'Company' : company,
      jobRole: _pick(json, ['job_role', 'role']),
      packageLpa: _pick(json, ['package']),
      location: _pick(json, ['location']),
      joiningDate: joining.length >= 10 ? joining.substring(0, 10) : joining,
      status: _pick(json, ['status']).isEmpty ? 'Offered' : _cap(_pick(json, ['status'])),
      source: _pick(json, ['source']).isEmpty ? 'manual' : _pick(json, ['source']),
      notes: _pick(json, ['notes']),
      course: _pick(json, ['course_name']),
      batch: _pick(json, ['batch_name']),
    );
  }

  bool get isManual => source.toLowerCase() == 'manual';
}

class FacultyMember {
  final String id;
  final String name;
  final String email;
  final String phone;
  final String designation;
  final String department;
  final String status;

  const FacultyMember({
    required this.id,
    required this.name,
    this.email = '',
    this.phone = '',
    this.designation = 'Faculty',
    this.department = '',
    this.status = 'active',
  });

  factory FacultyMember.fromJson(Map<String, dynamic> json) {
    return FacultyMember(
      id: _pick(json, ['id']),
      name: _pick(json, ['name']),
      email: _pick(json, ['email']),
      phone: _pick(json, ['phone', 'mobile']),
      designation: _pick(json, ['designation', 'role']).isEmpty ? 'Faculty' : _pick(json, ['designation', 'role']),
      department: _pick(json, ['department']),
      status: _pick(json, ['status']).isEmpty ? 'active' : _pick(json, ['status']).toLowerCase(),
    );
  }
}

class InstituteAlert {
  final String id;
  final String type;
  final String title;
  final String message;
  final bool isRead;
  final String createdAt;

  const InstituteAlert({
    required this.id,
    required this.title,
    this.type = '',
    this.message = '',
    this.isRead = false,
    this.createdAt = '',
  });

  factory InstituteAlert.fromJson(Map<String, dynamic> json) {
    return InstituteAlert(
      id: _pick(json, ['id']),
      type: _pick(json, ['alert_type']),
      title: _pick(json, ['title']).isEmpty ? 'Alert' : _pick(json, ['title']),
      message: _pick(json, ['message']),
      isRead: _i(json['is_read']) == 1 || json['is_read'] == true,
      createdAt: _pick(json, ['created_at']),
    );
  }
}

class CampusApplication {
  final String applicationId;
  final String studentId;
  final String name;
  final String email;
  final String phone;
  final String status;
  final bool attended;
  final bool canManage;
  final String appliedAt;
  final String assignedDay;
  final List<String> preferences;

  const CampusApplication({
    required this.applicationId,
    required this.studentId,
    required this.name,
    this.email = '',
    this.phone = '',
    this.status = 'Pending',
    this.attended = false,
    this.canManage = true,
    this.appliedAt = '',
    this.assignedDay = '',
    this.preferences = const [],
  });

  factory CampusApplication.fromJson(Map<String, dynamic> json) {
    final prefs = <String>[];
    if (json['preferences'] is List) {
      for (final p in json['preferences'] as List) {
        if (p is Map && _s(p['company_name']).isNotEmpty) prefs.add(_s(p['company_name']));
      }
    }
    return CampusApplication(
      applicationId: _pick(json, ['application_id', 'id']),
      studentId: _pick(json, ['student_id']),
      name: _pick(json, ['student_name', 'name']).isEmpty ? 'Student' : _pick(json, ['student_name', 'name']),
      email: _pick(json, ['student_email', 'email']),
      phone: _pick(json, ['student_phone', 'phone']),
      status: _pick(json, ['status']).isEmpty ? 'Pending' : _pick(json, ['status']),
      attended: json['attended'] == true || _i(json['attended']) == 1,
      canManage: json['can_manage'] != false,
      appliedAt: _pick(json, ['applied_at']),
      assignedDay: _pick(json, ['assigned_day']),
      preferences: prefs,
    );
  }

  String get statusKey => status.toLowerCase();
}

class StudentJourney {
  final List<Map<String, dynamic>> milestones;
  final List<Map<String, dynamic>> timeline;
  final Map<String, dynamic> summary;
  final int jobApplications;
  final int campusApplications;
  final int interviews;
  final int placements;

  const StudentJourney({
    this.milestones = const [],
    this.timeline = const [],
    this.summary = const {},
    this.jobApplications = 0,
    this.campusApplications = 0,
    this.interviews = 0,
    this.placements = 0,
  });

  factory StudentJourney.fromJson(Map<String, dynamic> json) {
    List<Map<String, dynamic>> list(String k) => json[k] is List
        ? (json[k] as List).whereType<Map>().map((e) => Map<String, dynamic>.from(e)).toList()
        : const [];
    int count(String k) => json[k] is List ? (json[k] as List).length : 0;
    return StudentJourney(
      milestones: list('milestones'),
      timeline: list('timeline'),
      summary: json['summary'] is Map ? Map<String, dynamic>.from(json['summary']) : const {},
      jobApplications: count('job_applications'),
      campusApplications: count('campus_applications'),
      interviews: count('interviews'),
      placements: count('placements'),
    );
  }
}

class InstituteDocument {
  final String id;
  final String type;
  final String name;
  final String url;
  final String status;
  final String createdAt;

  const InstituteDocument({
    required this.id,
    this.type = '',
    this.name = '',
    this.url = '',
    this.status = '',
    this.createdAt = '',
  });

  factory InstituteDocument.fromJson(Map<String, dynamic> json) {
    return InstituteDocument(
      id: _pick(json, ['id']),
      type: _pick(json, ['doc_type', 'document_type', 'type']),
      name: _pick(json, ['file_name', 'original_name', 'name', 'doc_type']),
      url: _pick(json, ['file_url', 'url', 'file_path', 'path']),
      status: _pick(json, ['status', 'verification_status']),
      createdAt: _pick(json, ['created_at']),
    );
  }
}

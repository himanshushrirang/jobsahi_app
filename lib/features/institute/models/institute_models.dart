/// Institute Dashboard Metrics
class InstituteDashboardStats {
  final int totalStudents;
  final int activeStudents;
  final int placementEligible;
  final String placementPercentage;
  final int ongoingDrives;
  final int partnerCompanies;
  final List<Map<String, dynamic>> recentDrives;

  const InstituteDashboardStats({
    this.totalStudents = 0,
    this.activeStudents = 0,
    this.placementEligible = 0,
    this.placementPercentage = '0%',
    this.ongoingDrives = 0,
    this.partnerCompanies = 0,
    this.recentDrives = const [],
  });

  factory InstituteDashboardStats.fromJson(Map<String, dynamic> json) {
    final stats = json['stats'] ?? json['data'] ?? json;
    
    return InstituteDashboardStats(
      totalStudents: int.tryParse(stats['total_students']?.toString() ?? '0') ?? 0,
      activeStudents: int.tryParse(stats['active_students']?.toString() ?? '0') ?? 0,
      placementEligible: int.tryParse(stats['placement_eligible']?.toString() ?? stats['eligible_students']?.toString() ?? '0') ?? 0,
      placementPercentage: stats['placement_percentage']?.toString() ?? stats['placed_percent']?.toString() ?? '0%',
      ongoingDrives: int.tryParse(stats['ongoing_drives']?.toString() ?? stats['campus_drives']?.toString() ?? '0') ?? 0,
      partnerCompanies: int.tryParse(stats['partner_companies']?.toString() ?? stats['companies']?.toString() ?? '0') ?? 0,
      recentDrives: (json['recent_drives'] is List)
          ? List<Map<String, dynamic>>.from(json['recent_drives'])
          : [],
    );
  }
}

/// Institute Student Model
class InstituteStudent {
  final String id;
  final String studentUniqueId;
  final String name;
  final String email;
  final String phone;
  final String rollNo;
  final String department;
  final String course;
  final String batch;
  final String passingYear;
  final String cgpa;
  final String placementStatus;
  final String status;

  const InstituteStudent({
    required this.id,
    this.studentUniqueId = '',
    required this.name,
    required this.email,
    this.phone = '',
    this.rollNo = '',
    this.department = '',
    this.course = '',
    this.batch = '',
    this.passingYear = '',
    this.cgpa = '',
    this.placementStatus = 'Eligible',
    this.status = 'Active',
  });

  factory InstituteStudent.fromJson(Map<String, dynamic> json) {
    return InstituteStudent(
      id: json['id']?.toString() ?? json['student_id']?.toString() ?? '',
      studentUniqueId: json['student_unique_id']?.toString() ?? json['unique_id']?.toString() ?? '',
      name: json['name']?.toString() ?? json['full_name']?.toString() ?? 'Student Name',
      email: json['email']?.toString() ?? '',
      phone: json['phone']?.toString() ?? json['mobile']?.toString() ?? '',
      rollNo: json['roll_no']?.toString() ?? json['enrollment_no']?.toString() ?? '',
      department: json['department_name']?.toString() ?? json['department']?.toString() ?? '',
      course: json['course_name']?.toString() ?? json['course']?.toString() ?? '',
      batch: json['batch_name']?.toString() ?? json['batch']?.toString() ?? '',
      passingYear: json['passing_year']?.toString() ?? json['year']?.toString() ?? '',
      cgpa: json['cgpa']?.toString() ?? json['percentage']?.toString() ?? '',
      placementStatus: json['placement_status']?.toString() ?? 'Eligible',
      status: json['status']?.toString() ?? 'Active',
    );
  }
}

/// Academic Department Item
class AcademicDepartment {
  final String id;
  final String name;
  final String code;

  const AcademicDepartment({required this.id, required this.name, this.code = ''});

  factory AcademicDepartment.fromJson(Map<String, dynamic> json) {
    return AcademicDepartment(
      id: json['id']?.toString() ?? '',
      name: json['name']?.toString() ?? json['department_name']?.toString() ?? '',
      code: json['code']?.toString() ?? '',
    );
  }
}

/// Academic Course Item
class AcademicCourse {
  final String id;
  final String name;
  final String duration;

  const AcademicCourse({required this.id, required this.name, this.duration = ''});

  factory AcademicCourse.fromJson(Map<String, dynamic> json) {
    return AcademicCourse(
      id: json['id']?.toString() ?? '',
      name: json['name']?.toString() ?? json['course_name']?.toString() ?? '',
      duration: json['duration']?.toString() ?? '',
    );
  }
}

/// Academic Batch Item
class AcademicBatch {
  final String id;
  final String name;
  final String courseId;

  const AcademicBatch({required this.id, required this.name, this.courseId = ''});

  factory AcademicBatch.fromJson(Map<String, dynamic> json) {
    return AcademicBatch(
      id: json['id']?.toString() ?? '',
      name: json['name']?.toString() ?? json['batch_name']?.toString() ?? '',
      courseId: json['course_id']?.toString() ?? '',
    );
  }
}


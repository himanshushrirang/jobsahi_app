import 'dart:convert';

/// Recruiter Dashboard Overview and KPIs
class RecruiterDashboardData {
  final int jobsPosted;
  final int totalApplicants;
  final int shortlistedCount;
  final int interviewsCount;
  final int hiredCount;
  final List<RecruiterActivity> recentActivities;
  final List<Map<String, dynamic>> weeklyStats;

  const RecruiterDashboardData({
    this.jobsPosted = 0,
    this.totalApplicants = 0,
    this.shortlistedCount = 0,
    this.interviewsCount = 0,
    this.hiredCount = 0,
    this.recentActivities = const [],
    this.weeklyStats = const [],
  });

  factory RecruiterDashboardData.fromJson(Map<String, dynamic> json) {
    final stats = json['dashboard_stats'] ?? json['data'] ?? json;
    
    // Parse activities
    List<RecruiterActivity> activities = [];
    if (json['activities'] is List) {
      activities = (json['activities'] as List)
          .map((item) => RecruiterActivity.fromJson(item as Map<String, dynamic>))
          .toList();
    } else if (json['recent_activities'] is List) {
      activities = (json['recent_activities'] as List)
          .map((item) => RecruiterActivity.fromJson(item as Map<String, dynamic>))
          .toList();
    }

    return RecruiterDashboardData(
      jobsPosted: int.tryParse(stats['jobs_posted']?.toString() ?? '0') ?? 0,
      totalApplicants: int.tryParse(stats['applied_job']?.toString() ?? stats['total_applicants']?.toString() ?? '0') ?? 0,
      shortlistedCount: int.tryParse(stats['shortlisted']?.toString() ?? '0') ?? 0,
      interviewsCount: int.tryParse(stats['interviews']?.toString() ?? '0') ?? 0,
      hiredCount: int.tryParse(stats['hired']?.toString() ?? '0') ?? 0,
      recentActivities: activities,
      weeklyStats: (json['weekly_stats'] is List)
          ? List<Map<String, dynamic>>.from(json['weekly_stats'])
          : [],
    );
  }
}

/// Recruiter Activity item
class RecruiterActivity {
  final String id;
  final String title;
  final String description;
  final String time;
  final String type;

  const RecruiterActivity({
    required this.id,
    required this.title,
    required this.description,
    required this.time,
    required this.type,
  });

  factory RecruiterActivity.fromJson(Map<String, dynamic> json) {
    return RecruiterActivity(
      id: json['id']?.toString() ?? '',
      title: json['title']?.toString() ?? json['candidate_name']?.toString() ?? 'Applicant Update',
      description: json['message']?.toString() ?? json['description']?.toString() ?? json['job_title']?.toString() ?? '',
      time: json['date']?.toString() ?? json['time']?.toString() ?? json['created_at']?.toString() ?? 'Recent',
      type: json['type']?.toString() ?? 'application',
    );
  }
}

/// Job model for Recruiter Jobs Management
class RecruiterJob {
  final String id;
  final String jobTitle;
  final String jobSector;
  final String jobSectorId;
  final String jobDescription;
  final String minSalary;
  final String maxSalary;
  final String jobType;
  final String experience;
  final String location;
  final String vacancies;
  final String closingDate;
  final String status;
  final int applicantsCount;
  final List<String> skills;
  final String createdAt;
  final String adminAction;
  final String contactPerson;
  final String contactPhone;
  final String additionalContact;

  const RecruiterJob({
    required this.id,
    required this.jobTitle,
    this.jobSector = '',
    this.jobSectorId = '',
    this.jobDescription = '',
    this.minSalary = '',
    this.maxSalary = '',
    this.jobType = 'full_time',
    this.experience = '',
    this.location = '',
    this.vacancies = '1',
    this.closingDate = '',
    this.status = 'open',
    this.applicantsCount = 0,
    this.skills = const [],
    this.createdAt = '',
    this.adminAction = '',
    this.contactPerson = '',
    this.contactPhone = '',
    this.additionalContact = '',
  });

  static String _str(dynamic v) {
    if (v == null) return '';
    final s = v.toString().trim();
    return s == 'null' ? '' : s;
  }

  static String _firstNonEmpty(List<dynamic> values) {
    for (final v in values) {
      final s = _str(v);
      if (s.isNotEmpty) return s;
    }
    return '';
  }

  static String _cleanAmount(String v) {
    final d = double.tryParse(v);
    if (d == null) return v;
    if (d == 0) return '';
    return d == d.roundToDouble() ? d.toInt().toString() : d.toString();
  }

  factory RecruiterJob.fromJson(Map<String, dynamic> json) {
    List<String> parsedSkills = [];
    final rawSkills = json['skills_required'] ?? json['required_skills'] ?? json['skills'] ?? json['requiredSkills'];
    if (rawSkills is List) {
      parsedSkills = rawSkills.map((e) => e.toString()).toList();
    } else if (rawSkills is String && rawSkills.isNotEmpty) {
      parsedSkills = rawSkills.split(',').map((e) => e.trim()).where((e) => e.isNotEmpty).toList();
    }

    return RecruiterJob(
      id: _firstNonEmpty([json['id'], json['job_id']]),
      jobTitle: _firstNonEmpty([json['title'], json['job_title']]).isEmpty
          ? 'Untitled job'
          : _firstNonEmpty([json['title'], json['job_title']]),
      jobSector: _firstNonEmpty([json['category_name'], json['job_sector'], json['category']]),
      jobSectorId: _firstNonEmpty([json['category_id'], json['job_sector_id']]),
      jobDescription: _firstNonEmpty([json['description'], json['job_description']]),
      minSalary: _cleanAmount(_firstNonEmpty([json['salary_min'], json['min_salary']])),
      maxSalary: _cleanAmount(_firstNonEmpty([json['salary_max'], json['max_salary']])),
      jobType: _firstNonEmpty([json['job_type'], json['jobType']]).isEmpty
          ? 'full_time'
          : _firstNonEmpty([json['job_type'], json['jobType']]),
      experience: _firstNonEmpty([json['experience_required'], json['experience']]),
      location: _firstNonEmpty([json['location'], json['city']]),
      vacancies: _firstNonEmpty([json['no_of_vacancies'], json['vacancies']]).isEmpty
          ? '1'
          : _firstNonEmpty([json['no_of_vacancies'], json['vacancies']]),
      closingDate: _firstNonEmpty([json['application_deadline'], json['closing_date']]),
      status: _firstNonEmpty([json['status']]).isEmpty ? 'open' : _firstNonEmpty([json['status']]).toLowerCase(),
      applicantsCount: int.tryParse(_firstNonEmpty([
            json['applicants_count'],
            json['applied_count'],
            json['total_applications'],
          ])) ??
          0,
      skills: parsedSkills,
      createdAt: _str(json['created_at']),
      adminAction: _firstNonEmpty([json['admin_action'], json['admin_status']]).toLowerCase(),
      contactPerson: _firstNonEmpty([json['person_name'], json['contact_person']]),
      contactPhone: _firstNonEmpty([json['phone'], json['contact_phone']]),
      additionalContact: _str(json['additional_contact']),
    );
  }

  String get jobTypeLabel {
    switch (jobType.toLowerCase().replaceAll('-', '_').replaceAll(' ', '_')) {
      case 'full_time':
        return 'Full-time';
      case 'part_time':
        return 'Part-time';
      case 'contract':
        return 'Contract';
      case 'internship':
        return 'Internship';
      default:
        return jobType;
    }
  }

  String get statusLabel {
    switch (status) {
      case 'open':
        return 'Open';
      case 'closed':
        return 'Closed';
      case 'paused':
        return 'Paused';
      default:
        return status.isEmpty ? 'Open' : '${status[0].toUpperCase()}${status.substring(1)}';
    }
  }

  String get approvalLabel {
    switch (adminAction) {
      case 'approved':
        return 'Approved';
      case 'rejected':
        return 'Rejected';
      case 'pending':
        return 'Pending approval';
      default:
        return '';
    }
  }

  String get closingDateOnly => closingDate.length >= 10 ? closingDate.substring(0, 10) : closingDate;
}

class RecruiterJobDetail {
  final RecruiterJob job;
  final int totalViews;
  final int totalApplications;
  final int pendingApplications;
  final int shortlistedApplications;
  final int selectedApplications;

  const RecruiterJobDetail({
    required this.job,
    this.totalViews = 0,
    this.totalApplications = 0,
    this.pendingApplications = 0,
    this.shortlistedApplications = 0,
    this.selectedApplications = 0,
  });

  factory RecruiterJobDetail.fromJson(Map<String, dynamic> json) {
    final info = json['job_info'] is Map ? Map<String, dynamic>.from(json['job_info']) : json;
    final stats = json['statistics'] is Map ? Map<String, dynamic>.from(json['statistics']) : <String, dynamic>{};
    int n(String k) => int.tryParse(stats[k]?.toString() ?? '') ?? 0;
    return RecruiterJobDetail(
      job: RecruiterJob.fromJson({...info, 'total_applications': stats['total_applications']}),
      totalViews: n('total_views'),
      totalApplications: n('total_applications'),
      pendingApplications: n('pending_applications'),
      shortlistedApplications: n('shortlisted_applications'),
      selectedApplications: n('selected_applications'),
    );
  }
}

/// Job Category item
class RecruiterJobCategory {
  final String id;
  final String name;

  const RecruiterJobCategory({required this.id, required this.name});

  factory RecruiterJobCategory.fromJson(Map<String, dynamic> json) {
    return RecruiterJobCategory(
      id: json['id']?.toString() ?? json['sector_id']?.toString() ?? '',
      name: json['category_name']?.toString() ??
          json['name']?.toString() ??
          json['sector_name']?.toString() ??
          '',
    );
  }
}

/// Candidate Applicant Model
class RecruiterApplicant {
  final String applicationId;
  final String studentId;
  final String jobId;
  final String name;
  final String email;
  final String phone;
  final String jobTitle;
  final String status;
  final String appliedDate;
  final String resumeUrl;
  final List<String> skills;
  final String experience;
  final String education;
  final String location;
  final String cgpa;
  final String photoUrl;

  const RecruiterApplicant({
    required this.applicationId,
    required this.studentId,
    required this.jobId,
    required this.name,
    this.email = '',
    this.phone = '',
    required this.jobTitle,
    this.status = 'Applied',
    this.appliedDate = '',
    this.resumeUrl = '',
    this.skills = const [],
    this.experience = '',
    this.education = '',
    this.location = '',
    this.cgpa = '',
    this.photoUrl = '',
  });

  factory RecruiterApplicant.fromJson(Map<String, dynamic> json) {
    List<String> parsedSkills = [];
    final rawSkills = json['skills'] ?? json['key_skills'] ?? json['required_skills'];
    if (rawSkills is List) {
      parsedSkills = rawSkills.map((e) => e.toString()).toList();
    } else if (rawSkills is String && rawSkills.isNotEmpty) {
      parsedSkills = rawSkills.split(',').map((e) => e.trim()).where((e) => e.isNotEmpty).toList();
    }

    String clean(dynamic v) {
      final t = v?.toString().trim() ?? '';
      return (t == 'null' || t == 'N/A' || t == '—' || t == '[]' || t == '{}') ? '' : t;
    }

    String pick(List<String> keys) {
      for (final k in keys) {
        final v = clean(json[k]);
        if (v.isNotEmpty) return v;
      }
      return '';
    }

    String parseExperience(dynamic raw) {
      if (raw == null) return '';
      if (raw is List) {
        if (raw.isEmpty) return '';
        final first = raw.first;
        if (first is Map) {
          final pos = clean(first['position'] ?? first['designation'] ?? first['role']);
          final comp = clean(first['company_name'] ?? first['company']);
          if (pos.isNotEmpty && comp.isNotEmpty) return '$pos, $comp';
          if (comp.isNotEmpty) return comp;
          if (pos.isNotEmpty) return pos;
        }
        return clean(first);
      }
      final s = clean(raw);
      if (s.isEmpty) return '';
      if (s.startsWith('[') || s.startsWith('{')) {
        try {
          final decoded = jsonDecode(s);
          return parseExperience(decoded);
        } catch (_) {}
      }
      return s;
    }

    String parseEducation(dynamic raw) {
      if (raw == null) return '';
      if (raw is List) {
        if (raw.isEmpty) return '';
        final first = raw.first;
        if (first is Map) {
          final qual = clean(first['qualification'] ?? first['degree'] ?? first['course']);
          final inst = clean(first['institute'] ?? first['college'] ?? first['school']);
          if (qual.isNotEmpty && inst.isNotEmpty) return '$qual, $inst';
          if (qual.isNotEmpty) return qual;
          if (inst.isNotEmpty) return inst;
        }
        return clean(first);
      }
      final s = clean(raw);
      if (s.isEmpty) return '';
      if (s.startsWith('[') || s.startsWith('{')) {
        try {
          final decoded = jsonDecode(s);
          return parseEducation(decoded);
        } catch (_) {}
      }
      return s;
    }

    String parseLocation(dynamic raw) {
      final s = clean(raw);
      if (s.isEmpty) return '';
      if (s.startsWith('[') || s.startsWith('{')) {
        try {
          final decoded = jsonDecode(s);
          if (decoded is List && decoded.isNotEmpty) {
            final f = decoded.first;
            if (f is Map) return clean(f['city'] ?? f['location']);
            return clean(f);
          } else if (decoded is Map) {
            return clean(decoded['city'] ?? decoded['location']);
          }
          return '';
        } catch (_) {}
      }
      return s;
    }

    final rawStatus = pick(['status', 'application_status']);
    return RecruiterApplicant(
      applicationId: pick(['application_id', 'id']),
      studentId: pick(['student_id', 'user_id']),
      jobId: pick(['job_id', 'applied_job_id']),
      name: pick(['name', 'candidate_name', 'student_name']).isEmpty ? 'Candidate' : pick(['name', 'candidate_name', 'student_name']),
      email: pick(['email', 'candidate_email']),
      phone: pick(['phone_number', 'phone', 'mobile']),
      jobTitle: pick(['applied_for', 'job_title', 'title']).isEmpty ? 'Applicant' : pick(['applied_for', 'job_title', 'title']),
      status: rawStatus.isEmpty ? 'Applied' : '${rawStatus[0].toUpperCase()}${rawStatus.substring(1).toLowerCase()}',
      appliedDate: pick(['applied_date', 'applied_at', 'created_at']),
      resumeUrl: pick(['resume_url', 'resume', 'cv']),
      skills: parsedSkills,
      experience: parseExperience(json['experience'] ?? json['total_experience'] ?? json['experience_years']),
      education: parseEducation(json['education'] ?? json['highest_qualification'] ?? json['degree']),
      location: parseLocation(pick(['location', 'candidate_location', 'city'])),
      cgpa: pick(['cgpa', 'percentage']),
      photoUrl: pick(['profile_image', 'photo']),
    );
  }

  RecruiterApplicant copyWith({
    String? status,
  }) {
    return RecruiterApplicant(
      applicationId: applicationId,
      studentId: studentId,
      jobId: jobId,
      name: name,
      email: email,
      phone: phone,
      jobTitle: jobTitle,
      status: status ?? this.status,
      appliedDate: appliedDate,
      resumeUrl: resumeUrl,
      skills: skills,
      experience: experience,
      education: education,
      location: location,
      cgpa: cgpa,
      photoUrl: photoUrl,
    );
  }
}

/// Scheduled Interview Model
class ScheduledInterview {
  final String id;
  final String applicationId;
  final String candidateName;
  final String candidateEmail;
  final String candidatePhone;
  final String jobTitle;
  final String date;
  final String time;
  final String mode;
  final String location;
  final String platformName;
  final String interviewLink;
  final String status;
  final String round;
  final String notes;
  final String scheduledBy;

  const ScheduledInterview({
    required this.id,
    required this.applicationId,
    required this.candidateName,
    this.candidateEmail = '',
    this.candidatePhone = '',
    this.jobTitle = '',
    this.date = '',
    this.time = '',
    this.mode = 'online',
    this.location = '',
    this.platformName = '',
    this.interviewLink = '',
    this.status = 'scheduled',
    this.round = '',
    this.notes = '',
    this.scheduledBy = '',
  });

  factory ScheduledInterview.fromJson(Map<String, dynamic> json) {
    String pick(List<String> keys) {
      for (final k in keys) {
        final v = json[k]?.toString().trim() ?? '';
        if (v.isNotEmpty && v != 'null' && v != '—') return v;
      }
      return '';
    }

    var date = pick(['date', 'interview_date']);
    var time = pick(['timeSlot', 'time']);
    final scheduledAt = pick(['scheduled_at']);
    if (date.isEmpty && scheduledAt.isNotEmpty) {
      final dt = DateTime.tryParse(scheduledAt.replaceFirst(' ', 'T'));
      if (dt != null) {
        date = '${dt.year}-${dt.month.toString().padLeft(2, '0')}-${dt.day.toString().padLeft(2, '0')}';
        time = '${dt.hour.toString().padLeft(2, '0')}:${dt.minute.toString().padLeft(2, '0')}';
      }
    }
    if (date.length > 10) date = date.substring(0, 10);
    if (time.length > 5) time = time.substring(0, 5);

    final name = pick(['candidateName', 'candidate_name', 'student_name']);
    final mode = pick(['interviewMode', 'mode']).toLowerCase();
    final status = pick(['status']).toLowerCase();

    return ScheduledInterview(
      id: pick(['interviewId', 'interview_id', 'id']),
      applicationId: pick(['application_id']),
      candidateName: name.isEmpty ? 'Candidate' : name,
      candidateEmail: pick(['candidate_email', 'email']),
      candidatePhone: pick(['candidate_phone', 'phone']),
      jobTitle: pick(['job_title', 'jobTitle']),
      date: date,
      time: time,
      mode: mode.isEmpty ? 'online' : mode,
      location: pick(['location']),
      platformName: pick(['platform_name']),
      interviewLink: pick(['interview_link', 'meeting_link']),
      status: status.isEmpty ? 'scheduled' : status,
      round: pick(['round', 'round_name']),
      notes: pick(['interview_info', 'notes', 'feedback']),
      scheduledBy: pick(['scheduledBy']),
    );
  }

  DateTime? get dateTime => DateTime.tryParse('${date}T${time.isEmpty ? '00:00' : time}:00');

  String get scheduledAt => [date, time].where((e) => e.isNotEmpty).join(' ');

  bool get isOnline => mode == 'online';

  String get statusLabel {
    switch (status) {
      case 'reschedule':
      case 'rescheduled':
        return 'Rescheduled';
      case 'completed':
        return 'Completed';
      case 'cancelled':
        return 'Cancelled';
      default:
        return 'Scheduled';
    }
  }

  bool get isOpen => status != 'completed' && status != 'cancelled';
}

class InterviewPanelist {
  final String id;
  final String interviewId;
  final String panelistName;
  final String feedback;
  final int rating;
  final String jobTitle;
  final String createdAt;

  const InterviewPanelist({
    required this.id,
    required this.interviewId,
    required this.panelistName,
    this.feedback = '',
    this.rating = 0,
    this.jobTitle = '',
    this.createdAt = '',
  });

  factory InterviewPanelist.fromJson(Map<String, dynamic> json) {
    return InterviewPanelist(
      id: json['id']?.toString() ?? '',
      interviewId: json['interview_id']?.toString() ?? '',
      panelistName: json['panelist_name']?.toString() ?? '',
      feedback: json['feedback']?.toString() ?? '',
      rating: (double.tryParse(json['rating']?.toString() ?? '') ?? 0).round(),
      jobTitle: json['job_title']?.toString() ?? '',
      createdAt: json['created_at']?.toString() ?? '',
    );
  }
}

/// Recruiter Campus Drive Mapping Model
class RecruiterCampusDriveMapping {
  final String driveId;
  final String driveTitle;
  final String instituteName;
  final String city;
  final String driveDate;
  final String mode;
  final List<Map<String, dynamic>> companies;

  const RecruiterCampusDriveMapping({
    required this.driveId,
    required this.driveTitle,
    this.instituteName = '',
    this.city = '',
    this.driveDate = '',
    this.mode = 'On Campus',
    this.companies = const [],
  });

  factory RecruiterCampusDriveMapping.fromJson(Map<String, dynamic> json) {
    List<Map<String, dynamic>> comps = [];
    if (json['companies'] is List) {
      comps = List<Map<String, dynamic>>.from(json['companies']);
    }

    return RecruiterCampusDriveMapping(
      driveId: json['drive_id']?.toString() ?? json['id']?.toString() ?? '',
      driveTitle: json['drive_title']?.toString() ?? json['title']?.toString() ?? 'Campus Drive',
      instituteName: json['institute_name']?.toString() ?? json['institute']?.toString() ?? '',
      city: json['city']?.toString() ?? json['location']?.toString() ?? '',
      driveDate: json['drive_date']?.toString() ?? json['preferred_date']?.toString() ?? '',
      mode: json['mode']?.toString() ?? 'On Campus',
      companies: comps,
    );
  }
}

/// Drive Student Candidate Model (for Recruiter Campus Drive evaluation)
class DriveCompanyStudent {
  final String applicationId;
  final String studentId;
  final String name;
  final String email;
  final String phone;
  final String college;
  final String department;
  final String selectionStatus;
  final String joiningDate;
  final String narration;
  final String appliedAt;
  final String resumeUrl;

  const DriveCompanyStudent({
    required this.applicationId,
    required this.studentId,
    required this.name,
    this.email = '',
    this.phone = '',
    this.college = '',
    this.department = '',
    this.selectionStatus = 'pending',
    this.joiningDate = '',
    this.narration = '',
    this.appliedAt = '',
    this.resumeUrl = '',
  });

  factory DriveCompanyStudent.fromJson(Map<String, dynamic> json) {
    return DriveCompanyStudent(
      applicationId: json['application_id']?.toString() ?? json['id']?.toString() ?? '',
      studentId: json['student_id']?.toString() ?? '',
      name: json['name']?.toString() ?? json['student_name']?.toString() ?? 'Candidate',
      email: json['email']?.toString() ?? '',
      phone: json['phone']?.toString() ?? json['mobile']?.toString() ?? '',
      college: json['college']?.toString() ?? json['institute_name']?.toString() ?? '',
      department: json['trade']?.toString() ?? json['department']?.toString() ?? '',
      selectionStatus: json['selection_status']?.toString() ?? json['status']?.toString() ?? 'pending',
      joiningDate: json['joining_date']?.toString() ?? '',
      narration: json['narration']?.toString() ?? '',
      appliedAt: json['applied_at']?.toString() ?? '',
      resumeUrl: json['resume']?.toString() ?? json['resume_url']?.toString() ?? '',
    );
  }
}

/// Recruiter Hiring Analytics Model
class RecruiterAnalyticsData {
  final int totalJobs;
  final int activeJobs;
  final int totalApplicants;
  final int hiredCount;
  final int totalInterviews;
  final String interviewToHireRatio;
  final String dropoffRate;
  final Map<String, int> candidateDropoff;
  final List<Map<String, dynamic>> jobPerformance;

  const RecruiterAnalyticsData({
    this.totalJobs = 0,
    this.activeJobs = 0,
    this.totalApplicants = 0,
    this.hiredCount = 0,
    this.totalInterviews = 0,
    this.interviewToHireRatio = '0',
    this.dropoffRate = '0%',
    this.candidateDropoff = const {},
    this.jobPerformance = const [],
  });

  factory RecruiterAnalyticsData.build({
    required Map<String, dynamic> report,
    required List<RecruiterJob> jobs,
    required List<RecruiterApplicant> applicants,
  }) {
    final km = report['key_metrics'] is Map ? Map<String, dynamic>.from(report['key_metrics']) : <String, dynamic>{};
    int n(dynamic v) => int.tryParse(v?.toString() ?? '') ?? (double.tryParse(v?.toString() ?? '')?.round() ?? 0);
    int count(String s) => applicants.where((a) => a.status.toLowerCase() == s).length;

    final total = applicants.isNotEmpty ? applicants.length : n(km['total_applications']);
    final rejected = count('rejected');
    final interviews = n(km['total_interviews']);

    final byJob = <String, Map<String, dynamic>>{};
    for (final a in applicants) {
      final key = a.jobId.isNotEmpty ? a.jobId : a.jobTitle;
      final row = byJob.putIfAbsent(key, () => {'title': a.jobTitle, 'applied': 0, 'hired': 0});
      row['applied'] = (row['applied'] as int) + 1;
      if (a.status.toLowerCase() == 'selected') row['hired'] = (row['hired'] as int) + 1;
    }
    final perf = byJob.values.toList()..sort((a, b) => (b['applied'] as int).compareTo(a['applied'] as int));

    return RecruiterAnalyticsData(
      totalJobs: jobs.isNotEmpty ? jobs.length : n(km['total_jobs']),
      activeJobs: jobs.where((j) => j.status == 'open' && j.adminAction == 'approved').length,
      totalApplicants: total,
      hiredCount: applicants.isNotEmpty ? count('selected') : n(km['total_hires']),
      totalInterviews: interviews,
      interviewToHireRatio: (km['interview_to_hire_ratio'] ?? '0').toString(),
      dropoffRate: total == 0 ? '0%' : '${(rejected * 100 / total).round()}%',
      candidateDropoff: {
        'Applied': total,
        'Shortlisted': count('shortlisted'),
        'Interviewed': interviews,
        'Selected': count('selected'),
        'Rejected': rejected,
      },
      jobPerformance: perf,
    );
  }
}

class SkillQuestion {
  final String id;
  final String jobId;
  final String questionText;
  final Map<String, String> options;
  final String correctOption;

  const SkillQuestion({
    required this.id,
    required this.jobId,
    required this.questionText,
    required this.options,
    this.correctOption = '',
  });

  factory SkillQuestion.fromJson(Map<String, dynamic> json) {
    String s(String k) => json[k]?.toString() ?? '';
    return SkillQuestion(
      id: s('id'),
      jobId: s('job_id'),
      questionText: s('question_text'),
      options: {
        'A': s('option_a'),
        'B': s('option_b'),
        'C': s('option_c'),
        'D': s('option_d'),
      },
      correctOption: s('correct_option').toUpperCase(),
    );
  }
}

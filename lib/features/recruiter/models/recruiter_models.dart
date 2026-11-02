import 'package:flutter/foundation.dart';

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
      description: json['description']?.toString() ?? json['job_title']?.toString() ?? '',
      time: json['time']?.toString() ?? json['created_at']?.toString() ?? 'Recent',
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

  const RecruiterJob({
    required this.id,
    required this.jobTitle,
    this.jobSector = '',
    this.jobSectorId = '',
    this.jobDescription = '',
    this.minSalary = '',
    this.maxSalary = '',
    this.jobType = 'Full-Time',
    this.experience = '',
    this.location = '',
    this.vacancies = '1',
    this.closingDate = '',
    this.status = 'Active',
    this.applicantsCount = 0,
    this.skills = const [],
    this.createdAt = '',
  });

  factory RecruiterJob.fromJson(Map<String, dynamic> json) {
    List<String> parsedSkills = [];
    final rawSkills = json['required_skills'] ?? json['skills'] ?? json['requiredSkills'];
    if (rawSkills is List) {
      parsedSkills = rawSkills.map((e) => e.toString()).toList();
    } else if (rawSkills is String && rawSkills.isNotEmpty) {
      parsedSkills = rawSkills.split(',').map((e) => e.trim()).where((e) => e.isNotEmpty).toList();
    }

    return RecruiterJob(
      id: json['id']?.toString() ?? json['job_id']?.toString() ?? '',
      jobTitle: json['job_title']?.toString() ?? json['title']?.toString() ?? 'Job Title',
      jobSector: json['job_sector']?.toString() ?? json['category']?.toString() ?? '',
      jobSectorId: json['job_sector_id']?.toString() ?? '',
      jobDescription: json['job_description']?.toString() ?? json['description']?.toString() ?? '',
      minSalary: json['min_salary']?.toString() ?? json['minSalary']?.toString() ?? '',
      maxSalary: json['max_salary']?.toString() ?? json['maxSalary']?.toString() ?? '',
      jobType: json['job_type']?.toString() ?? json['jobType']?.toString() ?? 'Full-Time',
      experience: json['experience']?.toString() ?? '${json['experience_years'] ?? ''} yrs',
      location: json['location']?.toString() ?? json['city']?.toString() ?? '',
      vacancies: json['no_of_vacancies']?.toString() ?? json['vacancies']?.toString() ?? '1',
      closingDate: json['closing_date']?.toString() ?? '',
      status: json['status']?.toString() ?? 'Active',
      applicantsCount: int.tryParse(json['applicants_count']?.toString() ?? json['applied_count']?.toString() ?? '0') ?? 0,
      skills: parsedSkills,
      createdAt: json['created_at']?.toString() ?? '',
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
      name: json['name']?.toString() ?? json['sector_name']?.toString() ?? '',
    );
  }
}


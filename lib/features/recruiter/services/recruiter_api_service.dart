import 'dart:convert';
import 'package:flutter/foundation.dart';
import '../../../shared/services/api_service.dart';
import '../models/recruiter_models.dart';

/// Recruiter API Service
class RecruiterApiService {
  final ApiService _apiService;

  RecruiterApiService({ApiService? apiService})
      : _apiService = apiService ?? ApiService();

  Future<RecruiterDashboardData> getDashboardData() async {
    Map<String, dynamic> jobsRes = {};
    List<dynamic> activities = [];
    List<RecruiterApplicant> applicants = [];
    int interviews = 0;
    await Future.wait([
      () async {
        try {
          jobsRes = _asMap((await _apiService.get('/employer/get_recruiter_jobs.php')).data);
        } catch (e) {
          debugPrint('Dashboard jobs fetch error: $e');
        }
      }(),
      () async {
        try {
          final act = _asMap((await _apiService.get('/employer/recent_activities.php')).data);
          if (act['data'] is List) activities = act['data'];
        } catch (e) {
          debugPrint('Dashboard activities fetch error: $e');
        }
      }(),
      () async {
        applicants = await getApplicantsTyped();
      }(),
      () async {
        interviews = (await getScheduledInterviews())
            .where((i) => i.status.toLowerCase() == 'scheduled')
            .length;
      }(),
    ]);

    final stats = jobsRes['dashboard'] is Map
        ? Map<String, dynamic>.from(jobsRes['dashboard'])
        : <String, dynamic>{};
    final jobsList = jobsRes['data'] is List ? jobsRes['data'] as List : const [];
    int countStatus(String s) => applicants.where((a) => a.status.toLowerCase() == s).length;

    return RecruiterDashboardData.fromJson({
      'dashboard_stats': {
        'jobs_posted': stats['jobs_posted'] ?? jobsList.length,
        'applied_job': stats['applied_job'] ?? applicants.length,
        'shortlisted': countStatus('shortlisted'),
        'interviews': interviews,
        'hired': countStatus('selected'),
      },
      'recent_activities': activities,
    });
  }

  /// Fetch list of recruiter's posted jobs
  Future<List<RecruiterJob>> getRecruiterJobs() async {
    try {
      final response = await _apiService.get('/employer/get_recruiter_jobs.php');
      final resData = response.data;
      List<dynamic> jobsList = [];
      if (resData is Map<String, dynamic>) {
        if (resData['data'] is List) {
          jobsList = resData['data'];
        } else if (resData['jobs'] is List) {
          jobsList = resData['jobs'];
        }
      } else if (resData is List) {
        jobsList = resData;
      } else if (resData is String) {
        final decoded = jsonDecode(resData);
        if (decoded is Map && decoded['data'] is List) {
          jobsList = decoded['data'];
        } else if (decoded is List) {
          jobsList = decoded;
        }
      }

      return jobsList
          .map((item) => RecruiterJob.fromJson(item as Map<String, dynamic>))
          .toList();
    } catch (e) {
      debugPrint('Error fetching recruiter jobs: $e');
      return [];
    }
  }

  /// Fetch job categories / sectors
  Future<List<RecruiterJobCategory>> getJobCategories() async {
    try {
      final response = await _apiService.get('/jobs/get_job_category.php');
      final resData = response.data;
      List<dynamic> categoriesList = [];
      if (resData is Map<String, dynamic>) {
        if (resData['data'] is List) {
          categoriesList = resData['data'];
        } else if (resData['categories'] is List) {
          categoriesList = resData['categories'];
        }
      } else if (resData is List) {
        categoriesList = resData;
      }

      return categoriesList
          .map((item) => RecruiterJobCategory.fromJson(item as Map<String, dynamic>))
          .toList();
    } catch (e) {
      debugPrint('Error fetching job categories: $e');
      return [];
    }
  }

  /// Create / Post a new job
  Future<Map<String, dynamic>> postJob(Map<String, dynamic> payload) async {
    try {
      final response = await _apiService.post(
        '/jobs/create_job.php',
        data: payload,
      );
      final map = _asMap(response.data);
      if (map.isEmpty) return {'status': true, 'message': 'Job posted successfully'};
      return {...map, 'status': _isOk(map)};
    } catch (e) {
      debugPrint('Error creating job: $e');
      return {'status': false, 'message': _errorText(e)};
    }
  }

  Map<String, dynamic> _asMap(dynamic resData) {
    if (resData is Map<String, dynamic>) return resData;
    if (resData is Map) return Map<String, dynamic>.from(resData);
    if (resData is String && resData.trim().isNotEmpty) {
      try {
        final decoded = jsonDecode(resData);
        if (decoded is Map) return Map<String, dynamic>.from(decoded);
      } catch (_) {}
    }
    return {};
  }

  bool _isOk(Map<String, dynamic> map) =>
      map['status'] == true ||
      map['status'] == 'success' ||
      map['success'] == true;

  String _errorText(Object e) {
    final s = e.toString();
    return s.contains('Exception:') ? s.split('Exception:').last.trim() : s;
  }

  Future<RecruiterJobDetail?> getJobDetail(String jobId) async {
    try {
      final response = await _apiService.get('/jobs/job-detail.php', queryParameters: {'id': jobId});
      final map = _asMap(response.data);
      final data = map['data'] is Map ? Map<String, dynamic>.from(map['data']) : <String, dynamic>{};
      if (data.isEmpty) return null;
      return RecruiterJobDetail.fromJson(data);
    } catch (e) {
      debugPrint('Error fetching job detail: $e');
      return null;
    }
  }

  Future<Map<String, dynamic>> updateJob(String jobId, Map<String, dynamic> payload) async {
    try {
      final response = await _apiService.put('/jobs/update_job.php?id=$jobId', data: payload);
      final map = _asMap(response.data);
      if (map.isEmpty) return {'status': true, 'message': 'Job updated successfully'};
      return {...map, 'status': _isOk(map)};
    } catch (e) {
      debugPrint('Error updating job: $e');
      return {'status': false, 'message': _errorText(e)};
    }
  }

  /// Delete a job
  Future<bool> deleteJob(String jobId) async {
    try {
      final response = await _apiService.delete('/jobs/delete_job.php?id=$jobId');
      final resData = response.data;
      if (resData is Map<String, dynamic>) {
        return resData['status'] == true;
      }
      return true;
    } catch (e) {
      debugPrint('Error deleting job: $e');
      return false;
    }
  }

  Future<List<RecruiterApplicant>> getApplicantsTyped({String? jobId, String? status, String? search}) async {
    try {
      final response = await _apiService.get(
        '/employer/get_recent_applicants.php',
        queryParameters: {
          'limit': 500,
          if (search != null && search.trim().isNotEmpty) 'search': search.trim(),
        },
      );
      final map = _asMap(response.data);
      List<dynamic> list = [];
      if (map['all_applicants'] is Map && map['all_applicants']['data'] is List) {
        list = map['all_applicants']['data'];
      } else if (map['data'] is List) {
        list = map['data'];
      } else if (response.data is List) {
        list = response.data;
      }

      var result = list
          .whereType<Map>()
          .map((item) => RecruiterApplicant.fromJson(Map<String, dynamic>.from(item)))
          .toList();
      if (jobId != null && jobId.isNotEmpty) {
        result = result.where((a) => a.jobId == jobId).toList();
      }
      if (status != null && status.isNotEmpty && status != 'All') {
        result = result.where((a) => a.status.toLowerCase() == status.toLowerCase()).toList();
      }
      return result;
    } catch (e) {
      debugPrint('Error fetching typed applicants: $e');
      return [];
    }
  }

  /// Legacy map applicants fetcher (kept for backward compatibility)
  Future<List<Map<String, dynamic>>> getApplicants() async {
    try {
      final response = await _apiService.get('/employer/get_recent_applicants.php');
      final resData = response.data;
      if (resData is Map<String, dynamic> && resData['data'] is List) {
        return List<Map<String, dynamic>>.from(resData['data']);
      } else if (resData is List) {
        return List<Map<String, dynamic>>.from(resData);
      }
      return [];
    } catch (e) {
      debugPrint('Error fetching applicants: $e');
      return [];
    }
  }

  /// Update Candidate Application Status (Shortlisted, Interview, Selected, Rejected)
  Future<bool> updateApplicationStatus({
    required String applicationId,
    required String status,
  }) async {
    try {
      final payload = {
        'status': status.toLowerCase(),
        'job_selected': status.toLowerCase() == 'selected' ? 1 : 0,
      };

      final response = await _apiService.put(
        '/applications/update_application_status.php?id=$applicationId',
        data: payload,
      );

      final resData = response.data;
      if (resData is Map<String, dynamic>) {
        return resData['status'] == true ||
            resData['status'] == 'success' ||
            resData['success'] == true;
      }
      return true;
    } catch (e) {
      debugPrint('Error updating application status: $e');
      return false;
    }
  }

  /// Schedule Interview for an applicant
  Future<Map<String, dynamic>> scheduleInterview(Map<String, dynamic> payload) async {
    try {
      final response = await _apiService.post(
        '/applications/schedule_interview.php',
        data: payload,
      );
      final map = _asMap(response.data);
      if (map.isEmpty) return {'status': true, 'message': 'Interview scheduled successfully'};
      return {...map, 'status': _isOk(map)};
    } catch (e) {
      debugPrint('Error scheduling interview: $e');
      return {'status': false, 'message': _errorText(e)};
    }
  }

  Future<List<ScheduledInterview>> getScheduledInterviews() async {
    try {
      final response = await _apiService.get('/applications/schedule_interview.php');
      final map = _asMap(response.data);
      List<dynamic> list = [];
      if (map['data'] is List) {
        list = map['data'];
      } else if (map['interviews'] is List) {
        list = map['interviews'];
      } else if (response.data is List) {
        list = response.data;
      }
      return list
          .whereType<Map>()
          .map((item) => ScheduledInterview.fromJson(Map<String, dynamic>.from(item)))
          .where((i) => i.id.isNotEmpty)
          .toList();
    } catch (e) {
      debugPrint('Error fetching scheduled interviews: $e');
      return [];
    }
  }

  Future<Map<String, dynamic>> updateInterview(Map<String, dynamic> payload) async {
    try {
      final response = await _apiService.put('/applications/update_interview.php', data: payload);
      final map = _asMap(response.data);
      if (map.isEmpty) return {'status': true, 'message': 'Interview updated'};
      return {...map, 'status': _isOk(map)};
    } catch (e) {
      debugPrint('Error updating interview: $e');
      return {'status': false, 'message': _errorText(e)};
    }
  }

  Future<List<InterviewPanelist>> getInterviewPanel({String? interviewId}) async {
    try {
      final response = await _apiService.get(
        '/interviews/get_interview_panel.php',
        queryParameters: interviewId != null && interviewId.isNotEmpty ? {'interview_id': interviewId} : null,
      );
      final map = _asMap(response.data);
      final list = map['data'] is List
          ? map['data'] as List
          : (map['panelists'] is List ? map['panelists'] as List : const []);
      return list
          .whereType<Map>()
          .map((e) => InterviewPanelist.fromJson(Map<String, dynamic>.from(e)))
          .toList();
    } catch (e) {
      debugPrint('Error fetching interview panel: $e');
      return [];
    }
  }

  Future<Map<String, dynamic>> addPanelist({
    required String interviewId,
    required String panelistName,
    required String feedback,
    required int rating,
  }) async {
    try {
      final response = await _apiService.post('/interviews/add_interview_panel.php', data: {
        'interview_id': int.tryParse(interviewId) ?? interviewId,
        'panelist_name': panelistName,
        'feedback': feedback,
        'rating': rating,
      });
      final map = _asMap(response.data);
      return {...map, 'status': _isOk(map)};
    } catch (e) {
      return {'status': false, 'message': _errorText(e)};
    }
  }

  Future<Map<String, dynamic>> updatePanelist({
    required String panelId,
    required String panelistName,
    required String feedback,
    required int rating,
  }) async {
    try {
      final response = await _apiService.put('/interviews/update_interview_panel.php', data: {
        'id': int.tryParse(panelId) ?? panelId,
        'panelist_name': panelistName,
        'feedback': feedback,
        'rating': rating,
      });
      final map = _asMap(response.data);
      return {...map, 'status': _isOk(map)};
    } catch (e) {
      return {'status': false, 'message': _errorText(e)};
    }
  }

  Future<Map<String, dynamic>> getCompanyProfile() async {
    try {
      final response = await _apiService.get('/employer/profile.php');
      final map = _asMap(response.data);
      final data = map['data'] is Map ? Map<String, dynamic>.from(map['data']) : map;
      Map<String, dynamic> profile = data;
      if (data['profiles'] is List && (data['profiles'] as List).isNotEmpty) {
        profile = Map<String, dynamic>.from((data['profiles'] as List).first as Map);
      }
      final flat = <String, dynamic>{};
      for (final section in ['personal_info', 'professional_info', 'documents']) {
        if (profile[section] is Map) flat.addAll(Map<String, dynamic>.from(profile[section]));
      }
      for (final e in profile.entries) {
        if (e.value is! Map && e.value is! List) flat.putIfAbsent(e.key, () => e.value);
      }
      return flat;
    } catch (e) {
      debugPrint('Error fetching company profile: $e');
      return {};
    }
  }

  /// Update company profile
  Future<Map<String, dynamic>> updateCompanyProfile(Map<String, dynamic> payload) async {
    try {
      final response = await _apiService.put(
        '/employer/update_recruiter_profile.php',
        data: payload,
      );
      final map = _asMap(response.data);
      if (map.isEmpty) return {'status': true, 'message': 'Company profile updated successfully'};
      return {...map, 'status': _isOk(map)};
    } catch (e) {
      debugPrint('Error updating company profile: $e');
      return {'status': false, 'message': _errorText(e)};
    }
  }

  Future<RecruiterAnalyticsData> getRecruiterAnalytics() async {
    Map<String, dynamic> report = {};
    try {
      final map = _asMap((await _apiService.get('/employer/recruiter_analytics_reports.php')).data);
      report = map['data'] is Map ? Map<String, dynamic>.from(map['data']) : map;
    } catch (e) {
      debugPrint('Error fetching recruiter analytics: $e');
    }
    final results = await Future.wait([getRecruiterJobs(), getApplicantsTyped()]);
    return RecruiterAnalyticsData.build(
      report: report,
      jobs: results[0] as List<RecruiterJob>,
      applicants: results[1] as List<RecruiterApplicant>,
    );
  }

  /// Fetch campus drive mappings assigned to this recruiter
  Future<List<RecruiterCampusDriveMapping>> getCampusDriveMappings() async {
    try {
      final response = await _apiService.get('/campus_drive/recruiter/get_my_campus_drive_mappings.php');
      final resData = response.data;
      List<dynamic> list = [];
      if (resData is Map<String, dynamic>) {
        if (resData['data'] is Map && resData['data']['drives'] is List) {
          list = resData['data']['drives'];
        } else if (resData['data'] is List) {
          list = resData['data'];
        } else if (resData['drives'] is List) {
          list = resData['drives'];
        }
      } else if (resData is List) {
        list = resData;
      }
      return list
          .map((item) => RecruiterCampusDriveMapping.fromJson(item as Map<String, dynamic>))
          .toList();
    } catch (e) {
      debugPrint('Error fetching drive mappings: $e');
      return [];
    }
  }

  /// Fetch student candidates for a mapped campus drive
  Future<List<DriveCompanyStudent>> getCampusDriveCompanyStudents({
    required String driveId,
    String? companyId,
  }) async {
    try {
      final queryParams = <String, dynamic>{
        'drive_id': driveId,
        if (companyId != null && companyId.isNotEmpty) 'company_id': companyId,
      };

      final response = await _apiService.get(
        '/campus_drive/recruiter/get_company_student_details.php',
        queryParameters: queryParams,
      );
      final resData = response.data;
      List<dynamic> list = [];
      if (resData is Map<String, dynamic>) {
        if (resData['data'] is List) {
          list = resData['data'];
        } else if (resData['data'] is Map && resData['data']['students'] is List) {
          list = resData['data']['students'];
        } else if (resData['students'] is List) {
          list = resData['students'];
        }
      } else if (resData is List) {
        list = resData;
      }
      return list
          .map((item) => DriveCompanyStudent.fromJson(item as Map<String, dynamic>))
          .toList();
    } catch (e) {
      debugPrint('Error fetching drive students: $e');
      return [];
    }
  }

  /// Update student selection status in campus drive
  Future<bool> updateCampusDriveStudentStatus({
    required String applicationId,
    required String status,
    String? joiningDate,
    String? narration,
    String? companyId,
  }) async {
    try {
      final payload = {
        'application_id': applicationId,
        'status': status.toLowerCase(),
        if (joiningDate != null && joiningDate.isNotEmpty) 'joining_date': joiningDate,
        if (narration != null && narration.isNotEmpty) 'narration': narration,
        if (companyId != null && companyId.isNotEmpty) 'company_id': companyId,
      };

      final response = await _apiService.post(
        '/campus_drive/recruiter/update_student_selection_status.php',
        data: payload,
      );
      final resData = response.data;
      if (resData is Map<String, dynamic>) {
        return resData['status'] == true || resData['success'] == true;
      }
      return true;
    } catch (e) {
      debugPrint('Error updating campus drive student status: $e');
      return false;
    }
  }


  Future<List<SkillQuestion>> getSkillQuestions(String jobId) async {
    try {
      final response = await _apiService.get('/skills/skill-questions.php', queryParameters: {'job_id': jobId});
      final map = _asMap(response.data);
      final list = map['data'] is List ? map['data'] as List : const [];
      return list.whereType<Map>().map((e) => SkillQuestion.fromJson(Map<String, dynamic>.from(e))).toList();
    } catch (e) {
      debugPrint('Error fetching skill questions: $e');
      return [];
    }
  }

  Future<Map<String, dynamic>> addSkillQuestion(Map<String, dynamic> payload) async {
    try {
      final response = await _apiService.post('/skills/skill-questions.php', data: payload);
      final map = _asMap(response.data);
      return {...map, 'status': _isOk(map)};
    } catch (e) {
      return {'status': false, 'message': _errorText(e)};
    }
  }

  Future<Map<String, dynamic>> updateSkillQuestion(String id, Map<String, dynamic> payload) async {
    try {
      final response = await _apiService.put('/skills/skill-questions.php', data: {...payload, 'id': int.tryParse(id) ?? id});
      final map = _asMap(response.data);
      return {...map, 'status': _isOk(map)};
    } catch (e) {
      return {'status': false, 'message': _errorText(e)};
    }
  }
}

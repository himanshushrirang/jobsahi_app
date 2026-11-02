import 'dart:convert';
import 'package:flutter/foundation.dart';
import '../../../shared/services/api_service.dart';
import '../models/recruiter_models.dart';

/// Recruiter API Service
class RecruiterApiService {
  final ApiService _apiService;

  RecruiterApiService({ApiService? apiService})
      : _apiService = apiService ?? ApiService();

  /// Fetch dashboard overview statistics and activities
  Future<RecruiterDashboardData> getDashboardData() async {
    try {
      final response = await _apiService.get('/employer/get_recruiter_jobs.php');
      final resData = response.data;
      Map<String, dynamic> dataMap = {};
      if (resData is Map<String, dynamic>) {
        dataMap = resData;
      } else if (resData is String) {
        dataMap = jsonDecode(resData) as Map<String, dynamic>;
      }

      // Also try to fetch recent activities
      try {
        final actResponse = await _apiService.get('/employer/recent_activities.php');
        final actData = actResponse.data;
        if (actData is Map<String, dynamic> && actData['data'] is List) {
          dataMap['recent_activities'] = actData['data'];
        } else if (actData is List) {
          dataMap['recent_activities'] = actData;
        }
      } catch (e) {
        debugPrint('Activities optional fetch error: $e');
      }

      return RecruiterDashboardData.fromJson(dataMap);
    } catch (e) {
      debugPrint('Error fetching recruiter dashboard: $e');
      return const RecruiterDashboardData();
    }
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
      final resData = response.data;
      if (resData is Map<String, dynamic>) {
        return resData;
      } else if (resData is String) {
        return jsonDecode(resData) as Map<String, dynamic>;
      }
      return {'status': true, 'message': 'Job posted successfully'};
    } catch (e) {
      debugPrint('Error creating job: $e');
      return {'status': false, 'message': e.toString()};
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

  /// Fetch candidate applicants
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

  /// Fetch company profile
  Future<Map<String, dynamic>> getCompanyProfile() async {
    try {
      final response = await _apiService.get('/employer/profile.php');
      final resData = response.data;
      if (resData is Map<String, dynamic>) {
        return resData['data'] ?? resData;
      }
      return {};
    } catch (e) {
      debugPrint('Error fetching company profile: $e');
      return {};
    }
  }
}


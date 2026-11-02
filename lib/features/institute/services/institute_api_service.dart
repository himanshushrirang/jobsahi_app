import 'dart:convert';
import 'package:flutter/foundation.dart';
import '../../../shared/services/api_service.dart';
import '../models/institute_models.dart';

/// Institute API Service
class InstituteApiService {
  final ApiService _apiService;

  InstituteApiService({ApiService? apiService})
      : _apiService = apiService ?? ApiService();

  /// Fetch Institute Dashboard Overview stats
  Future<InstituteDashboardStats> getDashboardStats() async {
    try {
      final response = await _apiService.get('/institute/dashboard_stats.php');
      final resData = response.data;
      Map<String, dynamic> dataMap = {};
      if (resData is Map<String, dynamic>) {
        dataMap = resData;
      } else if (resData is String) {
        dataMap = jsonDecode(resData) as Map<String, dynamic>;
      }

      return InstituteDashboardStats.fromJson(dataMap);
    } catch (e) {
      debugPrint('Error fetching institute dashboard: $e');
      return const InstituteDashboardStats();
    }
  }

  /// Fetch list of students with optional filters
  Future<List<InstituteStudent>> getStudents({
    String search = '',
    String placementStatus = '',
    String department = '',
    String course = '',
    String batch = '',
  }) async {
    try {
      final queryParams = <String, dynamic>{
        if (search.isNotEmpty) 'search': search,
        if (placementStatus.isNotEmpty && placementStatus != 'All')
          'placement_status': placementStatus,
        if (department.isNotEmpty) 'department': department,
        if (course.isNotEmpty) 'course': course,
        if (batch.isNotEmpty) 'batch': batch,
      };

      final response = await _apiService.get(
        '/institute/get_institute_students.php',
        queryParameters: queryParams.isNotEmpty ? queryParams : null,
      );

      final resData = response.data;
      List<dynamic> list = [];
      if (resData is Map<String, dynamic>) {
        if (resData['data'] is List) {
          list = resData['data'];
        } else if (resData['students'] is List) {
          list = resData['students'];
        }
      } else if (resData is List) {
        list = resData;
      }

      return list
          .map((item) => InstituteStudent.fromJson(item as Map<String, dynamic>))
          .toList();
    } catch (e) {
      debugPrint('Error fetching institute students: $e');
      return [];
    }
  }

  /// Add / Register a new student
  Future<Map<String, dynamic>> addStudent(Map<String, dynamic> payload) async {
    try {
      final response = await _apiService.post(
        '/institute/add_student.php',
        data: payload,
      );
      final resData = response.data;
      if (resData is Map<String, dynamic>) {
        return resData;
      } else if (resData is String) {
        return jsonDecode(resData) as Map<String, dynamic>;
      }
      return {'status': true, 'message': 'Student added successfully'};
    } catch (e) {
      debugPrint('Error adding student: $e');
      return {'status': false, 'message': e.toString()};
    }
  }

  /// Fetch academic departments
  Future<List<AcademicDepartment>> getDepartments() async {
    try {
      final response = await _apiService.get('/institute/departments.php');
      final resData = response.data;
      List<dynamic> list = [];
      if (resData is Map<String, dynamic> && resData['data'] is List) {
        list = resData['data'];
      } else if (resData is List) {
        list = resData;
      }
      return list
          .map((item) => AcademicDepartment.fromJson(item as Map<String, dynamic>))
          .toList();
    } catch (e) {
      debugPrint('Error fetching departments: $e');
      return [];
    }
  }

  /// Fetch academic courses
  Future<List<AcademicCourse>> getCourses() async {
    try {
      final response = await _apiService.get('/courses/courses.php');
      final resData = response.data;
      List<dynamic> list = [];
      if (resData is Map<String, dynamic> && resData['data'] is List) {
        list = resData['data'];
      } else if (resData is List) {
        list = resData;
      }
      return list
          .map((item) => AcademicCourse.fromJson(item as Map<String, dynamic>))
          .toList();
    } catch (e) {
      debugPrint('Error fetching courses: $e');
      return [];
    }
  }

  /// Fetch academic batches
  Future<List<AcademicBatch>> getBatches({String? courseId}) async {
    try {
      final queryParams = <String, dynamic>{
        if (courseId != null && courseId.isNotEmpty) 'course_id': courseId,
      };
      final response = await _apiService.get(
        '/batches/get_batch.php',
        queryParameters: queryParams.isNotEmpty ? queryParams : null,
      );
      final resData = response.data;
      List<dynamic> list = [];
      if (resData is Map<String, dynamic> && resData['data'] is List) {
        list = resData['data'];
      } else if (resData is List) {
        list = resData;
      }
      return list
          .map((item) => AcademicBatch.fromJson(item as Map<String, dynamic>))
          .toList();
    } catch (e) {
      debugPrint('Error fetching batches: $e');
      return [];
    }
  }

  /// Fetch campus drives
  Future<List<Map<String, dynamic>>> getCampusDrives() async {
    try {
      final response = await _apiService.get('/institute/campus_drive_request.php');
      final resData = response.data;
      if (resData is Map<String, dynamic> && resData['data'] is List) {
        return List<Map<String, dynamic>>.from(resData['data']);
      } else if (resData is List) {
        return List<Map<String, dynamic>>.from(resData);
      }
      return [];
    } catch (e) {
      debugPrint('Error fetching campus drives: $e');
      return [];
    }
  }

  /// Fetch institute alerts
  Future<List<Map<String, dynamic>>> getAlerts() async {
    try {
      final response = await _apiService.get('/institute/get_institute_alerts.php');
      final resData = response.data;
      if (resData is Map<String, dynamic> && resData['data'] is List) {
        return List<Map<String, dynamic>>.from(resData['data']);
      } else if (resData is List) {
        return List<Map<String, dynamic>>.from(resData);
      }
      return [];
    } catch (e) {
      debugPrint('Error fetching alerts: $e');
      return [];
    }
  }
}


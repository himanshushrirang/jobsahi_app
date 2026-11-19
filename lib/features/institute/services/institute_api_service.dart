import 'dart:convert';
import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import '../../../shared/services/api_service.dart';
import '../models/institute_models.dart';

class InstituteApiService {
  final ApiService _apiService;

  InstituteApiService({ApiService? apiService}) : _apiService = apiService ?? ApiService();

  Map<String, dynamic> _map(dynamic data) {
    if (data is Map<String, dynamic>) return data;
    if (data is Map) return Map<String, dynamic>.from(data);
    if (data is String && data.trim().isNotEmpty) {
      try {
        final d = jsonDecode(data);
        if (d is Map) return Map<String, dynamic>.from(d);
      } catch (_) {}
    }
    return {};
  }

  List<Map<String, dynamic>> _list(dynamic data, List<String> keys) {
    if (data is List) return data.whereType<Map>().map((e) => Map<String, dynamic>.from(e)).toList();
    final m = _map(data);
    for (final k in keys) {
      final v = m[k];
      if (v is List) return v.whereType<Map>().map((e) => Map<String, dynamic>.from(e)).toList();
      if (v is Map) {
        for (final inner in v.values) {
          if (inner is List) return inner.whereType<Map>().map((e) => Map<String, dynamic>.from(e)).toList();
        }
      }
    }
    return [];
  }

  bool _ok(Map<String, dynamic> m) => m['status'] == true || m['status'] == 'success' || m['success'] == true;

  String _err(Object e) {
    if (e is DioException) {
      final m = _map(e.response?.data);
      final msg = m['message']?.toString();
      if (msg != null && msg.isNotEmpty) return msg;
    }
    final s = e.toString();
    return s.contains('Exception:') ? s.split('Exception:').last.trim() : s;
  }

  Future<Map<String, dynamic>> _send(Future<Response> Function() call, String fallback) async {
    try {
      final res = await call();
      final m = _map(res.data);
      if (m.isEmpty) return {'status': true, 'message': fallback};
      return {...m, 'status': _ok(m), 'success': _ok(m)};
    } catch (e) {
      debugPrint('Institute API error: $e');
      return {'status': false, 'success': false, 'message': _err(e)};
    }
  }

  Future<InstituteDashboardStats> getDashboardStats() async {
    try {
      final response = await _apiService.get('/institute/dashboard_stats.php');
      return InstituteDashboardStats.fromJson(_map(response.data));
    } catch (e) {
      debugPrint('Error fetching institute dashboard: $e');
      return const InstituteDashboardStats();
    }
  }

  Future<List<InstituteStudent>> getStudents({
    String search = '',
    String placementStatus = '',
    String department = '',
    String course = '',
    String batch = '',
  }) async {
    try {
      final response = await _apiService.get(
        '/institute/get_institute_students.php',
        queryParameters: {
          'include_activity': 1,
          'limit': 1000,
          if (search.isNotEmpty) 'search': search,
          if (placementStatus.isNotEmpty && placementStatus != 'All') 'placement_status': placementStatus.toLowerCase(),
          if (department.isNotEmpty) 'category_id': department,
          if (course.isNotEmpty) 'course_id': course,
          if (batch.isNotEmpty) 'batch_id': batch,
        },
      );
      return _list(response.data, ['data', 'students']).map(InstituteStudent.fromJson).toList();
    } catch (e) {
      debugPrint('Error fetching institute students: $e');
      return [];
    }
  }

  Future<Map<String, dynamic>> addStudent(Map<String, dynamic> payload) =>
      _send(() => _apiService.post('/institute/add_student.php', data: payload), 'Student added successfully');

  Future<Map<String, dynamic>> updateStudent(Map<String, dynamic> payload) =>
      _send(() => _apiService.put('/institute/update_student.php', data: payload), 'Student updated successfully');

  Future<StudentJourney?> getStudentJourney(String studentId) async {
    try {
      final response = await _apiService.get('/institute/student_journey.php', queryParameters: {'student_id': studentId});
      final m = _map(response.data);
      if (m['data'] is! Map) return null;
      return StudentJourney.fromJson(Map<String, dynamic>.from(m['data']));
    } catch (e) {
      debugPrint('Error fetching student journey: $e');
      return null;
    }
  }

  Future<bool> resendStudentCredentials(String studentId) async {
    final res = await _send(
      () => _apiService.post('/institute/resend_student_credentials.php', data: {'student_id': int.tryParse(studentId) ?? studentId}),
      'Credentials sent',
    );
    return res['status'] == true;
  }

  Future<List<AcademicDepartment>> getDepartments() async {
    try {
      final response = await _apiService.get('/institute/departments.php');
      return _list(response.data, ['data']).map(AcademicDepartment.fromJson).where((d) => d.id.isNotEmpty).toList();
    } catch (e) {
      debugPrint('Error fetching departments: $e');
      return [];
    }
  }

  Map<String, dynamic> _departmentPayload(String name, String? hodName, String status) => {
        'department_name': name.trim(),
        'category_name': name.trim(),
        'department': name.trim(),
        'hod_name': (hodName ?? '').trim(),
        'status': status,
      };

  Future<Map<String, dynamic>> createDepartment({required String name, String? code, String? hodName, String status = 'Active'}) =>
      _send(() => _apiService.post('/institute/departments.php', data: _departmentPayload(name, hodName, status)), 'Department created');

  Future<Map<String, dynamic>> updateDepartment({required String id, required String name, String? hodName, String status = 'Active'}) =>
      _send(
        () => _apiService.put('/institute/departments.php?id=$id', data: {..._departmentPayload(name, hodName, status), 'id': int.tryParse(id) ?? id}),
        'Department updated',
      );

  Future<bool> deleteDepartment(String id) async =>
      (await _send(() => _apiService.delete('/institute/departments.php?id=$id'), 'Department deleted'))['status'] == true;

  Future<Map<String, dynamic>> deleteDepartmentWithMessage(String id) =>
      _send(() => _apiService.delete('/institute/departments.php?id=$id'), 'Department deleted');

  Future<List<AcademicCourse>> getCourses() async {
    try {
      final response = await _apiService.get('/courses/courses.php', queryParameters: {'limit': 500});
      return _list(response.data, ['courses', 'data']).map(AcademicCourse.fromJson).where((c) => c.id.isNotEmpty).toList();
    } catch (e) {
      debugPrint('Error fetching courses: $e');
      return [];
    }
  }

  Future<Map<String, dynamic>> createCourse(Map<String, dynamic> payload) =>
      _send(() => _apiService.post('/courses/create_course.php', data: payload), 'Course created');

  Future<Map<String, dynamic>> updateCourse(String id, Map<String, dynamic> payload) =>
      _send(() => _apiService.put('/courses/update_course.php?id=$id', data: payload), 'Course updated');

  Future<bool> deleteCourse(String id) async =>
      (await deleteCourseWithMessage(id))['status'] == true;

  Future<Map<String, dynamic>> deleteCourseWithMessage(String id) => _send(
        () => _apiService.delete('/courses/delete_course.php?id=$id', data: {'id': int.tryParse(id) ?? id}),
        'Course deleted',
      );

  Future<List<AcademicBatch>> getBatches({String? courseId}) async {
    try {
      final response = await _apiService.get(
        '/batches/get_batch.php',
        queryParameters: courseId != null && courseId.isNotEmpty ? {'course_id': courseId} : null,
      );
      return _list(response.data, ['batches', 'data']).map(AcademicBatch.fromJson).where((b) => b.id.isNotEmpty).toList();
    } catch (e) {
      debugPrint('Error fetching batches: $e');
      return [];
    }
  }

  Future<Map<String, dynamic>> createBatch(Map<String, dynamic> payload) =>
      _send(() => _apiService.post('/batches/create_batch.php', data: payload), 'Batch created');

  Future<Map<String, dynamic>> updateBatch(String id, Map<String, dynamic> payload) =>
      _send(() => _apiService.put('/batches/update_batch.php?batch_id=$id', data: payload), 'Batch updated');

  Future<bool> deleteBatch(String id) async => false;

  Future<List<FacultyMember>> getFaculty() async {
    try {
      final response = await _apiService.get('/faculty/get_faculty_users.php', queryParameters: {'limit': 500});
      return _list(response.data, ['data']).map(FacultyMember.fromJson).where((f) => f.id.isNotEmpty).toList();
    } catch (e) {
      debugPrint('Error fetching faculty: $e');
      return [];
    }
  }

  Future<Map<String, dynamic>> createFaculty(Map<String, dynamic> payload) =>
      _send(() => _apiService.post('/faculty/create_faculty_user.php', data: payload), 'Faculty added');

  Future<Map<String, dynamic>> updateFaculty(String id, Map<String, dynamic> payload) =>
      _send(() => _apiService.put('/faculty/update_faculty_user.php', data: {...payload, 'id': int.tryParse(id) ?? id}), 'Faculty updated');

  Future<Map<String, dynamic>> deleteFaculty(String id) => _send(
        () => _apiService.delete('/faculty/delete_faculty_user.php?id=$id', data: {'id': int.tryParse(id) ?? id}),
        'Faculty removed',
      );

  Future<List<Map<String, dynamic>>> getCampusDrives() async {
    try {
      final response = await _apiService.get('/institute/campus_drive_request.php');
      return _list(response.data, ['data']);
    } catch (e) {
      debugPrint('Error fetching campus drives: $e');
      return [];
    }
  }

  Future<Map<String, dynamic>?> getCampusDrive(String requestId) async {
    try {
      final response = await _apiService.get('/institute/campus_drive_request.php', queryParameters: {'id': requestId});
      final m = _map(response.data);
      if (m['data'] is Map) return Map<String, dynamic>.from(m['data']);
      final list = _list(m, ['data']);
      return list.isNotEmpty ? list.first : null;
    } catch (e) {
      debugPrint('Error fetching campus drive: $e');
      return null;
    }
  }

  Future<Map<String, dynamic>> requestCampusDrive(Map<String, dynamic> payload) => _send(
        () => _apiService.post('/institute/campus_drive_request.php', data: {'simple_request': true, 'companies': [], ...payload}),
        'Campus drive request submitted',
      );

  Future<Map<String, dynamic>> updateCampusDriveRequest(String requestId, Map<String, dynamic> payload) => _send(
        () => _apiService.put('/institute/campus_drive_request.php?id=$requestId', data: {'simple_request': true, 'companies': [], ...payload}),
        'Campus drive updated',
      );

  Future<List<CampusApplication>> getDriveApplications(String requestId, {String? status, String? search}) async {
    try {
      final response = await _apiService.get('/institute/campus_drive_institute.php', queryParameters: {
        'action': 'applications',
        'request_id': requestId,
        if (status != null && status.isNotEmpty && status != 'all') 'status': status,
        if (search != null && search.trim().isNotEmpty) 'search': search.trim(),
      });
      return _list(response.data, ['data']).map(CampusApplication.fromJson).toList();
    } catch (e) {
      debugPrint('Error fetching drive applications: $e');
      return [];
    }
  }

  Future<List<Map<String, dynamic>>> getDriveStudents(String driveId) async =>
      (await getDriveApplications(driveId))
          .map((a) => {
                'id': a.studentId,
                'student_id': a.studentId,
                'application_id': a.applicationId,
                'student_name': a.name,
                'name': a.name,
                'status': a.status,
                'attended': a.attended,
              })
          .toList();

  Future<List<Map<String, dynamic>>> getDriveResults(String driveId) async =>
      (await getDriveApplications(driveId))
          .where((a) => a.statusKey != 'pending')
          .map((a) => {
                'id': a.studentId,
                'student_id': a.studentId,
                'student_name': a.name,
                'name': a.name,
                'status': a.status,
                'selection_status': a.statusKey,
                'company_name': a.preferences.isNotEmpty ? a.preferences.first : '',
              })
          .toList();

  Future<Map<String, dynamic>> nominate(String requestId, List<String> studentIds) => _send(
        () => _apiService.post('/institute/campus_drive_institute.php', data: {
          'action': 'nominate',
          'request_id': int.tryParse(requestId) ?? requestId,
          'student_ids': studentIds.map((e) => int.tryParse(e) ?? e).toList(),
        }),
        'Students nominated',
      );

  Future<bool> nominateStudents({required String driveId, required List<String> studentIds}) async =>
      (await nominate(driveId, studentIds))['status'] == true;

  Future<Map<String, dynamic>> markAttendance(String requestId, List<String> studentIds, {bool attended = true}) => _send(
        () => _apiService.post('/institute/campus_drive_institute.php', data: {
          'action': 'attendance',
          'request_id': int.tryParse(requestId) ?? requestId,
          'student_ids': studentIds.map((e) => int.tryParse(e) ?? e).toList(),
          'attended': attended ? 1 : 0,
        }),
        'Attendance saved',
      );

  Future<bool> markDriveAttendance({required String driveId, required List<String> studentIds, int attended = 1}) async =>
      (await markAttendance(driveId, studentIds, attended: attended == 1))['status'] == true;

  Future<Map<String, dynamic>> updateDriveApplicationStatus(String requestId, String applicationId, String status) => _send(
        () => _apiService.post('/institute/campus_drive_institute.php', data: {
          'action': 'update_application_status',
          'request_id': int.tryParse(requestId) ?? requestId,
          'application_id': int.tryParse(applicationId) ?? applicationId,
          'status': status.toLowerCase(),
        }),
        'Status updated',
      );

  Future<List<Map<String, dynamic>>> getAlerts() async {
    try {
      final response = await _apiService.get('/institute/get_institute_alerts.php', queryParameters: {'limit': 100});
      return _list(response.data, ['data']);
    } catch (e) {
      debugPrint('Error fetching alerts: $e');
      return [];
    }
  }

  Future<List<InstituteAlert>> getAlertsTyped() async => (await getAlerts()).map(InstituteAlert.fromJson).toList();

  Future<Map<String, dynamic>> markAlertRead(String id) => _send(
        () => _apiService.post('/institute/mark_institute_alerts_read.php', data: {'id': int.tryParse(id) ?? id}),
        'Marked as read',
      );

  Future<Map<String, dynamic>> markAllAlertsRead() =>
      _send(() => _apiService.post('/institute/mark_institute_alerts_read.php', data: {'mark_all': true}), 'All alerts marked as read');

  Future<List<PlacementRecord>> getPlacements({bool distinctPlaced = false}) async {
    try {
      final response = await _apiService.get(
        '/institute/get_placements.php',
        queryParameters: distinctPlaced ? {'distinct_placed': 1} : null,
      );
      return _list(response.data, ['data']).map(PlacementRecord.fromJson).toList();
    } catch (e) {
      debugPrint('Error fetching placements: $e');
      return [];
    }
  }

  Future<Map<String, dynamic>> createPlacement(Map<String, dynamic> payload) =>
      _send(() => _apiService.post('/institute/placement_crud.php', data: payload), 'Placement saved');

  Future<Map<String, dynamic>> updatePlacement(String id, Map<String, dynamic> payload) =>
      _send(() => _apiService.put('/institute/placement_crud.php?id=$id', data: payload), 'Placement updated');

  Future<Map<String, dynamic>> getStudentAnalytics() async {
    try {
      final response = await _apiService.get('/institute/student_analytics.php');
      final m = _map(response.data);
      return m['data'] is Map ? Map<String, dynamic>.from(m['data']) : m;
    } catch (e) {
      debugPrint('Error fetching student analytics: $e');
      return {};
    }
  }

  Future<Map<String, dynamic>> getInstituteProfile() async {
    try {
      final response = await _apiService.get('/institute/profile.php');
      final m = _map(response.data);
      final data = m['data'] is Map ? Map<String, dynamic>.from(m['data']) : m;
      Map<String, dynamic> profile = data;
      if (data['profiles'] is List && (data['profiles'] as List).isNotEmpty) {
        profile = Map<String, dynamic>.from((data['profiles'] as List).first as Map);
      }
      final flat = <String, dynamic>{};
      for (final section in ['personal_info', 'institute_info', 'contact_info', 'status']) {
        if (profile[section] is Map) flat.addAll(Map<String, dynamic>.from(profile[section]));
      }
      for (final e in profile.entries) {
        if (e.value is! Map && e.value is! List) flat.putIfAbsent(e.key, () => e.value);
      }
      return flat;
    } catch (e) {
      debugPrint('Error fetching institute profile: $e');
      return {};
    }
  }

  Future<bool> updateInstituteProfile(Map<String, dynamic> payload) async =>
      (await updateInstituteProfileWithMessage(payload))['status'] == true;

  Future<Map<String, dynamic>> updateInstituteProfileWithMessage(Map<String, dynamic> payload) =>
      _send(() => _apiService.put('/institute/institute_profile_updated.php', data: payload), 'Profile updated');

  Future<List<InstituteDocument>> getDocuments() async {
    try {
      final response = await _apiService.get('/institute/documents.php');
      return _list(response.data, ['data']).map(InstituteDocument.fromJson).toList();
    } catch (e) {
      debugPrint('Error fetching documents: $e');
      return [];
    }
  }

  Future<Map<String, dynamic>> uploadDocument({required String docType, required String filePath, required String fileName}) => _send(
        () async => _apiService.post(
          '/institute/documents.php',
          data: FormData.fromMap({
            'doc_type': docType,
            'file': await MultipartFile.fromFile(filePath, filename: fileName),
          }),
        ),
        'Document uploaded',
      );
}

import 'package:flutter/foundation.dart';
import '../../../shared/services/api_service.dart';
import '../models/campus_drive.dart';

/// Abstract interface for campus drive repository
abstract class CampusDriveRepository {
  /// Lightweight list for home strip: id, title, start_date only
  Future<List<LiveDriveSummary>> getLiveDrivesSummary();
  Future<List<CampusDrive>> getCalendarDrives();
  Future<Map<String, dynamic>> getLiveDrives({
    int? page,
    int? limit,
    String? lastDateFilter,
  });
  Future<CampusDriveDetails> getDriveDetails(int driveId);
  Future<CampusApplication> applyToDrive({
    required int driveId,
    required List<Map<String, dynamic>> preferences,
  });
  Future<List<CampusApplication>> getMyApplications();

  /// Fetch detailed information about a specific application.
  ///
  /// [applicationId] is the primary key of the application row.
  /// Some backend implementations also expect a [driveId] (drive_id) param,
  /// so we pass it when available to avoid "missing drive_id" errors.
  Future<CampusApplication> getApplicationDetails({
    required int applicationId,
    int? driveId,
  });
  Future<CampusApplication> deletePreference({
    required int applicationId,
    required int preferenceNumber,
  });
}

/// Implementation of CampusDriveRepository
class CampusDriveRepositoryImpl implements CampusDriveRepository {
  final ApiService _apiService;

  CampusDriveRepositoryImpl({required ApiService apiService})
      : _apiService = apiService;

  @override
  Future<List<CampusDrive>> getCalendarDrives() async {
    try {
      debugPrint('🔵 [Campus Drive] Fetching calendar drives...');

      final response = await _apiService.get(
        '/campus_drive/candidate/get_live_drives.php',
        queryParameters: {
          'page': 1,
          'limit': 1000,
        },
      );

      final responseData = response.data as Map<String, dynamic>? ?? {};
      if (responseData['status'] == true || responseData['status'] == 'success') {
        final data = responseData['data'] as List<dynamic>? ?? [];
        final drives = data
            .map((json) => CampusDrive.fromJson(json as Map<String, dynamic>))
            .toList();

        debugPrint('✅ [Campus Drive] Fetched ${drives.length} calendar drives');
        return drives;
      } else {
        throw Exception(
          responseData['message']?.toString() ??
              'Failed to fetch calendar drives',
        );
      }
    } catch (e) {
      debugPrint('🔴 [Campus Drive] Error fetching calendar drives: $e');
      rethrow;
    }
  }

  @override
  Future<List<LiveDriveSummary>> getLiveDrivesSummary() async {
    try {
      debugPrint('🔵 [Campus Drive] Fetching live drives summary...');
      final response = await _apiService.get(
        '/campus_drive/candidate/get_live_drives_summary.php',
      );
      final responseData = response.data as Map<String, dynamic>? ?? {};
      if (responseData['status'] == true || responseData['status'] == 'success') {
        final data = responseData['data'] as List<dynamic>? ?? [];
        final list = data
            .map((json) => LiveDriveSummary.fromJson(json as Map<String, dynamic>))
            .toList();
        debugPrint('✅ [Campus Drive] Fetched ${list.length} live drives summary');
        return list;
      } else {
        throw Exception(
          responseData['message']?.toString() ?? 'Failed to fetch live drives summary',
        );
      }
    } catch (e) {
      debugPrint('🔴 [Campus Drive] Error fetching live drives summary: $e');
      rethrow;
    }
  }

  @override
  Future<Map<String, dynamic>> getLiveDrives({
    int? page,
    int? limit,
    String? lastDateFilter,
  }) async {
    try {
      debugPrint('🔵 [Campus Drive] Fetching live drives...');

      // Build query parameters
      final queryParams = <String, dynamic>{};
      if (page != null) queryParams['page'] = page;
      if (limit != null) queryParams['limit'] = limit;
      if (lastDateFilter != null && lastDateFilter.isNotEmpty) {
        queryParams['last_date'] = lastDateFilter;
      }

      final response = await _apiService.get(
        '/campus_drive/candidate/get_live_drives.php',
        queryParameters: queryParams.isNotEmpty ? queryParams : null,
      );

      final responseData = response.data as Map<String, dynamic>? ?? {};
      if (responseData['status'] == true || responseData['status'] == 'success') {
        final data = responseData['data'] as List<dynamic>? ?? [];
        final drives = data
            .map((json) => CampusDrive.fromJson(json as Map<String, dynamic>))
            .toList();

        // Safe int conversion helper
        int _toInt(dynamic value, {int defaultValue = 1}) {
          if (value is int) return value;
          if (value is String) return int.tryParse(value) ?? defaultValue;
          return defaultValue;
        }

        // Extract pagination info
        final pagination = responseData['pagination'] as Map<String, dynamic>?;
        final currentPage = _toInt(pagination?['current_page'], defaultValue: 1);
        final totalPages = _toInt(pagination?['total_pages'], defaultValue: 1);
        final totalCount = _toInt(pagination?['total_count'], defaultValue: drives.length);

        debugPrint('✅ [Campus Drive] Fetched ${drives.length} live drives (Page $currentPage of $totalPages)');
        
        return {
          'drives': drives,
          'current_page': currentPage,
          'total_pages': totalPages,
          'total_count': totalCount,
        };
      } else {
        throw Exception(responseData['message']?.toString() ?? 'Failed to fetch live drives');
      }
    } catch (e) {
      debugPrint('🔴 [Campus Drive] Error fetching live drives: $e');
      rethrow;
    }
  }

  @override
  Future<CampusDriveDetails> getDriveDetails(int driveId) async {
    try {
      debugPrint('🔵 [Campus Drive] Fetching drive details for ID: $driveId');

      final response = await _apiService.get(
        '/campus_drive/candidate/get_drive_details.php',
        queryParameters: {'drive_id': driveId},
      );

      final responseData = response.data as Map<String, dynamic>? ?? {};
      if (responseData['status'] == true || responseData['status'] == 'success') {
        final data = responseData['data'] as Map<String, dynamic>? ?? {};
        final details = CampusDriveDetails.fromJson(data);

        debugPrint('✅ [Campus Drive] Fetched drive details successfully');
        return details;
      } else {
        throw Exception(responseData['message']?.toString() ?? 'Failed to fetch drive details');
      }
    } catch (e) {
      debugPrint('🔴 [Campus Drive] Error fetching drive details: $e');
      rethrow;
    }
  }

  @override
  Future<CampusApplication> applyToDrive({
    required int driveId,
    required List<Map<String, dynamic>> preferences,
  }) async {
    try {
      debugPrint('🔵 [Campus Drive] Applying to drive ID: $driveId');
      debugPrint('🔵 [Campus Drive] Preferences count: ${preferences.length}');
      debugPrint('🔵 [Campus Drive] Preferences data: $preferences');

      // Basic validation - at least 1 preference required
      // Max limit is now validated by backend based on drive's preference_limit
      if (preferences.isEmpty) {
        throw Exception('Please select at least 1 company preference');
      }

      // Check for duplicates
      final companyIds = preferences
          .map((p) => p['company_id'] as int?)
          .where((id) => id != null)
          .toList();
      if (companyIds.length != companyIds.toSet().length) {
        throw Exception('Duplicate company preferences are not allowed');
      }

      debugPrint('🔵 [Campus Drive] Sending API request...');
      
      final response = await _apiService.post(
        '/campus_drive/candidate/apply_to_drive.php',
        data: {
          'drive_id': driveId,
          'preferences': preferences,
        },
      );

      debugPrint('🔵 [Campus Drive] API Response received');
      debugPrint('🔵 [Campus Drive] Response data: ${response.data}');
      
      final responseData = response.data as Map<String, dynamic>? ?? {};
      final message = responseData['message']?.toString() ?? '';
      
      // Check if this is a "no new companies" response - treat as info, not error
      if (message.contains('No new companies selected')) {
        debugPrint('ℹ️ [Campus Drive] No new companies to add - already applied to these');
        throw Exception('You have already applied to the selected companies');
      }
      
      if (responseData['status'] == true || responseData['status'] == 'success') {
        final data = responseData['data'] as Map<String, dynamic>? ?? {};
        debugPrint('🔵 [Campus Drive] Application data from response: $data');
        final application = CampusApplication.fromJson(data);

        debugPrint('✅ [Campus Drive] Application submitted successfully, ID: ${application.id}');
        return application;
      } else {
        debugPrint('🔴 [Campus Drive] API returned error: ${responseData['message']}');
        throw Exception(responseData['message']?.toString() ?? 'Failed to submit application');
      }
    } catch (e) {
      debugPrint('🔴 [Campus Drive] Error applying to drive: $e');
      rethrow;
    }
  }

  @override
  Future<List<CampusApplication>> getMyApplications() async {
    try {
      debugPrint('🔵 [Campus Drive] Fetching my applications...');

      final response = await _apiService.get(
        '/campus_drive/candidate/get_my_applications.php',
      );

      final responseData = response.data as Map<String, dynamic>? ?? {};
      if (responseData['status'] == true || responseData['status'] == 'success') {
        final data = responseData['data'] as List<dynamic>? ?? [];
        final applications = data
            .map((json) => CampusApplication.fromJson(json as Map<String, dynamic>))
            .toList();

        debugPrint('✅ [Campus Drive] Fetched ${applications.length} applications');
        return applications;
      } else {
        throw Exception(responseData['message']?.toString() ?? 'Failed to fetch applications');
      }
    } catch (e) {
      debugPrint('🔴 [Campus Drive] Error fetching applications: $e');
      rethrow;
    }
  }

  @override
  Future<CampusApplication> getApplicationDetails({
    required int applicationId,
    int? driveId,
  }) async {
    try {
      debugPrint(
        '🔵 [Campus Drive] Fetching application details for ID: $applicationId, driveId: ${driveId ?? 'null'}',
      );

      final queryParameters = <String, dynamic>{
        'application_id': applicationId,
      };

      // Some backend implementations require drive_id as well.
      if (driveId != null) {
        queryParameters['drive_id'] = driveId;
      }

      final response = await _apiService.get(
        '/campus_drive/candidate/get_application_details.php',
        queryParameters: queryParameters,
      );

      final responseData = response.data as Map<String, dynamic>? ?? {};
      if (responseData['status'] == true || responseData['status'] == 'success') {
        final data = responseData['data'] as Map<String, dynamic>? ?? {};
        final application = CampusApplication.fromJson(data);

        debugPrint('✅ [Campus Drive] Fetched application details successfully');
        return application;
      } else {
        throw Exception(
          responseData['message']?.toString() ?? 'Failed to fetch application details',
        );
      }
    } catch (e) {
      debugPrint('🔴 [Campus Drive] Error fetching application details: $e');
      rethrow;
    }
  }

  @override
  Future<CampusApplication> deletePreference({
    required int applicationId,
    required int preferenceNumber,
  }) async {
    try {
      debugPrint('🔵 [Campus Drive] Deleting preference $preferenceNumber from application ID: $applicationId');

      final response = await _apiService.post(
        '/campus_drive/candidate/delete_preference.php',
        data: {
          'application_id': applicationId,
          'preference_number': preferenceNumber,
        },
      );

      final responseData = response.data as Map<String, dynamic>? ?? {};
      if (responseData['status'] == true || responseData['status'] == 'success') {
        final data = responseData['data'] as Map<String, dynamic>? ?? {};
        final application = CampusApplication.fromJson(data);

        debugPrint('✅ [Campus Drive] Preference deleted successfully');
        return application;
      } else {
        throw Exception(responseData['message']?.toString() ?? 'Failed to delete preference');
      }
    } catch (e) {
      debugPrint('🔴 [Campus Drive] Error deleting preference: $e');
      rethrow;
    }
  }
}

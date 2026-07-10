import 'package:bloc/bloc.dart';
import 'package:flutter/foundation.dart';
import '../../../core/utils/network_error_helper.dart';
import '../repository/campus_drive_repository.dart';
import '../models/campus_drive.dart';
import 'campus_drive_event.dart';
import 'campus_drive_state.dart';

/// Campus Drive BLoC
/// Handles all campus drive-related business logic
class CampusDriveBloc extends Bloc<CampusDriveEvent, CampusDriveState> {
  final CampusDriveRepository _repository;

  CampusDriveBloc({required CampusDriveRepository repository})
      : _repository = repository,
        super(const CampusDriveState()) {
    // Register event handlers
    on<LoadLiveDrivesEvent>(_onLoadLiveDrives);
    on<LoadLiveDrivesSummaryEvent>(_onLoadLiveDrivesSummary);
    on<LoadCalendarDrivesEvent>(_onLoadCalendarDrives);
    on<LoadDriveDetailsEvent>(_onLoadDriveDetails);
    on<ApplyToDriveEvent>(_onApplyToDrive);
    on<RefreshLiveDrivesEvent>(_onRefreshLiveDrives);
  on<LoadMyApplicationsEvent>(_onLoadMyApplications);
  on<LoadApplicationDetailsEvent>(_onLoadApplicationDetails);
  on<ClearCampusDriveErrorEvent>(_onClearError);
  on<DeletePreferenceEvent>(_onDeletePreference);
  on<LoadDrivesPageEvent>(_onLoadDrivesPage);
  on<ApplyLastDateFilterEvent>(_onApplyLastDateFilter);
  on<ToggleDriveSortOrderEvent>(_onToggleDriveSortOrder);
  }

  List<CampusDrive> _sortDrives(List<CampusDrive> drives, bool ascending) {
    final sorted = List<CampusDrive>.from(drives);
    sorted.sort((a, b) {
      final dateA = DateTime.tryParse(a.startDate) ?? DateTime(0);
      final dateB = DateTime.tryParse(b.startDate) ?? DateTime(0);
      return ascending
          ? dateA.compareTo(dateB)
          : dateB.compareTo(dateA);
    });
    return sorted;
  }

  Map<int, List<CampusDrive>> _resortCache(
    Map<int, List<CampusDrive>> cache,
    bool ascending,
  ) {
    return cache.map(
      (page, drives) => MapEntry(page, _sortDrives(drives, ascending)),
    );
  }

  void _onToggleDriveSortOrder(
    ToggleDriveSortOrderEvent event,
    Emitter<CampusDriveState> emit,
  ) {
    final ascending = !state.sortAscending;
    emit(
      state.copyWith(
        sortAscending: ascending,
        liveDrives: _sortDrives(state.liveDrives, ascending),
        cachedPages: _resortCache(state.cachedPages, ascending),
      ),
    );
  }

  /// Handle load live drives
  Future<void> _onLoadLiveDrives(
    LoadLiveDrivesEvent event,
    Emitter<CampusDriveState> emit,
  ) async {
    try {
      emit(state.copyWith(
        status: CampusDriveStatus.loading,
        isLiveDrivesLoading: true,
        errorMessage: null,
      ));
      
      final result = await _repository.getLiveDrives(page: 1, limit: 5);
      final drives = result['drives'] as List;
      final drivesList = _sortDrives(
        List<CampusDrive>.from(drives),
        state.sortAscending,
      );
      
      // Safe int conversion
      int _toInt(dynamic value) {
        if (value is int) return value;
        if (value is String) return int.tryParse(value) ?? 0;
        return 0;
      }
      
      // Initialize cache with page 1
      final initialCache = <int, List<CampusDrive>>{1: drivesList};
      
      emit(state.copyWith(
        status: CampusDriveStatus.success,
        liveDrives: drivesList,
        isLiveDrivesLoading: false,
        currentPage: _toInt(result['current_page']),
        totalPages: _toInt(result['total_pages']),
        totalCount: _toInt(result['total_count']),
        cachedPages: initialCache,
      ));
    } catch (e) {
      debugPrint('🔴 [Campus Drive] Error loading live drives: $e');
      final errorMessage = NetworkErrorHelper.extractErrorMessage(e);
      emit(state.copyWith(
        status: CampusDriveStatus.failure,
        errorMessage: errorMessage,
        isLiveDrivesLoading: false,
      ));
    }
  }

  /// Handle load drives page with caching
  Future<void> _onLoadDrivesPage(
    LoadDrivesPageEvent event,
    Emitter<CampusDriveState> emit,
  ) async {
    try {
      // Store previous page BEFORE changing
      final prevPage = state.currentPage;
      
      // Check if page is already cached
      if (state.cachedPages.containsKey(event.page)) {
        debugPrint('✅ [Campus Drive] Page ${event.page} loaded from cache');
        final cachedDrives = state.cachedPages[event.page]!;
        emit(state.copyWith(
          liveDrives: cachedDrives,
          previousPage: prevPage,
          currentPage: event.page,
          loadingPage: null, // Clear loading page
        ));
        return;
      }
      
      // Fetch from API if not cached - set loading page first
      debugPrint('🔵 [Campus Drive] Fetching page ${event.page} from API');
      emit(state.copyWith(
        isLiveDrivesLoading: true,
        loadingPage: event.page, // Set which page is loading
      ));
      
      final result = await _repository.getLiveDrives(
        page: event.page,
        limit: 5,
        lastDateFilter: event.lastDateFilter ?? state.lastDateFilter,
      );
      final drives = result['drives'] as List;
      final drivesList = _sortDrives(
        List<CampusDrive>.from(drives),
        state.sortAscending,
      );
      
      // Safe int conversion
      int _toInt(dynamic value) {
        if (value is int) return value;
        if (value is String) return int.tryParse(value) ?? 0;
        return 0;
      }
      
      // Update cache with new page
      final updatedCache = Map<int, List<CampusDrive>>.from(state.cachedPages);
      updatedCache[event.page] = drivesList;
      
      emit(state.copyWith(
        liveDrives: drivesList,
        isLiveDrivesLoading: false,
        previousPage: prevPage,
        currentPage: _toInt(result['current_page']),
        totalPages: _toInt(result['total_pages']),
        totalCount: _toInt(result['total_count']),
        cachedPages: updatedCache,
        loadingPage: null, // Clear loading page
      ));
    } catch (e) {
      debugPrint('🔴 [Campus Drive] Error loading page: $e');
      emit(state.copyWith(
        isLiveDrivesLoading: false,
        loadingPage: null, // Clear loading page on error
      ));
    }
  }

  /// Handle apply last date filter
  Future<void> _onApplyLastDateFilter(
    ApplyLastDateFilterEvent event,
    Emitter<CampusDriveState> emit,
  ) async {
    try {
      emit(state.copyWith(
        isLiveDrivesLoading: true,
        lastDateFilter: event.lastDate,
      ));
      
      final result = await _repository.getLiveDrives(
        page: 1,
        limit: 5,
        lastDateFilter: event.lastDate,
      );
      final drives = result['drives'] as List;
      final drivesList = _sortDrives(
        drives.cast<CampusDrive>(),
        state.sortAscending,
      );
      
      // Safe int conversion
      int _toInt(dynamic value) {
        if (value is int) return value;
        if (value is String) return int.tryParse(value) ?? 0;
        return 0;
      }
      
      // Clear cache and start fresh with filtered results
      final newCache = <int, List<CampusDrive>>{1: drivesList};
      
      emit(state.copyWith(
        liveDrives: drivesList,
        isLiveDrivesLoading: false,
        currentPage: _toInt(result['current_page']),
        totalPages: _toInt(result['total_pages']),
        totalCount: _toInt(result['total_count']),
        cachedPages: newCache,
      ));
    } catch (e) {
      debugPrint('🔴 [Campus Drive] Error applying filter: $e');
      emit(state.copyWith(isLiveDrivesLoading: false));
    }
  }

  /// Handle load live drives summary (for home strip: id, title, date only)
  Future<void> _onLoadLiveDrivesSummary(
    LoadLiveDrivesSummaryEvent event,
    Emitter<CampusDriveState> emit,
  ) async {
    try {
      emit(state.copyWith(
        isLiveDrivesSummaryLoading: true,
        errorMessage: null,
      ));
      final list = await _repository.getLiveDrivesSummary();
      emit(state.copyWith(
        liveDrivesSummary: list,
        isLiveDrivesSummaryLoading: false,
      ));
    } catch (e) {
      debugPrint('🔴 [Campus Drive] Error loading live drives summary: $e');
      emit(state.copyWith(
        isLiveDrivesSummaryLoading: false,
      ));
    }
  }

  /// Handle load campus drives for calendar view
  Future<void> _onLoadCalendarDrives(
    LoadCalendarDrivesEvent event,
    Emitter<CampusDriveState> emit,
  ) async {
    try {
      emit(
        state.copyWith(
          isCalendarDrivesLoading: true,
          errorMessage: null,
        ),
      );

      final drives = await _repository.getCalendarDrives();
      emit(
        state.copyWith(
          calendarDrives: drives,
          isCalendarDrivesLoading: false,
        ),
      );
    } catch (e) {
      debugPrint('🔴 [Campus Drive] Error loading calendar drives: $e');
      final errorMessage = NetworkErrorHelper.extractErrorMessage(e);
      emit(
        state.copyWith(
          status: CampusDriveStatus.failure,
          errorMessage: errorMessage,
          isCalendarDrivesLoading: false,
        ),
      );
    }
  }

  /// Handle refresh live drives
  Future<void> _onRefreshLiveDrives(
    RefreshLiveDrivesEvent event,
    Emitter<CampusDriveState> emit,
  ) async {
    try {
      final result = await _repository.getLiveDrives(
        page: state.currentPage,
        limit: 5,
        lastDateFilter: state.lastDateFilter,
      );
      final drives = result['drives'] as List;
      final drivesList = _sortDrives(
        drives.cast<CampusDrive>(),
        state.sortAscending,
      );

      // Safe int conversion
      int _toInt(dynamic value) {
        if (value is int) return value;
        if (value is String) return int.tryParse(value) ?? 0;
        return 0;
      }

      // Update cache for current page
      final updatedCache = Map<int, List<CampusDrive>>.from(state.cachedPages);
      updatedCache[state.currentPage] = drivesList;

      emit(state.copyWith(
        status: CampusDriveStatus.success,
        liveDrives: drivesList,
        currentPage: _toInt(result['current_page']),
        totalPages: _toInt(result['total_pages']),
        totalCount: _toInt(result['total_count']),
        cachedPages: updatedCache,
      ));
    } catch (e) {
      debugPrint('🔴 [Campus Drive] Error refreshing live drives: $e');
      final errorMessage = NetworkErrorHelper.extractErrorMessage(e);
      emit(state.copyWith(
        status: CampusDriveStatus.failure,
        errorMessage: errorMessage,
      ));
    }
  }

  /// Handle load my applications
  Future<void> _onLoadMyApplications(
    LoadMyApplicationsEvent event,
    Emitter<CampusDriveState> emit,
  ) async {
    try {
      emit(state.copyWith(
        status: CampusDriveStatus.loading,
        isMyApplicationsLoading: true,
        errorMessage: null,
      ));
      
      final applications = await _repository.getMyApplications();
      
      emit(state.copyWith(
        status: CampusDriveStatus.success,
        myApplications: applications,
        isMyApplicationsLoading: false,
      ));
    } catch (e) {
      debugPrint('🔴 [Campus Drive] Error loading my applications: $e');
      final errorMessage = NetworkErrorHelper.extractErrorMessage(e);
      emit(state.copyWith(
        status: CampusDriveStatus.failure,
        errorMessage: errorMessage,
        isMyApplicationsLoading: false,
      ));
    }
  }

  /// Handle load application details
  Future<void> _onLoadApplicationDetails(
    LoadApplicationDetailsEvent event,
    Emitter<CampusDriveState> emit,
  ) async {
    try {
      emit(state.copyWith(
        status: CampusDriveStatus.loading,
        isDetailsLoading: true,
        errorMessage: null,
      ));

      final application = await _repository.getApplicationDetails(
        applicationId: event.applicationId,
        driveId: event.driveId,
      );

      emit(state.copyWith(
        status: CampusDriveStatus.success,
        selectedApplicationDetails: application,
        isDetailsLoading: false,
      ));
    } catch (e) {
      debugPrint('🔴 [Campus Drive] Error loading application details: $e');
      final errorMessage = NetworkErrorHelper.extractErrorMessage(e);
      emit(state.copyWith(
        status: CampusDriveStatus.failure,
        errorMessage: errorMessage,
        isDetailsLoading: false,
      ));
    }
  }

  /// Handle load drive details
  Future<void> _onLoadDriveDetails(
    LoadDriveDetailsEvent event,
    Emitter<CampusDriveState> emit,
  ) async {
    try {
      emit(state.copyWith(
        status: CampusDriveStatus.loading,
        isDetailsLoading: true,
        errorMessage: null,
      ));
      
      final details = await _repository.getDriveDetails(event.driveId);
      
      emit(state.copyWith(
        status: CampusDriveStatus.success,
        selectedDriveDetails: details,
        isDetailsLoading: false,
      ));
    } catch (e) {
      debugPrint('🔴 [Campus Drive] Error loading drive details: $e');
      final errorMessage = NetworkErrorHelper.extractErrorMessage(e);
      emit(state.copyWith(
        status: CampusDriveStatus.failure,
        errorMessage: errorMessage,
        isDetailsLoading: false,
      ));
    }
  }

  /// Handle apply to drive
  Future<void> _onApplyToDrive(
    ApplyToDriveEvent event,
    Emitter<CampusDriveState> emit,
  ) async {
    try {
      emit(state.copyWith(
        status: CampusDriveStatus.loading,
        isDetailsLoading: true,
        errorMessage: null,
      ));
      
      await _repository.applyToDrive(
        driveId: event.driveId,
        preferences: event.preferences,
      );
      
      // After successful application, reload the drive details to show updated status
      final details = await _repository.getDriveDetails(event.driveId);
      
      // Also reload my applications list to reflect the new application
      // We don't await this to keep UI responsive, or we can emit it later
      add(const LoadMyApplicationsEvent());
      add(const LoadLiveDrivesEvent(forceRefresh: true));

      emit(state.copyWith(
        status: CampusDriveStatus.success,
        selectedDriveDetails: details,
        isDetailsLoading: false,
        applicationSubmitted: true, // Flag for successful application
      ));
    } catch (e) {
      debugPrint('🔴 [Campus Drive] Error applying to drive: $e');
      final errorMessage = NetworkErrorHelper.extractErrorMessage(e);
      emit(state.copyWith(
        status: CampusDriveStatus.failure,
        errorMessage: errorMessage,
        isDetailsLoading: false,
        applicationSubmitted: false,
      ));
    }
  }

  /// Handle clear error
  Future<void> _onClearError(
    ClearCampusDriveErrorEvent event,
    Emitter<CampusDriveState> emit,
  ) async {
    emit(state.copyWith(
      errorMessage: null,
      status: CampusDriveStatus.initial,
    ));
  }

  /// Handle delete preference
  Future<void> _onDeletePreference(
    DeletePreferenceEvent event,
    Emitter<CampusDriveState> emit,
  ) async {
    try {
      emit(state.copyWith(
        status: CampusDriveStatus.loading,
        isDetailsLoading: true,
        errorMessage: null,
      ));
      
      final updatedApplication = await _repository.deletePreference(
        applicationId: event.applicationId,
        preferenceNumber: event.preferenceNumber,
      );
      
      // Update the application in the list
      final updatedApplications = state.myApplications.map((app) {
        if (app.id == updatedApplication.id) {
          return updatedApplication;
        }
        return app;
      }).toList();
      
      // Also update the selected application details if it matches
      CampusApplication? updatedSelectedApplication;
      if (state.selectedApplicationDetails?.id == updatedApplication.id) {
        updatedSelectedApplication = updatedApplication;
      }

      emit(state.copyWith(
        status: CampusDriveStatus.success,
        myApplications: updatedApplications,
        selectedApplicationDetails: updatedSelectedApplication,
        isDetailsLoading: false,
      ));
    } catch (e) {
      debugPrint('🔴 [Campus Drive] Error deleting preference: $e');
      final errorMessage = NetworkErrorHelper.extractErrorMessage(e);
      emit(state.copyWith(
        status: CampusDriveStatus.failure,
        errorMessage: errorMessage,
        isDetailsLoading: false,
      ));
    }
  }
}

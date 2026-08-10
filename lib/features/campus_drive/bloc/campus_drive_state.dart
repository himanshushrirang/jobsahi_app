import 'package:equatable/equatable.dart';
import '../models/campus_drive.dart';

enum CampusDriveStatus { initial, loading, success, failure }

/// Unified Campus Drive State
class CampusDriveState extends Equatable {
  final CampusDriveStatus status;
  final List<CampusDrive> liveDrives;
  final List<CampusApplication> myApplications;
  final CampusDriveDetails? selectedDriveDetails;
  final CampusApplication? selectedApplicationDetails;
  final String? errorMessage;
  
  // Specific loading states to prevent full UI blocking
  final bool isLiveDrivesLoading;
  final bool isMyApplicationsLoading;
  final bool isDetailsLoading;

  /// Home strip: lightweight list (id, title, start_date only)
  final List<LiveDriveSummary> liveDrivesSummary;
  final bool isLiveDrivesSummaryLoading;

  /// Calendar view data
  final List<CampusDrive> calendarDrives;
  final bool isCalendarDrivesLoading;
  
  /// Flag to indicate application was just submitted successfully
  final bool applicationSubmitted;

  /// Pagination fields
  final int currentPage;
  final int totalPages;
  final int totalCount;
  final String? lastDateFilter;
  final int previousPage; // Track previous page for animation direction
  final int? loadingPage; // Track which page is being loaded (for loader indicator)
  
  /// Cache for all loaded pages - key: page number, value: list of drives
  final Map<int, List<CampusDrive>> cachedPages;

  /// Sort live drives by start date (true = ascending, false = descending).
  final bool sortAscending;

  const CampusDriveState({
    this.status = CampusDriveStatus.initial,
    this.liveDrives = const [],
    this.myApplications = const [],
    this.selectedDriveDetails,
    this.selectedApplicationDetails,
    this.errorMessage,
    this.isLiveDrivesLoading = false,
    this.isMyApplicationsLoading = false,
    this.isDetailsLoading = false,
    this.liveDrivesSummary = const [],
    this.isLiveDrivesSummaryLoading = false,
    this.calendarDrives = const [],
    this.isCalendarDrivesLoading = false,
    this.applicationSubmitted = false,
    this.currentPage = 1,
    this.totalPages = 1,
    this.totalCount = 0,
    this.lastDateFilter,
    this.previousPage = 1,
    this.loadingPage,
    this.cachedPages = const {},
    this.sortAscending = false,
  });

  CampusDriveState copyWith({
    CampusDriveStatus? status,
    List<CampusDrive>? liveDrives,
    List<CampusApplication>? myApplications,
    CampusDriveDetails? selectedDriveDetails,
    CampusApplication? selectedApplicationDetails,
    String? errorMessage,
    bool? isLiveDrivesLoading,
    bool? isMyApplicationsLoading,
    bool? isDetailsLoading,
    List<LiveDriveSummary>? liveDrivesSummary,
    bool? isLiveDrivesSummaryLoading,
    List<CampusDrive>? calendarDrives,
    bool? isCalendarDrivesLoading,
    bool? applicationSubmitted,
    int? currentPage,
    int? totalPages,
    int? totalCount,
    String? lastDateFilter,
    int? previousPage,
    int? loadingPage,
    Map<int, List<CampusDrive>>? cachedPages,
    bool? sortAscending,
  }) {
    return CampusDriveState(
      status: status ?? this.status,
      liveDrives: liveDrives ?? this.liveDrives,
      myApplications: myApplications ?? this.myApplications,
      selectedDriveDetails: selectedDriveDetails ?? this.selectedDriveDetails,
      selectedApplicationDetails: selectedApplicationDetails ?? this.selectedApplicationDetails,
      errorMessage: errorMessage ?? this.errorMessage,
      isLiveDrivesLoading: isLiveDrivesLoading ?? this.isLiveDrivesLoading,
      isMyApplicationsLoading: isMyApplicationsLoading ?? this.isMyApplicationsLoading,
      isDetailsLoading: isDetailsLoading ?? this.isDetailsLoading,
      liveDrivesSummary: liveDrivesSummary ?? this.liveDrivesSummary,
      isLiveDrivesSummaryLoading: isLiveDrivesSummaryLoading ?? this.isLiveDrivesSummaryLoading,
      calendarDrives: calendarDrives ?? this.calendarDrives,
      isCalendarDrivesLoading: isCalendarDrivesLoading ?? this.isCalendarDrivesLoading,
      applicationSubmitted: applicationSubmitted ?? false,
      currentPage: currentPage ?? this.currentPage,
      totalPages: totalPages ?? this.totalPages,
      totalCount: totalCount ?? this.totalCount,
      lastDateFilter: lastDateFilter ?? this.lastDateFilter,
      previousPage: previousPage ?? this.previousPage,
      loadingPage: loadingPage,
      cachedPages: cachedPages ?? this.cachedPages,
      sortAscending: sortAscending ?? this.sortAscending,
    );
  }

  @override
  List<Object?> get props => [
        status,
        liveDrives,
        myApplications,
        selectedDriveDetails,
        selectedApplicationDetails,
        errorMessage,
        isLiveDrivesLoading,
        isMyApplicationsLoading,
        isDetailsLoading,
        liveDrivesSummary,
        isLiveDrivesSummaryLoading,
        calendarDrives,
        isCalendarDrivesLoading,
        applicationSubmitted,
        currentPage,
        totalPages,
        totalCount,
        lastDateFilter,
        previousPage,
        loadingPage,
        cachedPages,
        sortAscending,
      ];
}

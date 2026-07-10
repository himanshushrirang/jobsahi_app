import 'package:equatable/equatable.dart';

/// Base class for all campus drive events
abstract class CampusDriveEvent extends Equatable {
  const CampusDriveEvent();

  @override
  List<Object?> get props => [];
}

/// Load live campus drives (full list for Campus Drive tab)
class LoadLiveDrivesEvent extends CampusDriveEvent {
  final bool forceRefresh;

  const LoadLiveDrivesEvent({this.forceRefresh = false});

  @override
  List<Object?> get props => [forceRefresh];
}

/// Load live drives summary (id, title, date only) for home strip
class LoadLiveDrivesSummaryEvent extends CampusDriveEvent {
  const LoadLiveDrivesSummaryEvent();
}

/// Load campus drives for calendar view
class LoadCalendarDrivesEvent extends CampusDriveEvent {
  const LoadCalendarDrivesEvent();
}

/// Load campus drive details
class LoadDriveDetailsEvent extends CampusDriveEvent {
  final int driveId;

  const LoadDriveDetailsEvent(this.driveId);

  @override
  List<Object?> get props => [driveId];
}

/// Apply to campus drive
class ApplyToDriveEvent extends CampusDriveEvent {
  final int driveId;
  final List<Map<String, dynamic>> preferences;

  const ApplyToDriveEvent({
    required this.driveId,
    required this.preferences,
  });

  @override
  List<Object?> get props => [driveId, preferences];
}

/// Load my applications
class LoadMyApplicationsEvent extends CampusDriveEvent {
  const LoadMyApplicationsEvent();
}

/// Load application details
class LoadApplicationDetailsEvent extends CampusDriveEvent {
  final int applicationId;

  /// Optional drive ID to satisfy backend that expects drive_id
  /// for fetching application details.
  final int? driveId;

  const LoadApplicationDetailsEvent({
    required this.applicationId,
    this.driveId,
  });

  @override
  List<Object?> get props => [applicationId, driveId];
}

/// Refresh live drives
class RefreshLiveDrivesEvent extends CampusDriveEvent {
  const RefreshLiveDrivesEvent();
}

/// Clear error state
class ClearCampusDriveErrorEvent extends CampusDriveEvent {
  const ClearCampusDriveErrorEvent();
}

/// Delete preference from application
class DeletePreferenceEvent extends CampusDriveEvent {
  final int applicationId;
  final int preferenceNumber;

  const DeletePreferenceEvent({
    required this.applicationId,
    required this.preferenceNumber,
  });

  @override
  List<Object?> get props => [applicationId, preferenceNumber];
}

/// Load drives page
class LoadDrivesPageEvent extends CampusDriveEvent {
  final int page;
  final String? lastDateFilter;

  const LoadDrivesPageEvent({
    required this.page,
    this.lastDateFilter,
  });

  @override
  List<Object?> get props => [page, lastDateFilter];
}

/// Apply last date filter
class ApplyLastDateFilterEvent extends CampusDriveEvent {
  final String? lastDate;

  const ApplyLastDateFilterEvent({this.lastDate});

  @override
  List<Object?> get props => [lastDate];
}

/// Toggle ascending / descending sort by drive start date.
class ToggleDriveSortOrderEvent extends CampusDriveEvent {
  const ToggleDriveSortOrderEvent();
}

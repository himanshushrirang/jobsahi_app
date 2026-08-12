import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../core/utils/app_constants.dart';
import '../../../shared/widgets/common/no_internet_widget.dart';
import '../bloc/campus_drive_bloc.dart';
import '../bloc/campus_drive_event.dart';
import '../bloc/campus_drive_state.dart';
import '../models/campus_application.dart';

class ApplicationDetailsScreen extends StatefulWidget {
  final String applicationId;

  /// Optional drive ID passed from the list/details screen so that
  /// the backend can receive the required `drive_id` parameter.
  final int? driveId;

  const ApplicationDetailsScreen({
    super.key,
    required this.applicationId,
    this.driveId,
  });

  @override
  State<ApplicationDetailsScreen> createState() =>
      _ApplicationDetailsScreenState();
}

class _ApplicationDetailsScreenState extends State<ApplicationDetailsScreen> {
  @override
  void initState() {
    super.initState();
    _loadDetails();
  }

  void _loadDetails() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        final id = int.tryParse(widget.applicationId);
        if (id != null) {
          context.read<CampusDriveBloc>().add(
                LoadApplicationDetailsEvent(
                  applicationId: id,
                  driveId: widget.driveId,
                ),
              );
        }
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppConstants.backgroundColor,
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => Navigator.of(context).pop(),
        ),
        title: const Text(
          'Application Details',
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.w600,
          ),
        ),
        backgroundColor: Colors.white,
        foregroundColor: AppConstants.textPrimaryColor,
        elevation: 0,
        centerTitle: true,
      ),
      body: BlocConsumer<CampusDriveBloc, CampusDriveState>(
        listener: (context, state) {
          // Handle errors if needed
        },
        builder: (context, state) {
          if (state.isDetailsLoading &&
              state.selectedApplicationDetails == null) {
            return const Center(
              child: CircularProgressIndicator(
                valueColor: AlwaysStoppedAnimation<Color>(
                  AppConstants.secondaryColor,
                ),
              ),
            );
          }

          if (state.status == CampusDriveStatus.failure &&
              state.selectedApplicationDetails == null) {
            // Show a smart error widget:
            // - If it's really a network issue, show the "No internet" UI
            // - Otherwise, show a generic error with the actual message
            return NoInternetErrorWidget(
              errorMessage: state.errorMessage,
              onRetry: _loadDetails,
            );
          }

          // Prefer the most complete application data we have:
          // 1. Detailed response from API (selectedApplicationDetails)
          // 2. Fallback to the application from myApplications list
          CampusApplication? application = state.selectedApplicationDetails;
          final appId = int.tryParse(widget.applicationId);
          if (appId != null) {
            // Find matching application from the list
            final fromList = state.myApplications.where((a) => a.id == appId);
            if (fromList.isNotEmpty) {
              final listApplication = fromList.first;
              // If detailed data is missing or has no preferences, prefer list data
              if (application == null ||
                  application.preferences.isEmpty &&
                      listApplication.preferences.isNotEmpty) {
                application = listApplication;
              }
            }
          }

          if (application != null) {
            return _buildContent(application);
          }

          return const SizedBox.shrink();
        },
      ),
    );
  }

  Widget _buildContent(CampusApplication application) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(AppConstants.defaultPadding),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header Card
          Container(
            padding: const EdgeInsets.all(AppConstants.defaultPadding),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(AppConstants.borderRadius),
              border: Border.all(color: Colors.grey.shade200),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    const SizedBox(width: 4),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Application #${application.id}',
                            style: const TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                              color: AppConstants.textPrimaryColor,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            'Applied on ${application.appliedAt}',
                            style: const TextStyle(
                              fontSize: 14,
                              color: AppConstants.textSecondaryColor,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 8),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        _buildStatusBadge(
                          application.preferences.any((p) => p.status == 'selected') 
                              ? 'selected' 
                              : application.status
                        ),
                        if (application.preferences.any((p) => p.status == 'selected' && p.joinedStatus != null && p.joinedStatus!.isNotEmpty)) ...[
                          const SizedBox(height: 8),
                          _buildJoinedStatusBadge(
                            application.preferences.firstWhere((p) => p.status == 'selected' && p.joinedStatus != null && p.joinedStatus!.isNotEmpty).joinedStatus!
                          ),
                        ],
                        if (application.preferences.any((p) => p.status == 'selected' && p.joiningDate != null && p.joiningDate!.isNotEmpty)) ...[
                          const SizedBox(height: 8),
                          _buildSimpleBadge(
                            application.preferences.firstWhere((p) => p.status == 'selected' && p.joiningDate != null && p.joiningDate!.isNotEmpty).joiningDate!,
                            Icons.calendar_month,
                          ),
                        ],
                      ],
                    ),
                  ],
                ),
                const SizedBox(height: 24),

                if (application.driveTitle != null) ...[
                  _buildInfoRowWithGreenIcon(
                    Icons.event,
                    'Drive',
                    application.driveTitle!,
                  ),
                  const SizedBox(height: 16),
                ],

                if (application.venue != null) ...[
                  _buildInfoRowWithGreenIcon(
                    Icons.location_on,
                    'Venue',
                    '${application.venue}, ${application.city}',
                  ),
                  const SizedBox(height: 16),
                ],

                if (application.assignedDay != null) ...[
                  _buildInfoRowWithGreenIcon(
                    Icons.calendar_today,
                    'Assigned Day',
                    '${application.assignedDay} (${application.assignedDate})',
                  ),
                ],
              ],
            ),
          ),
          const SizedBox(height: 24),

          // Preferences Section
          const Text(
            'Your Preferences',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: AppConstants.textPrimaryColor,
            ),
          ),
          const SizedBox(height: 16),

          if (application.preferences.isEmpty)
            const Center(
              child: Padding(
                padding: EdgeInsets.all(16.0),
                child: Text('No preferences selected'),
              ),
            )
          else
            ListView.separated(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: application.preferences.length,
              separatorBuilder: (context, index) => const SizedBox(height: 12),
              itemBuilder: (context, index) {
                final pref = application.preferences[index];
                return _PreferenceCard(preference: pref);
              },
            ),
        ],
      ),
    );
  }

  Widget _buildStatusBadge(String status) {
    Color color;
    Color bgColor;

    String displayStatus = status;

    switch (status.toLowerCase()) {
      case 'accepted':
      case 'selected':
        final isSelected = status.toLowerCase() == 'selected';
        color = isSelected ? Colors.white : AppConstants.successColor;
        bgColor = isSelected ? AppConstants.successColor : AppConstants.successColor.withOpacity(0.1);
        displayStatus = isSelected ? "Selected" : "Registered";
        break;
      case 'pending':
        color = AppConstants.successColor;
        bgColor = AppConstants.successColor.withOpacity(0.1);
        displayStatus = "Registered";
        break;

      case 'rejected':
        color = AppConstants.errorColor;
        bgColor = AppConstants.errorColor.withOpacity(0.1);
        displayStatus = "Rejected";
        break;
      case 'shortlisted':
        color = Colors.blue.shade700;
        bgColor = Colors.blue.withOpacity(0.12);
        displayStatus = "Shortlisted";
        break;
      case 'interviewed':
        color = Colors.purple.shade700;
        bgColor = Colors.purple.withOpacity(0.12);
        displayStatus = "Interview Scheduled";
        break;

      default:
        color = Colors.orange;
        bgColor = Colors.orange.withOpacity(0.1);
        break;
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        displayStatus.toUpperCase(),
        style: TextStyle(
          fontSize: 12,
          fontWeight: FontWeight.bold,
          color: color,
        ),
      ),
    );
  }

  Widget _buildJoinedStatusBadge(String status) {
    final bool isJoined = status.toLowerCase() == 'joined';
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: isJoined ? Colors.green : Colors.red,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        isJoined ? "JOINED" : "NOT JOINED",
        style: const TextStyle(
          fontSize: 10,
          fontWeight: FontWeight.bold,
          color: Colors.white,
        ),
      ),
    );
  }

  Widget _buildSimpleBadge(String text, IconData icon) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: AppConstants.primaryColor.withOpacity(0.1),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppConstants.primaryColor.withOpacity(0.2)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 14, color: AppConstants.primaryColor),
          const SizedBox(width: 4),
          Text(
            text,
            style: const TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.bold,
              color: AppConstants.primaryColor,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildInfoRowWithGreenIcon(IconData icon, String label, String value) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: AppConstants.successColor.withOpacity(0.1),
            borderRadius: BorderRadius.circular(6),
          ),
          child: Icon(icon, size: 18, color: AppConstants.successColor),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                style: const TextStyle(
                  fontSize: 12,
                  color: AppConstants.textSecondaryColor,
                  fontWeight: FontWeight.w500,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                value,
                style: const TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w600,
                  color: AppConstants.textPrimaryColor,
                  height: 1.3,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _PreferenceCard extends StatelessWidget {
  final CampusPreference preference;

  const _PreferenceCard({required this.preference});

  @override
  Widget build(BuildContext context) {
    final bool isSelected = preference.status == 'selected';

    return Container(
      decoration: BoxDecoration(
        color: isSelected ? Colors.green.shade50.withOpacity(0.5) : Colors.white,
        borderRadius: BorderRadius.circular(AppConstants.borderRadius),
        border: Border.all(
          color: isSelected ? AppConstants.successColor : Colors.grey.shade200,
          width: isSelected ? 1.5 : 1,
        ),
        boxShadow: isSelected
            ? [
                BoxShadow(
                  color: AppConstants.successColor.withOpacity(0.1),
                  blurRadius: 10,
                  offset: const Offset(0, 4),
                )
              ]
            : null,
      ),
      padding: const EdgeInsets.all(AppConstants.defaultPadding),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Preference Number Badge
              Container(
                width: 32,
                height: 32,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: isSelected ? AppConstants.successColor : AppConstants.primaryColor,
                  shape: BoxShape.circle,
                ),
                child: Text(
                  '${preference.preferenceNumber}',
                  style: const TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                    fontSize: 16,
                  ),
                ),
              ),
              const SizedBox(width: 16),

              // Company Name
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      preference.companyName ?? 'Unknown Company',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                        color: isSelected ? AppConstants.successColor : AppConstants.textPrimaryColor,
                      ),
                    ),
                    if (preference.jobRoles.isNotEmpty) ...[
                      const SizedBox(height: 8),
                      Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        children: preference.jobRoles.map((role) {
                          return Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 12,
                              vertical: 4,
                            ),
                            decoration: BoxDecoration(
                              color: AppConstants.successColor.withOpacity(0.1),
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: Text(
                              role,
                              style: const TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.w600,
                                color: AppConstants.successColor,
                              ),
                            ),
                          );
                        }).toList(),
                      ),
                    ],
                  ],
                ),
              ),
              if (isSelected)
                const Icon(
                  Icons.verified,
                  color: AppConstants.successColor,
                  size: 24,
                ),
            ],
          ),

          if (preference.criteria.isNotEmpty) ...[
            const SizedBox(height: 16),
            const Divider(),
            const SizedBox(height: 12),
            ...preference.criteria.entries.map((entry) {
              final key = entry.key;
              final value = entry.value;

              if (key.startsWith('manual_') ||
                  key.startsWith('_') ||
                  key.toLowerCase() == 'year' ||
                  key.toLowerCase() == 'years' ||
                  key.toLowerCase() == 'branches') {
                return const SizedBox.shrink();
              }

              String displayKey = key.toLowerCase() == 'min_cgpa'
                  ? 'Description'
                  : key
                      .replaceAll('_', ' ')
                      .split(' ')
                      .map((word) => word.isNotEmpty
                          ? word[0].toUpperCase() + word.substring(1)
                          : '')
                      .join(' ');

              String displayValue = value is List ? (value).join(', ') : value.toString();

              if (displayValue.trim().isEmpty || displayValue == 'null') {
                return const SizedBox.shrink();
              }

              return Padding(
                padding: const EdgeInsets.only(bottom: 12.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      displayKey,
                      style: const TextStyle(
                        fontSize: 13,
                        color: AppConstants.textSecondaryColor,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      displayValue,
                      style: const TextStyle(
                        fontSize: 14,
                        color: AppConstants.textPrimaryColor,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ],
                ),
              );
            }),
          ],

          // Moved Status and Narration below Eligibility/Criteria
          if (preference.status != null && preference.status != 'pending') ...[
            const SizedBox(height: 16),
            const Divider(),
            const SizedBox(height: 12),
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(
                    color: isSelected
                        ? AppConstants.successColor
                        : (preference.status == 'rejected'
                            ? AppConstants.errorColor.withOpacity(0.1)
                            : Colors.blue.withOpacity(0.1)),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(
                      color: isSelected
                          ? AppConstants.successColor
                          : (preference.status == 'rejected'
                              ? AppConstants.errorColor.withOpacity(0.3)
                              : Colors.blue.withOpacity(0.3)),
                    ),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        isSelected
                            ? Icons.check_circle
                            : (preference.status == 'rejected' ? Icons.cancel : Icons.info),
                        size: 14,
                        color: isSelected
                            ? Colors.white
                            : (preference.status == 'rejected' ? AppConstants.errorColor : Colors.blue),
                      ),
                      const SizedBox(width: 4),
                      Text(
                        preference.status!.toUpperCase(),
                        style: TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.bold,
                          color: isSelected
                              ? Colors.white
                              : (preference.status == 'rejected' ? AppConstants.errorColor : Colors.blue),
                        ),
                      ),
                    ],
                  ),
                ),
                if (isSelected && preference.joiningDate != null && preference.joiningDate!.isNotEmpty) ...[
                  const SizedBox(width: 8),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                    decoration: BoxDecoration(
                      color: AppConstants.primaryColor,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: AppConstants.primaryColor),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(
                          Icons.calendar_month,
                          size: 14,
                          color: Colors.white,
                        ),
                        const SizedBox(width: 4),
                        Text(
                          preference.joiningDate!,
                          style: const TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.bold,
                            color: Colors.white,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
                if (isSelected && preference.joinedStatus != null && preference.joinedStatus!.isNotEmpty) ...[
                  const SizedBox(width: 8),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                    decoration: BoxDecoration(
                      color: preference.joinedStatus == 'joined' ? Colors.green : Colors.red,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Text(
                      preference.joinedStatus == 'joined' ? 'JOINED' : 'NOT JOINED',
                      style: const TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                      ),
                    ),
                  ),
                ],
              ],
            ),
          ],

          if (isSelected || (preference.narration != null && preference.narration!.isNotEmpty)) ...[
            const SizedBox(height: 16),
            if (preference.joinedStatus == 'not_joined' && preference.notJoinedReason != null && preference.notJoinedReason!.isNotEmpty) ...[
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(12),
                margin: const EdgeInsets.only(bottom: 8),
                decoration: BoxDecoration(
                  color: Colors.red.shade50,
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: Colors.red.shade100),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Non-Joining Reason:',
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.bold,
                        color: Colors.red,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      preference.notJoinedReason!,
                      style: TextStyle(
                        fontSize: 13,
                        color: Colors.red.shade900,
                      ),
                    ),
                  ],
                ),
              ),
            ],
            const SizedBox(height: 16),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: AppConstants.successColor,
                borderRadius: const BorderRadius.only(
                  topLeft: Radius.circular(4),
                  topRight: Radius.circular(16),
                  bottomLeft: Radius.circular(16),
                  bottomRight: Radius.circular(16),
                ),
                boxShadow: [
                  BoxShadow(
                    color: AppConstants.successColor.withOpacity(0.3),
                    blurRadius: 8,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  CircleAvatar(
                    radius: 12,
                    backgroundColor: Colors.white.withOpacity(0.2),
                    child: const Icon(Icons.business, size: 14, color: Colors.white),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          preference.companyName ?? 'Company',
                          style: const TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.bold,
                            color: Colors.white,
                          ),
                        ),
                        const SizedBox(height: 8),
                        if (preference.joiningDate != null) ...[
                          Row(
                            children: [
                              const Icon(Icons.calendar_month, size: 14, color: Colors.white),
                              const SizedBox(width: 8),
                              Text(
                                'Joining Date: ${preference.joiningDate}',
                                style: const TextStyle(
                                  fontSize: 12,
                                  fontWeight: FontWeight.w600,
                                  color: Colors.white,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 8),
                        ],
                        if (isSelected || (preference.narration != null && preference.narration!.isNotEmpty)) ...[
                          Text(
                            (preference.narration != null && preference.narration!.isNotEmpty)
                                ? preference.narration!
                                : "Congratulations! You have been selected.",
                            style: const TextStyle(
                              fontSize: 13,
                              color: Colors.white,
                              height: 1.4,
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }
}

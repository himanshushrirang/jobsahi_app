/// Campus Drive List Screen
/// Shows all live campus drives

library;

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import '../../../core/utils/app_constants.dart';
import '../../../core/constants/app_routes.dart';
import '../../../shared/widgets/common/top_snackbar.dart';
import '../../../shared/widgets/common/empty_state_widget.dart';
import '../../../shared/widgets/common/no_internet_widget.dart';
import '../bloc/campus_drive_bloc.dart';
import '../bloc/campus_drive_event.dart';
import '../bloc/campus_drive_state.dart';
import '../models/campus_drive.dart';
import 'my_applications_list.dart';

class CampusDriveListScreen extends StatefulWidget {
  const CampusDriveListScreen({super.key});

  @override
  State<CampusDriveListScreen> createState() => _CampusDriveListScreenState();
}

class _CampusDriveListScreenState extends State<CampusDriveListScreen>
    with WidgetsBindingObserver, SingleTickerProviderStateMixin {
  late TabController _tabController;
  bool _hasSetInitialTab = false;

  @override
  void initState() {
    super.initState();
    
    // Initialize with default tab (will be updated in didChangeDependencies)
    _tabController = TabController(
      length: 2,
      vsync: this,
      initialIndex: 0,
    );
    
    WidgetsBinding.instance.addObserver(this);
    // Load live drives when screen initializes
    _loadDrives();
  }

  @override
  void dispose() {
    _tabController.dispose();
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      // Reload drives when app comes to foreground
      _loadDrives();
    }
  }

  void _loadDrives() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        context.read<CampusDriveBloc>().add(const LoadLiveDrivesEvent());
      }
    });
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    
    // Set initial tab from query parameter (only once)
    if (!_hasSetInitialTab) {
      _hasSetInitialTab = true;
      final state = GoRouterState.of(context);
      final tabParam = state.uri.queryParameters['tab'];
      if (tabParam == 'myApplications') {
        _tabController.index = 1;
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        // Tab Bar
        Container(
          color: Colors.white,
          child: TabBar(
            controller: _tabController,
            labelColor: AppConstants.secondaryColor,
            unselectedLabelColor: AppConstants.textSecondaryColor,
            indicatorColor: AppConstants.secondaryColor,
            tabs: const [
              Tab(text: 'All Drives'),
              Tab(text: 'My Applications'),
            ],
          ),
        ),
        // Tab View
        Expanded(
          child: TabBarView(
            controller: _tabController,
            children: [
              _buildAllDrivesTab(),
              const MyApplicationsList(),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildAllDrivesTab() {
    return BlocConsumer<CampusDriveBloc, CampusDriveState>(
      listener: (context, state) {
        if (state.status == CampusDriveStatus.failure &&
            state.errorMessage != null) {
          TopSnackBar.showError(context, message: state.errorMessage!);
        }
      },
      builder: (context, state) {
        if (state.isLiveDrivesLoading && state.liveDrives.isEmpty) {
          return const Center(
            child: CircularProgressIndicator(
              valueColor: AlwaysStoppedAnimation<Color>(
                AppConstants.secondaryColor,
              ),
            ),
          );
        }

        if (state.status == CampusDriveStatus.failure &&
            state.liveDrives.isEmpty) {
          return NoInternetWidget(
            message:
                state.errorMessage ??
                'Failed to load campus drives. Please check your connection.',
            onRefresh: () {
              context.read<CampusDriveBloc>().add(const LoadLiveDrivesEvent());
            },
          );
        }

        if (state.liveDrives.isEmpty) {
          return EmptyStateWidget(
            icon: Icons.calendar_today_outlined,
            title: 'No Campus Drives Available',
            subtitle: 'There are no campus drives available at the moment.',
          );
        }

        return RefreshIndicator(
          onRefresh: () async {
            context.read<CampusDriveBloc>().add(const RefreshLiveDrivesEvent());
          },
          color: AppConstants.secondaryColor,
          child: ListView.builder(
            padding: const EdgeInsets.all(AppConstants.defaultPadding),
            itemCount: state.liveDrives.length,
            itemBuilder: (context, index) {
              final drive = state.liveDrives[index];
              return _CampusDriveCard(
                drive: drive,
                onTap: () {
                  context.push(
                    AppRoutes.campusDriveDetailsWithId(drive.id.toString()),
                  );
                },
              );
            },
          ),
        );
      },
    );
  }
}

/// Campus Drive Card Widget
class _CampusDriveCard extends StatelessWidget {
  final CampusDrive drive;
  final VoidCallback onTap;

  const _CampusDriveCard({required this.drive, required this.onTap});

  String _formatDate(String? dateStr) {
    if (dateStr == null || dateStr.isEmpty) return 'N/A';
    try {
      final date = DateTime.parse(dateStr);
      return '${date.day}/${date.month}/${date.year}';
    } catch (e) {
      return dateStr;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.only(bottom: AppConstants.defaultPadding),
      elevation: 2,
      color: Colors.white,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppConstants.borderRadius),
      ),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(AppConstants.borderRadius),
        child: Padding(
          padding: const EdgeInsets.all(AppConstants.defaultPadding),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Header with icon and title
              Row(
                children: [
                  // Left side - Green icon container
                  Container(
                    width: 48,
                    height: 48,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: AppConstants.successColor,
                      borderRadius: BorderRadius.circular(
                        AppConstants.smallBorderRadius,
                      ),
                    ),
                    child: const Icon(
                      Icons.calendar_today,
                      color: Colors.white,
                      size: 24,
                    ),
                  ),
                  const SizedBox(width: AppConstants.defaultPadding),
                  // Title and Status
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          drive.title,
                          style: const TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                            color: AppConstants.textPrimaryColor,
                          ),
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                        ),
                        if (drive.organizer.isNotEmpty) ...[
                          const SizedBox(height: 4),
                          Text(
                            drive.organizer,
                            style: const TextStyle(
                              fontSize: 14,
                              color: AppConstants.textSecondaryColor,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ],
                      ],
                    ),
                  ),
                  const SizedBox(width: 8),
                  // Status badge
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: drive.status.toLowerCase() == 'live'
                          ? AppConstants.successColor.withOpacity(0.1)
                          : drive.status.toLowerCase() == 'closed'
                              ? Colors.red.withOpacity(0.1)
                              : Colors.grey.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Text(
                      drive.status.toUpperCase(),
                      style: TextStyle(
                        fontSize: 10,
                        fontWeight: FontWeight.bold,
                        color: drive.status.toLowerCase() == 'live'
                            ? AppConstants.successColor
                            : drive.status.toLowerCase() == 'closed'
                                ? Colors.red
                                : Colors.grey,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: AppConstants.smallPadding),

              // Drive info
              _buildDriveInfo(),
              const SizedBox(height: AppConstants.smallPadding),

              // Companies and Applications count
              _buildStatsRow(),
              const SizedBox(height: AppConstants.smallPadding),

              // Green button
              _buildActionButton(context),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildDriveInfo() {
    return Column(
      children: [
        // Venue and City
        Row(
          children: [
            const Icon(
              Icons.location_on,
              size: 16,
              color: AppConstants.textSecondaryColor,
            ),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                '${drive.venue}, ${drive.city}',
                style: const TextStyle(
                  fontSize: 14,
                  color: AppConstants.textSecondaryColor,
                ),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ],
        ),
        const SizedBox(height: 6),
        // Dates
        Row(
          children: [
            const Icon(
              Icons.date_range,
              size: 16,
              color: AppConstants.textSecondaryColor,
            ),
            const SizedBox(width: 8),
            Text(
              'Last Date: ${_formatDate(drive.endDate)}',
              style: const TextStyle(
                fontSize: 14,
                color: AppConstants.textSecondaryColor,
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildStatsRow() {
    return Row(
      children: [
        // Companies count
        _buildStatItem(
          Icons.business,
          '${drive.totalCompanies ?? 0} Companies',
        ),
        const SizedBox(width: 16),
        // Applications count (if available)
        _buildStatItem(
          Icons.people_outline,
          '${drive.totalApplications ?? 0} Applicants',
        ),
      ],
    );
  }

  Widget _buildStatItem(IconData icon, String text) {
    return Row(
      children: [
        Icon(icon, size: 14, color: AppConstants.textSecondaryColor),
        const SizedBox(width: 4),
        Text(
          text,
          style: const TextStyle(
            fontSize: 12,
            color: AppConstants.textSecondaryColor,
          ),
        ),
      ],
    );
  }

  Widget _buildActionButton(BuildContext context) {
    final isClosed = drive.status.toLowerCase() == 'closed';
    
    return SizedBox(
      width: double.infinity,
      child: ElevatedButton(
        onPressed: isClosed ? null : onTap,
        style: ElevatedButton.styleFrom(
          backgroundColor: isClosed 
              ? Colors.grey 
              : AppConstants.successColor,
          foregroundColor: Colors.white,
          elevation: 0,
          padding: const EdgeInsets.symmetric(vertical: 12),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AppConstants.borderRadius),
          ),
          disabledBackgroundColor: Colors.grey,
          disabledForegroundColor: Colors.white,
        ),
        child: Text(
          isClosed ? 'Closed' : 'Apply Now',
          style: const TextStyle(fontSize: 14, fontWeight: FontWeight.bold),
        ),
      ),
    );
  }
}

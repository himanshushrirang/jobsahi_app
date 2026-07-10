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
import '../../../core/extensions/localization_extension.dart';
import '../../../core/utils/application_utils.dart';
import '../../../core/utils/network_error_helper.dart';
import 'package:share_plus/share_plus.dart';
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
            tabs: [
              Tab(text: context.l10n.allDrives),
              Tab(text: context.l10n.myApplications),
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
      listener: (context, state) async {
        if (state.status == CampusDriveStatus.failure &&
            state.errorMessage != null) {
          final isNetworkError = NetworkErrorHelper.isNetworkError(state.errorMessage);
          final hasInternet = await NetworkErrorHelper.checkInternetConnectivity();
          
          if (isNetworkError && !hasInternet && state.liveDrives.isNotEmpty) {
            TopSnackBar.showOffline(
              context,
              message: state.errorMessage!,
              onRefresh: () {
                context.read<CampusDriveBloc>().add(const LoadLiveDrivesEvent());
              },
            );
          } else {
            TopSnackBar.showError(context, message: state.errorMessage!);
          }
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
          return NoInternetErrorWidget(
            errorMessage:
                state.errorMessage ?? context.l10n.failedLoadCampus,
            onRetry: () {
              context.read<CampusDriveBloc>().add(const LoadLiveDrivesEvent());
            },
          );
        }

        if (state.liveDrives.isEmpty) {
          return EmptyStateWidget(
            icon: Icons.calendar_today_outlined,
            title: context.l10n.noCampusAvailable,
            subtitle: context.l10n.noCampusSub,
          );
        }

        // Calculate slide direction using state values
        final isForward = state.currentPage > state.previousPage;
        
        debugPrint('🎬 Animation: prev=${state.previousPage}, curr=${state.currentPage}, forward=$isForward');

        return RefreshIndicator(
          onRefresh: () async {
            context.read<CampusDriveBloc>().add(const RefreshLiveDrivesEvent());
          },
          color: AppConstants.secondaryColor,
          child: Column(
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
                child: Align(
                  alignment: Alignment.centerRight,
                  child: OutlinedButton.icon(
                    onPressed: () {
                      context.read<CampusDriveBloc>().add(
                            const ToggleDriveSortOrderEvent(),
                          );
                    },
                    icon: Icon(
                      state.sortAscending
                          ? Icons.arrow_upward_rounded
                          : Icons.arrow_downward_rounded,
                      size: 18,
                    ),
                    label: Text(
                      state.sortAscending
                          ? 'Date: Oldest first'
                          : 'Date: Newest first',
                    ),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: AppConstants.secondaryColor,
                      side: const BorderSide(color: AppConstants.secondaryColor),
                    ),
                  ),
                ),
              ),
              Expanded(
                child: AnimatedSwitcher(
            duration: const Duration(milliseconds: 300),
            transitionBuilder: (Widget child, Animation<double> animation) {
              // Use the pre-calculated direction from state
              final offsetBegin = isForward 
                  ? const Offset(1.0, 0.0)  // Forward: slide from right
                  : const Offset(-1.0, 0.0); // Backward: slide from left
              
              final offsetAnimation = Tween<Offset>(
                begin: offsetBegin,
                end: Offset.zero,
              ).animate(CurvedAnimation(
                parent: animation,
                curve: Curves.easeInOut,
              ));

              return SlideTransition(
                position: offsetAnimation,
                child: child,
              );
            },
            child: ListView.builder(
              key: ValueKey<int>(state.currentPage),
              physics: const AlwaysScrollableScrollPhysics(),
              padding: const EdgeInsets.all(AppConstants.defaultPadding),
              itemCount: state.liveDrives.length + (state.totalPages > 1 ? 1 : 0),
              itemBuilder: (context, index) {
                // Show drive cards
                if (index < state.liveDrives.length) {
                  final drive = state.liveDrives[index];
                  return _CampusDriveCard(
                    drive: drive,
                    onTap: () {
                      context.push(
                        AppRoutes.campusDriveDetailsWithId(drive.id.toString()),
                      );
                    },
                  );
                }
                
                // Show pagination at the end
                return Padding(
                  padding: const EdgeInsets.only(top: 16.0, bottom: 16.0),
                  child: _PaginationControls(state: state),
                );
              },
            ),
                ),
              ),
            ],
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
                  // Status badge and Share
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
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
                      const SizedBox(height: 8),
                      InkWell(
                        onTap: () {
                          final encodedId = ApplicationUtils.encodeDriveId(drive.id.toString());
                          Share.share(
                            '🚀 New Campus Drive Alert!\n\n'
                            '🎓 ${drive.title}\n'
                            '📍 ${drive.city} | 🏢 By ${drive.organizer}\n\n'
                            'Check details and apply here:\n'
                            'https://jobsahi.com/campus-drive/$encodedId',
                          );
                        },
                        borderRadius: BorderRadius.circular(20),
                        child: const Padding(
                          padding: EdgeInsets.all(4.0),
                          child: Icon(
                            Icons.share_outlined,
                            size: 20,
                            color: AppConstants.secondaryColor,
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
              const SizedBox(height: AppConstants.smallPadding),

              // Drive info
              _buildDriveInfo(context),
              const SizedBox(height: AppConstants.smallPadding),

              // Companies and Applications count
              _buildStatsRow(context),
              const SizedBox(height: AppConstants.smallPadding),

              // Green button
              _buildActionButton(context),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildDriveInfo(BuildContext context) {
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
              context.l10n.lastDate(_formatDate(drive.endDate)),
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

  Widget _buildStatsRow(BuildContext context) {
    return Row(
      children: [
        // Companies count
        _buildStatItem(
          Icons.business,
          context.l10n.companiesCount(drive.totalCompanies ?? 0),
        ),
        const SizedBox(width: 16),
        // Applications count (if available)
        _buildStatItem(
          Icons.people_outline,
          context.l10n.applicantsCount(drive.totalApplications ?? 0),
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
          isClosed ? context.l10n.closed : context.l10n.applyNow,
          style: const TextStyle(fontSize: 14, fontWeight: FontWeight.bold),
        ),
      ),
    );
  }
}

/// Pagination Controls Widget
class _PaginationControls extends StatelessWidget {
  final CampusDriveState state;
  
  const _PaginationControls({required this.state});
  
  @override
  Widget build(BuildContext context) {
    final currentPage = state.currentPage;
    final totalPages = state.totalPages;

    // Calculate which page numbers to show
    List<int> pageNumbers = [];
    const int maxPagesToShow = 3;
    
    if (totalPages <= maxPagesToShow) {
      pageNumbers = List.generate(totalPages, (index) => index + 1);
    } else {
      if (currentPage <= 2) {
        pageNumbers = List.generate(maxPagesToShow, (index) => index + 1);
      } else if (currentPage >= totalPages - 1) {
        pageNumbers = List.generate(maxPagesToShow, (index) => totalPages - maxPagesToShow + 1 + index);
      } else {
        pageNumbers = List.generate(maxPagesToShow, (index) => currentPage - 1 + index);
      }
    }

    return Container(
      margin: const EdgeInsets.symmetric(vertical: 16, horizontal: 16),
      child: Column(
        children: [
          // Page info text
          Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: Text(
              context.l10n.pageInfo(currentPage, totalPages),
              style: TextStyle(
                fontSize: 14,
                color: AppConstants.textSecondaryColor,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
          
          // Pagination buttons - centered
          Center(
            child: SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                mainAxisSize: MainAxisSize.min,
                children: [
                  // Previous button
                  _buildPaginationButton(
                    context,
                    icon: Icons.chevron_left,
                    enabled: currentPage > 1,
                    onTap: () {
                      if (currentPage > 1) {
                        context.read<CampusDriveBloc>().add(
                          LoadDrivesPageEvent(page: currentPage - 1),
                        );
                      }
                    },
                  ),
                  const SizedBox(width: 12),
                  
                  // First page if not visible
                  if (pageNumbers.isNotEmpty && pageNumbers.first > 1) ...[
                    _buildPageNumberButton(context, 1, currentPage),
                    if (pageNumbers.first > 2) _buildEllipsis(),
                  ],
                  
                  // Page numbers
                  ...pageNumbers.map((page) => Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 4),
                    child: _buildPageNumberButton(context, page, currentPage),
                  )),
                  
                  // Last page if not visible
                  if (pageNumbers.isNotEmpty && pageNumbers.last < totalPages) ...[
                    if (pageNumbers.last < totalPages - 1) _buildEllipsis(),
                    _buildPageNumberButton(context, totalPages, currentPage),
                  ],
                  
                  const SizedBox(width: 12),
                  // Next button
                  _buildPaginationButton(
                    context,
                    icon: Icons.chevron_right,
                    enabled: currentPage < totalPages,
                    onTap: () {
                      if (currentPage < totalPages) {
                        context.read<CampusDriveBloc>().add(
                          LoadDrivesPageEvent(page: currentPage + 1),
                        );
                      }
                    },
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  /// Builds a pagination button (prev/next)
  Widget _buildPaginationButton(
    BuildContext context, {
    required IconData icon,
    required bool enabled,
    required VoidCallback onTap,
  }) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: enabled ? onTap : null,
        borderRadius: BorderRadius.circular(20),
        child: Container(
          width: 40,
          height: 40,
          decoration: BoxDecoration(
            color: enabled ? Colors.white : Colors.grey[200],
            shape: BoxShape.circle,
            border: Border.all(
              color: enabled ? Colors.grey[300]! : Colors.grey[200]!,
              width: 1,
            ),
            boxShadow: enabled
                ? [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.08),
                      blurRadius: 4,
                      offset: const Offset(0, 2),
                    ),
                  ]
                : null,
          ),
          child: Icon(
            icon,
            color: enabled ? Colors.black87 : Colors.grey[400],
            size: 20,
          ),
        ),
      ),
    );
  }

  /// Builds a page number button
  Widget _buildPageNumberButton(BuildContext context, int page, int currentPage) {
    final isActive = page == currentPage;
    final isLoading = state.loadingPage == page; // Check if THIS page is loading
    
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: isLoading ? null : () {
          if (!isActive) {
            context.read<CampusDriveBloc>().add(LoadDrivesPageEvent(page: page));
          }
        },
        borderRadius: BorderRadius.circular(20),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          width: 40,
          height: 40,
          decoration: BoxDecoration(
            color: isLoading 
                ? AppConstants.secondaryColor  // Green for loading page
                : isActive 
                    ? AppConstants.secondaryColor 
                    : Colors.white,
            shape: BoxShape.circle,
            border: Border.all(
              color: (isActive || isLoading) 
                  ? AppConstants.secondaryColor 
                  : Colors.grey[300]!,
              width: 1,
            ),
            boxShadow: [
              BoxShadow(
                color: (isActive || isLoading)
                    ? AppConstants.secondaryColor.withOpacity(0.3)
                    : Colors.black.withOpacity(0.08),
                blurRadius: (isActive || isLoading) ? 8 : 4,
                offset: const Offset(0, 2),
              ),
            ],
          ),
          child: Center(
            child: isLoading
                ? SizedBox(
                    width: 20,
                    height: 20,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      valueColor: AlwaysStoppedAnimation<Color>(
                        Colors.white,
                      ),
                    ),
                  )
                : Text(
                    page.toString(),
                    style: TextStyle(
                      fontSize: 15,
                      fontWeight: isActive ? FontWeight.w700 : FontWeight.w600,
                      color: isActive ? Colors.white : Colors.black87,
                    ),
                  ),
          ),
        ),
      ),
    );
  }

  /// Builds ellipsis for pagination
  Widget _buildEllipsis() {
    return Container(
      width: 40,
      height: 40,
      margin: const EdgeInsets.symmetric(horizontal: 4),
      child: Center(
        child: Text(
          '...',
          style: TextStyle(
            fontSize: 16,
            color: Colors.grey[600],
            fontWeight: FontWeight.w700,
            letterSpacing: 1,
          ),
        ),
      ),
    );
  }
}

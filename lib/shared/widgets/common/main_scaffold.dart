import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../core/utils/app_constants.dart';
import '../../../core/constants/app_routes.dart';
import 'bottom_navigation.dart';
import 'tab_navigation_manager.dart';
import 'custom_app_bar.dart';
import 'tab_app_bar.dart';
import 'search_filter_bar.dart';
import '../../../features/courses/bloc/courses_bloc.dart';
import '../../../features/courses/bloc/courses_event.dart';
import '../../../features/courses/bloc/courses_state.dart';
import '../../../core/extensions/localization_extension.dart';
import '../../../features/profile/bloc/profile_bloc.dart';
import '../../../features/profile/bloc/profile_state.dart';
import '../../../features/profile/services/profile_completion_service.dart';

class MainScaffold extends StatefulWidget {
  final Widget child;

  const MainScaffold({super.key, required this.child});

  @override
  State<MainScaffold> createState() => _MainScaffoldState();
}

class _MainScaffoldState extends State<MainScaffold> {
  late TabNavigationManager _navigationManager;

  @override
  void initState() {
    super.initState();
    _navigationManager = TabNavigationManager.instance;
    _navigationManager.addListener(_onNavigationChanged);
  }

  @override
  void dispose() {
    _navigationManager.removeListener(_onNavigationChanged);
    super.dispose();
  }

  void _onNavigationChanged() {
    if (mounted) {
      setState(() {});
    }
  }

  @override
  Widget build(BuildContext context) {
    // Get current location to determine active tab
    final state = GoRouterState.of(context);
    final String location = state.uri.path;
    final bool fromProfileParam =
        state.uri.queryParameters['fromProfile'] == 'true';
    final int currentIndex = _getCurrentIndex(location);
    final bool showSupportFab = _shouldShowSupportFab(location);

    // Update navigation manager's current tab only if different
    if (_navigationManager.currentTabIndex != currentIndex) {
      _navigationManager.setCurrentTab(currentIndex);
    }

    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, result) {
        if (!didPop) {
          _handleBackPress(context, currentIndex);
        }
      },
      child: Scaffold(
        backgroundColor: AppConstants.cardBackgroundColor,
        appBar: _buildAppBar(
          _navigationManager.currentTabIndex,
          hideForFromProfile:
              fromProfileParam && location.startsWith('/application-tracker'),
        ),
        body: Stack(
          children: [
            widget.child,
            if (showSupportFab)
              Positioned(
                right: 16,
                bottom: _supportFabBottomOffset(context) + 80,
                child: BlocBuilder<ProfileBloc, ProfileState>(
                  builder: (context, state) {
                    double percentage = 0;
                    if (state is ProfileDetailsLoaded) {
                      percentage = ProfileCompletionService.calculateCompletionPercentage(
                        userProfile: state.userProfile,
                        skills: state.skills,
                        education: state.education,
                        experience: state.experience,
                        certificates: state.certificates,
                        resumeFileName: state.resumeFileName,
                        profileImagePath: state.profileImagePath,
                      );
                    }

                    return GestureDetector(
                      onTap: () => context.go('${AppRoutes.profileDetails}?from=home'),
                      child: Container(
                        width: 56,
                        height: 56,
                        decoration: BoxDecoration(
                          color: Colors.white,
                          shape: BoxShape.circle,
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withValues(alpha: 0.1),
                              blurRadius: 8,
                              offset: const Offset(0, 4),
                            ),
                          ],
                        ),
                        child: Stack(
                          alignment: Alignment.center,
                          children: [
                            SizedBox(
                              width: 48,
                              height: 48,
                              child: CircularProgressIndicator(
                                value: percentage / 100,
                                strokeWidth: 4,
                                backgroundColor: Colors.grey.shade200,
                                valueColor: AlwaysStoppedAnimation<Color>(
                                  percentage < 50
                                      ? Colors.orange
                                      : AppConstants.secondaryColor,
                                ),
                              ),
                            ),
                            Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Text(
                                  '${percentage.round()}%',
                                  style: TextStyle(
                                    fontSize: 10,
                                    fontWeight: FontWeight.bold,
                                    color: AppConstants.textPrimaryColor,
                                  ),
                                ),
                                const Text(
                                  'Profile',
                                  style: TextStyle(
                                    fontSize: 7,
                                    fontWeight: FontWeight.w600,
                                    color: AppConstants.textSecondaryColor,
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                ),
              ),
          ],
        ),
        floatingActionButton: showSupportFab
            ? Padding(
                padding: EdgeInsets.only(
                  bottom: _supportFabBottomOffset(context),
                ),
                child: FloatingActionButton(
                  backgroundColor: AppConstants.primaryColor,
                  foregroundColor: Colors.white,
                  tooltip: 'Support Chat',
                  onPressed: () {
                    context.push(AppRoutes.supportChat);
                  },
                  child: const Icon(Icons.support_agent_rounded),
                ),
              )
            : null,
        floatingActionButtonLocation: FloatingActionButtonLocation.endFloat,
        bottomNavigationBar: CustomBottomNavigation(
          currentIndex: _navigationManager.currentTabIndex,
          onTap: (index) => _onTabSelected(context, index),
        ),
      ),
    );
  }

  bool _shouldShowSupportFab(String location) {
    // Avoid showing FAB on support chat route itself.
    if (location.startsWith(AppRoutes.supportChat)) return false;
    return true;
  }

  double _supportFabBottomOffset(BuildContext context) {
    final mediaQuery = MediaQuery.of(context);
    final keyboardInset = mediaQuery.viewInsets.bottom;
    if (keyboardInset > 0) {
      // Keep it above keyboard while typing.
      return keyboardInset + 12;
    }
    // Keep it just above bottom navigation.
    return mediaQuery.padding.bottom + 8;
  }

  /// Build appropriate app bar based on current tab
  PreferredSizeWidget? _buildAppBar(
    int currentIndex, {
    bool hideForFromProfile = false,
  }) {
    if (hideForFromProfile) return null;

    switch (currentIndex) {
      case 0:
        // Jobs tab — show search + filter AppBar
        return CustomAppBar(
          showMenuButton: true,
          customTitle: _buildHomeAppBarTitle(context),
          onMenuPressed: () => _openMenuFromScreen(context, 0),
        );
      case 1:
        // Feed tab — menu + title
        return CustomAppBar(
          showMenuButton: true,
          customTitle: Text(
            context.l10n.feed,
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w600,
              color: AppConstants.textPrimaryColor,
            ),
          ),
          onMenuPressed: () => _openMenuFromScreen(context, 1),
        );
      case 2:
        // Campus Drive tab
        return CustomAppBar(
          showMenuButton: true,
          customTitle: Text(
            context.l10n.campusDrive,
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w600,
              color: AppConstants.textPrimaryColor,
            ),
          ),
          onMenuPressed: () => _openMenuFromScreen(context, 2),
          customActions: [
            Padding(
              padding: const EdgeInsets.only(right: 8.0, top: 8, bottom: 8),
              child: IconButton(
                icon: const Icon(
                  Icons.calendar_month_outlined,
                  color: AppConstants.textPrimaryColor,
                ),
                onPressed: () {
                  context.push(AppRoutes.campusCalendar);
                },
              ),
            ),
          ],
        );
      case 3:
        // Application Tracker tab
        return TabAppBar(
          title: context.l10n.jobStatus,
          onBackPressed: () => _handleBackPress(context, currentIndex),
        );
      case 4:
        // Profile tab
        return TabAppBar(
          title: context.l10n.profileDetails,
          onBackPressed: () => _handleBackPress(context, currentIndex),
        );
      default:
        return null;
    }
  }

  /// Get current tab index based on route path
  int _getCurrentIndex(String path) {
    int index = 0;
    if (path.startsWith('/jobs'))
      index = 0;
    else if (path.startsWith('/feed'))
      index = 1;
    else if (path.startsWith('/campus-drive'))
      index = 2;
    else if (path.startsWith('/application-tracker'))
      index = 3;
    else if (path.startsWith('/profile'))
      index = 4;
    else
      index = 0;

    return index;
  }

  /// Handle tab selection with stack navigation
  void _onTabSelected(BuildContext context, int index) {
    _navigationManager.switchToTab(index);
  }

  /// Open menu/profile from a specific screen and remember the source
  void _openMenuFromScreen(BuildContext context, int sourceScreenIndex) {
    // Store the source screen index in query parameter
    String sourceRoute;
    switch (sourceScreenIndex) {
      case 0:
        sourceRoute = 'jobs';
        break;
      case 1:
        sourceRoute = 'feed';
        break;
      case 2:
        sourceRoute = 'campus-drive';
        break;
      default:
        sourceRoute = 'jobs';
    }
    context.go('${AppRoutes.profile}?from=$sourceRoute');
  }

  /// Handle back press with stack navigation logic
  void _handleBackPress(BuildContext context, int currentIndex) {
    // Check if we're on application tracker with fromProfile parameter
    final state = GoRouterState.of(context);
    final fromProfileParam = state.uri.queryParameters['fromProfile'] == 'true';
    final location = state.uri.path;

    // If coming from profile menu, navigate back to menu
    if (fromProfileParam && location.startsWith('/application-tracker')) {
      context.go('/profile/menu');
      return;
    }

    // If on home tab and at root (only home route in stack), show exit dialog directly
    if (currentIndex == 0 && _navigationManager.getCurrentStackDepth() <= 1) {
      _showExitConfirmation(context);
      return;
    }

    // Otherwise, let navigation manager handle back navigation
    final handled = _navigationManager.handleBackNavigation();

    // If not handled and on home tab, show exit confirmation
    if (!handled && currentIndex == 0) {
      _showExitConfirmation(context);
    }
  }

  /// Show exit confirmation dialog
  void _showExitConfirmation(BuildContext context) {
    showDialog(
      context: context,
      barrierDismissible: true,
      builder: (BuildContext context) {
        return Dialog(
          backgroundColor: Colors.white,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          child: Container(
            constraints: const BoxConstraints(maxWidth: 320),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                // Icon and Title
                Padding(
                  padding: const EdgeInsets.fromLTRB(24, 28, 24, 16),
                  child: Column(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: AppConstants.errorColor.withValues(alpha: 0.1),
                          shape: BoxShape.circle,
                        ),
                        child: Icon(
                          Icons.exit_to_app_rounded,
                          color: AppConstants.errorColor,
                          size: 32,
                        ),
                      ),
                      const SizedBox(height: 16),
                      Text(
                        context.l10n.exitApp,
                        style: TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                          color: AppConstants.textPrimaryColor,
                          height: 1.3,
                        ),
                        textAlign: TextAlign.center,
                      ),
                      const SizedBox(height: 12),
                      Text(
                        context.l10n.exitConfirm,
                        style: TextStyle(
                          fontSize: 15,
                          color: AppConstants.textSecondaryColor,
                          height: 1.4,
                        ),
                        textAlign: TextAlign.center,
                      ),
                    ],
                  ),
                ),

                // Action buttons
                Container(height: 1, color: Colors.grey.shade200),
                Row(
                  children: [
                    Expanded(
                      child: TextButton(
                        onPressed: () => Navigator.of(context).pop(),
                        style: TextButton.styleFrom(
                          padding: const EdgeInsets.symmetric(vertical: 16),
                          shape: const RoundedRectangleBorder(
                            borderRadius: BorderRadius.only(
                              bottomLeft: Radius.circular(16),
                            ),
                          ),
                        ),
                        child: Text(
                          context.l10n.cancel,
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w600,
                            color: AppConstants.textSecondaryColor,
                          ),
                        ),
                      ),
                    ),
                    Container(
                      width: 1,
                      height: 50,
                      color: Colors.grey.shade200,
                    ),
                    Expanded(
                      child: Material(
                        color: Colors.transparent,
                        borderRadius: const BorderRadius.only(
                          bottomRight: Radius.circular(16),
                        ),
                        child: InkWell(
                          onTap: () {
                            Navigator.of(context).pop();
                            SystemNavigator.pop();
                          },
                          borderRadius: const BorderRadius.only(
                            bottomRight: Radius.circular(16),
                          ),
                          splashColor: AppConstants.errorColor.withValues(
                            alpha: 0.2,
                          ),
                          highlightColor: AppConstants.errorColor.withValues(
                            alpha: 0.1,
                          ),
                          child: Container(
                            padding: const EdgeInsets.symmetric(vertical: 16),
                            alignment: Alignment.center,
                            child: Text(
                              context.l10n.exit,
                              style: TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.w600,
                                color: AppConstants.errorColor,
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  /// Build home app bar title with search and filter
  Widget _buildHomeAppBarTitle(BuildContext context) {
    return SearchFilterBarWithBloc(searchHint: context.l10n.searchJobs);
  }

  /// Build Learning Center app bar with search box and filter button
  PreferredSizeWidget _buildLearningCenterAppBar(
    BuildContext context,
    int currentIndex,
  ) {
    return PreferredSize(
      preferredSize: const Size.fromHeight(
        kToolbarHeight + 16,
      ), // Same as jobs section
      child: AppBar(
        backgroundColor:
            AppConstants.cardBackgroundColor, // Same as jobs section
        elevation: 0,
        toolbarHeight:
            kToolbarHeight + 16, // Same as jobs section (56 + 16 = 72)
        titleSpacing: 0,
        flexibleSpace: Container(
          decoration: const BoxDecoration(
            border: Border(bottom: BorderSide(color: Colors.grey, width: 0.5)),
          ),
        ),
        leading: IconButton(
          onPressed: () => _handleBackPress(context, currentIndex),
          icon: const Icon(
            Icons.arrow_back,
            color: AppConstants.primaryColor,
            size: 24,
          ),
        ),
        title: _buildSearchAndFilterRow(context),
        centerTitle: false,
      ),
    );
  }

  /// Build search box and filter button row
  Widget _buildSearchAndFilterRow(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(top: 8, bottom: 8), // Same as jobs section
      child: Row(
        children: [
          Expanded(child: _LearningCenterSearchBox()),
          const SizedBox(width: 8), // Same spacing as jobs section
          // Filter Button with clicking effect and animation
          BlocBuilder<CoursesBloc, CoursesState>(
            builder: (context, state) {
              final isFilterVisible =
                  state is CoursesLoaded && state.showFilters;
              return Material(
                color: Colors.transparent,
                child: InkWell(
                  onTap: () {
                    context.read<CoursesBloc>().add(const ToggleFiltersEvent());
                  },
                  borderRadius: BorderRadius.circular(
                    22.5,
                  ), // Same as jobs section
                  child: Container(
                    width: 45, // Same as jobs section
                    height: 45, // Same as jobs section
                    decoration: BoxDecoration(
                      color: isFilterVisible
                          ? AppConstants.primaryColor
                          : AppConstants
                                .backgroundColor, // Same as jobs section
                      borderRadius: BorderRadius.circular(
                        22.5,
                      ), // Same as jobs section
                      border: Border.all(
                        color: AppConstants.borderColor, // Same as jobs section
                        width: 1,
                      ),
                    ),
                    child: AnimatedSwitcher(
                      duration: const Duration(milliseconds: 200),
                      transitionBuilder: (child, animation) {
                        return ScaleTransition(
                          scale: animation,
                          child: FadeTransition(
                            opacity: animation,
                            child: child,
                          ),
                        );
                      },
                      child: Icon(
                        isFilterVisible ? Icons.close : Icons.tune,
                        key: ValueKey(isFilterVisible),
                        color: isFilterVisible
                            ? Colors.white
                            : AppConstants.textSecondaryColor,
                        size: 24, // Same as jobs section
                      ),
                    ),
                  ),
                ),
              );
            },
          ),
        ],
      ),
    );
  }
}

/// Search box widget for Learning Center app bar
class _LearningCenterSearchBox extends StatefulWidget {
  @override
  State<_LearningCenterSearchBox> createState() =>
      _LearningCenterSearchBoxState();
}

class _LearningCenterSearchBoxState extends State<_LearningCenterSearchBox> {
  late TextEditingController _controller;
  bool _isInitialized = false;

  @override
  void initState() {
    super.initState();
    _controller = TextEditingController();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<CoursesBloc, CoursesState>(
      builder: (context, state) {
        // Get bloc from context
        final bloc = context.read<CoursesBloc>();

        // Initialize controller text from state if not already initialized
        if (!_isInitialized && state is CoursesLoaded) {
          WidgetsBinding.instance.addPostFrameCallback((_) {
            if (mounted && _controller.text != state.searchQuery) {
              _controller.text = state.searchQuery;
            }
          });
          _isInitialized = true;
        }

        // Sync controller when search query changes from outside
        if (state is CoursesLoaded && _isInitialized) {
          final currentQuery = state.searchQuery;
          if (_controller.text != currentQuery) {
            WidgetsBinding.instance.addPostFrameCallback((_) {
              if (mounted) {
                _controller.text = currentQuery;
              }
            });
          }
        }

        return Container(
          height: 45, // Same as jobs section
          decoration: BoxDecoration(
            color: AppConstants.backgroundColor, // Same as jobs section
            borderRadius: BorderRadius.circular(22.5), // Same as jobs section
            border: Border.all(
              color: AppConstants.borderColor, // Same as jobs section
              width: 1,
            ),
          ),
          child: TextField(
            controller: _controller,
            style: const TextStyle(
              color: AppConstants.textPrimaryColor,
              fontSize: 14, // Same as jobs section
            ),
            decoration: InputDecoration(
              hintText: context.l10n.searchCourses,
              hintStyle: const TextStyle(
                color: AppConstants.textSecondaryColor,
                fontSize: 14, // Same as jobs section
              ),
              prefixIcon: const Icon(
                Icons.search,
                color: AppConstants.textSecondaryColor,
                size: 20,
              ),
              border: InputBorder.none,
              enabledBorder: InputBorder.none,
              focusedBorder: InputBorder.none,
              contentPadding: const EdgeInsets.symmetric(
                horizontal: 16,
                vertical: 12, // Same as jobs section
              ),
            ),
            onChanged: (value) {
              // Dispatch search event to bloc
              if (value.isEmpty) {
                bloc.add(ClearSearchEvent());
              } else {
                bloc.add(SearchCoursesEvent(query: value));
              }
            },
          ),
        );
      },
    );
  }
}

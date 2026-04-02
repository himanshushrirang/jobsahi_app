import 'dart:async';
import 'package:url_launcher/url_launcher.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import '../../../core/utils/app_constants.dart';
import '../../../core/utils/application_utils.dart';
import '../../../core/constants/app_routes.dart';
import '../../../shared/widgets/common/no_internet_widget.dart';
import '../../../shared/widgets/common/keyboard_dismiss_wrapper.dart';
import '../../../shared/widgets/common/navigation_helper.dart';
import '../../../shared/widgets/common/empty_state_widget.dart';
import '../../../shared/widgets/common/custom_tab_structure.dart';
import '../../../shared/services/app_preferences.dart';
import '../../../shared/widgets/cards/job_card.dart';
import '../../../shared/widgets/activity_tracker.dart';
import '../../../shared/services/home_cache_service.dart';
import '../../campus_drive/bloc/campus_drive_bloc.dart';
import '../../campus_drive/bloc/campus_drive_event.dart';
import '../../campus_drive/bloc/campus_drive_state.dart';
import '../../campus_drive/models/campus_drive.dart';
import '../bloc/home_bloc.dart';
import '../bloc/home_event.dart';
import '../bloc/home_state.dart';
import '../bloc/banner_bloc.dart';
import '../bloc/banner_event.dart';
import '../bloc/banner_state.dart';
import '../bloc/notice_bloc.dart';
import '../bloc/notice_event.dart';
import '../bloc/notice_state.dart';
import '../models/notice_popup.dart';
import '../widgets/notice_popup_card.dart';
import 'package:cached_network_image/cached_network_image.dart';
import '../../../shared/widgets/loaders/jobsahi_loader.dart';
import '../../../core/extensions/localization_extension.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  bool _handledEntryPhonePrompt = false;

  @override
  void initState() {
    super.initState();
    // Load home data when screen initializes
    context.read<HomeBloc>().add(const LoadHomeDataEvent());

    // If coming from login/OAuth flow, prompt for phone immediately on dashboard entry
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _maybePromptPhoneOnEntry();
    });
  }

  Future<void> _maybePromptPhoneOnEntry() async {
    if (!mounted || _handledEntryPhonePrompt) return;
    _handledEntryPhonePrompt = true;

    // Run the phone check on dashboard entry.
    // ApplicationUtils has an internal session guard so this won't repeat.
    await ApplicationUtils.promptPhoneOnDashboardEntry(context: context);
  }

  @override
  Widget build(BuildContext context) {
    return ActivityTracker(
      child: KeyboardDismissWrapper(
        child: MultiBlocProvider(
          providers: [
            BlocProvider(
              create: (context) => BannerBloc()..add(const LoadBannersEvent()),
            ),
            BlocProvider(
              create: (context) => NoticeBloc(),
            ),
            BlocProvider.value(value: context.read<HomeBloc>()),
          ],
          child: BlocBuilder<HomeBloc, HomeState>(
          buildWhen: (previous, current) {
            // Only rebuild if state type changes
            return previous.runtimeType != current.runtimeType;
          },
          builder: (context, state) {
            if (state is HomeError) {
              return Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Icon(
                      Icons.error_outline,
                      size: 64,
                      color: Colors.red,
                    ),
                    const SizedBox(height: 16),
                    Text(
                      state.message,
                      style: const TextStyle(fontSize: 16),
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 16),
                    ElevatedButton(
                      onPressed: () {
                        context.read<HomeBloc>().add(const LoadHomeDataEvent());
                      },
                      child: Text(context.l10n.retry),
                    ),
                  ],
                ),
              );
            } else {
              // Show HomePage content (including during loading)
              return const HomePage();
            }
          },
        ),
      ),
    ),
  );
}
}

/// Home Page Widget
/// The main content of the home screen showing job listings
class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage>
    with TickerProviderStateMixin, AutomaticKeepAliveClientMixin {
  TabController? _tabController;
  PageController? _bannerController;
  int _currentBannerIndex = 0;
  Timer? _bannerTimer;
  bool _isBannerLoading = true;
  late AnimationController _skeletonController;
  bool _allImagesPreloaded = false;
  bool _isUserHolding = false;
  NoticePopup? _activeNotice;
  bool _noticeVisible = false;
  bool _noticeHandledThisSession = false;
  bool _noticeLoadRequested = false;
  Timer? _noticeTimer;

  /// Campus drive summary strip: auto-scroll + manual scroll (timer pauses when user drags)
  ScrollController? _driveSummaryScrollController;
  Timer? _driveSummaryScrollTimer;
  Timer? _driveSummaryResumeTimer;
  int _driveSummaryItemCount = 0;
  bool _driveSummaryScrollListenerAdded = false;
  static const double _driveCardWidth = 280.0;
  static const double _driveCardGap = 12.0;
  static const double _driveCardStep = _driveCardWidth + _driveCardGap;

  // Banner data from API
  List<Map<String, dynamic>> _banners = [];


  @override
  void initState() {
    super.initState();
    _tabController = TabController(
      length: 2,
      vsync: this,
      animationDuration: const Duration(milliseconds: 400),
    );
    _bannerController = PageController(initialPage: _currentBannerIndex);

    _skeletonController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1200),
    )..repeat();

    // Load live drives summary (id, title, date only) for home strip — uses get_live_drives_summary API
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        context.read<CampusDriveBloc>().add(const LoadLiveDrivesSummaryEvent());
        
        // Also check if banners are already loaded to start timer
        final bannerState = context.read<BannerBloc>().state;
        if (bannerState is BannerLoaded && bannerState.banners.isNotEmpty) {
          _banners = bannerState.banners;
          _startBannerTimer();
        }
      }
    });
    // Timer will start after first image loads (see frameBuilder)

    // Removed auto-loading saved jobs on tab switch to avoid redundant API calls
  }

  // Removed old manual preloading logic as it's now handled by the Bloc and Image.network

  void _startBannerTimer() {
    _bannerTimer?.cancel();
    final bannersCount = _banners.length;
    if (bannersCount == 0) return;
    
    _bannerTimer = Timer(const Duration(seconds: 4), () {
      if (mounted && !_isUserHolding) {
        final nextIndex = (_currentBannerIndex + 1) % bannersCount;
        _bannerController?.animateToPage(
          nextIndex,
          duration: const Duration(milliseconds: 600),
          curve: Curves.easeInOut,
        );
      } else if (mounted) {
        _startBannerTimer(); // Retry if user was holding
      }
    });
  }

  /// Preload all banner images in background so they don't load when scrolling into view
  void _preloadBannerImages(List<Map<String, dynamic>> banners) {
    if (!mounted) return;
    for (final banner in banners) {
      final url = banner['image_url'] as String?;
      if (url != null && url.isNotEmpty) {
        precacheImage(CachedNetworkImageProvider(url), context);
      }
    }
  }

  /// Pause banner auto-scroll when user holds
  void _pauseBannerTimer() {
    if (!_isUserHolding) {
      setState(() {
        _isUserHolding = true;
      });
    }
  }

  /// Resume banner auto-scroll when user releases
  void _resumeBannerTimer() {
    if (_isUserHolding) {
      setState(() {
        _isUserHolding = false;
      });
      // Timer will automatically resume since _isUserHolding is now false
      // No need to restart timer as it's still running
    }
  }

  void _startDriveSummaryAutoScroll(int itemCount) {
    if (itemCount <= 1 || !mounted) return;
    _driveSummaryItemCount = itemCount;
    _driveSummaryScrollTimer?.cancel();
    _driveSummaryScrollController ??= ScrollController();

    _driveSummaryScrollTimer = Timer(const Duration(seconds: 3), () {
      if (!mounted || _driveSummaryScrollController == null) return;
      final sc = _driveSummaryScrollController!;
      if (!sc.hasClients) return;
      final max = sc.position.maxScrollExtent;
      final current = sc.offset;

      double nextPixels;
      if (current >= max - 2) {
        nextPixels = 0;
      } else {
        nextPixels = (current + _driveCardStep).clamp(0.0, max);
      }

      sc.animateTo(
        nextPixels,
        duration: const Duration(milliseconds: 400),
        curve: Curves.easeInOut,
      );
      // Note: _startDriveSummaryAutoScroll will be called via _onDriveSummaryScrollChanged
      // when the animation stops.
    });
  }

  void _onDriveSummaryScrollChanged() {
    if (_driveSummaryScrollController == null ||
        !_driveSummaryScrollController!.hasClients) return;
    final isScrolling =
        _driveSummaryScrollController!.position.isScrollingNotifier.value;

    // Reset the resume timer on any scroll state change
    _driveSummaryResumeTimer?.cancel();

    if (isScrolling) {
      // User is interacting; pause the auto-scroll timer
      _driveSummaryScrollTimer?.cancel();
      _driveSummaryScrollTimer = null;
    } else {
      // User stopped interacting (including snapping finish);
      // schedule the next auto-scroll
      if (mounted &&
          _driveSummaryScrollTimer == null &&
          _driveSummaryItemCount > 1) {
        _startDriveSummaryAutoScroll(_driveSummaryItemCount);
      }
    }
  }

  @override
  void dispose() {
    _bannerTimer?.cancel();
    _driveSummaryScrollTimer?.cancel();
    _driveSummaryResumeTimer?.cancel();
    _bannerController?.dispose();
    _noticeTimer?.cancel();
    if (_driveSummaryScrollController != null &&
        _driveSummaryScrollController!.hasClients &&
        _driveSummaryScrollListenerAdded) {
      _driveSummaryScrollController!.position.isScrollingNotifier.removeListener(_onDriveSummaryScrollChanged);
    }
    _driveSummaryScrollController?.dispose();
    _skeletonController.dispose();
    _tabController?.dispose();
    super.dispose();
  }

  TabController get tabController {
    _tabController ??= TabController(
      length: 2,
      vsync: this,
      animationDuration: const Duration(milliseconds: 400),
    );
    return _tabController!;
  }

  @override
  bool get wantKeepAlive => true; // Keep widget alive to maintain banner timer

  @override
  Widget build(BuildContext context) {
    super.build(context); // Required for AutomaticKeepAliveClientMixin
    return MultiBlocListener(
      listeners: [
        BlocListener<BannerBloc, BannerState>(
          listener: (context, state) {
            if (state is BannerLoaded && state.banners.isNotEmpty) {
              // Sync banners and start timer
              _banners = state.banners;
              _startBannerTimer();
              // Preload all banner images in background
              _preloadBannerImages(state.banners);
            }
          },
        ),
        BlocListener<NoticeBloc, NoticeState>(
          listener: (context, state) async {
            if (state is NoticeLoaded &&
                !_noticeHandledThisSession &&
                state.notice != null) {
              await _maybeShowNotice(state.notice!);
            }
          },
        ),
        BlocListener<HomeBloc, HomeState>(
          listener: (context, state) {
            if (!_noticeLoadRequested && state is HomeLoaded) {
              _noticeLoadRequested = true;
              context.read<NoticeBloc>().add(const LoadActiveNoticeEvent());
            }
          },
        ),
      ],
      child: BlocBuilder<HomeBloc, HomeState>(
      buildWhen: (previous, current) {
        // Rebuild only on relevant state changes
        if (previous is HomeLoading && current is HomeLoaded) return true;
        if (previous is HomeLoaded && current is HomeError) return true;
        if (current is HomeError) return true;
        if (previous is! HomeLoaded || current is! HomeLoaded) return true;
        // For HomeLoaded states, check if data actually changed
        final prevLoaded = previous;
        final currLoaded = current;
        return prevLoaded.filteredJobs != currLoaded.filteredJobs ||
            prevLoaded.recommendedJobs != currLoaded.recommendedJobs ||
            prevLoaded.savedJobIds != currLoaded.savedJobIds ||
            prevLoaded.showFilters != currLoaded.showFilters;
      },
      builder: (context, state) {
        return BlocBuilder<BannerBloc, BannerState>(
          builder: (context, bannerState) {
            return BlocBuilder<CampusDriveBloc, CampusDriveState>(
              builder: (BuildContext context, CampusDriveState driveState) {
                final bool isHomeLoading = state is HomeLoading;
                final bool isBannerLoading = bannerState is BannerLoading;
                final bool isDriveLoading = driveState.isLiveDrivesSummaryLoading && driveState.liveDrivesSummary.isEmpty;

                // Unified loading check
                final bool showUnifiedLoader = isHomeLoading || isBannerLoading || isDriveLoading;

                if (showUnifiedLoader) {
                  return const Scaffold(
                    backgroundColor: Colors.white,
                    body: Center(
                      child: CircularProgressIndicator(
                        color: AppConstants.secondaryColor,
                      ),
                    ),
                  );
                }

                if (state is HomeError) {
                  return NoInternetErrorWidget(
                    errorMessage: state.message,
                    onRetry: () {
                      context.read<HomeBloc>().add(const LoadHomeDataEvent());
                    },
                    showImage: true,
                    enablePullToRefresh: true,
                  );
                }

                final HomeLoaded? homeLoaded = state is HomeLoaded ? state : null;

                final Widget bodyWidget;
                if (homeLoaded != null) {
                  bodyWidget = DefaultTabController(
                    length: 2,
                    child: Builder(
                      builder: (BuildContext innerContext) {
                        return Stack(
                          children: <Widget>[
                            CustomTabStructure(
                              tabs: <TabConfig>[
                                TabConfig(title: context.l10n.allJobs),
                                TabConfig(title: context.l10n.savedJobs),
                              ],
                              tabContents: <Widget>[
                                _buildAllJobsTab(),
                                _buildSavedJobsTab(),
                              ],
                            ),
                            Positioned(
                              top: 56,
                              left: 0,
                              right: 0,
                              child: BlocBuilder<HomeBloc, HomeState>(
                                builder: (BuildContext context, HomeState state) {
                                  if (state is HomeLoaded) {
                                    final bool showFilters = state.showFilters;
                                    return TweenAnimationBuilder<double>(
                                      tween: Tween<double>(
                                        begin: 0.0,
                                        end: showFilters ? 1.0 : 0.0,
                                      ),
                                      duration: const Duration(milliseconds: 300),
                                      curve: Curves.easeInOut,
                                      builder: (BuildContext context, double value, Widget? child) {
                                        return ClipRect(
                                          child: Transform.translate(
                                            offset: Offset(0, -80 * (1 - value)),
                                            child: Opacity(
                                              opacity: value,
                                              child: child,
                                            ),
                                          ),
                                        );
                                      },
                                      child: _buildFiltersSection(),
                                    );
                                  }
                                  return const SizedBox.shrink();
                                },
                              ),
                            ),
                          ],
                        );
                      },
                    ),
                  );
                } else {
                  bodyWidget = const Center(
                    child: CircularProgressIndicator(
                      color: AppConstants.secondaryColor,
                    ),
                  );
                }

                return SafeArea(
                  child: KeyboardDismissWrapper(
                    child: Stack(
                      children: [
                        Container(
                          color: Colors.white,
                          child: NestedScrollView(
                            headerSliverBuilder: (BuildContext context, bool innerBoxIsScrolled) {
                              return <Widget>[
                                SliverToBoxAdapter(child: _buildBanner()),
                                SliverToBoxAdapter(child: _buildLiveCampusDriveSection()),
                              ];
                            },
                            body: bodyWidget,
                          ),
                        ),
                        if (_activeNotice != null)
                          Positioned.fill(
                            child: IgnorePointer(
                              ignoring: !_noticeVisible,
                              child: Center(
                                child: AnimatedSlide(
                                  duration: const Duration(milliseconds: 280),
                                  curve: Curves.easeInOut,
                                  offset: _noticeVisible
                                      ? Offset.zero
                                      : const Offset(0, 0.08),
                                  child: AnimatedOpacity(
                                    duration: const Duration(milliseconds: 240),
                                    opacity: _noticeVisible ? 1 : 0,
                                    child: NoticePopupCard(
                                      notice: _activeNotice!,
                                      onClose: _dismissNotice,
                                      onOpenLink: _activeNotice!.hasLink
                                          ? () => _openNoticeLink(_activeNotice!.link!)
                                          : null,
                                    ),
                                  ),
                                ),
                              ),
                            ),
                          ),
                      ],
                    ),
                  ),
                );
              },
            );
          },
        );
      },
    ),
  );
}

  /// Handle save toggle for a job
  void _handleSaveToggle(Map<String, dynamic> job) {
    final jobId = job['id']?.toString();
    if (jobId == null) return;

    final currentState = context.read<HomeBloc>().state;
    if (currentState is HomeLoaded) {
      final isCurrentlySaved = currentState.savedJobIds.contains(jobId);

      if (isCurrentlySaved) {
        context.read<HomeBloc>().add(UnsaveJobEvent(jobId: jobId));
      } else {
        context.read<HomeBloc>().add(SaveJobEvent(jobId: jobId));
      }
    }
  }

  Future<void> _maybeShowNotice(NoticePopup notice) async {
    _noticeHandledThisSession = true;
    final appPrefs = AppPreferences.instance;
    final alreadyShown = await appPrefs.hasShownNoticeForCurrentSession();
    if (alreadyShown) return;
    if (!mounted) return;
    _showNotice(notice);
    await appPrefs.markNoticeShownForCurrentSession();
  }

  void _showNotice(NoticePopup notice) {
    _noticeTimer?.cancel();
    setState(() {
      _activeNotice = notice;
      _noticeVisible = true;
    });

    _noticeTimer = Timer(const Duration(seconds: 10), _dismissNotice);
  }

  void _dismissNotice() {
    if (!mounted || !_noticeVisible) return;
    _noticeTimer?.cancel();
    setState(() {
      _noticeVisible = false;
    });
    Future<void>.delayed(const Duration(milliseconds: 280), () {
      if (!mounted) return;
      setState(() {
        _activeNotice = null;
      });
    });
  }

  Future<void> _openNoticeLink(String link) async {
    if (link.trim().isEmpty) return;
    try {
      String urlToLaunch = link.trim();
      if (!urlToLaunch.startsWith('http://') &&
          !urlToLaunch.startsWith('https://')) {
        urlToLaunch = 'https://$urlToLaunch';
      }

      final uri = Uri.parse(urlToLaunch);
      final launched = await launchUrl(
        uri,
        mode: LaunchMode.externalApplication,
      );
      if (!launched) {
        await launchUrl(uri, mode: LaunchMode.platformDefault);
      }
    } catch (_) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Could not open notice link')),
      );
    }
  }

  /// Builds a single banner image widget
  Widget _buildBannerImage(int index) {
    final imageUrl = _banners[index]['image_url'];

    return CachedNetworkImage(
      imageUrl: imageUrl,
      fit: BoxFit.cover,
      width: double.infinity,
      placeholder: (context, url) => const SizedBox.shrink(),
      errorWidget: (context, url, error) => Container(
        color: AppConstants.primaryColor,
        child: const Center(
          child: Icon(Icons.image_not_supported, color: Colors.white),
        ),
      ),
    );
  }
  /// Builds the banner carousel
  Widget _buildBanner() {
    return BlocBuilder<BannerBloc, BannerState>(
      builder: (context, state) {
        if (state is BannerLoaded) {
          _banners = state.banners;
        }

        if (_banners.isEmpty && state is! BannerLoading) {
          return const SizedBox.shrink();
        }

        final bool showLoading = state is BannerLoading && _banners.isEmpty;
        final int itemCount = _banners.length;

        return Container(
          height: 180,
          margin: const EdgeInsets.only(
            left: AppConstants.defaultPadding,
            right: AppConstants.defaultPadding,
            top: AppConstants.defaultPadding,
            bottom: 8,
          ),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(AppConstants.borderRadius),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.1),
                blurRadius: 8,
                offset: const Offset(0, 2),
              ),
            ],
          ),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(AppConstants.borderRadius),
            child: GestureDetector(
              onTapDown: (_) => _pauseBannerTimer(),
              onTapUp: (_) => _resumeBannerTimer(),
              onTapCancel: () => _resumeBannerTimer(),
              child: Stack(
                children: [
                  if (showLoading)
                    const SizedBox.shrink(), // Unified loader handles initial load
                  PageView.builder(
                    controller: _bannerController,
                    itemCount: itemCount,
                    onPageChanged: (index) {
                      setState(() {
                        _currentBannerIndex = index;
                      });
                      _startBannerTimer();
                    },
                    itemBuilder: (context, index) => _buildBannerImage(index),
                  ),
                  if (itemCount > 1)
                    Positioned(
                      bottom: 12,
                      left: 0,
                      right: 0,
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: List.generate(
                          itemCount,
                          (index) => AnimatedContainer(
                            duration: const Duration(milliseconds: 300),
                            width: _currentBannerIndex == index ? 24 : 8,
                            height: 8,
                            margin: const EdgeInsets.symmetric(horizontal: 4),
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(4),
                              color: _currentBannerIndex == index
                                  ? Colors.white
                                  : Colors.white.withOpacity(0.5),
                            ),
                          ),
                        ),
                      ),
                    ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  /// Section below banner: full width, horizontal scroll of live campus drive cards.
  /// Each card shows drive name, date, and "Apply Now" button.
  static const double _liveDriveSectionHeight = 100.0;

  Widget _buildLiveCampusDriveSection() {
    return SizedBox(
      height: _liveDriveSectionHeight,
      width: double.infinity,
      child: BlocBuilder<CampusDriveBloc, CampusDriveState>(
        buildWhen: (prev, curr) =>
            prev.liveDrivesSummary != curr.liveDrivesSummary ||
            prev.isLiveDrivesSummaryLoading != curr.isLiveDrivesSummaryLoading,
        builder: (context, state) {
          if (state.isLiveDrivesSummaryLoading && state.liveDrivesSummary.isEmpty) {
            return const SizedBox.shrink(); // Unified loader handles initial load
          }
          if (state.liveDrivesSummary.isEmpty) {
            _driveSummaryScrollTimer?.cancel();
            return const SizedBox.shrink();
          }
          _driveSummaryScrollController ??= ScrollController();
          if (state.liveDrivesSummary.length > 1 && _driveSummaryScrollTimer == null) {
            WidgetsBinding.instance.addPostFrameCallback((_) {
              if (mounted) _startDriveSummaryAutoScroll(state.liveDrivesSummary.length);
            });
          }
          // Pause auto-scroll when user manually scrolls; resume after they stop
          if (!_driveSummaryScrollListenerAdded && _driveSummaryScrollController!.hasClients) {
            _driveSummaryScrollListenerAdded = true;
            _driveSummaryScrollController!.position.isScrollingNotifier.addListener(_onDriveSummaryScrollChanged);
          }
          return ListView.separated(
            controller: _driveSummaryScrollController,
            scrollDirection: Axis.horizontal,
            physics: _SnappingScrollPhysics(itemSize: _driveCardStep),
            padding: const EdgeInsets.symmetric(
              horizontal: AppConstants.defaultPadding,
              vertical: 10,
            ),
            itemCount: state.liveDrivesSummary.length,
            separatorBuilder: (_, __) => const SizedBox(width: 12),
            itemBuilder: (context, index) {
              final summary = state.liveDrivesSummary[index];
              return _LiveCampusDriveCard(
                summary: summary,
                onTap: () {
                  // Navigate directly using go_router push
                  // Back button will return to home screen (not Campus Drive tab)
                  context.push(
                    AppRoutes.campusDriveDetailsWithId(summary.id.toString()),
                  );
                },
              );
            },
          );
        },
      ),
    );
  }

  /// Builds the All Jobs tab
  Widget _buildAllJobsTab() {
    return BlocBuilder<HomeBloc, HomeState>(
      builder: (context, state) {
        if (state is HomeLoaded) {
          return _buildRecommendedJobsSection(state.filteredJobs);
        }
        return const SizedBox.shrink();
      },
    );
  }

  /// Builds the Saved Jobs tab
  /// Replica of All Jobs tab - just filters by savedJobIds
  Widget _buildSavedJobsTab() {
    return BlocBuilder<HomeBloc, HomeState>(
      builder: (context, state) {
        if (state is HomeLoaded) {
          // Filter jobs by savedJobIds - same as All Jobs but filtered
          final savedJobs = state.allJobs.where((job) {
            final jobId = job['id'] is int
                ? job['id'].toString()
                : job['id']?.toString() ?? '';
            return state.savedJobIds.contains(jobId);
          }).toList();

          // Note: Saved jobs tab doesn't apply search/filters since we load all jobs initially
          // and filters are applied server-side for All Jobs tab

          // Use the same recommended jobs section builder (replica of All Jobs)
          return _buildRecommendedJobsSection(savedJobs);
        }
        return const SizedBox.shrink();
      },
    );
  }

  /// Apply filters to jobs list (helper method for saved jobs tab)
  List<Map<String, dynamic>> _applyFiltersToJobs(
    List<Map<String, dynamic>> jobs,
    Map<String, String?> filters,
  ) {
    if (filters.isEmpty) return jobs;

    var filteredJobs = jobs;

    for (final entry in filters.entries) {
      final filterType = entry.key;
      final filterValue = entry.value;

      if (filterValue == null || filterValue.isEmpty) continue;

      filteredJobs = filteredJobs.where((job) {
        switch (filterType) {
          case 'fields':
            final title = job['title']?.toString().toLowerCase() ?? '';
            final description =
                job['description']?.toString().toLowerCase() ?? '';
            final filterLower = filterValue.toLowerCase();
            return title.contains(filterLower) ||
                description.contains(filterLower);

          case 'salary':
            // Use salary RANGE overlap logic:
            // If the job's [min, max] salary overlaps the selected filter range,
            // we include it. This way a job with 14K–20K shows up in both
            // 10K–15K and 15K–20K filters.
            final salaryText = job['salary']?.toString() ?? '';
            final range = _parseSalaryRangeToInt(salaryText);
            if (range == null) return false;

            final minSalary = range['min']!;
            final maxSalary = range['max']!;

            switch (filterValue) {
              case '₹0 - ₹10K':
                return _salaryOverlaps(minSalary, maxSalary, 0, 10000);
              case '₹10K - ₹15K':
                return _salaryOverlaps(minSalary, maxSalary, 10000, 15000);
              case '₹15K - ₹20K':
                return _salaryOverlaps(minSalary, maxSalary, 15000, 20000);
              case '₹20K - ₹30K':
                return _salaryOverlaps(minSalary, maxSalary, 20000, 30000);
              case 'Above ₹30K':
                return _salaryOverlaps(minSalary, maxSalary, 30000, null);
              default:
                // Fallback to substring match if an unknown value appears
                return salaryText
                    .toLowerCase()
                    .contains(filterValue.toLowerCase());
            }

          case 'location':
            // Match predefined city names inside the job's location text.
            final location = job['location']?.toString().toLowerCase() ?? '';
            final city = filterValue.toLowerCase();
            return location.contains(city);

          case 'job_type':
            final jobType =
                job['job_type_display']?.toString() ??
                job['job_type']?.toString() ??
                '';
            final normalizedType = jobType.toLowerCase();
            final filterLower = filterValue.toLowerCase();

            if (filterLower == 'full-time') {
              return normalizedType.contains('full');
            } else if (filterLower == 'part-time') {
              return normalizedType.contains('part');
            } else if (filterLower == 'internship') {
              return normalizedType.contains('intern');
            }
            return false;

          case 'work_mode':
            final isRemote = job['is_remote'] ?? false;
            final filterLower = filterValue.toLowerCase();

            if (filterLower == 'remote') {
              return isRemote;
            } else if (filterLower == 'on-site') {
              return !isRemote;
            }
            return false;

          default:
            return true;
        }
      }).toList();
    }

    return filteredJobs;
  }

  /// Parse salary string into a [min, max] range (in rupees per month).
  /// Works with formats like:
  /// - '₹16.0K - ₹22.0K'
  /// - '₹14K-20K'
  /// - '₹2.5 LPA'
  Map<String, int>? _parseSalaryRangeToInt(String salaryText) {
    if (salaryText.isEmpty) return null;

    final regex = RegExp(r'([\d]+(?:\.\d+)?)');
    final matches = regex.allMatches(salaryText).toList();
    if (matches.isEmpty) return null;

    // If only one number, treat it as both min and max
    final firstStr = matches.first.group(1);
    final lastStr = matches.last.group(1);
    if (firstStr == null || lastStr == null) return null;

    final firstVal = double.tryParse(firstStr);
    final lastVal = double.tryParse(lastStr);
    if (firstVal == null || lastVal == null) return null;

    final lower = salaryText.toLowerCase();

    int toRupees(double v) {
      if (lower.contains('lpa') ||
          lower.contains('lac') ||
          lower.contains('lakh')) {
        // Lakhs per annum -> approx per month
        return (v * 100000 / 12).round();
      } else if (lower.contains('k')) {
        // Thousands per month
        return (v * 1000).round();
      } else {
        return v.round();
      }
    }

    final min = toRupees(firstVal);
    final max = toRupees(lastVal);

    return {
      'min': min <= max ? min : max,
      'max': max >= min ? max : min,
    };
  }

  /// Check if job salary range [jobMin, jobMax] overlaps filter range [filterMin, filterMax].
  /// If filterMax is null, treat it as "no upper limit".
  bool _salaryOverlaps(int jobMin, int jobMax, int filterMin, int? filterMax) {
    final effectiveFilterMax = filterMax ?? 1 << 31; // large number as infinity
    return jobMax >= filterMin && jobMin <= effectiveFilterMax;
  }

  /// Builds the recommended jobs section
  Widget _buildRecommendedJobsSection(List<Map<String, dynamic>> jobs) {
    return RefreshIndicator(
      color: AppConstants.successColor,
      onRefresh: () async {
        context.read<HomeBloc>().add(const LoadHomeDataEvent());
        await Future.delayed(const Duration(milliseconds: 500));
      },
      child: BlocBuilder<HomeBloc, HomeState>(
        builder: (context, state) {
          // Check if jobs are empty and show empty state
          if (jobs.isEmpty) {
            final hasActiveFilters =
                state is HomeLoaded &&
                (state.searchQuery.isNotEmpty ||
                    state.activeFilters.isNotEmpty);

            return RefreshIndicator(
              color: AppConstants.successColor,
              onRefresh: () async {
                context.read<HomeBloc>().add(const LoadHomeDataEvent());
                await Future.delayed(const Duration(milliseconds: 500));
              },
              child: SingleChildScrollView(
                physics: const AlwaysScrollableScrollPhysics(),
                child: SizedBox(
                  height: MediaQuery.of(context).size.height * 0.6,
                  child: EmptyStateWidget(
                    icon: Icons.search_off,
                    title: context.l10n.noJobsFound,
                    subtitle: context.l10n.adjustSearchFilters,
                    actionButton: hasActiveFilters
                        ? ElevatedButton(
                            onPressed: () {
                              final bloc = context.read<HomeBloc>();
                              bloc.add(const ClearSearchEvent());
                              bloc.add(const ClearAllFiltersEvent());
                            },
                            style: ElevatedButton.styleFrom(
                              backgroundColor: AppConstants.primaryColor,
                              foregroundColor: Colors.white,
                              padding: const EdgeInsets.symmetric(
                                horizontal: 24,
                                vertical: 12,
                              ),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(
                                  AppConstants.borderRadius,
                                ),
                              ),
                            ),
                            child: Text(context.l10n.clearAll),
                          )
                        : null,
                  ),
                ),
              ),
            );
          }

          final filterPadding = (state is HomeLoaded && state.showFilters)
              ? 92.0
              : 12.0;

          // Calculate slide direction for animation
          final isForward = state is HomeLoaded 
              ? state.currentPage > state.previousPage
              : true;

          return AnimatedSwitcher(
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
            child: CustomScrollView(
              key: state is HomeLoaded 
                  ? ValueKey<int>(state.currentPage)
                  : const ValueKey<int>(0),
              slivers: [
                // Animated spacing at top (same as courses section)
                SliverToBoxAdapter(
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 300),
                    curve: Curves.easeInOut,
                    height: filterPadding - 12,
                  ),
                ),
                // Job list as SliverList
                SliverPadding(
                  padding: const EdgeInsets.fromLTRB(
                    AppConstants.defaultPadding,
                    12,
                    AppConstants.defaultPadding,
                    0,
                  ),
                  sliver: SliverList(
                    delegate: SliverChildBuilderDelegate((context, index) {
                      final job = jobs[index];
                      final currentState = BlocProvider.of<HomeBloc>(
                        context,
                      ).state;
                      final homeLoaded = currentState is HomeLoaded
                          ? currentState
                          : null;

                      // Check if this job is featured
                      final jobId = job['id'] is int
                          ? job['id'].toString()
                          : job['id']?.toString() ?? '';
                      final isFeatured =
                          homeLoaded != null &&
                          homeLoaded.featuredJobs.any((featuredJob) {
                            final featuredJobId = featuredJob['id'] is int
                                ? featuredJob['id'].toString()
                                : featuredJob['id']?.toString() ?? '';
                          return featuredJobId == jobId;
                        });

                    return RepaintBoundary(
                      child: JobCard(
                        job: job,
                        onTap: () {
                          if (jobId.isNotEmpty) {
                            NavigationHelper.navigateTo(
                              AppRoutes.jobDetailsWithId(jobId),
                            );
                          }
                        },
                        onSaveToggle: () {
                          _handleSaveToggle(job);
                        },
                        isSaved:
                            homeLoaded != null &&
                            homeLoaded.savedJobIds.contains(jobId),
                        isFeatured: isFeatured,
                      ),
                    );
                  }, childCount: jobs.length),
                ),
              ),
              // Pagination controls
              if (state is HomeLoaded && state.totalPages > 1)
                SliverToBoxAdapter(
                  child: _buildPaginationControls(state),
                ),
            ],
          ),
          );
        },
      ),
    );
  }

  /// Builds the pagination controls
  Widget _buildPaginationControls(HomeLoaded state) {
    final currentPage = state.currentPage;
    final totalPages = state.totalPages;

    // Calculate which page numbers to show
    List<int> pageNumbers = [];
    const int maxPagesToShow = 5;
    
    if (totalPages <= maxPagesToShow) {
      // Show all pages
      pageNumbers = List.generate(totalPages, (index) => index + 1);
    } else {
      // Show pages with ellipsis
      if (currentPage <= 3) {
        // Show: 1 2 3 4 5
        pageNumbers = List.generate(maxPagesToShow, (index) => index + 1);
      } else if (currentPage >= totalPages - 2) {
        // Show: n-4 n-3 n-2 n-1 n
        pageNumbers = List.generate(maxPagesToShow, (index) => totalPages - maxPagesToShow + 1 + index);
      } else {
        // Show: current-2 current-1 current current+1 current+2
        pageNumbers = List.generate(maxPagesToShow, (index) => currentPage - 2 + index);
      }
    }

    return Container(
      margin: const EdgeInsets.symmetric(
        vertical: 16,
        horizontal: AppConstants.defaultPadding,
      ),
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
                    icon: Icons.chevron_left,
                    enabled: currentPage > 1,
                    onTap: () {
                      if (currentPage > 1) {
                        context.read<HomeBloc>().add(LoadPageEvent(page: currentPage - 1));
                      }
                    },
                  ),
                  const SizedBox(width: 12),
                  
                  // First page if not visible
                  if (pageNumbers.isNotEmpty && pageNumbers.first > 1) ...[
                    _buildPageNumberButton(1, currentPage, state),
                    if (pageNumbers.first > 2)
                      _buildEllipsis(),
                  ],
                  
                  // Page numbers
                  ...pageNumbers.map((page) => Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 4),
                    child: _buildPageNumberButton(page, currentPage, state),
                  )),
                  
                  // Last page if not visible
                  if (pageNumbers.isNotEmpty && pageNumbers.last < totalPages) ...[
                    if (pageNumbers.last < totalPages - 1)
                      _buildEllipsis(),
                    _buildPageNumberButton(totalPages, currentPage, state),
                  ],
                  
                  const SizedBox(width: 12),
                  // Next button
                  _buildPaginationButton(
                    icon: Icons.chevron_right,
                    enabled: currentPage < totalPages,
                    onTap: () {
                      if (currentPage < totalPages) {
                        context.read<HomeBloc>().add(LoadPageEvent(page: currentPage + 1));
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
  Widget _buildPaginationButton({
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
  Widget _buildPageNumberButton(int page, int currentPage, HomeLoaded state) {
    final isActive = page == currentPage;
    final isLoading = state.loadingPage == page; // Check if THIS page is loading
    
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: isLoading ? null : () {
          if (!isActive) {
            context.read<HomeBloc>().add(LoadPageEvent(page: page));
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

  /// Builds the filters section
  Widget _buildFiltersSection() {
    return BlocBuilder<HomeBloc, HomeState>(
      builder: (context, state) {
        if (state is! HomeLoaded) return const SizedBox.shrink();

        return GestureDetector(
          onHorizontalDragUpdate: (_) {
            // Consume horizontal drag gestures to prevent tab switching
          },
          child: Container(
            height: 80.0, // Full height to capture all gestures
            decoration: const BoxDecoration(
              color: AppConstants.cardBackgroundColor,
              border: Border(
                top: BorderSide(color: Colors.grey, width: 0.5),
                bottom: BorderSide(color: Colors.grey, width: 0.5),
              ),
            ),
            child: SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              physics: const BouncingScrollPhysics(),
              child: Container(
                height: 70.0,
                child: Center(
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      SizedBox(width: AppConstants.defaultPadding),
                      _buildFilterChip(
                        context,
                        state,
                        'salary',
                        context.l10n.salary,
                        Icons.attach_money_outlined,
                      ),
                      const SizedBox(width: 12),
                      _buildFilterChip(
                        context,
                        state,
                        'location',
                        context.l10n.location,
                        Icons.location_on_outlined,
                      ),
                      const SizedBox(width: 12),
                      _buildFilterChip(
                        context,
                        state,
                        'job_type',
                        context.l10n.jobType,
                        Icons.work_outline,
                      ),
                      const SizedBox(width: 12),
                      _buildFilterChip(
                        context,
                        state,
                        'work_mode',
                        context.l10n.workMode,
                        Icons.business,
                      ),
                      SizedBox(width: AppConstants.defaultPadding),
                    ],
                  ),
                ),
              ),
            ),
          ),
        );
      },
    );
  }

  /// Builds a filter chip button
  Widget _buildFilterChip(
    BuildContext context,
    HomeLoaded state,
    String filterType,
    String label,
    IconData icon,
  ) {
    final isActive =
        state.activeFilters.containsKey(filterType) &&
        state.activeFilters[filterType] != null;
    final activeValue = state.activeFilters[filterType];

    return InkWell(
      onTap: () {
        // Show filter modal
        _showFilterModal(context, filterType, label);
      },
      borderRadius: BorderRadius.circular(AppConstants.borderRadius),
      child: Container(
        height: 48,
        padding: EdgeInsets.symmetric(
          horizontal: isActive ? 8 : 12,
          vertical: AppConstants.smallPadding,
        ),
        decoration: BoxDecoration(
          color: isActive ? AppConstants.primaryColor : Colors.transparent,
          border: Border.all(
            color: isActive
                ? AppConstants.primaryColor
                : AppConstants.primaryColor.withOpacity(0.5),
            width: isActive ? 2 : 1,
          ),
          borderRadius: BorderRadius.circular(AppConstants.borderRadius),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            // Icon
            Icon(
              icon,
              color: isActive ? Colors.white : AppConstants.primaryColor,
              size: 16,
            ),
            const SizedBox(width: 6),
            // Text - show active value if available, otherwise show label
            // Truncate to 15 characters with ellipsis
            Flexible(
              child: Text(
                _truncateText(activeValue != null ? _getTranslatedOption(context, activeValue) : label, 15),
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  color: isActive ? Colors.white : AppConstants.primaryColor,
                  fontSize: 14,
                  fontWeight: isActive ? FontWeight.w600 : FontWeight.w500,
                ),
              ),
            ),
            // Right side: Cross icon (only when active)
            if (isActive) ...[
              const SizedBox(width: 6),
              Material(
                color: Colors.transparent,
                child: InkWell(
                  onTap: () {
                    context.read<HomeBloc>().add(
                      ClearFilterEvent(filterType: filterType),
                    );
                  },
                  borderRadius: BorderRadius.circular(12),
                  child: const Padding(
                    padding: EdgeInsets.all(4),
                    child: Icon(Icons.close, color: Colors.white, size: 14),
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  /// Truncate text to max length with ellipsis
  String _truncateText(String text, int maxLength) {
    if (text.length <= maxLength) {
      return text;
    }
    return '${text.substring(0, maxLength)}...';
  }

  /// Shows filter modal for selecting filter value
  void _showFilterModal(BuildContext context, String filterType, String label) {
    final state = context.read<HomeBloc>().state;
    if (state is! HomeLoaded) return;

    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (context) {
        return _FilterModalContent(
          filterType: filterType,
          label: label,
          currentValue: state.activeFilters[filterType],
          jobs: state.recommendedJobs,
        );
      },
    );
  }

  String _getTranslatedOption(BuildContext context, String option) {
    final l10n = context.l10n;
    switch (option) {
      case 'All':
        return l10n.optionAll;
      case 'Full-Time':
        return l10n.optionFullTime;
      case 'Part-Time':
        return l10n.optionPartTime;
      case 'Internship':
        return l10n.optionInternship;
      case 'Remote':
        return l10n.optionRemote;
      case 'On-site':
        return l10n.optionOnSite;
      case '₹0 - ₹10K':
        return l10n.salaryRange1;
      case '₹10K - ₹15K':
        return l10n.salaryRange2;
      case '₹15K - ₹20K':
        return l10n.salaryRange3;
      case '₹20K - ₹30K':
        return l10n.salaryRange4;
      case 'Above ₹30K':
        return l10n.salaryRange5;
      case 'Pune':
        return l10n.cityPune;
      case 'Nagpur':
        return l10n.cityNagpur;
      case 'Mumbai':
        return l10n.cityMumbai;
      case 'Delhi':
        return l10n.cityDelhi;
      case 'Noida':
        return l10n.cityNoida;
      case 'Gurgaon':
        return l10n.cityGurgaon;
      case 'Bengaluru':
        return l10n.cityBengaluru;
      case 'Hyderabad':
        return l10n.cityHyderabad;
      case 'Chennai':
        return l10n.cityChennai;
      case 'Kolkata':
        return l10n.cityKolkata;
      case 'Ahmedabad':
        return l10n.cityAhmedabad;
      case 'Surat':
        return l10n.citySurat;
      case 'Indore':
        return l10n.cityIndore;
      case 'Jaipur':
        return l10n.cityJaipur;
      default:
        return option;
    }
  }
}

/// Compact card for live campus drive in the horizontal strip below banner.
/// Uses [LiveDriveSummary] from get_live_drives_summary API; tap opens drive details.
class _LiveCampusDriveCard extends StatelessWidget {
  final LiveDriveSummary summary;
  final VoidCallback onTap;

  const _LiveCampusDriveCard({
    required this.summary,
    required this.onTap,
  });

  String _formatDate(String? dateStr) {
    if (dateStr == null || dateStr.isEmpty) return '—';
    try {
      final date = DateTime.parse(dateStr);
      return '${date.day}/${date.month}/${date.year}';
    } catch (e) {
      return dateStr;
    }
  }

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 280,
      height: 80,
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(AppConstants.borderRadius),
          child: Container(
            decoration: BoxDecoration(
              color: AppConstants.cardBackgroundColor,
              borderRadius: BorderRadius.circular(AppConstants.borderRadius),
              border: Border.all(
                color: AppConstants.borderColor,
                width: 1,
              ),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.06),
                  blurRadius: 6,
                  offset: const Offset(0, 2),
                ),
              ],
            ),
            padding: const EdgeInsets.symmetric(
              horizontal: AppConstants.smallPadding,
              vertical: 8,
            ),
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(
                        summary.title,
                        style: const TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                          color: AppConstants.primaryColor,
                        ),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                      const SizedBox(height: 4),
                      Text.rich(
                        TextSpan(
                          text: '${context.l10n.lastDateLabel}: ',
                          style: TextStyle(
                            fontSize: 12,
                            color: AppConstants.textSecondaryColor,
                          ),
                          children: [
                            TextSpan(
                              text: _formatDate(summary.endDate.isNotEmpty
                                  ? summary.endDate
                                  : summary.startDate),
                              style: TextStyle(
                                fontSize: 12,
                                color: AppConstants.textSecondaryColor,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 8),
                FilledButton(
                  onPressed: onTap,
                  style: FilledButton.styleFrom(
                    backgroundColor: AppConstants.secondaryColor,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 8,
                    ),
                    minimumSize: const Size(0, 36),
                    shape: RoundedRectangleBorder(
                      borderRadius:
                          BorderRadius.circular(AppConstants.smallBorderRadius),
                    ),
                  ),
                  child: Text(context.l10n.applyNow),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Job List Widget
/// Displays a list of job cards
class JobList extends StatelessWidget {
  /// List of jobs to display
  final List<Map<String, dynamic>> jobs;

  /// Callback when save button is toggled
  final Function(Map<String, dynamic>)? onSaveToggle;

  /// Function to check if a job is saved
  final bool Function(Map<String, dynamic>)? isSaved;

  /// List of featured jobs to check against
  final List<Map<String, dynamic>>? featuredJobs;

  const JobList({
    super.key,
    required this.jobs,
    this.onSaveToggle,
    this.isSaved,
    this.featuredJobs,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: jobs.map<Widget>((job) {
        final jobId = job['id'] is int
            ? job['id'].toString()
            : job['id']?.toString() ?? '';
        final isFeatured =
            featuredJobs != null &&
            featuredJobs!.any((featuredJob) {
              final featuredJobId = featuredJob['id'] is int
                  ? featuredJob['id'].toString()
                  : featuredJob['id']?.toString() ?? '';
              return featuredJobId == jobId;
            });

        return RepaintBoundary(
          child: JobCard(
            job: job,
            onTap: () {
              if (jobId.isNotEmpty) {
                NavigationHelper.navigateTo(AppRoutes.jobDetailsWithId(jobId));
              }
            },
            onSaveToggle: onSaveToggle != null
                ? () => onSaveToggle!(job)
                : null,
            isSaved: isSaved != null ? isSaved!(job) : false,
            isFeatured: isFeatured,
          ),
        );
      }).toList(),
    );
  }
}

/// Filter Modal Content Widget
class _FilterModalContent extends StatefulWidget {
  final String filterType;
  final String label;
  final String? currentValue;
  final List<Map<String, dynamic>> jobs;

  const _FilterModalContent({
    required this.filterType,
    required this.label,
    this.currentValue,
    required this.jobs,
  });

  @override
  State<_FilterModalContent> createState() => _FilterModalContentState();
}

class _FilterModalContentState extends State<_FilterModalContent> {
  String? selectedValue;

  @override
  void initState() {
    super.initState();
    selectedValue = widget.currentValue;
  }

  List<String> getFilterOptions() {
    final Set<String> options = {};

    for (final job in widget.jobs) {
      switch (widget.filterType) {
        case 'salary':
          final salary = job['salary']?.toString();
          if (salary != null && salary.isNotEmpty) {
            options.add(salary);
          }
          break;
        case 'location':
          final location = job['location']?.toString();
          if (location != null && location.isNotEmpty) {
            options.add(location);
          }
          break;
        case 'job_type':
          final jobType = job['job_type_display']?.toString() ??
              job['job_type']?.toString() ??
              '';
          if (jobType.isNotEmpty) {
            final normalizedType = jobType.toLowerCase();
            if (normalizedType.contains('full')) {
              options.add('Full-Time');
            } else if (normalizedType.contains('part')) {
              options.add('Part-Time');
            } else if (normalizedType.contains('intern')) {
              options.add('Internship');
            }
          }
          break;
        case 'work_mode':
          final isRemote = job['is_remote'] ?? false;
          if (isRemote) {
            options.add('Remote');
          } else {
            options.add('On-site');
          }
          break;
      }
    }
    return options.toList()..sort();
  }

  List<String> getPredefinedOptions() {
    switch (widget.filterType) {
      case 'job_type':
        return ['All', 'Full-Time', 'Part-Time', 'Internship'];
      case 'work_mode':
        return ['All', 'Remote', 'On-site'];
      case 'location':
        return [
          'All',
          'Pune',
          'Nagpur',
          'Mumbai',
          'Delhi',
          'Noida',
          'Gurgaon',
          'Bengaluru',
          'Hyderabad',
          'Chennai',
          'Kolkata',
          'Ahmedabad',
          'Surat',
          'Indore',
          'Jaipur',
        ];
      case 'salary':
        return [
          'All',
          '₹0 - ₹10K',
          '₹10K - ₹15K',
          '₹15K - ₹20K',
          '₹20K - ₹30K',
          'Above ₹30K',
        ];
      default:
        return [];
    }
  }

  @override
  Widget build(BuildContext context) {
    final predefinedOptions = getPredefinedOptions();
    final dynamicOptions = getFilterOptions();
    final options = predefinedOptions.isNotEmpty
        ? predefinedOptions
        : ['All', ...dynamicOptions];

    final currentSelectedValue = selectedValue ?? widget.currentValue;

    return Container(
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      padding: const EdgeInsets.fromLTRB(
        AppConstants.defaultPadding,
        24,
        AppConstants.defaultPadding,
        32,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Center(
            child: Container(
              width: 40,
              height: 4,
              decoration: BoxDecoration(
                color: Colors.grey[300],
                borderRadius: BorderRadius.circular(2),
              ),
            ),
          ),
          const SizedBox(height: 20),
          Text(
            context.l10n.selectOption(widget.label),
            style: const TextStyle(
              fontSize: 22,
              fontWeight: FontWeight.bold,
              color: AppConstants.textPrimaryColor,
              letterSpacing: 0.5,
            ),
          ),
          const SizedBox(height: 20),
          Flexible(
            child: ListView.builder(
              shrinkWrap: true,
              physics: const BouncingScrollPhysics(),
              itemCount: options.length,
              itemBuilder: (context, index) {
                final option = options[index];
                final isSelected = option == currentSelectedValue ||
                    (option == 'All' && currentSelectedValue == null);

                return InkWell(
                  onTap: () {
                    final valueToApply = option == 'All' ? null : option;
                    context.read<HomeBloc>().add(
                          ApplyFilterEvent(
                            filterType: widget.filterType,
                            filterValue: valueToApply,
                          ),
                        );
                    Navigator.pop(context);
                  },
                  borderRadius: BorderRadius.circular(12),
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 16,
                    ),
                    margin: const EdgeInsets.only(bottom: 4),
                    decoration: BoxDecoration(
                      color: isSelected
                          ? AppConstants.primaryColor.withOpacity(0.1)
                          : Colors.transparent,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Row(
                      children: [
                        Icon(
                          isSelected
                              ? Icons.check_circle
                              : Icons.radio_button_unchecked,
                          color: isSelected
                              ? AppConstants.primaryColor
                              : AppConstants.textSecondaryColor,
                          size: 24,
                        ),
                        const SizedBox(width: 16),
                        Expanded(
                          child: Text(
                            _getTranslatedOption(context, option),
                            style: TextStyle(
                              fontSize: 16,
                              color: isSelected
                                  ? AppConstants.primaryColor
                                  : AppConstants.textPrimaryColor,
                              fontWeight: isSelected
                                  ? FontWeight.w600
                                  : FontWeight.normal,
                            ),
                          ),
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
    );
  }

  String _getTranslatedOption(BuildContext context, String option) {
    final l10n = context.l10n;
    switch (option) {
      case 'All':
        return l10n.optionAll;
      case 'Full-Time':
        return l10n.optionFullTime;
      case 'Part-Time':
        return l10n.optionPartTime;
      case 'Internship':
        return l10n.optionInternship;
      case 'Remote':
        return l10n.optionRemote;
      case 'On-site':
        return l10n.optionOnSite;
      case '₹0 - ₹10K':
        return l10n.salaryRange1;
      case '₹10K - ₹15K':
        return l10n.salaryRange2;
      case '₹15K - ₹20K':
        return l10n.salaryRange3;
      case '₹20K - ₹30K':
        return l10n.salaryRange4;
      case 'Above ₹30K':
        return l10n.salaryRange5;
      case 'Pune':
        return l10n.cityPune;
      case 'Nagpur':
        return l10n.cityNagpur;
      case 'Mumbai':
        return l10n.cityMumbai;
      case 'Delhi':
        return l10n.cityDelhi;
      case 'Noida':
        return l10n.cityNoida;
      case 'Gurgaon':
        return l10n.cityGurgaon;
      case 'Bengaluru':
        return l10n.cityBengaluru;
      case 'Hyderabad':
        return l10n.cityHyderabad;
      case 'Chennai':
        return l10n.cityChennai;
      case 'Kolkata':
        return l10n.cityKolkata;
      case 'Ahmedabad':
        return l10n.cityAhmedabad;
      case 'Surat':
        return l10n.citySurat;
      case 'Indore':
        return l10n.cityIndore;
      case 'Jaipur':
        return l10n.cityJaipur;
      default:
        return option;
    }
  }
}

/// Bottom Navigation Screen Widgets
/// These are placeholder screens for the bottom navigation tabs

/// Custom scroll physics that snaps to the nearest item in a list.
class _SnappingScrollPhysics extends ScrollPhysics {
  final double itemSize;

  const _SnappingScrollPhysics({required this.itemSize, ScrollPhysics? parent})
      : super(parent: parent);

  @override
  _SnappingScrollPhysics applyTo(ScrollPhysics? ancestor) {
    return _SnappingScrollPhysics(
      itemSize: itemSize,
      parent: buildParent(ancestor),
    );
  }

  double _getTargetPixels(
    ScrollMetrics position,
    double tolerance,
    double velocity,
  ) {
    double pixels = position.pixels;
    double actualItemSize = itemSize;
    double index = pixels / actualItemSize;
    if (velocity < -tolerance) {
      index = index.floorToDouble();
    } else if (velocity > tolerance) {
      index = index.ceilToDouble();
    } else {
      index = index.roundToDouble();
    }
    return index * actualItemSize;
  }

  @override
  Simulation? createBallisticSimulation(
    ScrollMetrics position,
    double velocity,
  ) {
    // If we're at an edge and we're trying to scroll off it, use the normal ballistic simulation
    if ((velocity <= 0.0 && position.pixels <= position.minScrollExtent) ||
        (velocity >= 0.0 && position.pixels >= position.maxScrollExtent)) {
      return super.createBallisticSimulation(position, velocity);
    }
    final Tolerance tolerance = toleranceFor(position);
    final double target = _getTargetPixels(
      position,
      tolerance.velocity,
      velocity,
    );
    if (target != position.pixels) {
      return ScrollSpringSimulation(
        spring,
        position.pixels,
        target,
        velocity,
        tolerance: tolerance,
      );
    }
    return null;
  }

  @override
  bool get allowImplicitScrolling => false;
}

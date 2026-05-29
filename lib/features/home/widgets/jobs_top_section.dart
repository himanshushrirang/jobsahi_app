import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:cached_network_image/cached_network_image.dart';

import '../../../core/utils/app_constants.dart';
import '../../../core/constants/app_routes.dart';
import '../../campus_drive/bloc/campus_drive_bloc.dart';
import '../../campus_drive/bloc/campus_drive_event.dart';
import '../../campus_drive/bloc/campus_drive_state.dart';
import '../../campus_drive/models/campus_drive.dart';
import '../bloc/banner_bloc.dart';
import '../bloc/banner_event.dart';
import '../bloc/banner_state.dart';

class JobsTopSection extends StatelessWidget {
  const JobsTopSection({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => BannerBloc()..add(const LoadBannersEvent()),
      child: const _JobsTopSectionContent(),
    );
  }
}

class _JobsTopSectionContent extends StatefulWidget {
  const _JobsTopSectionContent();

  @override
  State<_JobsTopSectionContent> createState() => _JobsTopSectionContentState();
}

class _JobsTopSectionContentState extends State<_JobsTopSectionContent>
    with TickerProviderStateMixin {
  // ----- Banner -----
  PageController? _bannerController;
  int _currentBannerIndex = 0;
  Timer? _bannerTimer;
  bool _isUserHolding = false;
  List<Map<String, dynamic>> _banners = [];

  // ----- Campus Drive auto-scroll -----
  ScrollController? _driveSummaryScrollController;
  Timer? _driveSummaryScrollTimer;
  Timer? _driveSummaryResumeTimer;
  int _driveSummaryItemCount = 0;
  bool _driveSummaryScrollListenerAdded = false;
  static const double _driveCardWidth = 290.0;
  static const double _driveCardGap = 12.0;
  static const double _driveCardStep = _driveCardWidth + _driveCardGap;
  static const double _liveDriveSectionHeight = 130.0;

  @override
  void initState() {
    super.initState();
    _bannerController = PageController(initialPage: 0);

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      // Load campus drive summary
      context.read<CampusDriveBloc>().add(const LoadLiveDrivesSummaryEvent());
      // Check if banners already loaded
      final bannerState = context.read<BannerBloc>().state;
      if (bannerState is BannerLoaded && bannerState.banners.isNotEmpty) {
        _banners = bannerState.banners;
        _startBannerTimer();
        _preloadBannerImages(bannerState.banners);
      }
    });
  }

  // ---------------------------------------------------------------- Banner
  void _startBannerTimer() {
    _bannerTimer?.cancel();
    final count = _banners.length;
    if (count == 0) return;
    _bannerTimer = Timer(const Duration(seconds: 4), () {
      if (!mounted || _isUserHolding) {
        if (mounted) _startBannerTimer();
        return;
      }
      final next = (_currentBannerIndex + 1) % count;
      _bannerController?.animateToPage(
        next,
        duration: const Duration(milliseconds: 600),
        curve: Curves.easeInOut,
      );
    });
  }

  void _preloadBannerImages(List<Map<String, dynamic>> banners) {
    if (!mounted) return;
    for (final b in banners) {
      final url = b['image_url'] as String?;
      if (url != null && url.isNotEmpty) {
        precacheImage(CachedNetworkImageProvider(url), context);
      }
    }
  }

  void _pauseBannerTimer() {
    if (!_isUserHolding) setState(() => _isUserHolding = true);
  }

  void _resumeBannerTimer() {
    if (_isUserHolding) {
      setState(() => _isUserHolding = false);
    }
  }

  // ---------------------------------------------------------------- Campus Drive auto-scroll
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
      final next = current >= max - 2 ? 0.0 : (current + _driveCardStep).clamp(0.0, max);
      sc.animateTo(next, duration: const Duration(milliseconds: 400), curve: Curves.easeInOut);
    });
  }

  void _onDriveSummaryScrollChanged() {
    if (_driveSummaryScrollController == null ||
        !_driveSummaryScrollController!.hasClients) return;
    final isScrolling =
        _driveSummaryScrollController!.position.isScrollingNotifier.value;
    _driveSummaryResumeTimer?.cancel();
    if (isScrolling) {
      _driveSummaryScrollTimer?.cancel();
      _driveSummaryScrollTimer = null;
    } else {
      if (mounted && _driveSummaryScrollTimer == null && _driveSummaryItemCount > 1) {
        _startDriveSummaryAutoScroll(_driveSummaryItemCount);
      }
    }
  }

  @override
  void dispose() {
    _bannerTimer?.cancel();
    _bannerController?.dispose();
    _driveSummaryScrollTimer?.cancel();
    _driveSummaryResumeTimer?.cancel();
    if (_driveSummaryScrollController != null &&
        _driveSummaryScrollController!.hasClients &&
        _driveSummaryScrollListenerAdded) {
      _driveSummaryScrollController!
          .position
          .isScrollingNotifier
          .removeListener(_onDriveSummaryScrollChanged);
    }
    _driveSummaryScrollController?.dispose();
    super.dispose();
  }

  Widget _buildBannerImage(int index) {
    final imageUrl = _banners[index]['image_url'] as String? ?? '';
    return CachedNetworkImage(
      imageUrl: imageUrl,
      fit: BoxFit.cover,
      width: double.infinity,
      placeholder: (_, __) => const SizedBox.shrink(),
      errorWidget: (_, __, ___) => Container(
        color: AppConstants.primaryColor,
        child: const Center(
          child: Icon(Icons.image_not_supported, color: Colors.white),
        ),
      ),
    );
  }

  Widget _buildBanner() {
    return BlocListener<BannerBloc, BannerState>(
      listener: (context, state) {
        if (state is BannerLoaded && state.banners.isNotEmpty) {
          _banners = state.banners;
          _startBannerTimer();
          _preloadBannerImages(state.banners);
        }
      },
      child: BlocBuilder<BannerBloc, BannerState>(
        builder: (context, state) {
          if (state is BannerLoaded) _banners = state.banners;
          if (_banners.isEmpty && state is! BannerLoading) return const SizedBox.shrink();

          final int itemCount = _banners.length;
          return Container(
            height: 180,
            margin: const EdgeInsets.only(
              left: AppConstants.defaultPadding,
              right: AppConstants.defaultPadding,
              top: 8,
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
                onTapCancel: _resumeBannerTimer,
                child: Stack(
                  children: [
                    PageView.builder(
                      controller: _bannerController,
                      itemCount: itemCount,
                      onPageChanged: (index) {
                        setState(() => _currentBannerIndex = index);
                        _startBannerTimer();
                      },
                      itemBuilder: (_, index) => _buildBannerImage(index),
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
                            (i) => AnimatedContainer(
                              duration: const Duration(milliseconds: 300),
                              width: _currentBannerIndex == i ? 24 : 8,
                              height: 8,
                              margin: const EdgeInsets.symmetric(horizontal: 4),
                              decoration: BoxDecoration(
                                borderRadius: BorderRadius.circular(4),
                                color: _currentBannerIndex == i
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
      ),
    );
  }

  Widget _buildLiveCampusDriveSection() {
    return BlocBuilder<CampusDriveBloc, CampusDriveState>(
      buildWhen: (prev, curr) =>
          prev.liveDrivesSummary != curr.liveDrivesSummary ||
          prev.isLiveDrivesSummaryLoading != curr.isLiveDrivesSummaryLoading,
      builder: (context, state) {
        if (state.isLiveDrivesSummaryLoading && state.liveDrivesSummary.isEmpty) {
          return const SizedBox.shrink();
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
        if (!_driveSummaryScrollListenerAdded &&
            _driveSummaryScrollController!.hasClients) {
          _driveSummaryScrollListenerAdded = true;
          _driveSummaryScrollController!
              .position
              .isScrollingNotifier
              .addListener(_onDriveSummaryScrollChanged);
        }

        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.symmetric(
                  horizontal: AppConstants.defaultPadding),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Live Campus Drives',
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.w700,
                          color: Color(0xFF1A1A2E),
                          letterSpacing: 0.1,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        'Abhi apply karo, seat mat chodo!',
                        style: TextStyle(
                          fontSize: 12,
                          color: AppConstants.textSecondaryColor,
                          fontWeight: FontWeight.w400,
                        ),
                      ),
                    ],
                  ),
                  Row(
                    children: [
                      GestureDetector(
                        onTap: () => context.push(AppRoutes.campusCalendar),
                        child: Container(
                          padding: const EdgeInsets.all(6),
                          decoration: BoxDecoration(
                            color: AppConstants.primaryColor.withOpacity(0.08),
                            shape: BoxShape.circle,
                          ),
                          child: Icon(
                            Icons.calendar_month_outlined,
                            size: 16,
                            color: AppConstants.primaryColor,
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      GestureDetector(
                        onTap: () => context.push(AppRoutes.campusDriveList),
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 12, vertical: 6),
                          decoration: BoxDecoration(
                            color: AppConstants.primaryColor.withOpacity(0.08),
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: Text(
                            'See All',
                            style: TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                              color: AppConstants.primaryColor,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 10),
            SizedBox(
              height: _liveDriveSectionHeight,
              width: double.infinity,
              child: ListView.separated(
                controller: _driveSummaryScrollController,
                scrollDirection: Axis.horizontal,
                physics: const _SnappingScrollPhysics(itemSize: _driveCardStep),
                padding: const EdgeInsets.symmetric(
                  horizontal: AppConstants.defaultPadding,
                  vertical: 4,
                ),
                itemCount: state.liveDrivesSummary.length,
                separatorBuilder: (_, __) => const SizedBox(width: 12),
                itemBuilder: (context, index) {
                  final summary = state.liveDrivesSummary[index];
                  return _LiveCampusDriveCard(
                    summary: summary,
                    onTap: () => context.push(
                      AppRoutes.campusDriveDetailsWithId(summary.id.toString()),
                    ),
                  );
                },
              ),
            ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildBanner(),
        const SizedBox(height: 8),
        _buildLiveCampusDriveSection(),
        const SizedBox(height: 8),
      ],
    );
  }
}

class _LivePulseIndicator extends StatefulWidget {
  const _LivePulseIndicator();

  @override
  State<_LivePulseIndicator> createState() => _LivePulseIndicatorState();
}

class _LivePulseIndicatorState extends State<_LivePulseIndicator>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 2),
    )..repeat();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _controller,
      builder: (context, child) {
        return Stack(
          alignment: Alignment.center,
          children: [
            Container(
              width: 16,
              height: 16,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: Colors.red.withOpacity(1.0 - _controller.value),
              ),
            ),
            Container(
              width: 8,
              height: 8,
              decoration: const BoxDecoration(
                shape: BoxShape.circle,
                color: Colors.red,
              ),
            ),
          ],
        );
      },
    );
  }
}

class _LiveCampusDriveCard extends StatelessWidget {
  final LiveDriveSummary summary;
  final VoidCallback onTap;

  const _LiveCampusDriveCard({required this.summary, required this.onTap});

  String _formatDate(String? dateStr) {
    if (dateStr == null || dateStr.isEmpty) return '—';
    try {
      final date = DateTime.parse(dateStr);
      final months = [
        'Jan',
        'Feb',
        'Mar',
        'Apr',
        'May',
        'Jun',
        'Jul',
        'Aug',
        'Sep',
        'Oct',
        'Nov',
        'Dec'
      ];
      return '${date.day} ${months[date.month - 1]} ${date.year}';
    } catch (_) {
      return dateStr;
    }
  }

  int _calculateDaysLeft(String? dateStr) {
    if (dateStr == null || dateStr.isEmpty) return -1;
    try {
      final date = DateTime.parse(dateStr);
      final now = DateTime.now();
      // Calculate difference starting from today's midnight to the target date's end of day
      final today = DateTime(now.year, now.month, now.day);
      final targetDate = DateTime(date.year, date.month, date.day);
      final difference = targetDate.difference(today).inDays;
      return difference >= 0 ? difference : -1;
    } catch (_) {
      return -1;
    }
  }

  @override
  Widget build(BuildContext context) {
    final lastDate = summary.endDate.isNotEmpty ? summary.endDate : summary.startDate;
    final daysLeft = _calculateDaysLeft(lastDate);

    return Container(
      width: 290,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: AppConstants.primaryColor.withValues(alpha: 0.1),
          width: 1,
        ),
        boxShadow: [
          BoxShadow(
            color: AppConstants.primaryColor.withValues(alpha: 0.08),
            blurRadius: 15,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(16),
        child: Material(
          color: Colors.transparent,
          child: InkWell(
            onTap: onTap,
            child: Stack(
              children: [
                // Background Decorative Icon
                Positioned(
                  right: -10,
                  bottom: -10,
                  child: Icon(
                    Icons.school_outlined,
                    size: 80,
                    color: AppConstants.primaryColor.withValues(alpha: 0.03),
                  ),
                ),

                Padding(
                  padding: const EdgeInsets.all(12.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Top Row: Title and Live Badge
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Expanded(
                            child: Text(
                              summary.title.toUpperCase(),
                              style: TextStyle(
                                fontSize: 13,
                                fontWeight: FontWeight.w800,
                                color: AppConstants.primaryColor.withValues(alpha: 0.9),
                                letterSpacing: 0.2,
                                height: 1.3,
                              ),
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                          const SizedBox(width: 8),
                          // Live Badge
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 6,
                              vertical: 2,
                            ),
                            decoration: BoxDecoration(
                              color: Colors.red.withValues(alpha: 0.08),
                              borderRadius: BorderRadius.circular(4),
                              border: Border.all(
                                color: Colors.red.withValues(alpha: 0.2),
                                width: 0.5,
                              ),
                            ),
                            child: const Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                _LivePulseIndicator(),
                                SizedBox(width: 4),
                                Text(
                                  'LIVE',
                                  style: TextStyle(
                                    color: Colors.red,
                                    fontSize: 9,
                                    fontWeight: FontWeight.w900,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),

                      const Spacer(),

                      // Bottom Row: Date and Button
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children: [
                          // Date Info
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'Last Date:',
                                  style: TextStyle(
                                    fontSize: 10,
                                    color: AppConstants.textSecondaryColor.withValues(alpha: 0.7),
                                    fontWeight: FontWeight.w500,
                                  ),
                                ),
                                const SizedBox(height: 2),
                                Row(
                                  children: [
                                    Icon(
                                      Icons.calendar_today_outlined,
                                      size: 11,
                                      color: AppConstants.textSecondaryColor,
                                    ),
                                    const SizedBox(width: 4),
                                    Text(
                                      _formatDate(lastDate),
                                      style: TextStyle(
                                        fontSize: 11,
                                        fontWeight: FontWeight.w600,
                                        color: AppConstants.textSecondaryColor,
                                      ),
                                    ),
                                    if (daysLeft >= 0) ...[
                                      const SizedBox(width: 6),
                                      Container(
                                        padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 1),
                                        decoration: BoxDecoration(
                                          color: Colors.orange.withValues(alpha: 0.1),
                                          borderRadius: BorderRadius.circular(4),
                                          border: Border.all(color: Colors.orange.withValues(alpha: 0.3), width: 0.5),
                                        ),
                                        child: Text(
                                          daysLeft == 0 ? 'Today' : '$daysLeft days left',
                                          style: const TextStyle(
                                            fontSize: 9,
                                            fontWeight: FontWeight.w700,
                                            color: Colors.orange,
                                          ),
                                        ),
                                      ),
                                    ],
                                  ],
                                ),
                              ],
                            ),
                          ),

                          // Action Button
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 14,
                              vertical: 7,
                            ),
                            decoration: BoxDecoration(
                              color: AppConstants.secondaryColor,
                              borderRadius: BorderRadius.circular(10),
                              boxShadow: [
                                BoxShadow(
                                  color: AppConstants.secondaryColor.withValues(alpha: 0.3),
                                  blurRadius: 8,
                                  offset: const Offset(0, 3),
                                ),
                              ],
                            ),
                            child: const Text(
                              'Apply Now',
                              style: TextStyle(
                                color: Colors.white,
                                fontSize: 11,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _SnappingScrollPhysics extends ScrollPhysics {
  final double itemSize;

  const _SnappingScrollPhysics({required this.itemSize, ScrollPhysics? parent})
      : super(parent: parent);

  @override
  _SnappingScrollPhysics applyTo(ScrollPhysics? ancestor) =>
      _SnappingScrollPhysics(itemSize: itemSize, parent: buildParent(ancestor));

  double _getTargetPixels(ScrollMetrics position, double tolerance, double velocity) {
    double index = position.pixels / itemSize;
    if (velocity < -tolerance) {
      index = index.floorToDouble();
    } else if (velocity > tolerance) {
      index = index.ceilToDouble();
    } else {
      index = index.roundToDouble();
    }
    return index * itemSize;
  }

  @override
  Simulation? createBallisticSimulation(ScrollMetrics position, double velocity) {
    if ((velocity <= 0.0 && position.pixels <= position.minScrollExtent) ||
        (velocity >= 0.0 && position.pixels >= position.maxScrollExtent)) {
      return super.createBallisticSimulation(position, velocity);
    }
    final Tolerance tolerance = toleranceFor(position);
    final double target = _getTargetPixels(position, tolerance.velocity, velocity);
    if (target != position.pixels) {
      return ScrollSpringSimulation(spring, position.pixels, target, velocity,
          tolerance: tolerance);
    }
    return null;
  }

  @override
  bool get allowImplicitScrolling => false;
}

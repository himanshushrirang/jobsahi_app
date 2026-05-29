import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:cached_network_image/cached_network_image.dart';

import '../../../core/utils/app_constants.dart';
import '../../../core/constants/app_routes.dart';
import '../../../shared/widgets/activity_tracker.dart';
import '../../../shared/widgets/common/keyboard_dismiss_wrapper.dart';
import '../../campus_drive/bloc/campus_drive_bloc.dart';
import '../../campus_drive/bloc/campus_drive_event.dart';
import '../../campus_drive/bloc/campus_drive_state.dart';
import '../../campus_drive/models/campus_drive.dart';
import '../bloc/banner_bloc.dart';
import '../bloc/banner_event.dart';
import '../bloc/banner_state.dart';
import '../../../core/extensions/localization_extension.dart';

/// New Home Screen
/// Shows a branded app bar, banner carousel, and live campus drive summary strip.
class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen>
    with TickerProviderStateMixin, AutomaticKeepAliveClientMixin {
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

  @override
  bool get wantKeepAlive => true;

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

  // ================================================================ Build
  @override
  Widget build(BuildContext context) {
    super.build(context);
    return ActivityTracker(
      child: KeyboardDismissWrapper(
        child: MultiBlocProvider(
          providers: [
            BlocProvider(
              create: (_) => BannerBloc()..add(const LoadBannersEvent()),
            ),
          ],
          child: BlocListener<BannerBloc, BannerState>(
            listener: (context, state) {
              if (state is BannerLoaded && state.banners.isNotEmpty) {
                _banners = state.banners;
                _startBannerTimer();
                _preloadBannerImages(state.banners);
              }
            },
            child: Scaffold(
              backgroundColor: Colors.white,
              // ---- Custom App Bar ----
              appBar: _buildHomeAppBar(context),
              body: SafeArea(
                top: false,
                child: SingleChildScrollView(
                  physics: const BouncingScrollPhysics(),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Banner carousel
                      _buildBanner(),
                      const SizedBox(height: 8),
                      // Campus Drive summary strip
                      _buildLiveCampusDriveSection(),
                      const SizedBox(height: 20),
                      // ITI Trades section
                      _buildITITradesSection(),
                      const SizedBox(height: 24),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  // ---------------------------------------------------------------- App Bar
  PreferredSizeWidget _buildHomeAppBar(BuildContext context) {
    return AppBar(
      backgroundColor: Colors.white,
      elevation: 0,
      scrolledUnderElevation: 0,
      surfaceTintColor: Colors.transparent,
      toolbarHeight: kToolbarHeight + 8,
      titleSpacing: 0,
      flexibleSpace: Container(
        decoration: const BoxDecoration(
          border: Border(bottom: BorderSide(color: Color(0xFFE0E0E0), width: 0.5)),
        ),
      ),
      // Hamburger menu
      leading: IconButton(
        icon: const Icon(Icons.menu, color: AppConstants.textPrimaryColor, size: 24),
        onPressed: () => context.go('${AppRoutes.profile}?from=home'),
        padding: const EdgeInsets.all(8),
        constraints: const BoxConstraints(minWidth: 32, minHeight: 32),
      ),
      // "Jobsahi" branding in center
      title: RichText(
        text: TextSpan(
          children: [
            TextSpan(
              text: 'Job',
              style: TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.w800,
                color: AppConstants.primaryColor,
                letterSpacing: 0.2,
              ),
            ),
            TextSpan(
              text: 'sahi',
              style: TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.w800,
                color: AppConstants.secondaryColor,
                letterSpacing: 0.2,
              ),
            ),
          ],
        ),
      ),
      centerTitle: true,
      // Notification icon
      actions: [
        Padding(
          padding: const EdgeInsets.only(right: 4),
          child: IconButton(
            icon: const Icon(
              Icons.notifications_outlined,
              color: AppConstants.textPrimaryColor,
              size: 24,
            ),
            onPressed: () {
              // Navigate to notification history
              context.push(AppRoutes.notificationHistory);
            },
          ),
        ),
      ],
    );
  }

  // ---------------------------------------------------------------- Banner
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
    return BlocBuilder<BannerBloc, BannerState>(
      builder: (context, state) {
        if (state is BannerLoaded) _banners = state.banners;
        if (_banners.isEmpty && state is! BannerLoading) return const SizedBox.shrink();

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
    );
  }

  // ---------------------------------------------------------------- Campus Drive Summary
  static const double _liveDriveSectionHeight = 130.0;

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
            // Section Header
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
                          fontSize: 20,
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
            // Horizontal scroll list
            SizedBox(
              height: _liveDriveSectionHeight,
              width: double.infinity,
              child: ListView.separated(
                controller: _driveSummaryScrollController,
                scrollDirection: Axis.horizontal,
                physics: _SnappingScrollPhysics(itemSize: _driveCardStep),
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

  // ---------------------------------------------------------------- ITI Trades Section
  Widget _buildITITradesSection() {
    final trades = [
      _ITITrade(
        name: 'Mechanical',
        hindiName: 'मैकेनिकल',
        icon: Icons.settings_outlined,
        gradient: const LinearGradient(
          colors: [Color(0xFF1565C0), Color(0xFF42A5F5)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        accentColor: const Color(0xFF1565C0),
        bgColor: const Color(0xFFE3F2FD),
        jobCount: '240+ Jobs',
      ),
      _ITITrade(
        name: 'Civil',
        hindiName: 'सिविल',
        icon: Icons.foundation_outlined,
        gradient: const LinearGradient(
          colors: [Color(0xFF2E7D32), Color(0xFF66BB6A)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        accentColor: const Color(0xFF2E7D32),
        bgColor: const Color(0xFFE8F5E9),
        jobCount: '180+ Jobs',
      ),
      _ITITrade(
        name: 'Electrical',
        hindiName: 'इलेक्ट्रिकल',
        icon: Icons.bolt_outlined,
        gradient: const LinearGradient(
          colors: [Color(0xFFF57F17), Color(0xFFFFCA28)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        accentColor: const Color(0xFFF57F17),
        bgColor: const Color(0xFFFFF9C4),
        jobCount: '310+ Jobs',
      ),
      _ITITrade(
        name: 'Computer Science',
        hindiName: 'कंप्यूटर साइंस',
        icon: Icons.computer_outlined,
        gradient: const LinearGradient(
          colors: [Color(0xFF6A1B9A), Color(0xFFBA68C8)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        accentColor: const Color(0xFF6A1B9A),
        bgColor: const Color(0xFFF3E5F5),
        jobCount: '150+ Jobs',
      ),
    ];

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: AppConstants.defaultPadding),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Section header
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Browse by Trade',
                    style: TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.w700,
                      color: Color(0xFF1A1A2E),
                      letterSpacing: 0.1,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    'ITI Trade ke anusar Jobs dhundhe',
                    style: TextStyle(
                      fontSize: 12,
                      color: AppConstants.textSecondaryColor,
                      fontWeight: FontWeight.w400,
                    ),
                  ),
                ],
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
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
            ],
          ),
          const SizedBox(height: 16),
          // 2x2 Grid
          GridView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 2,
              crossAxisSpacing: 12,
              mainAxisSpacing: 12,
              childAspectRatio: 1.45,
            ),
            itemCount: trades.length,
            itemBuilder: (context, index) => _ITITradeCard(trade: trades[index]),
          ),
        ],
      ),
    );
  }
}

// ============================================================ ITI Trade Data Model
class _ITITrade {
  final String name;
  final String hindiName;
  final IconData icon;
  final LinearGradient gradient;
  final Color accentColor;
  final Color bgColor;
  final String jobCount;

  const _ITITrade({
    required this.name,
    required this.hindiName,
    required this.icon,
    required this.gradient,
    required this.accentColor,
    required this.bgColor,
    required this.jobCount,
  });
}

// ============================================================ ITI Trade Card
class _ITITradeCard extends StatefulWidget {
  final _ITITrade trade;
  const _ITITradeCard({required this.trade});

  @override
  State<_ITITradeCard> createState() => _ITITradeCardState();
}

class _ITITradeCardState extends State<_ITITradeCard>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _scaleAnimation;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 120),
      lowerBound: 0.0,
      upperBound: 1.0,
    );
    _scaleAnimation = Tween<double>(begin: 1.0, end: 0.96).animate(
      CurvedAnimation(parent: _controller, curve: Curves.easeInOut),
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final trade = widget.trade;
    return GestureDetector(
      onTapDown: (_) => _controller.forward(),
      onTapUp: (_) => _controller.reverse(),
      onTapCancel: () => _controller.reverse(),
      onTap: () {
        // TODO: Navigate to trade-specific jobs
      },
      child: AnimatedBuilder(
        animation: _scaleAnimation,
        builder: (context, child) => Transform.scale(
          scale: _scaleAnimation.value,
          child: child,
        ),
        child: Container(
          decoration: BoxDecoration(
            color: trade.bgColor,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(
              color: trade.accentColor.withOpacity(0.18),
              width: 1.2,
            ),
            boxShadow: [
              BoxShadow(
                color: trade.accentColor.withOpacity(0.12),
                blurRadius: 12,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              // Icon with gradient background
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Container(
                    width: 42,
                    height: 42,
                    decoration: BoxDecoration(
                      gradient: trade.gradient,
                      borderRadius: BorderRadius.circular(12),
                      boxShadow: [
                        BoxShadow(
                          color: trade.accentColor.withOpacity(0.35),
                          blurRadius: 8,
                          offset: const Offset(0, 3),
                        ),
                      ],
                    ),
                    child: Icon(
                      trade.icon,
                      color: Colors.white,
                      size: 22,
                    ),
                  ),
                  Icon(
                    Icons.arrow_forward_ios_rounded,
                    size: 14,
                    color: trade.accentColor.withOpacity(0.5),
                  ),
                ],
              ),
              // Name + job count
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    trade.name,
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w700,
                      color: trade.accentColor,
                      letterSpacing: 0.1,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Row(
                    children: [
                      Container(
                        width: 6,
                        height: 6,
                        decoration: BoxDecoration(
                          color: trade.accentColor,
                          shape: BoxShape.circle,
                        ),
                      ),
                      const SizedBox(width: 5),
                      Text(
                        trade.jobCount,
                        style: TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w500,
                          color: trade.accentColor.withOpacity(0.7),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// ============================================================ Live Drive Card
// ============================================================ Live Drive Card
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
      duration: const Duration(seconds: 1),
    )..repeat(reverse: true);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return FadeTransition(
      opacity: _controller,
      child: Container(
        width: 8,
        height: 8,
        decoration: const BoxDecoration(
          color: Colors.red,
          shape: BoxShape.circle,
        ),
      ),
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

  @override
  Widget build(BuildContext context) {
    final lastDate = summary.endDate.isNotEmpty ? summary.endDate : summary.startDate;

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

// ============================================================ Snapping physics (reused)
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

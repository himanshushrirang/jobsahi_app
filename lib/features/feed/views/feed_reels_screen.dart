import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import '../../../core/constants/app_routes.dart';
import '../../../core/utils/app_constants.dart';
import '../../../core/extensions/localization_extension.dart';
import '../bloc/feed_bloc.dart';
import '../bloc/feed_event.dart';
import '../bloc/feed_state.dart';
import '../models/feed_models.dart';
import '../widgets/feed_media_widgets.dart';
import '../widgets/feed_reel_overlay.dart';
import '../../../shared/widgets/common/no_internet_widget.dart';

/// Full-screen vertical reels experience.
class FeedReelsScreen extends StatefulWidget {
  final int initialIndex;

  /// When set (shared post deep link), start on the post with this id.
  final String? initialPostId;

  const FeedReelsScreen({
    super.key,
    this.initialIndex = 0,
    this.initialPostId,
  });

  @override
  State<FeedReelsScreen> createState() => _FeedReelsScreenState();
}

class _FeedReelsScreenState extends State<FeedReelsScreen> {
  late final PageController _pageController;
  int _current = 0;
  bool _muted = false;
  Timer? _viewTimer;
  bool _didApplyInitialPage = false;
  bool _requestedSharedPost = false;

  @override
  void initState() {
    super.initState();
    _current = widget.initialIndex;
    _pageController = PageController();

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      final bloc = context.read<FeedBloc>();
      final state = bloc.state;
      if (state is FeedInitial || state is FeedError) {
        bloc.add(const LoadFeedEvent());
      } else if (state is FeedReady && !_didApplyInitialPage) {
        _tryApplyInitialTarget(state);
      } else {
        _scheduleViewForCurrent(bloc);
      }
    });
  }

  /// Jump to the initial reel once the feed is ready. Returns false while
  /// still waiting for the shared post to be fetched into the feed.
  bool _tryApplyInitialTarget(FeedReady state) {
    if (state.filteredPosts.isEmpty) return false;
    final last = state.filteredPosts.length - 1;
    int target;
    final pid = widget.initialPostId;
    if (pid != null && pid.isNotEmpty) {
      final idx = state.filteredPosts.indexWhere((p) => p.id == pid);
      if (idx >= 0) {
        target = idx;
      } else if (!_requestedSharedPost) {
        _requestedSharedPost = true;
        context.read<FeedBloc>().add(EnsureFeedPostEvent(pid));
        return false;
      } else {
        // Shared post unavailable (deleted/inactive) — start at the top.
        target = widget.initialIndex.clamp(0, last);
      }
    } else {
      target = widget.initialIndex.clamp(0, last);
    }
    _didApplyInitialPage = true;
    _current = target;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted || !_pageController.hasClients) return;
      _pageController.jumpToPage(target);
      _scheduleViewForCurrent(context.read<FeedBloc>());
    });
    return true;
  }

  @override
  void dispose() {
    _viewTimer?.cancel();
    _pageController.dispose();
    super.dispose();
  }

  void _scheduleViewForCurrent(FeedBloc bloc) {
    _viewTimer?.cancel();
    final state = bloc.state;
    if (state is! FeedReady) return;
    if (state.filteredPosts.isEmpty) return;
    final i = _current.clamp(0, state.filteredPosts.length - 1);
    final id = state.filteredPosts[i].id;
    _viewTimer = Timer(const Duration(milliseconds: 1800), () {
      if (!mounted) return;
      bloc.add(FeedRecordViewEvent(id));
    });
  }

  void _onPageChanged(int i, FeedBloc bloc) {
    setState(() => _current = i);
    _scheduleViewForCurrent(bloc);
  }

  Future<void> _handlePop() async {
    if (!mounted) return;
    if (context.canPop()) {
      context.pop();
    } else {
      context.go(AppRoutes.feedLanding);
    }
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, result) async {
        await _handlePop();
      },
      child: Scaffold(
        backgroundColor: AppConstants.backgroundColor,
        body: BlocConsumer<FeedBloc, FeedState>(
          listener: (context, state) {
            if (state is FeedReady && state.filteredPosts.isNotEmpty) {
              if (!_didApplyInitialPage) {
                _tryApplyInitialTarget(state);
              } else {
                _scheduleViewForCurrent(context.read<FeedBloc>());
              }
            }
          },
          builder: (context, state) {
            if (state is FeedLoading || state is FeedInitial) {
              return Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const CircularProgressIndicator(
                      color: AppConstants.primaryColor,
                    ),
                    const SizedBox(height: 16),
                    Text(
                      context.l10n.feedLoading,
                      style: const TextStyle(color: Colors.white70),
                    ),
                  ],
                ),
              );
            }
            if (state is FeedError) {
              return NoInternetErrorWidget(
                errorMessage: state.message,
                onRetry: () => context.read<FeedBloc>().add(
                      const LoadFeedEvent(forceRefresh: true),
                    ),
              );
            }
            if (state is! FeedReady) {
              return const SizedBox.shrink();
            }
            final posts = state.filteredPosts;
            if (posts.isEmpty) {
              return Center(
                child: Text(
                  context.l10n.feedEmpty,
                  style: const TextStyle(color: Colors.white70),
                ),
              );
            }

            return Stack(
              children: [
                PageView.builder(
                  scrollDirection: Axis.vertical,
                  controller: _pageController,
                  itemCount: posts.length,
                  onPageChanged: (i) =>
                      _onPageChanged(i, context.read<FeedBloc>()),
                  itemBuilder: (context, index) {
                    final post = posts[index];
                    final active = index == _current;
                    return Stack(
                      children: [
                        Positioned.fill(
                          child: ClipRRect(
                            borderRadius: BorderRadius.zero,
                            // (
                            //   AppConstants.largeBorderRadius,
                            // ),
                            child: Stack(
                              fit: StackFit.expand,
                              children: [
                                ColoredBox(
                                  color: Colors.black,
                                  child: _buildMedia(post, active),
                                ),
                                DecoratedBox(
                                  decoration: BoxDecoration(
                                    gradient: LinearGradient(
                                      begin: Alignment.topCenter,
                                      end: Alignment.bottomCenter,
                                      colors: [
                                        AppConstants.primaryColor.withValues(
                                          alpha: 0.14,
                                        ),
                                        Colors.transparent,
                                        Colors.black.withValues(alpha: 0.24),
                                      ],
                                      stops: const [0.0, 0.45, 1.0],
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                        FeedReelOverlay(
                          post: post,
                          muted: _muted,
                          onToggleMute: () =>
                              setState(() => _muted = !_muted),
                        ),
                      ],
                    );
                  },
                ),
                SafeArea(
                  child: Align(
                    alignment: Alignment.topLeft,
                    child: Padding(
                      padding: const EdgeInsets.only(left: 12, top: 4),
                      child: IconButton(
                        icon: const Icon(
                          Icons.arrow_back_ios_new_rounded,
                          shadows: [Shadow(blurRadius: 4, color: Colors.black)],
                        ),
                        color: Colors.white,
                        onPressed: _handlePop,
                      ),
                    ),
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }

  Widget _buildMedia(FeedPost post, bool active) {
    switch (post.mediaType) {
      case FeedMediaType.video:
        return FeedVideoLayer(
          url: post.mediaUrl,
          isActive: active,
          muted: _muted,
        );
      case FeedMediaType.image:
      case FeedMediaType.unknown:
        return FeedImageLayer(url: post.mediaUrl);
      case FeedMediaType.pdf:
        return FeedPdfLayer(
          post: post,
          onOpen: () => openPdfUrl(post.mediaUrl),
        );
    }
  }
}

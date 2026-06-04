import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import '../../../core/constants/app_routes.dart';
import '../../../core/utils/app_constants.dart';
import '../../../core/extensions/localization_extension.dart';
import '../../../shared/widgets/common/empty_state_widget.dart';
import '../../../shared/widgets/loaders/jobsahi_loader.dart';
import '../bloc/feed_bloc.dart';
import '../bloc/feed_event.dart';
import '../bloc/feed_state.dart';
import '../models/feed_models.dart';
import '../widgets/feed_media_widgets.dart';

/// Discovery hub: categories, popular videos, latest posts.
class FeedLandingScreen extends StatefulWidget {
  const FeedLandingScreen({super.key});

  @override
  State<FeedLandingScreen> createState() => _FeedLandingScreenState();
}

class _FeedLandingScreenState extends State<FeedLandingScreen> {
  String _searchQuery = '';

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<FeedBloc>().add(const LoadFeedEvent());
    });
  }

  void _openReels(BuildContext context, {int initialIndex = 0}) {
    context.push(
      AppRoutes.feedReelsWith(initialIndex: initialIndex),
    );
  }

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<FeedBloc, FeedState>(
      builder: (context, state) {
        if (state is FeedLoading || state is FeedInitial) {
          return const Center(child: JobsahiLoader());
        }
        if (state is FeedError) {
          return Center(
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    state.message,
                    textAlign: TextAlign.center,
                    style: const TextStyle(color: AppConstants.textSecondaryColor),
                  ),
                  const SizedBox(height: 16),
                  FilledButton(
                    onPressed: () => context.read<FeedBloc>().add(
                          const LoadFeedEvent(forceRefresh: true),
                        ),
                    child: Text(context.l10n.retry),
                  ),
                ],
              ),
            ),
          );
        }
        if (state is! FeedReady) {
          return const SizedBox.shrink();
        }

        final ready = state;
        final latest = [...ready.filteredPosts]
          ..sort(
            (a, b) => (b.createdAt ?? DateTime(1970))
                .compareTo(a.createdAt ?? DateTime(1970)),
          );

        bool matches(FeedPost p) {
          final q = _searchQuery.trim().toLowerCase();
          if (q.isEmpty) return true;
          return p.caption.toLowerCase().contains(q) ||
              (p.categoryName ?? '').toLowerCase().contains(q);
        }

        final popular = ready.popularVideos.where(matches).toList();
        final latestFiltered = latest.where(matches).toList();

        return RefreshIndicator(
          color: AppConstants.primaryColor,
          onRefresh: () async {
            context.read<FeedBloc>().add(const LoadFeedEvent(forceRefresh: true));
            await Future<void>.delayed(const Duration(milliseconds: 400));
          },
          child: CustomScrollView(
            physics: const AlwaysScrollableScrollPhysics(),
            slivers: [
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
                  child: TextField(
                    onChanged: (v) => setState(() => _searchQuery = v),
                    decoration: InputDecoration(
                      hintText: context.l10n.feedSearchHint,
                      prefixIcon: const Icon(
                        Icons.search,
                        color: AppConstants.textSecondaryColor,
                      ),
                      filled: true,
                      fillColor: AppConstants.backgroundColor,
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(22.5),
                        borderSide: const BorderSide(
                          color: AppConstants.borderColor,
                        ),
                      ),
                      enabledBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(22.5),
                        borderSide: const BorderSide(
                          color: AppConstants.borderColor,
                        ),
                      ),
                      contentPadding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 10,
                      ),
                    ),
                  ),
                ),
              ),
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
                  child: Container(
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(AppConstants.borderRadius),
                      gradient: LinearGradient(
                        colors: [
                          AppConstants.primaryColor,
                          AppConstants.primaryColor.withValues(alpha: 0.82),
                        ],
                      ),
                    ),
                    child: Row(
                      children: [
                        Expanded(
                          child: Text(
                            context.l10n.feedDiscoverTitle,
                            style: const TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.w700,
                              fontSize: 17,
                            ),
                          ),
                        ),
                        TextButton.icon(
                          style: TextButton.styleFrom(
                            foregroundColor: AppConstants.primaryColor,
                            backgroundColor: Colors.white,
                          ),
                          onPressed: () => _openReels(context),
                          icon: const Icon(Icons.play_circle_fill_rounded),
                          label: Text(context.l10n.feedWatchNow),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              SliverToBoxAdapter(child: _CategoryChips(ready: ready)),
              if (popular.isNotEmpty)
                SliverToBoxAdapter(
                  child: _SectionTitle(title: context.l10n.feedPopularVideos),
                ),
              if (popular.isNotEmpty)
                SliverToBoxAdapter(
                  child: SizedBox(
                    height: 200,
                    child: ListView.separated(
                      padding: const EdgeInsets.symmetric(horizontal: 16),
                      scrollDirection: Axis.horizontal,
                      itemCount: popular.length,
                      separatorBuilder: (_, __) => const SizedBox(width: 12),
                      itemBuilder: (context, i) {
                        final post = popular[i];
                        final globalIndex =
                            ready.filteredPosts.indexWhere((p) => p.id == post.id);
                        return _HorizontalCard(
                          post: post,
                          onTap: () => _openReels(
                            context,
                            initialIndex: globalIndex >= 0 ? globalIndex : i,
                          ),
                        );
                      },
                    ),
                  ),
                ),
              SliverToBoxAdapter(
                child: _SectionTitle(title: context.l10n.feedLatest),
              ),
              if (latestFiltered.isEmpty)
                SliverFillRemaining(
                  hasScrollBody: false,
                  child: EmptyStateWidget(
                    icon: Icons.video_library_outlined,
                    title: context.l10n.feedEmptyTitle,
                    subtitle: context.l10n.feedEmptySubtitle,
                  ),
                )
              else
                SliverPadding(
                  padding: const EdgeInsets.fromLTRB(16, 0, 16, 100),
                  sliver: SliverGrid(
                    gridDelegate:
                        const SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: 2,
                      mainAxisSpacing: 12,
                      crossAxisSpacing: 12,
                      childAspectRatio: 0.72,
                    ),
                    delegate: SliverChildBuilderDelegate(
                      (context, i) {
                        final post = latestFiltered[i];
                        final idx = ready.filteredPosts.indexWhere(
                          (p) => p.id == post.id,
                        );
                        return _GridCard(
                          post: post,
                          onTap: () => _openReels(
                            context,
                            initialIndex: idx >= 0 ? idx : 0,
                          ),
                        );
                      },
                      childCount: latestFiltered.length,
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

class _SectionTitle extends StatelessWidget {
  final String title;

  const _SectionTitle({required this.title});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
      child: Align(
        alignment: Alignment.centerLeft,
        child: Text(
          title,
          style: AppConstants.subheadingStyle,
        ),
      ),
    );
  }
}

class _CategoryChips extends StatelessWidget {
  final FeedReady ready;

  const _CategoryChips({required this.ready});

  @override
  Widget build(BuildContext context) {
    final selected = ready.selectedCategoryId;
    return SizedBox(
      height: 44,
      child: ListView(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 12),
        children: [
          Padding(
            padding: const EdgeInsets.only(right: 8),
            child: ChoiceChip(
              label: Text(context.l10n.feedCategoryAll),
              selected: selected == null,
              onSelected: (_) {
                context.read<FeedBloc>().add(const SelectFeedCategoryEvent(null));
              },
              selectedColor: AppConstants.primaryColor.withValues(alpha: 0.2),
              labelStyle: TextStyle(
                color: selected == null
                    ? AppConstants.primaryColor
                    : AppConstants.textSecondaryColor,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
          ...ready.categories.map(
            (c) => Padding(
              padding: const EdgeInsets.only(right: 8),
              child: ChoiceChip(
                label: Text(c.name),
                selected: selected == c.id,
                onSelected: (_) {
                  context.read<FeedBloc>().add(SelectFeedCategoryEvent(c.id));
                },
                selectedColor: AppConstants.primaryColor.withValues(alpha: 0.2),
                labelStyle: TextStyle(
                  color: selected == c.id
                      ? AppConstants.primaryColor
                      : AppConstants.textSecondaryColor,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _HorizontalCard extends StatelessWidget {
  final FeedPost post;
  final VoidCallback onTap;

  const _HorizontalCard({required this.post, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.white,
      borderRadius: BorderRadius.circular(AppConstants.borderRadius),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: SizedBox(
          width: 140,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Expanded(
                child: _thumb(post),
              ),
              Padding(
                padding: const EdgeInsets.all(8),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _typeBadgeLight(post.mediaType),
                    const SizedBox(height: 6),
                    Text(
                      post.caption.isNotEmpty ? post.caption : '—',
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                        color: AppConstants.textPrimaryColor,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Row(
                      children: [
                        const Icon(
                          Icons.favorite_border,
                          size: 13,
                          color: AppConstants.textSecondaryColor,
                        ),
                        const SizedBox(width: 3),
                        Text(
                          '${post.likesCount}',
                          style: AppConstants.captionStyle,
                        ),
                        const SizedBox(width: 8),
                        const Icon(
                          Icons.visibility_outlined,
                          size: 13,
                          color: AppConstants.textSecondaryColor,
                        ),
                        const SizedBox(width: 3),
                        Text(
                          '${post.viewsCount}',
                          style: AppConstants.captionStyle,
                        ),
                        const SizedBox(width: 8),
                        const Icon(
                          Icons.comment_outlined,
                          size: 13,
                          color: AppConstants.textSecondaryColor,
                        ),
                        const SizedBox(width: 3),
                        Text(
                          '${post.commentsCount}',
                          style: AppConstants.captionStyle,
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
    );
  }
}

class _GridCard extends StatelessWidget {
  final FeedPost post;
  final VoidCallback onTap;

  const _GridCard({required this.post, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.white,
      borderRadius: BorderRadius.circular(AppConstants.borderRadius),
      clipBehavior: Clip.antiAlias,
      elevation: 1,
      shadowColor: Colors.black12,
      child: InkWell(
        onTap: onTap,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Expanded(
              child: _thumb(post),
            ),
            Padding(
              padding: const EdgeInsets.all(8),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _typeBadgeLight(post.mediaType),
                  const SizedBox(height: 6),
                  Text(
                    post.caption.isNotEmpty ? post.caption : 'Post',
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                      color: AppConstants.textPrimaryColor,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Row(
                    children: [
                      const Icon(
                        Icons.favorite_border,
                        size: 13,
                        color: AppConstants.textSecondaryColor,
                      ),
                      Text(
                        ' ${post.likesCount}',
                        style: AppConstants.captionStyle,
                      ),
                      const SizedBox(width: 8),
                      const Icon(
                        Icons.visibility_outlined,
                        size: 13,
                        color: AppConstants.textSecondaryColor,
                      ),
                      Text(
                        ' ${post.viewsCount}',
                        style: AppConstants.captionStyle,
                      ),
                      const SizedBox(width: 8),
                      const Icon(
                        Icons.comment_outlined,
                        size: 13,
                        color: AppConstants.textSecondaryColor,
                      ),
                      Text(
                        ' ${post.commentsCount}',
                        style: AppConstants.captionStyle,
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

Widget _thumb(FeedPost post) {
  if (post.mediaType == FeedMediaType.video) {
    return FeedVideoThumbnail(url: post.mediaUrl);
  }
  if (post.mediaType == FeedMediaType.image ||
      post.mediaType == FeedMediaType.unknown) {
    return CachedNetworkImage(
      imageUrl: post.mediaUrl,
      fit: BoxFit.cover,
      placeholder: (_, __) => Container(color: AppConstants.backgroundColor),
      errorWidget: (_, __, ___) => Container(
        color: AppConstants.backgroundColor,
        child: const Icon(Icons.perm_media_outlined),
      ),
    );
  }
  return Container(
    color: AppConstants.primaryColor.withValues(alpha: 0.15),
    child: const Icon(
      Icons.picture_as_pdf_rounded,
      size: 48,
      color: AppConstants.primaryColor,
    ),
  );
}

Widget _typeBadge(FeedMediaType t) {
  String label;
  IconData icon;
  switch (t) {
    case FeedMediaType.video:
      label = 'Video';
      icon = Icons.play_arrow_rounded;
      break;
    case FeedMediaType.pdf:
      label = 'PDF';
      icon = Icons.picture_as_pdf;
      break;
    default:
      label = 'Image';
      icon = Icons.image_outlined;
  }
  return Container(
    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
    decoration: BoxDecoration(
      color: Colors.black.withValues(alpha: 0.55),
      borderRadius: BorderRadius.circular(8),
    ),
    child: Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 14, color: Colors.white),
        const SizedBox(width: 4),
        Text(
          label,
          style: const TextStyle(
            color: Colors.white,
            fontSize: 10,
            fontWeight: FontWeight.w600,
          ),
        ),
      ],
    ),
  );
}
Widget _typeBadgeLight(FeedMediaType t) {
  String label;
  IconData icon;
  switch (t) {
    case FeedMediaType.video:
      label = 'Video';
      icon = Icons.play_arrow_rounded;
      break;
    case FeedMediaType.pdf:
      label = 'PDF';
      icon = Icons.picture_as_pdf;
      break;
    default:
      label = 'Image';
      icon = Icons.image_outlined;
  }
  return Container(
    padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 3),
    decoration: BoxDecoration(
      color: AppConstants.primaryColor.withValues(alpha: 0.1),
      borderRadius: BorderRadius.circular(6),
    ),
    child: Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 12, color: AppConstants.primaryColor),
        const SizedBox(width: 4),
        Text(
          label,
          style: const TextStyle(
            color: AppConstants.primaryColor,
            fontSize: 10,
            fontWeight: FontWeight.w700,
          ),
        ),
      ],
    ),
  );
}

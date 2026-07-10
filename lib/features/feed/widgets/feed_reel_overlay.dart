import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../core/utils/app_constants.dart';
import '../bloc/feed_bloc.dart';
import '../bloc/feed_event.dart';
import '../models/feed_models.dart';
import '../utils/feed_share.dart';
import 'feed_comments_bottom_sheet.dart';

/// Right-side actions + bottom caption/meta for one reel page.
class FeedReelOverlay extends StatelessWidget {
  final FeedPost post;
  final bool muted;
  final VoidCallback onToggleMute;

  const FeedReelOverlay({
    super.key,
    required this.post,
    required this.muted,
    required this.onToggleMute,
  });

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Stack(
        children: [
          Positioned(
            right: 8,
            bottom: 24,
            child: Column(
              children: [
                if (post.mediaType == FeedMediaType.video)
                  _circleIcon(
                    icon: muted ? Icons.volume_off_rounded : Icons.volume_up_rounded,
                    label: muted ? 'Sound' : 'Mute',
                    onTap: onToggleMute,
                  ),
                const SizedBox(height: 20),
                _circleIcon(
                  icon: post.likedByMe ? Icons.favorite : Icons.favorite_border,
                  label: _fmt(post.likesCount),
                  color: post.likedByMe ? Colors.redAccent : Colors.white,
                  onTap: () => context.read<FeedBloc>().add(
                        ToggleFeedLikeEvent(post.id),
                      ),
                ),
                const SizedBox(height: 20),
                _circleIcon(
                  icon: Icons.comment_rounded,
                  label: _fmt(post.commentsCount),
                  color: Colors.white,
                  onTap: () {
                    FeedCommentsBottomSheet.show(context, post.id);
                  },
                ),
                const SizedBox(height: 20),
                _circleIcon(
                  icon: post.savedByMe
                      ? Icons.bookmark
                      : Icons.bookmark_border,
                  label: _fmt(post.savesCount),
                  color: post.savedByMe ? AppConstants.primaryColor : Colors.white,
                  onTap: () => context.read<FeedBloc>().add(
                        ToggleFeedSaveEvent(post.id),
                      ),
                ),
                const SizedBox(height: 20),
                _circleIcon(
                  icon: Icons.share_rounded,
                  label: _fmt(post.sharesCount),
                  onTap: () async {
                    await shareFeedPost(post);
                    if (context.mounted) {
                      context.read<FeedBloc>().add(FeedRecordShareEvent(post.id));
                    }
                  },
                ),
              ],
            ),
          ),
          Positioned(
            left: 0,
            right: 64,
            bottom: 24,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  if (post.categoryName != null &&
                      post.categoryName!.trim().isNotEmpty)
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: Colors.black.withValues(alpha: 0.5),
                        borderRadius: BorderRadius.circular(4),
                      ),
                      child: Text(
                        post.categoryName!,
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  if (post.categoryName != null &&
                      post.categoryName!.trim().isNotEmpty)
                    const SizedBox(height: 8),
                  _ExpandableCaption(text: post.caption),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      const Icon(
                        Icons.play_arrow_rounded,
                        size: 16,
                        color: Colors.white,
                        shadows: [Shadow(blurRadius: 4, color: Colors.black)],
                      ),
                      const SizedBox(width: 4),
                      Text(
                        '${_fmt(post.viewsCount)} views',
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 13,
                          shadows: [Shadow(blurRadius: 4, color: Colors.black)],
                        ),
                      ),
                      const SizedBox(width: 14),
                      Text(
                        _mediaLabel(post.mediaType),
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                          shadows: [Shadow(blurRadius: 4, color: Colors.black)],
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  static String _fmt(int n) {
    if (n >= 1000000) return '${(n / 1000000).toStringAsFixed(1)}M';
    if (n >= 1000) return '${(n / 1000).toStringAsFixed(1)}k';
    return '$n';
  }

  static String _mediaLabel(FeedMediaType t) {
    switch (t) {
      case FeedMediaType.video:
        return 'Video';
      case FeedMediaType.image:
        return 'Image';
      case FeedMediaType.pdf:
        return 'PDF';
      case FeedMediaType.unknown:
        return 'Post';
    }
  }

  Widget _circleIcon({
    required IconData icon,
    required String label,
    required VoidCallback onTap,
    Color color = Colors.white,
  }) {
    return Column(
      children: [
        InkWell(
          customBorder: const CircleBorder(),
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.all(8.0),
            child: Icon(
              icon,
              color: color,
              size: 32,
              shadows: const [
                Shadow(blurRadius: 10, color: Colors.black54),
                Shadow(blurRadius: 2, color: Colors.black54),
              ],
            ),
          ),
        ),
        const SizedBox(height: 2),
        Text(
          label,
          style: const TextStyle(
            color: Colors.white,
            fontSize: 12,
            fontWeight: FontWeight.w600,
            shadows: [
              Shadow(blurRadius: 6, color: Colors.black),
              Shadow(blurRadius: 2, color: Colors.black),
            ],
          ),
        ),
      ],
    );
  }
}

class _ExpandableCaption extends StatefulWidget {
  final String text;
  const _ExpandableCaption({required this.text});

  @override
  State<_ExpandableCaption> createState() => _ExpandableCaptionState();
}

class _ExpandableCaptionState extends State<_ExpandableCaption> {
  bool _expanded = false;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () {
        setState(() {
          _expanded = !_expanded;
        });
      },
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            widget.text,
            maxLines: _expanded ? null : 1,
            overflow: _expanded ? null : TextOverflow.ellipsis,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 15,
              height: 1.35,
              fontWeight: FontWeight.w500,
              shadows: [
                Shadow(
                  blurRadius: 6,
                  color: Colors.black,
                ),
              ],
            ),
          ),
          if (!_expanded && widget.text.length > 40)
            Padding(
              padding: const EdgeInsets.only(top: 4),
              child: Text(
                'see more',
                style: TextStyle(
                  color: Colors.white.withValues(alpha: 0.7),
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                  shadows: const [
                    Shadow(blurRadius: 4, color: Colors.black),
                  ],
                ),
              ),
            ),
        ],
      ),
    );
  }
}

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../core/utils/app_constants.dart';
import '../bloc/feed_bloc.dart';
import '../bloc/feed_event.dart';
import '../models/feed_models.dart';
import '../utils/feed_share.dart';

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
            bottom: 110,
            child: Column(
              children: [
                if (post.mediaType == FeedMediaType.video)
                  _circleIcon(
                    icon: muted ? Icons.volume_off_rounded : Icons.volume_up_rounded,
                    label: muted ? 'Sound' : 'Mute',
                    onTap: onToggleMute,
                  ),
                const SizedBox(height: 14),
                _circleIcon(
                  icon: post.likedByMe ? Icons.favorite : Icons.favorite_border,
                  label: _fmt(post.likesCount),
                  color: post.likedByMe ? Colors.redAccent : AppConstants.primaryColor,
                  onTap: () => context.read<FeedBloc>().add(
                        ToggleFeedLikeEvent(post.id),
                      ),
                ),
                const SizedBox(height: 14),
                // _circleIcon(
                //   icon: post.savedByMe ? Icons.bookmark : Icons.bookmark_border,
                //   label: _fmt(post.savesCount),
                //   color: post.savedByMe ? AppConstants.primaryColor : Colors.black87,
                //   onTap: () => context.read<FeedBloc>().add(
                //         ToggleFeedSaveEvent(post.id),
                //       ),
                // ),
                _circleIcon(
                  icon: Icons.comment_rounded,
                  label: '0',
                  color: AppConstants.primaryColor,
                  onTap: () {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text('Comments coming soon'),
                      ),
                    );
                  },
                ),
                const SizedBox(height: 14),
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
              child: Container(
                padding: const EdgeInsets.fromLTRB(12, 10, 12, 10),
                decoration: BoxDecoration(
                  color: Colors.black.withValues(alpha: 0.42),
                  borderRadius: BorderRadius.circular(AppConstants.borderRadius),
                  border: Border.all(color: Colors.white.withValues(alpha: 0.1)),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                  if (post.categoryName != null &&
                      post.categoryName!.trim().isNotEmpty)
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: AppConstants.primaryColor.withValues(alpha: 0.3),
                        borderRadius: BorderRadius.circular(20),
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
                  Text(
                    post.caption,
                    maxLines: 4,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 15,
                      height: 1.35,
                      fontWeight: FontWeight.w500,
                      shadows: [
                        Shadow(
                          blurRadius: 8,
                          color: Colors.black54,
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      Icon(
                        Icons.remove_red_eye_outlined,
                        size: 16,
                        color: Colors.white.withValues(alpha: 0.9),
                      ),
                      const SizedBox(width: 4),
                      Text(
                        '${_fmt(post.viewsCount)} views',
                        style: TextStyle(
                          color: Colors.white.withValues(alpha: 0.9),
                          fontSize: 13,
                        ),
                      ),
                      const SizedBox(width: 14),
                      Text(
                        _mediaLabel(post.mediaType),
                        style: TextStyle(
                          color: Colors.white.withValues(alpha: 0.85),
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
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
        Material(
          color: Colors.white.withValues(alpha: 0.92),
          shape: const CircleBorder(),
          elevation: 1,
          child: InkWell(
            customBorder: const CircleBorder(),
            onTap: onTap,
            child: Padding(
              padding: const EdgeInsets.all(12),
              child: Icon(icon, color: color, size: 26),
            ),
          ),
        ),
        const SizedBox(height: 4),
        Text(
          label,
          style: TextStyle(
            color: Colors.white.withValues(alpha: 0.97),
            fontSize: 11,
            fontWeight: FontWeight.w600,
            shadows: const [
              Shadow(blurRadius: 6, color: Colors.black54),
            ],
          ),
        ),
      ],
    );
  }
}

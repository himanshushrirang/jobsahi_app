import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:video_player/video_player.dart';
import '../../../core/utils/app_constants.dart';
import '../models/feed_models.dart';

/// Full-bleed video layer for reels; plays only when [isActive].
class FeedVideoLayer extends StatefulWidget {
  final String url;
  final bool isActive;
  final bool muted;

  const FeedVideoLayer({
    super.key,
    required this.url,
    required this.isActive,
    this.muted = true,
  });

  @override
  State<FeedVideoLayer> createState() => _FeedVideoLayerState();
}

class _FeedVideoLayerState extends State<FeedVideoLayer> {
  VideoPlayerController? _controller;
  bool _loading = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    _init();
  }

  Future<void> _init() async {
    try {
      final uri = Uri.parse(widget.url);
      final c = VideoPlayerController.networkUrl(uri);
      _controller = c;
      await c.initialize();
      await c.setLooping(true);
      await c.setVolume(widget.muted ? 0 : 1);
      if (!mounted) return;
      setState(() {
        _loading = false;
      });
      if (widget.isActive) {
        await c.play();
      }
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _loading = false;
        _error = e.toString();
      });
    }
  }

  @override
  void didUpdateWidget(covariant FeedVideoLayer oldWidget) {
    super.didUpdateWidget(oldWidget);
    final c = _controller;
    if (c == null || !c.value.isInitialized) return;

    if (oldWidget.muted != widget.muted) {
      c.setVolume(widget.muted ? 0 : 1);
    }

    if (oldWidget.isActive != widget.isActive) {
      if (widget.isActive) {
        c.play();
      } else {
        c.pause();
      }
    }
  }

  @override
  void dispose() {
    _controller?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (_error != null) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Text(
            'Could not load video',
            style: TextStyle(color: Colors.white.withValues(alpha: 0.9)),
            textAlign: TextAlign.center,
          ),
        ),
      );
    }
    final c = _controller;
    if (_loading || c == null || !c.value.isInitialized) {
      return const Center(
        child: CircularProgressIndicator(color: Colors.white),
      );
    }
    return SizedBox.expand(
      child: FittedBox(
        fit: BoxFit.contain,
        child: SizedBox(
          width: c.value.size.width,
          height: c.value.size.height,
          child: VideoPlayer(c),
        ),
      ),
    );
  }
}

/// Image layer for reels — full-screen portrait crop (9:16 style).
class FeedImageLayer extends StatelessWidget {
  final String url;

  const FeedImageLayer({super.key, required this.url});

  @override
  Widget build(BuildContext context) {
    return SizedBox.expand(
      child: ClipRect(
        child: CachedNetworkImage(
          imageUrl: url,
          fit: BoxFit.cover,
          alignment: Alignment.center,
          placeholder: (_, __) => const Center(
            child: CircularProgressIndicator(color: Colors.white),
          ),
          errorWidget: (_, __, ___) => Center(
            child: Icon(
              Icons.broken_image_outlined,
              color: Colors.white.withValues(alpha: 0.85),
              size: 56,
            ),
          ),
          imageBuilder: (context, imageProvider) => Container(
            width: double.infinity,
            height: double.infinity,
            decoration: BoxDecoration(
              image: DecorationImage(
                image: imageProvider,
                fit: BoxFit.cover,
                alignment: Alignment.center,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// PDF placeholder + open action.
class FeedPdfLayer extends StatelessWidget {
  final FeedPost post;
  final VoidCallback onOpen;

  const FeedPdfLayer({
    super.key,
    required this.post,
    required this.onOpen,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      color: AppConstants.primaryColor.withValues(alpha: 0.35),
      child: Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(AppConstants.borderRadius),
                ),
                child: Icon(
                  Icons.picture_as_pdf_rounded,
                  size: 72,
                  color: Colors.white.withValues(alpha: 0.95),
                ),
              ),
              const SizedBox(height: 20),
              Text(
                post.caption.isNotEmpty ? post.caption : 'PDF document',
                maxLines: 3,
                overflow: TextOverflow.ellipsis,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 20),
              FilledButton.icon(
                style: FilledButton.styleFrom(
                  backgroundColor: Colors.white,
                  foregroundColor: AppConstants.primaryColor,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 20,
                    vertical: 12,
                  ),
                ),
                onPressed: onOpen,
                icon: const Icon(Icons.open_in_new_rounded),
                label: const Text('Open PDF'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

Future<void> openPdfUrl(String url) async {
  final uri = Uri.parse(url);
  if (await canLaunchUrl(uri)) {
    await launchUrl(uri, mode: LaunchMode.externalApplication);
  }
}

/// Video thumbnail widget that initializes a VideoPlayer and pauses it at the first frame.
class FeedVideoThumbnail extends StatefulWidget {
  final String url;
  const FeedVideoThumbnail({super.key, required this.url});

  @override
  State<FeedVideoThumbnail> createState() => _FeedVideoThumbnailState();
}

class _FeedVideoThumbnailState extends State<FeedVideoThumbnail> {
  VideoPlayerController? _controller;
  bool _initialized = false;

  @override
  void initState() {
    super.initState();
    _controller = VideoPlayerController.networkUrl(Uri.parse(widget.url))
      ..initialize().then((_) {
        if (mounted) {
          setState(() {
            _initialized = true;
          });
        }
      }).catchError((_) {
        // Handle error silently for thumbnail
      });
  }

  @override
  void dispose() {
    _controller?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (!_initialized || _controller == null) {
      return Container(
        color: AppConstants.backgroundColor,
        child: const Center(
          child: SizedBox(
            width: 24,
            height: 24,
            child: CircularProgressIndicator(strokeWidth: 2),
          ),
        ),
      );
    }
    return SizedBox.expand(
      child: ClipRect(
        child: FittedBox(
          fit: BoxFit.cover,
          child: SizedBox(
            width: _controller!.value.size.width,
            height: _controller!.value.size.height,
            child: VideoPlayer(_controller!),
          ),
        ),
      ),
    );
  }
}

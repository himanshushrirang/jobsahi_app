import 'package:flutter/foundation.dart';
import 'package:share_plus/share_plus.dart';
import 'package:url_launcher/url_launcher.dart';
import '../models/feed_models.dart';

/// Share caption + media link; tries WhatsApp first, then system share sheet.
Future<void> shareFeedPost(FeedPost post) async {
  final text = post.caption.trim().isNotEmpty
      ? '${post.caption.trim()}\n\n${post.mediaUrl}'
      : post.mediaUrl;
  try {
    final wa = Uri.parse(
      'whatsapp://send?text=${Uri.encodeComponent(text)}',
    );
    if (await canLaunchUrl(wa)) {
      await launchUrl(wa, mode: LaunchMode.externalApplication);
      return;
    }
  } catch (e, st) {
    debugPrint('WhatsApp share fallback: $e\n$st');
  }
  await Share.share(text);
}

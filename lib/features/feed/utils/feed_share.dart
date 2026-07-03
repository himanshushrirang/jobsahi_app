import 'package:flutter/foundation.dart';
import 'package:share_plus/share_plus.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../../core/constants/app_routes.dart';
import '../models/feed_models.dart';
import 'feed_share_codec.dart';

/// Base URL matching Android App Links / iOS Universal Links configuration.
/// Format: https://jobsahi.com/feed/post/{encodedId}
/// Opens the app directly on this post if installed,
/// or falls back to the browser if the app is not installed.
String feedPostShareLink(String postId) =>
    'https://jobsahi.com${AppRoutes.feedPostWith(encodeFeedShareId(postId))}';

/// Remove #hashtags from the caption and tidy leftover whitespace.
String _stripHashtags(String caption) {
  return caption
      .replaceAll(RegExp(r'#[^\s#]+'), '')
      .replaceAll(RegExp(r'[ \t]{2,}'), ' ')
      .replaceAll(RegExp(r'\n{3,}'), '\n\n')
      .trim();
}

/// Share caption (without tags) + app link; tries WhatsApp first,
/// then system share sheet.
Future<void> shareFeedPost(FeedPost post) async {
  final link = feedPostShareLink(post.id);
  final caption = _stripHashtags(post.caption);
  final buffer = StringBuffer();
  if (caption.isNotEmpty) {
    buffer.writeln(caption);
    buffer.writeln();
  }
  buffer.writeln('📱 *Watch on Jobsahi:*');
  buffer.writeln(link);
  buffer.writeln();
  buffer.write('_Download the Jobsahi app for more opportunities_');
  final text = buffer.toString();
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

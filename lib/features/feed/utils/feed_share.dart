import 'package:flutter/foundation.dart';
import 'package:share_plus/share_plus.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../../core/constants/app_routes.dart';
import '../models/feed_models.dart';
import 'feed_share_codec.dart';

/// Web URL for shared feed posts (App Links / Universal Links).
String feedPostWebShareLink(String postId) =>
    'https://jobsahi.com${AppRoutes.feedPostWith(encodeFeedShareId(postId))}';

/// Custom-scheme deep link that opens the Jobsahi app directly.
/// Uses an empty host (`jobsahi:///feed/post/...`) so GoRouter receives
/// the full `/feed/post/{token}` path.
String feedPostAppDeepLink(String postId) =>
    'jobsahi:/${AppRoutes.feedPostWith(encodeFeedShareId(postId))}';

/// Primary share link: app deep link first, web URL as fallback.
String feedPostShareLink(String postId) => feedPostAppDeepLink(postId);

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
  final appLink = feedPostAppDeepLink(post.id);
  final webLink = feedPostWebShareLink(post.id);
  final caption = _stripHashtags(post.caption);
  final buffer = StringBuffer();
  if (caption.isNotEmpty) {
    buffer.writeln(caption);
    buffer.writeln();
  }
  buffer.writeln('📱 *Watch on Jobsahi:*');
  buffer.writeln(appLink);
  buffer.writeln();
  buffer.writeln('Or open in browser:');
  buffer.writeln(webLink);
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

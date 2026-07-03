import 'dart:convert';

/// Obfuscates feed post ids in share links so the raw numeric id is not
/// visible (e.g. `/feed/post/v1e30` instead of `/feed/post/14`).
///
/// Note: this hides the id from casual viewers; it is not cryptographic
/// security. Encode and decode both happen inside the app.
const String _shareIdKey = 'JobsahiFeed2026';
const String _tokenPrefix = 'v1';

String encodeFeedShareId(String postId) {
  final keyBytes = utf8.encode(_shareIdKey);
  final idBytes = utf8.encode(postId);
  final mixed = List<int>.generate(
    idBytes.length,
    (i) => idBytes[i] ^ keyBytes[i % keyBytes.length],
  );
  final b64 = base64UrlEncode(mixed).replaceAll('=', '');
  return '$_tokenPrefix$b64';
}

/// Decode a share token back to the post id. Plain numeric ids (legacy
/// links) and unrecognized tokens are returned unchanged.
String decodeFeedShareId(String token) {
  if (RegExp(r'^\d+$').hasMatch(token)) return token;
  if (!token.startsWith(_tokenPrefix)) return token;
  try {
    var b64 = token.substring(_tokenPrefix.length);
    while (b64.length % 4 != 0) {
      b64 += '=';
    }
    final mixed = base64Url.decode(b64);
    final keyBytes = utf8.encode(_shareIdKey);
    final idBytes = List<int>.generate(
      mixed.length,
      (i) => mixed[i] ^ keyBytes[i % keyBytes.length],
    );
    return utf8.decode(idBytes);
  } catch (_) {
    return token;
  }
}

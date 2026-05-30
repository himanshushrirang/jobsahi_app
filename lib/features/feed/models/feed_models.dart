import 'package:equatable/equatable.dart';

String? _readString(Map<String, dynamic> json, List<String> keys) {
  for (final k in keys) {
    final v = json[k];
    if (v != null && '$v'.isNotEmpty) return '$v';
  }
  return null;
}

bool? _readBoolLoose(dynamic v) {
  if (v == null) return null;
  if (v is bool) return v;
  if (v is num) return v != 0;
  final s = v.toString().trim().toLowerCase();
  if (s.isEmpty) return null;
  if (s == '1' || s == 'true' || s == 'yes' || s == 'y') return true;
  if (s == '0' || s == 'false' || s == 'no' || s == 'n') return false;
  return null;
}

/// Media type for feed posts (aligned with admin uploads).
enum FeedMediaType { image, video, pdf, unknown }

FeedMediaType feedMediaTypeFromString(String? raw) {
  if (raw == null || raw.isEmpty) return FeedMediaType.unknown;
  final s = raw.toLowerCase().trim();
  if (s.contains('video') || s == 'mp4' || s == 'mov') {
    return FeedMediaType.video;
  }
  if (s.contains('pdf') || s == 'application/pdf') {
    return FeedMediaType.pdf;
  }
  if (s.contains('image') ||
      s.contains('photo') ||
      s == 'jpg' ||
      s == 'jpeg' ||
      s == 'png' ||
      s == 'webp') {
    return FeedMediaType.image;
  }
  return FeedMediaType.unknown;
}

/// Infer media type from file extension when [media_type] is missing.
FeedMediaType feedMediaTypeFromUrl(String? url) {
  if (url == null || url.isEmpty) return FeedMediaType.unknown;
  final lower = url.split('?').first.toLowerCase();
  if (lower.endsWith('.pdf')) return FeedMediaType.pdf;
  if (lower.endsWith('.mp4') ||
      lower.endsWith('.mov') ||
      lower.endsWith('.webm') ||
      lower.endsWith('.m4v')) {
    return FeedMediaType.video;
  }
  if (lower.endsWith('.jpg') ||
      lower.endsWith('.jpeg') ||
      lower.endsWith('.png') ||
      lower.endsWith('.gif') ||
      lower.endsWith('.webp')) {
    return FeedMediaType.image;
  }
  return FeedMediaType.unknown;
}

/// Single feed item for student consumption.
class FeedPost extends Equatable {
  final String id;
  final String mediaUrl;
  final FeedMediaType mediaType;
  final String caption;
  final String? categoryId;
  final String? categoryName;
  final bool isActive;
  final int likesCount;
  final int savesCount;
  final int sharesCount;
  final int viewsCount;
  final int commentsCount;
  final DateTime? createdAt;
  final bool likedByMe;
  final bool savedByMe;

  const FeedPost({
    required this.id,
    required this.mediaUrl,
    required this.mediaType,
    this.caption = '',
    this.categoryId,
    this.categoryName,
    this.isActive = true,
    this.likesCount = 0,
    this.savesCount = 0,
    this.sharesCount = 0,
    this.viewsCount = 0,
    this.commentsCount = 0,
    this.createdAt,
    this.likedByMe = false,
    this.savedByMe = false,
  });

  FeedPost copyWith({
    String? id,
    String? mediaUrl,
    FeedMediaType? mediaType,
    String? caption,
    String? categoryId,
    String? categoryName,
    bool? isActive,
    int? likesCount,
    int? savesCount,
    int? sharesCount,
    int? viewsCount,
    int? commentsCount,
    DateTime? createdAt,
    bool? likedByMe,
    bool? savedByMe,
  }) {
    return FeedPost(
      id: id ?? this.id,
      mediaUrl: mediaUrl ?? this.mediaUrl,
      mediaType: mediaType ?? this.mediaType,
      caption: caption ?? this.caption,
      categoryId: categoryId ?? this.categoryId,
      categoryName: categoryName ?? this.categoryName,
      isActive: isActive ?? this.isActive,
      likesCount: likesCount ?? this.likesCount,
      savesCount: savesCount ?? this.savesCount,
      sharesCount: sharesCount ?? this.sharesCount,
      viewsCount: viewsCount ?? this.viewsCount,
      commentsCount: commentsCount ?? this.commentsCount,
      createdAt: createdAt ?? this.createdAt,
      likedByMe: likedByMe ?? this.likedByMe,
      savedByMe: savedByMe ?? this.savedByMe,
    );
  }

  factory FeedPost.fromJson(Map<String, dynamic> json) {
    final id =
        _readString(json, ['id', 'feed_id', 'post_id', 'feed_post_id']) ?? '';
    final mediaUrl = _readString(json, [
      'media_url',
      'mediaUrl',
      'url',
      'file_url',
      'video_url',
      'image_url',
    ]) ?? '';

    final typeRaw = _readString(json, [
      'media_type',
      'mediaType',
      'type',
      'mime_type',
    ]);
    var mediaType = feedMediaTypeFromString(typeRaw);
    if (mediaType == FeedMediaType.unknown && mediaUrl.isNotEmpty) {
      mediaType = feedMediaTypeFromUrl(mediaUrl);
    }

    final active = _boolAny(json, ['is_active', 'isActive', 'active']) ?? true;
    final interaction =
        (json['interaction'] is Map<String, dynamic>)
            ? json['interaction'] as Map<String, dynamic>
            : (json['user_interaction'] is Map<String, dynamic>)
            ? json['user_interaction'] as Map<String, dynamic>
            : (json['meta'] is Map<String, dynamic>)
            ? json['meta'] as Map<String, dynamic>
            : null;

    return FeedPost(
      id: id,
      mediaUrl: mediaUrl,
      mediaType: mediaType,
      caption: _readString(json, ['caption', 'title', 'description']) ?? '',
      categoryId: _readString(json, ['category_id', 'categoryId']),
      categoryName:
          _readString(json, ['category_name', 'categoryName', 'category']),
      isActive: active,
      likesCount:
          _intAny(json, ['likes_count', 'like_count', 'likesCount', 'likes']) ??
          0,
      savesCount:
          _intAny(json, ['saves_count', 'save_count', 'savesCount', 'saves']) ??
          0,
      sharesCount: _intAny(
            json,
            ['shares_count', 'share_count', 'sharesCount', 'shares'],
          ) ??
          0,
      viewsCount:
          _intAny(json, ['views_count', 'view_count', 'viewsCount', 'views']) ??
          0,
      commentsCount:
          _intAny(json, ['comments_count', 'comment_count', 'commentsCount', 'comments']) ??
          0,
      createdAt: _parseDate(
        _readString(json, ['created_at', 'createdAt', 'date']),
      ),
      likedByMe:
          _boolAny(json, [
            'liked_by_me',
            'liked',
            'is_liked',
            'likedByMe',
            'user_liked',
            'has_liked',
            'liked_status',
            'like_status',
          ]) ??
          _readBoolLoose(interaction?['liked']) ??
          _readBoolLoose(interaction?['is_liked']) ??
          _readBoolLoose(interaction?['like_status']) ??
          false,
      savedByMe:
          _boolAny(json, [
            'saved_by_me',
            'saved',
            'is_saved',
            'savedByMe',
            'user_saved',
            'has_saved',
            'saved_status',
            'save_status',
            'bookmarked',
          ]) ??
          _readBoolLoose(interaction?['saved']) ??
          _readBoolLoose(interaction?['is_saved']) ??
          _readBoolLoose(interaction?['save_status']) ??
          false,
    );
  }

  static int? _intAny(Map<String, dynamic> json, List<String> keys) {
    for (final k in keys) {
      final v = json[k];
      if (v == null) continue;
      if (v is int) return v;
      return int.tryParse(v.toString());
    }
    return null;
  }

  static bool? _boolAny(Map<String, dynamic> json, List<String> keys) {
    for (final k in keys) {
      final v = json[k];
      if (v == null) continue;
      if (v is bool) return v;
      final s = v.toString().toLowerCase();
      if (s == '1' || s == 'true' || s == 'yes' || s == 'y') return true;
      if (s == '0' || s == 'false' || s == 'no' || s == 'n') return false;
    }
    return null;
  }

  static DateTime? _parseDate(String? raw) {
    if (raw == null || raw.isEmpty) return null;
    return DateTime.tryParse(raw);
  }

  @override
  List<Object?> get props => [
        id,
        mediaUrl,
        mediaType,
        caption,
        categoryId,
        categoryName,
        isActive,
        likesCount,
        savesCount,
        sharesCount,
        viewsCount,
        commentsCount,
        createdAt,
        likedByMe,
        savedByMe,
      ];
}

/// Category for filtering feed content.
class FeedCategory extends Equatable {
  final String id;
  final String name;

  const FeedCategory({required this.id, required this.name});

  factory FeedCategory.fromJson(Map<String, dynamic> json) {
    return FeedCategory(
      id: _readString(json, ['id', 'category_id']) ?? '',
      name: _readString(json, ['name', 'title', 'category_name']) ?? '',
    );
  }

  @override
  List<Object?> get props => [id, name];
}

/// Comment for a feed post.
class FeedComment extends Equatable {
  final int id;
  final String comment;
  final String? fullName;
  final String? profileImage;
  final DateTime? createdAt;

  const FeedComment({
    required this.id,
    required this.comment,
    this.fullName,
    this.profileImage,
    this.createdAt,
  });

  factory FeedComment.fromJson(Map<String, dynamic> json) {
    return FeedComment(
      id: int.tryParse(json['id']?.toString() ?? '') ?? 0,
      comment: _readString(json, ['comment', 'text', 'content']) ?? '',
      fullName: _readString(json, ['full_name', 'name', 'student_name']),
      profileImage: _readString(json, ['profile_image', 'avatar', 'image']),
      createdAt: FeedPost._parseDate(_readString(json, ['created_at', 'createdAt', 'date'])),
    );
  }

  @override
  List<Object?> get props => [id, comment, fullName, profileImage, createdAt];
}

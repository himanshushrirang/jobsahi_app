import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../../core/utils/app_constants.dart';
import '../../../shared/services/app_preferences.dart';
import '../../../shared/services/api_service.dart';
import '../models/feed_models.dart';

List<Map<String, dynamic>>? _extractObjectList(Map<String, dynamic> json) {
  const listKeys = ['data', 'posts', 'feed', 'items', 'records', 'categories'];

  for (final k in listKeys) {
    final v = json[k];
    if (v is List) {
      return v
          .map((e) => e is Map<String, dynamic> ? e : <String, dynamic>{})
          .toList();
    }
  }

  return null;
}

List<Map<String, dynamic>>? _extractCommentsList(Map<String, dynamic> json) {
  final direct = json['comments'];
  if (direct is List) {
    return direct
        .map((e) => e is Map<String, dynamic> ? e : <String, dynamic>{})
        .toList();
  }

  final data = json['data'];
  if (data is Map<String, dynamic>) {
    final nested = data['comments'];
    if (nested is List) {
      return nested
          .map((e) => e is Map<String, dynamic> ? e : <String, dynamic>{})
          .toList();
    }
  }

  return null;
}

bool _responseSuccess(Map<String, dynamic> json) {
  final st = json['status'];
  if (st is bool) return st;

  final s = json['success'];
  if (s is bool) return s;
  if (s is int) return s == 1;
  if (s is String) return s == '1' || s.toLowerCase() == 'true';

  return true;
}

bool _interactionSucceeded(Map<String, dynamic>? data) {
  if (data == null) return false;
  return _responseSuccess(data);
}

abstract class FeedRepository {
  Future<List<FeedComment>> fetchComments(String postId);

  Future<void> addComment(String postId, String comment);

  Future<List<FeedPost>> fetchSavedFeeds();

  Future<List<FeedPost>> fetchPosts({int page, int limit, String? categoryId});

  /// Fetch a single post by id (used for shared post deep links).
  Future<FeedPost?> fetchPostById(String postId);

  Future<List<FeedCategory>> fetchCategories();

  Future<FeedPost?> toggleLike(String postId, {required bool currentlyLiked});

  Future<FeedPost?> toggleSave(String postId, {required bool currentlySaved});

  Future<void> recordView(String postId);

  Future<void> recordShare(String postId);
}

class FeedRepositoryImpl implements FeedRepository {
  FeedRepositoryImpl({required ApiService apiService}) : _api = apiService;

  final ApiService _api;
  final AppPreferences _prefs = AppPreferences.instance;

  Future<String> _cacheKey(String type) async {
    final userId = await _prefs.getUserId();
    final safeUser = (userId == null || userId.isEmpty) ? 'guest' : userId;
    return 'feed_${type}_ids_$safeUser';
  }

  Future<Set<String>> _readCachedIds(String type) async {
    final sp = await SharedPreferences.getInstance();
    final key = await _cacheKey(type);
    final raw = sp.getStringList(key) ?? const <String>[];
    return raw.toSet();
  }

  Future<void> _writeCachedIds(String type, Set<String> ids) async {
    final sp = await SharedPreferences.getInstance();
    final key = await _cacheKey(type);
    await sp.setStringList(key, ids.toList());
  }

  Future<List<FeedPost>> _applyInteractionCache(List<FeedPost> posts) async {
    final likedIds = await _readCachedIds('liked');
    final savedIds = await _readCachedIds('saved');

    return posts.map((p) {
      final liked = p.likedByMe || likedIds.contains(p.id);
      final saved = p.savedByMe || savedIds.contains(p.id);

      return p.copyWith(likedByMe: liked, savedByMe: saved);
    }).toList();
  }

  Future<void> _cacheToggle({
    required String type,
    required String postId,
    required bool active,
  }) async {
    final ids = await _readCachedIds(type);

    if (active) {
      ids.add(postId);
    } else {
      ids.remove(postId);
    }

    await _writeCachedIds(type, ids);
  }

  @override
  Future<List<FeedPost>> fetchPosts({
    int page = 1,
    int limit = 50,
    String? categoryId,
  }) async {
    final query = <String, dynamic>{
      'page': page,
      'limit': limit,
      if (categoryId != null && categoryId.isNotEmpty)
        'category_id': categoryId,
    };

    final response = await _api.get(
      AppConstants.getFeedPostsEndpoint,
      queryParameters: query,
    );

    final data = ApiService.tryParseMap(response.data);
    if (data == null) {
      throw Exception('Invalid feed response');
    }

    final list = _extractObjectList(data);

    if (list == null) {
      if (!_responseSuccess(data)) {
        throw Exception(data['message']?.toString() ?? 'Failed to load feed');
      }
      return [];
    }

    final posts = list
        .map(FeedPost.fromJson)
        .where((p) => p.isActive && p.mediaUrl.isNotEmpty)
        .toList();

    return _applyInteractionCache(posts);
  }

  @override
  Future<FeedPost?> fetchPostById(String postId) async {
    try {
      final response = await _api.get(
        AppConstants.getFeedPostsEndpoint,
        queryParameters: {'post_id': postId},
      );

      final data = ApiService.tryParseMap(response.data);
      if (data == null) return null;

      final list = _extractObjectList(data);

      if (list == null || list.isEmpty) return null;

      final posts = list
          .map(FeedPost.fromJson)
          .where((p) => p.id == postId && p.isActive && p.mediaUrl.isNotEmpty)
          .toList();

      if (posts.isEmpty) return null;

      final cached = await _applyInteractionCache(posts);
      return cached.first;
    } catch (e) {
      debugPrint('fetchPostById error: $e');
      return null;
    }
  }

  @override
  Future<List<FeedCategory>> fetchCategories() async {
    try {
      final response = await _api.get(AppConstants.getFeedCategoriesEndpoint);

      final data = ApiService.tryParseMap(response.data);
      if (data == null) {
        return [];
      }

      final list = _extractObjectList(data);

      if (list == null) return [];

      return list
          .map(FeedCategory.fromJson)
          .where((c) => c.id.isNotEmpty && c.name.isNotEmpty)
          .toList();
    } catch (e) {
      debugPrint('fetchCategories error: $e');
      return [];
    }
  }

  @override
  Future<FeedPost?> toggleLike(
    String postId, {
    required bool currentlyLiked,
  }) async {
    try {
      final response = await _api.post(
        AppConstants.feedLikeEndpoint,
        data: {
          'feed_post_id': postId,
          'feed_id': postId,
          'post_id': postId,
          'liked': !currentlyLiked,
        },
      );

      await _cacheToggle(
        type: 'liked',
        postId: postId,
        active: !currentlyLiked,
      );

      final data = ApiService.tryParseMap(response.data);

      if (data != null && _interactionSucceeded(data)) {
        final inner = data['data'];
        if (inner is Map<String, dynamic>) {
          return FeedPost.fromJson(inner);
        }
        return null;
      }

      await _cacheToggle(
        type: 'liked',
        postId: postId,
        active: currentlyLiked,
      );
      return null;
    } catch (e) {
      debugPrint('toggleLike error: $e');
      return null;
    }
  }

  @override
  Future<FeedPost?> toggleSave(
    String postId, {
    required bool currentlySaved,
  }) async {
    try {
      final response = await _api.post(
        AppConstants.feedSaveEndpoint,
        data: {
          'feed_post_id': postId,
          'feed_id': postId,
          'post_id': postId,
          'saved': !currentlySaved,
        },
      );

      final data = ApiService.tryParseMap(response.data);

      if (data != null && _interactionSucceeded(data)) {
        await _cacheToggle(
          type: 'saved',
          postId: postId,
          active: !currentlySaved,
        );

        final inner = data['data'];
        if (inner is Map<String, dynamic>) {
          return FeedPost.fromJson(inner);
        }
        return null;
      }

      return null;
    } catch (e) {
      debugPrint('toggleSave error: $e');
      return null;
    }
  }

  @override
  Future<void> recordView(String postId) async {
    try {
      await _api.post(
        AppConstants.feedViewEndpoint,
        data: {'feed_post_id': postId, 'feed_id': postId, 'post_id': postId},
      );
    } catch (e) {
      debugPrint('recordView error: $e');
    }
  }

  @override
  Future<void> recordShare(String postId) async {
    try {
      await _api.post(
        AppConstants.feedShareEndpoint,
        data: {'feed_post_id': postId, 'feed_id': postId, 'post_id': postId},
      );
    } catch (e) {
      debugPrint('recordShare error: $e');
    }
  }

  @override
  Future<List<FeedComment>> fetchComments(String postId) async {
<<<<<<< HEAD
    try {
      final response = await _api.get(
        AppConstants.feedCommentsEndpoint,
        queryParameters: {'post_id': postId},
      );

      final data = ApiService.tryParseMap(response.data);
      if (data == null) {
        throw Exception('Invalid comments response');
      }

      if (!_responseSuccess(data)) {
        throw Exception(
          data['message']?.toString() ?? 'Failed to load comments',
        );
      }

      final commentsData = _extractCommentsList(data);
      if (commentsData == null) return [];

      return commentsData.map(FeedComment.fromJson).toList();
    } catch (e) {
      debugPrint('fetchComments error: $e');
      rethrow;
=======
    final response = await _api.get(
      AppConstants.feedCommentsEndpoint,
      queryParameters: {
        'post_id': postId,
      },
    );

    final data = response.data;

    if (data is! Map<String, dynamic>) {
      throw Exception('Invalid comments response');
>>>>>>> b1411ddbf527092e0bcb609ed6b4ad07d570459d
    }

    if (!_responseSuccess(data)) {
      throw Exception(data['message']?.toString() ?? 'Failed to load comments');
    }

    final commentsData = data['comments'];

    if (commentsData is! List) return [];

    return commentsData
        .whereType<Map<String, dynamic>>()
        .map(FeedComment.fromJson)
        .toList();
  }

  @override
  Future<void> addComment(String postId, String comment) async {
    final studentId = await _prefs.getUserId();
<<<<<<< HEAD
    if (studentId == null || studentId.isEmpty) {
      throw Exception('Please log in to comment');
=======

    if (studentId == null || studentId.isEmpty) {
      throw Exception('Please sign in again to post a comment');
>>>>>>> b1411ddbf527092e0bcb609ed6b4ad07d570459d
    }

    final response = await _api.post(
      AppConstants.addFeedCommentEndpoint,
      data: {
        'post_id': postId,
<<<<<<< HEAD
        'feed_post_id': postId,
        'student_id': studentId,
        'comment': comment.trim(),
      },
    );

    final data = ApiService.tryParseMap(response.data);
    if (data == null || !_responseSuccess(data)) {
      throw Exception(
        data?['message']?.toString() ?? 'Failed to add comment',
      );
=======
        'student_id': studentId,
        'comment': comment,
      },
    );

    final data = response.data;

    if (data is Map<String, dynamic> && !_responseSuccess(data)) {
      throw Exception(data['message']?.toString() ?? 'Failed to add comment');
>>>>>>> b1411ddbf527092e0bcb609ed6b4ad07d570459d
    }
  }

  @override
  Future<List<FeedPost>> fetchSavedFeeds() async {
    try {
      final response = await _api.get(AppConstants.getSavedFeedPostsEndpoint);

      final data = response.data;

      debugPrint('SAVED FEED RESPONSE: $data');

      if (data is! Map<String, dynamic>) {
        return [];
      }

      final list = _extractObjectList(data);

      if (list == null) {
        return [];
      }

      final posts = list
          .map((e) => FeedPost.fromJson(e))
          .where((p) => p.mediaUrl.isNotEmpty)
          .toList();

      return _applyInteractionCache(posts);
    } catch (e) {
      debugPrint('fetchSavedFeeds error: $e');
      return [];
    }
  }
}

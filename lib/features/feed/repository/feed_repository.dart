import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../../core/utils/app_constants.dart';
import '../../../shared/services/app_preferences.dart';
import '../../../shared/services/api_service.dart';
import '../models/feed_models.dart';

/// Parses a JSON map that may wrap lists under different keys.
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

bool _responseSuccess(Map<String, dynamic> json) {
  final st = json['status'];
  if (st is bool) return st;
  final s = json['success'];
  if (s is bool) return s;
  if (s is int) return s == 1;
  if (s is String) return s == '1' || s.toLowerCase() == 'true';
  return true;
}

/// Feed data access — wired to PHP endpoints under [AppConstants.baseUrl].
abstract class FeedRepository {
  Future<List<FeedPost>> fetchPosts({
    int page,
    int limit,
    String? categoryId,
  });

  Future<List<FeedCategory>> fetchCategories();

  /// Toggle like — backend may return updated counts.
  Future<FeedPost?> toggleLike(String postId, {required bool currentlyLiked});

  /// Toggle save / bookmark.
  Future<FeedPost?> toggleSave(String postId, {required bool currentlySaved});

  /// Record a view impression (fire-and-forget friendly).
  Future<void> recordView(String postId);

  /// Optional: notify server of a share for analytics.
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
    try {
      final query = <String, dynamic>{
        'page': page,
        'limit': limit,
        if (categoryId != null && categoryId.isNotEmpty)
          'category_id': categoryId,
      };

      final Response response = await _api.get(
        AppConstants.getFeedPostsEndpoint,
        queryParameters: query,
      );

      final data = response.data;
      if (data is! Map<String, dynamic>) {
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
    } catch (e, st) {
      debugPrint('🔴 fetchPosts: $e\n$st');
      rethrow;
    }
  }

  @override
  Future<List<FeedCategory>> fetchCategories() async {
    try {
      final Response response = await _api.get(
        AppConstants.getFeedCategoriesEndpoint,
      );

      final data = response.data;
      if (data is! Map<String, dynamic>) {
        return [];
      }

      final list = _extractObjectList(data);
      if (list == null) return [];

      return list
          .map(FeedCategory.fromJson)
          .where((c) => c.id.isNotEmpty && c.name.isNotEmpty)
          .toList();
    } catch (e, st) {
      debugPrint('🔴 fetchCategories (optional): $e\n$st');
      return [];
    }
  }

  @override
  Future<FeedPost?> toggleLike(String postId, {required bool currentlyLiked}) async {
    try {
      final Response response = await _api.post(
        AppConstants.feedLikeEndpoint,
        data: {
          'feed_post_id': postId,
          'feed_id': postId,
          'post_id': postId,
          'liked': !currentlyLiked,
        },
      );
      final data = response.data;
      await _cacheToggle(type: 'liked', postId: postId, active: !currentlyLiked);
      if (data is Map<String, dynamic>) {
        final inner = data['data'];
        if (inner is Map<String, dynamic>) {
          return FeedPost.fromJson(inner);
        }
      }
      return null;
    } catch (e, st) {
      debugPrint('🔴 toggleLike (TODO verify endpoint): $e\n$st');
      return null;
    }
  }

  @override
  Future<FeedPost?> toggleSave(String postId, {required bool currentlySaved}) async {
    try {
      final Response response = await _api.post(
        AppConstants.feedSaveEndpoint,
        data: {
          'feed_post_id': postId,
          'feed_id': postId,
          'post_id': postId,
          'saved': !currentlySaved,
        },
      );
      final data = response.data;
      await _cacheToggle(type: 'saved', postId: postId, active: !currentlySaved);
      if (data is Map<String, dynamic>) {
        final inner = data['data'];
        if (inner is Map<String, dynamic>) {
          return FeedPost.fromJson(inner);
        }
      }
      return null;
    } catch (e, st) {
      debugPrint('🔴 toggleSave (TODO verify endpoint): $e\n$st');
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
    } catch (e, st) {
      debugPrint('🔴 recordView (optional): $e\n$st');
    }
  }

  @override
  Future<void> recordShare(String postId) async {
    try {
      await _api.post(
        AppConstants.feedShareEndpoint,
        data: {'feed_post_id': postId, 'feed_id': postId, 'post_id': postId},
      );
    } catch (e, st) {
      debugPrint('🔴 recordShare (optional): $e\n$st');
    }
  }
}

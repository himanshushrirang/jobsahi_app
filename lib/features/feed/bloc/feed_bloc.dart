import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../shared/services/api_service.dart';
import '../models/feed_models.dart';
import '../repository/feed_repository.dart';
import 'feed_event.dart';
import 'feed_state.dart';
import 'package:flutter/foundation.dart';

int _engagementScore(FeedPost p) {
  return p.likesCount * 3 + p.viewsCount + p.sharesCount * 2;
}

List<FeedPost> _popularFrom(List<FeedPost> source) {
  final videos = source
      .where((p) => p.mediaType == FeedMediaType.video)
      .toList();
  final pool = videos.isNotEmpty ? videos : source;
  final sorted = [...pool]
    ..sort((a, b) => _engagementScore(b).compareTo(_engagementScore(a)));
  return sorted.take(12).toList();
}

List<FeedPost> _applyCategory(List<FeedPost> all, String? categoryId) {
  if (categoryId == null || categoryId.isEmpty) return all;
  return all
      .where((p) => p.categoryId == categoryId || p.categoryName == categoryId)
      .toList();
}

class FeedBloc extends Bloc<FeedEvent, FeedState> {
  FeedBloc({required FeedRepository feedRepository})
    : _repo = feedRepository,
      super(const FeedInitial()) {
    on<LoadFeedEvent>(_onLoad);
    on<EnsureFeedPostEvent>(_onEnsurePost);
    on<SelectFeedCategoryEvent>(_onSelectCategory);
    on<ToggleFeedLikeEvent>(_onToggleLike);
    on<ToggleFeedSaveEvent>(_onToggleSave);
    on<FeedRecordViewEvent>(_onRecordView);
    on<FeedRecordShareEvent>(_onRecordShare);
    on<FeedRecordCommentEvent>(_onRecordComment);
    on<LoadSavedFeedsEvent>(_onLoadSavedFeeds);
  }

  final FeedRepository _repo;

  Future<void> _onLoad(LoadFeedEvent event, Emitter<FeedState> emit) async {
    final prev = state;
    final keepCategory = prev is FeedReady ? prev.selectedCategoryId : null;

    if (!event.forceRefresh && prev is FeedReady) {
      emit(prev.copyWith(isRefreshing: true));
    } else {
      emit(const FeedLoading());
    }

    try {
      final results = await Future.wait([
        _repo.fetchPosts(page: 1, limit: 80),
        _repo.fetchCategories(),
      ]);
      final posts = results[0] as List<FeedPost>;
      final categories = results[1] as List<FeedCategory>;

      final filtered = _applyCategory(posts, keepCategory);
      emit(
        FeedReady(
          allPosts: posts,
          filteredPosts: filtered,
          categories: categories,
          selectedCategoryId: keepCategory,
          popularVideos: _popularFrom(filtered),
          viewRecordedIds: prev is FeedReady ? prev.viewRecordedIds : {},
          isRefreshing: false,
        ),
      );
    } catch (e, st) {
      debugPrint('FEED LOAD ERROR: $e');
      debugPrint(st.toString());
      if (prev is FeedReady) {
        emit(prev.copyWith(isRefreshing: false));
      } else {
        emit(FeedError(ApiService.feedErrorMessage(e)));
      }
    }
  }

  /// Make sure a shared post (deep link) is loaded and visible: fetch it by
  /// id if missing, then clear any category filter so it can be shown.
  Future<void> _onEnsurePost(
    EnsureFeedPostEvent event,
    Emitter<FeedState> emit,
  ) async {
    if (state is! FeedReady) return;
    var ready = state as FeedReady;

    if (!ready.allPosts.any((p) => p.id == event.postId)) {
      final post = await _repo.fetchPostById(event.postId);
      if (post == null) return;
      if (state is! FeedReady) return;
      ready = state as FeedReady;
      if (!ready.allPosts.any((p) => p.id == event.postId)) {
        ready = ready.copyWith(allPosts: [post, ...ready.allPosts]);
      }
    }

    emit(
      FeedReady(
        allPosts: ready.allPosts,
        filteredPosts: ready.allPosts,
        savedFeeds: ready.savedFeeds,
        categories: ready.categories,
        selectedCategoryId: null,
        popularVideos: _popularFrom(ready.allPosts),
        viewRecordedIds: ready.viewRecordedIds,
        isRefreshing: false,
      ),
    );
  }

  Future<void> _onSelectCategory(
    SelectFeedCategoryEvent event,
    Emitter<FeedState> emit,
  ) async {
    if (state is! FeedReady) return;
    final current = state as FeedReady;

    emit(current.copyWith(isRefreshing: true));

    try {
      final posts = await _repo.fetchPosts(
        page: 1,
        limit: 80,
        categoryId: event.categoryId,
      );
      emit(
        FeedReady(
          allPosts: posts,
          filteredPosts: posts,
          categories: current.categories,
          selectedCategoryId: event.categoryId,
          popularVideos: _popularFrom(posts),
          viewRecordedIds: current.viewRecordedIds,
          isRefreshing: false,
        ),
      );
    } catch (e) {
      if (event.categoryId == null || event.categoryId!.isEmpty) {
        emit(
          FeedError(
            'Could not refresh feed: ${ApiService.feedErrorMessage(e)}',
          ),
        );
        return;
      }
      final filtered = _applyCategory(current.allPosts, event.categoryId);
      emit(
        current.copyWith(
          filteredPosts: filtered,
          selectedCategoryId: event.categoryId,
          popularVideos: _popularFrom(filtered),
          isRefreshing: false,
        ),
      );
    }
  }

  Future<void> _onToggleLike(
    ToggleFeedLikeEvent event,
    Emitter<FeedState> emit,
  ) async {
    if (state is! FeedReady) return;
    final ready = state as FeedReady;

    FeedPost patch(FeedPost p) {
      if (p.id != event.postId) return p;
      final liked = !p.likedByMe;
      return p.copyWith(
        likedByMe: liked,
        likesCount: liked
            ? p.likesCount + 1
            : (p.likesCount > 0 ? p.likesCount - 1 : 0),
      );
    }

    final optimistic = ready.copyWith(
      allPosts: ready.allPosts.map(patch).toList(),
      filteredPosts: ready.filteredPosts.map(patch).toList(),
      popularVideos: ready.popularVideos.map(patch).toList(),
    );
    emit(optimistic);

    FeedPost? original;
    for (final p in ready.allPosts) {
      if (p.id == event.postId) {
        original = p;
        break;
      }
    }
    if (original == null) {
      for (final p in ready.filteredPosts) {
        if (p.id == event.postId) {
          original = p;
          break;
        }
      }
    }
    if (original == null) return;
    await _repo.toggleLike(event.postId, currentlyLiked: original.likedByMe);
  }

  Future<void> _onToggleSave(
    ToggleFeedSaveEvent event,
    Emitter<FeedState> emit,
  ) async {
    if (state is! FeedReady) return;
    final ready = state as FeedReady;

    FeedPost patch(FeedPost p) {
      if (p.id != event.postId) return p;
      final saved = !p.savedByMe;
      return p.copyWith(
        savedByMe: saved,
        savesCount: saved
            ? p.savesCount + 1
            : (p.savesCount > 0 ? p.savesCount - 1 : 0),
      );
    }

    emit(
      ready.copyWith(
        allPosts: ready.allPosts.map(patch).toList(),
        filteredPosts: ready.filteredPosts.map(patch).toList(),
        popularVideos: ready.popularVideos.map(patch).toList(),
      ),
    );

    FeedPost? original;
    for (final p in ready.allPosts) {
      if (p.id == event.postId) {
        original = p;
        break;
      }
    }
    if (original == null) {
      for (final p in ready.filteredPosts) {
        if (p.id == event.postId) {
          original = p;
          break;
        }
      }
    }
    if (original == null) return;
    final snapshot = original;
    final result = await _repo.toggleSave(
      event.postId,
      currentlySaved: snapshot.savedByMe,
    );
    if (result != null || state is! FeedReady) return;

    final reverted = state as FeedReady;
    FeedPost revert(FeedPost p) {
      if (p.id != event.postId) return p;
      return p.copyWith(
        savedByMe: snapshot.savedByMe,
        savesCount: snapshot.savesCount,
      );
    }

    emit(
      reverted.copyWith(
        allPosts: reverted.allPosts.map(revert).toList(),
        filteredPosts: reverted.filteredPosts.map(revert).toList(),
        popularVideos: reverted.popularVideos.map(revert).toList(),
      ),
    );
  }

  Future<void> _onRecordView(
    FeedRecordViewEvent event,
    Emitter<FeedState> emit,
  ) async {
    if (state is! FeedReady) return;
    final ready = state as FeedReady;
    if (ready.viewRecordedIds.contains(event.postId)) return;

    final nextIds = {...ready.viewRecordedIds, event.postId};
    FeedPost bump(FeedPost p) {
      if (p.id != event.postId) return p;
      return p.copyWith(viewsCount: p.viewsCount + 1);
    }

    emit(
      ready.copyWith(
        viewRecordedIds: nextIds,
        allPosts: ready.allPosts.map(bump).toList(),
        filteredPosts: ready.filteredPosts.map(bump).toList(),
        popularVideos: ready.popularVideos.map(bump).toList(),
      ),
    );

    await _repo.recordView(event.postId);
  }

  Future<void> _onRecordShare(
    FeedRecordShareEvent event,
    Emitter<FeedState> emit,
  ) async {
    await _repo.recordShare(event.postId);
    if (state is! FeedReady) return;
    final ready = state as FeedReady;
    FeedPost bump(FeedPost p) {
      if (p.id != event.postId) return p;
      return p.copyWith(sharesCount: p.sharesCount + 1);
    }

    emit(
      ready.copyWith(
        allPosts: ready.allPosts.map(bump).toList(),
        filteredPosts: ready.filteredPosts.map(bump).toList(),
        popularVideos: ready.popularVideos.map(bump).toList(),
      ),
    );
  }

  Future<void> _onRecordComment(
    FeedRecordCommentEvent event,
    Emitter<FeedState> emit,
  ) async {
    if (state is! FeedReady) return;
    final ready = state as FeedReady;
    FeedPost bump(FeedPost p) {
      if (p.id != event.postId) return p;
      return p.copyWith(commentsCount: p.commentsCount + 1);
    }

    emit(
      ready.copyWith(
        allPosts: ready.allPosts.map(bump).toList(),
        filteredPosts: ready.filteredPosts.map(bump).toList(),
        popularVideos: ready.popularVideos.map(bump).toList(),
      ),
    );
  }

  Future<void> _onLoadSavedFeeds(
    LoadSavedFeedsEvent event,
    Emitter<FeedState> emit,
  ) async {
    emit(const FeedLoading());

    try {
      final savedFeeds = await _repo.fetchSavedFeeds();

      emit(
        FeedReady(
          allPosts: savedFeeds,
          filteredPosts: savedFeeds,
          categories: const [],
          selectedCategoryId: null,
          popularVideos: savedFeeds,
          viewRecordedIds: {},
          isRefreshing: false,
          savedFeeds: savedFeeds,
        ),
      );
    } catch (e) {
      emit(FeedError(ApiService.feedErrorMessage(e)));
    }
  }
}

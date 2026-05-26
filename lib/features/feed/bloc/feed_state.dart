import 'package:equatable/equatable.dart';
import '../models/feed_models.dart';

abstract class FeedState extends Equatable {
  const FeedState();

  @override
  List<Object?> get props => [];
}

class FeedInitial extends FeedState {
  const FeedInitial();
}

class FeedLoading extends FeedState {
  const FeedLoading();
}

class FeedReady extends FeedState {
  /// Full list from last fetch (used when category = All).
  final List<FeedPost> allPosts;

  /// Posts shown for current category filter.
  final List<FeedPost> filteredPosts;
  final List<FeedPost> savedFeeds;

  final List<FeedCategory> categories;

  /// `null` = All categories.
  final String? selectedCategoryId;

  /// Derived: video-first, sorted by engagement.
  final List<FeedPost> popularVideos;

  final Set<String> viewRecordedIds;

  final bool isRefreshing;

  const FeedReady({
    required this.allPosts,
    required this.filteredPosts,
    required this.categories,
    required this.selectedCategoryId,
    required this.popularVideos,
    required this.viewRecordedIds,
    this.isRefreshing = false,
    this.savedFeeds = const [],
  });

  FeedReady copyWith({
    List<FeedPost>? allPosts,
    List<FeedPost>? filteredPosts,
    List<FeedPost>? savedFeeds,
    List<FeedCategory>? categories,
    String? selectedCategoryId,
    List<FeedPost>? popularVideos,
    Set<String>? viewRecordedIds,
    bool? isRefreshing,
  }) {
    return FeedReady(
      allPosts: allPosts ?? this.allPosts,
      filteredPosts: filteredPosts ?? this.filteredPosts,
      savedFeeds: savedFeeds ?? this.savedFeeds,
      categories: categories ?? this.categories,
      selectedCategoryId: selectedCategoryId ?? this.selectedCategoryId,
      popularVideos: popularVideos ?? this.popularVideos,
      viewRecordedIds: viewRecordedIds ?? this.viewRecordedIds,
      isRefreshing: isRefreshing ?? this.isRefreshing,
    );
  }

  @override
  List<Object?> get props => [
    allPosts,
    filteredPosts,
    savedFeeds,
    categories,
    selectedCategoryId,
    popularVideos,
    viewRecordedIds,
    isRefreshing,
  ];
}

class FeedError extends FeedState {
  final String message;

  const FeedError(this.message);

  @override
  List<Object?> get props => [message];
}

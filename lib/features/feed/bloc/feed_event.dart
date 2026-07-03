import 'package:equatable/equatable.dart';

abstract class FeedEvent extends Equatable {
  const FeedEvent();

  @override
  List<Object?> get props => [];
}

class LoadFeedEvent extends FeedEvent {
  final bool forceRefresh;

  const LoadFeedEvent({this.forceRefresh = false});

  @override
  List<Object?> get props => [forceRefresh];
}

/// Filter by category — `null` means All.
class SelectFeedCategoryEvent extends FeedEvent {
  final String? categoryId;

  const SelectFeedCategoryEvent(this.categoryId);

  @override
  List<Object?> get props => [categoryId];
}

/// Ensure a specific post (opened via shared deep link) is present and
/// visible in the feed; fetches it by id if it isn't already loaded.
class EnsureFeedPostEvent extends FeedEvent {
  final String postId;

  const EnsureFeedPostEvent(this.postId);

  @override
  List<Object?> get props => [postId];
}

class ToggleFeedLikeEvent extends FeedEvent {
  final String postId;

  const ToggleFeedLikeEvent(this.postId);

  @override
  List<Object?> get props => [postId];
}

class ToggleFeedSaveEvent extends FeedEvent {
  final String postId;

  const ToggleFeedSaveEvent(this.postId);

  @override
  List<Object?> get props => [postId];
}

/// When a reel is visible long enough, record view once per session load.
class FeedRecordViewEvent extends FeedEvent {
  final String postId;

  const FeedRecordViewEvent(this.postId);

  @override
  List<Object?> get props => [postId];
}

class FeedRecordShareEvent extends FeedEvent {
  final String postId;

  const FeedRecordShareEvent(this.postId);

  @override
  List<Object?> get props => [postId];
}

class FeedRecordCommentEvent extends FeedEvent {
  final String postId;

  const FeedRecordCommentEvent(this.postId);

  @override
  List<Object?> get props => [postId];
}

class LoadSavedFeedsEvent extends FeedEvent {}
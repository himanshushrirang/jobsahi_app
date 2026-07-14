import 'package:flutter_bloc/flutter_bloc.dart';
import '../repository/feed_repository.dart';
import 'feed_comments_state.dart';
import '../models/feed_models.dart';

class FeedCommentsCubit extends Cubit<FeedCommentsState> {
  final FeedRepository _repository;
  final String _postId;

  FeedCommentsCubit({
    required FeedRepository repository,
    required String postId,
  })  : _repository = repository,
        _postId = postId,
        super(FeedCommentsLoading()) {
    loadComments();
  }

  Future<void> loadComments() async {
    emit(FeedCommentsLoading());
    try {
      final comments = await _repository.fetchComments(_postId);
      emit(FeedCommentsLoaded(comments: comments));
    } catch (e) {
      emit(FeedCommentsError('Failed to load comments: $e'));
    }
  }

  /// Posts [commentText] and returns whether it reached the server, so the
  /// caller only bumps the post's comment count on a real success.
  Future<bool> addComment(String commentText) async {
    final currentState = state;
    if (currentState is! FeedCommentsLoaded) return false;

    final text = commentText.trim();
    if (text.isEmpty) return false;

    emit(FeedCommentsLoaded(
      comments: currentState.comments,
      isAddingComment: true,
    ));

    try {
      await _repository.addComment(_postId, text);
      // Fetch fresh comments after adding to get the new comment with user details
      final newComments = await _repository.fetchComments(_postId);
      emit(FeedCommentsLoaded(comments: newComments));
      return true;
    } catch (e) {
      // Keep the loaded list on screen; only report that the post failed.
      emit(FeedCommentsLoaded(
        comments: currentState.comments,
        addError: _messageFor(e),
      ));
      return false;
    }
  }

  String _messageFor(Object e) {
    final raw = e is Exception ? e.toString() : 'Something went wrong';
    return raw.replaceFirst('Exception: ', '');
  }
}

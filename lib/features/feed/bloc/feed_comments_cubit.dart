import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../shared/services/api_service.dart';
import '../repository/feed_repository.dart';
import 'feed_comments_state.dart';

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
      emit(FeedCommentsError(ApiService.feedErrorMessage(e)));
    }
  }

<<<<<<< HEAD
  Future<void> addComment(String commentText) async {
    if (state is! FeedCommentsLoaded) return;

    final currentState = state as FeedCommentsLoaded;
    if (commentText.trim().isEmpty) return;

    emit(currentState.copyWith(isAddingComment: true, clearSubmitError: true));

    try {
      await _repository.addComment(_postId, commentText);
=======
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
>>>>>>> b1411ddbf527092e0bcb609ed6b4ad07d570459d
      final newComments = await _repository.fetchComments(_postId);
      emit(FeedCommentsLoaded(comments: newComments));
      return true;
    } catch (e) {
<<<<<<< HEAD
      emit(
        currentState.copyWith(
          isAddingComment: false,
          submitError: ApiService.feedErrorMessage(e),
        ),
      );
=======
      // Keep the loaded list on screen; only report that the post failed.
      emit(FeedCommentsLoaded(
        comments: currentState.comments,
        addError: _messageFor(e),
      ));
      return false;
>>>>>>> b1411ddbf527092e0bcb609ed6b4ad07d570459d
    }
  }

  String _messageFor(Object e) {
    final raw = e is Exception ? e.toString() : 'Something went wrong';
    return raw.replaceFirst('Exception: ', '');
  }
}

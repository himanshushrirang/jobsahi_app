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

  /// Posts [commentText] and returns whether it reached the server, so the
  /// caller only bumps the post's comment count on a real success.
  Future<bool> addComment(String commentText) async {
    if (state is! FeedCommentsLoaded) return false;

    final currentState = state as FeedCommentsLoaded;
    final text = commentText.trim();
    if (text.isEmpty) return false;

    emit(currentState.copyWith(isAddingComment: true, clearSubmitError: true));

    try {
      await _repository.addComment(_postId, text);
      // Fetch fresh comments after adding to get the new comment with user details
      final newComments = await _repository.fetchComments(_postId);
      emit(FeedCommentsLoaded(comments: newComments));
      return true;
    } catch (e) {
      final msg = ApiService.feedErrorMessage(e);
      emit(
        currentState.copyWith(
          isAddingComment: false,
          submitError: msg,
          addError: msg,
        ),
      );
      return false;
    }
  }
}

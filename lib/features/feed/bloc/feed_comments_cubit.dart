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

  Future<void> addComment(String commentText) async {
    if (state is! FeedCommentsLoaded) return;

    final currentState = state as FeedCommentsLoaded;
    if (commentText.trim().isEmpty) return;

    emit(currentState.copyWith(isAddingComment: true, clearSubmitError: true));

    try {
      await _repository.addComment(_postId, commentText);
      final newComments = await _repository.fetchComments(_postId);
      emit(FeedCommentsLoaded(comments: newComments, isAddingComment: false));
    } catch (e) {
      emit(
        currentState.copyWith(
          isAddingComment: false,
          submitError: ApiService.feedErrorMessage(e),
        ),
      );
    }
  }
}

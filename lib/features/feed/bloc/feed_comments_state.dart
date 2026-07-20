import 'package:equatable/equatable.dart';
import '../models/feed_models.dart';

abstract class FeedCommentsState extends Equatable {
  const FeedCommentsState();

  @override
  List<Object?> get props => [];
}

class FeedCommentsLoading extends FeedCommentsState {}

class FeedCommentsLoaded extends FeedCommentsState {
  final List<FeedComment> comments;
  final bool isAddingComment;

  /// Set when posting a comment failed. The already-loaded [comments] stay
  /// visible; the sheet surfaces this once and then it is cleared.
  final String? addError;

  const FeedCommentsLoaded({
    required this.comments,
    this.isAddingComment = false,
    this.addError,
  });

  FeedCommentsLoaded copyWith({
    List<FeedComment>? comments,
    bool? isAddingComment,
    String? addError,
    bool clearAddError = false,
  }) {
    return FeedCommentsLoaded(
      comments: comments ?? this.comments,
      isAddingComment: isAddingComment ?? this.isAddingComment,
      addError: clearAddError ? null : (addError ?? this.addError),
    );
  }

  @override
  List<Object?> get props => [comments, isAddingComment, addError];
}

class FeedCommentsError extends FeedCommentsState {
  final String message;

  const FeedCommentsError(this.message);

  @override
  List<Object?> get props => [message];
}

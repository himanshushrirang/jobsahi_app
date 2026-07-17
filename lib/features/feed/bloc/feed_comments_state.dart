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
  final String? submitError;

  /// Set when posting a comment failed. The already-loaded [comments] stay
  /// visible; the sheet surfaces this once and then it is cleared.
  final String? addError;

  const FeedCommentsLoaded({
    required this.comments,
    this.isAddingComment = false,
<<<<<<< HEAD
    this.submitError,
  });

  FeedCommentsLoaded copyWith({
    List<FeedComment>? comments,
    bool? isAddingComment,
    String? submitError,
    bool clearSubmitError = false,
  }) {
    return FeedCommentsLoaded(
      comments: comments ?? this.comments,
      isAddingComment: isAddingComment ?? this.isAddingComment,
      submitError:
          clearSubmitError ? null : (submitError ?? this.submitError),
    );
  }

  @override
  List<Object?> get props => [comments, isAddingComment, submitError];
=======
    this.addError,
  });

  @override
  List<Object?> get props => [comments, isAddingComment, addError];
>>>>>>> b1411ddbf527092e0bcb609ed6b4ad07d570459d
}

class FeedCommentsError extends FeedCommentsState {
  final String message;

  const FeedCommentsError(this.message);

  @override
  List<Object?> get props => [message];
}

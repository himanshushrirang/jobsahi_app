import 'package:equatable/equatable.dart';
import '../models/feed_models.dart';

abstract class FeedCommentsState extends Equatable {
  const FeedCommentsState();

  @override
  List<Object> get props => [];
}

class FeedCommentsLoading extends FeedCommentsState {}

class FeedCommentsLoaded extends FeedCommentsState {
  final List<FeedComment> comments;
  final bool isAddingComment;

  const FeedCommentsLoaded({
    required this.comments,
    this.isAddingComment = false,
  });

  FeedCommentsLoaded copyWith({
    List<FeedComment>? comments,
    bool? isAddingComment,
  }) {
    return FeedCommentsLoaded(
      comments: comments ?? this.comments,
      isAddingComment: isAddingComment ?? this.isAddingComment,
    );
  }

  @override
  List<Object> get props => [comments, isAddingComment];
}

class FeedCommentsError extends FeedCommentsState {
  final String message;

  const FeedCommentsError(this.message);

  @override
  List<Object> get props => [message];
}

import 'package:equatable/equatable.dart';
import '../models/notice_popup.dart';

abstract class NoticeState extends Equatable {
  const NoticeState();

  @override
  List<Object?> get props => [];
}

class NoticeInitial extends NoticeState {}

class NoticeLoading extends NoticeState {}

class NoticeLoaded extends NoticeState {
  final NoticePopup? notice;
  const NoticeLoaded(this.notice);

  @override
  List<Object?> get props => [notice];
}

class NoticeError extends NoticeState {
  final String message;
  const NoticeError(this.message);

  @override
  List<Object?> get props => [message];
}

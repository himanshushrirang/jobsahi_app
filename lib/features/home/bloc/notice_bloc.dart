import 'dart:math';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../shared/services/api_service.dart';
import 'notice_event.dart';
import 'notice_state.dart';

class NoticeBloc extends Bloc<NoticeEvent, NoticeState> {
  final ApiService _apiService = ApiService();
  final Random _random = Random();

  NoticeBloc() : super(NoticeInitial()) {
    on<LoadActiveNoticeEvent>(_onLoadActiveNotice);
  }

  Future<void> _onLoadActiveNotice(
    LoadActiveNoticeEvent event,
    Emitter<NoticeState> emit,
  ) async {
    emit(NoticeLoading());
    try {
      final notices = await _apiService.getActiveNotices();
      if (notices.isEmpty) {
        emit(const NoticeLoaded(null));
        return;
      }
      final randomNotice = notices[_random.nextInt(notices.length)];
      emit(NoticeLoaded(randomNotice));
    } catch (e) {
      emit(NoticeError(e.toString()));
    }
  }
}

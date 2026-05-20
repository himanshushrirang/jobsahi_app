import 'dart:math';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../models/notice_popup.dart';
import '../../../shared/services/api_service.dart';
import 'notice_event.dart';
import 'notice_state.dart';

class NoticeBloc extends Bloc<NoticeEvent, NoticeState> {
  final ApiService _apiService = ApiService();
  final Random _random = Random();
  final Set<String> _shownNoticeKeys = <String>{};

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

      // Remove stale keys when active notice set changes.
      final activeKeys = notices.map((notice) => notice.dedupeKey).toSet();
      _shownNoticeKeys.removeWhere((key) => !activeKeys.contains(key));

      List<NoticePopup> candidates = notices
          .where((notice) => !_shownNoticeKeys.contains(notice.dedupeKey))
          .toList();

      // All active notices are already shown once, start a fresh cycle.
      if (candidates.isEmpty) {
        _shownNoticeKeys.clear();
        candidates = List<NoticePopup>.from(notices);
      }

      final randomNotice = candidates[_random.nextInt(candidates.length)];
      _shownNoticeKeys.add(randomNotice.dedupeKey);
      emit(NoticeLoaded(randomNotice));
    } catch (e) {
      emit(NoticeError(e.toString()));
    }
  }
}

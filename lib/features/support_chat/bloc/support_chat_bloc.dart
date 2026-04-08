import 'package:bloc/bloc.dart';
import 'package:equatable/equatable.dart';
import '../models/support_message.dart';
import '../models/support_thread.dart';
import '../repository/support_chat_repository.dart';

abstract class SupportChatEvent extends Equatable {
  const SupportChatEvent();

  @override
  List<Object?> get props => [];
}

class LoadSupportChatEvent extends SupportChatEvent {
  const LoadSupportChatEvent();
}

class SendSupportMessageEvent extends SupportChatEvent {
  final String message;
  const SendSupportMessageEvent(this.message);

  @override
  List<Object?> get props => [message];
}

abstract class SupportChatState extends Equatable {
  const SupportChatState();

  @override
  List<Object?> get props => [];
}

class SupportChatInitial extends SupportChatState {
  const SupportChatInitial();
}

class SupportChatLoading extends SupportChatState {
  const SupportChatLoading();
}

class SupportChatLoaded extends SupportChatState {
  final SupportThread thread;
  final List<SupportMessage> messages;
  final bool isSending;

  const SupportChatLoaded({
    required this.thread,
    required this.messages,
    this.isSending = false,
  });

  SupportChatLoaded copyWith({
    SupportThread? thread,
    List<SupportMessage>? messages,
    bool? isSending,
  }) {
    return SupportChatLoaded(
      thread: thread ?? this.thread,
      messages: messages ?? this.messages,
      isSending: isSending ?? this.isSending,
    );
  }

  @override
  List<Object?> get props => [thread, messages, isSending];
}

class SupportChatError extends SupportChatState {
  final String message;
  const SupportChatError(this.message);

  @override
  List<Object?> get props => [message];
}

class SupportChatBloc extends Bloc<SupportChatEvent, SupportChatState> {
  final SupportChatRepository _repository;

  SupportChatBloc({required SupportChatRepository repository})
      : _repository = repository,
        super(const SupportChatInitial()) {
    on<LoadSupportChatEvent>(_onLoad);
    on<SendSupportMessageEvent>(_onSend);
  }

  Future<void> _onLoad(
    LoadSupportChatEvent event,
    Emitter<SupportChatState> emit,
  ) async {
    final current = state;
    if (current is! SupportChatLoaded) {
      emit(const SupportChatLoading());
    }
    try {
      final (thread, messages) = await _repository.getStudentThread();
      await _repository.markRead(threadId: thread.id);
      emit(SupportChatLoaded(thread: thread, messages: messages));
    } catch (e) {
      emit(SupportChatError(e.toString()));
    }
  }

  Future<void> _onSend(
    SendSupportMessageEvent event,
    Emitter<SupportChatState> emit,
  ) async {
    final current = state;
    if (current is! SupportChatLoaded) return;
    final text = event.message.trim();
    if (text.isEmpty) return;

    emit(current.copyWith(isSending: true));
    try {
      await _repository.sendMessage(threadId: current.thread.id, message: text);
      final (thread, messages) = await _repository.getStudentThread();
      emit(SupportChatLoaded(thread: thread, messages: messages, isSending: false));
    } catch (e) {
      emit(SupportChatError(e.toString()));
      emit(current.copyWith(isSending: false));
    }
  }
}

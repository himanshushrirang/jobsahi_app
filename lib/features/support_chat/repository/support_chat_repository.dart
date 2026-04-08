import '../../../shared/services/api_service.dart';
import '../models/support_message.dart';
import '../models/support_thread.dart';

abstract class SupportChatRepository {
  Future<(SupportThread, List<SupportMessage>)> getStudentThread();
  Future<void> sendMessage({required int threadId, required String message});
  Future<void> markRead({required int threadId});
}

class SupportChatRepositoryImpl implements SupportChatRepository {
  final ApiService _apiService;

  SupportChatRepositoryImpl({required ApiService apiService})
      : _apiService = apiService;

  @override
  Future<(SupportThread, List<SupportMessage>)> getStudentThread() async {
    final response = await _apiService.getStudentSupportThread();
    final data = response['data'] as Map<String, dynamic>? ?? {};
    final threadMap = data['thread'] as Map<String, dynamic>? ?? {};
    final messagesRaw = data['messages'] as List<dynamic>? ?? [];

    final thread = SupportThread.fromJson(threadMap);
    final messages = messagesRaw
        .whereType<Map>()
        .map((e) => SupportMessage.fromJson(Map<String, dynamic>.from(e)))
        .toList();

    return (thread, messages);
  }

  @override
  Future<void> sendMessage({required int threadId, required String message}) async {
    await _apiService.sendSupportMessage(threadId: threadId, message: message);
  }

  @override
  Future<void> markRead({required int threadId}) async {
    await _apiService.markSupportMessagesRead(threadId: threadId);
  }
}

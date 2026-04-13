class SupportMessage {
  final int id;
  final int threadId;
  final int senderUserId;
  final String senderRole;
  final String messageType;
  final String message;
  final String? readAt;
  final String createdAt;

  const SupportMessage({
    required this.id,
    required this.threadId,
    required this.senderUserId,
    required this.senderRole,
    required this.messageType,
    required this.message,
    required this.createdAt,
    this.readAt,
  });

  factory SupportMessage.fromJson(Map<String, dynamic> json) {
    return SupportMessage(
      id: int.tryParse(json['id']?.toString() ?? '') ?? 0,
      threadId: int.tryParse(json['thread_id']?.toString() ?? '') ?? 0,
      senderUserId: int.tryParse(json['sender_user_id']?.toString() ?? '') ?? 0,
      senderRole: json['sender_role']?.toString() ?? '',
      messageType: json['message_type']?.toString() ?? 'user',
      message: json['message']?.toString() ?? '',
      readAt: json['read_at']?.toString(),
      createdAt: json['created_at']?.toString() ?? '',
    );
  }
}

class SupportThread {
  final int id;
  final int studentUserId;
  final int? assignedAdminUserId;
  final String status;
  final String phase;
  final String? escalationReason;
  final int botFallbackCount;
  final String? subject;
  final String lastMessageAt;

  const SupportThread({
    required this.id,
    required this.studentUserId,
    required this.status,
    required this.phase,
    required this.botFallbackCount,
    required this.lastMessageAt,
    this.assignedAdminUserId,
    this.subject,
    this.escalationReason,
  });

  factory SupportThread.fromJson(Map<String, dynamic> json) {
    return SupportThread(
      id: int.tryParse(json['id']?.toString() ?? '') ?? 0,
      studentUserId: int.tryParse(json['student_user_id']?.toString() ?? '') ?? 0,
      assignedAdminUserId: int.tryParse(
        json['assigned_admin_user_id']?.toString() ?? '',
      ),
      status: json['status']?.toString() ?? 'open',
      phase: json['phase']?.toString() ?? 'bot',
      escalationReason: json['escalation_reason']?.toString(),
      botFallbackCount: int.tryParse(json['bot_fallback_count']?.toString() ?? '') ?? 0,
      subject: json['subject']?.toString(),
      lastMessageAt: json['last_message_at']?.toString() ?? '',
    );
  }
}

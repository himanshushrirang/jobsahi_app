import 'package:flutter/material.dart';
import '../../../shared/widgets/common/top_snackbar.dart';
import '../models/institute_models.dart';
import '../services/institute_api_service.dart';

class InstituteAlertsScreen extends StatefulWidget {
  const InstituteAlertsScreen({super.key});

  @override
  State<InstituteAlertsScreen> createState() => _InstituteAlertsScreenState();
}

class _InstituteAlertsScreenState extends State<InstituteAlertsScreen> {
  final InstituteApiService _apiService = InstituteApiService();
  List<InstituteAlert> _alerts = [];
  bool _isLoading = true;
  bool _isMarkingAll = false;

  @override
  void initState() {
    super.initState();
    _loadAlerts();
  }

  Future<void> _loadAlerts() async {
    setState(() => _isLoading = true);
    final list = await _apiService.getAlertsTyped();
    if (mounted) {
      setState(() {
        _alerts = list;
        _isLoading = false;
      });
    }
  }

  Future<void> _handleMarkRead(InstituteAlert alert) async {
    if (alert.isRead) return;
    final res = await _apiService.markAlertRead(alert.id);
    if (mounted && (res['status'] == true || res['success'] == true)) {
      _loadAlerts();
    }
  }

  Future<void> _handleMarkAllRead() async {
    if (_alerts.every((a) => a.isRead)) {
      TopSnackBar.showInfo(context, message: 'All alerts are already read');
      return;
    }
    setState(() => _isMarkingAll = true);
    final res = await _apiService.markAllAlertsRead();
    if (mounted) {
      setState(() => _isMarkingAll = false);
      if (res['status'] == true || res['success'] == true) {
        TopSnackBar.showSuccess(context, message: 'All alerts marked as read');
        _loadAlerts();
      } else {
        TopSnackBar.showError(context, message: res['message'] ?? 'Failed to mark all as read');
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final unreadCount = _alerts.where((a) => !a.isRead).length;

    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFC),
      appBar: AppBar(
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Automated Drive Alerts',
              style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18, color: Color(0xFF0F172A)),
            ),
            if (unreadCount > 0)
              Text(
                '$unreadCount unread notifications',
                style: const TextStyle(fontSize: 11, color: Color(0xFF5C9A24), fontWeight: FontWeight.w600),
              ),
          ],
        ),
        backgroundColor: Colors.white,
        elevation: 0,
        iconTheme: const IconThemeData(color: Color(0xFF0F172A)),
        actions: [
          if (_alerts.isNotEmpty)
            TextButton(
              onPressed: _isMarkingAll ? null : _handleMarkAllRead,
              child: _isMarkingAll
                  ? const SizedBox(width: 14, height: 14, child: CircularProgressIndicator(strokeWidth: 2, color: Color(0xFF5C9A24)))
                  : const Text(
                      'Mark all read',
                      style: TextStyle(color: Color(0xFF5C9A24), fontWeight: FontWeight.bold, fontSize: 13),
                    ),
            ),
          IconButton(
            icon: const Icon(Icons.refresh, color: Color(0xFF64748B)),
            onPressed: _loadAlerts,
          ),
        ],
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator(color: Color(0xFF5C9A24)))
          : _alerts.isEmpty
              ? Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Container(
                        width: 64,
                        height: 64,
                        decoration: BoxDecoration(
                          color: const Color(0xFF5C9A24).withValues(alpha: 0.1),
                          shape: BoxShape.circle,
                        ),
                        child: const Icon(Icons.notifications_none, size: 36, color: Color(0xFF5C9A24)),
                      ),
                      const SizedBox(height: 14),
                      const Text(
                        'No Automated Alerts',
                        style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Color(0xFF0F172A)),
                      ),
                      const SizedBox(height: 6),
                      const Padding(
                        padding: EdgeInsets.symmetric(horizontal: 32),
                        child: Text(
                          'All campus drive notifications and student alerts are up to date.',
                          textAlign: TextAlign.center,
                          style: TextStyle(fontSize: 12, color: Color(0xFF64748B)),
                        ),
                      ),
                    ],
                  ),
                )
              : ListView.builder(
                  padding: const EdgeInsets.all(16),
                  itemCount: _alerts.length,
                  itemBuilder: (context, index) {
                    final alert = _alerts[index];
                    final isUnread = !alert.isRead;

                    return Container(
                      margin: const EdgeInsets.only(bottom: 10),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(
                          color: isUnread ? const Color(0xFF5C9A24).withValues(alpha: 0.4) : const Color(0xFFE2E8F0),
                          width: isUnread ? 1.5 : 1,
                        ),
                      ),
                      child: InkWell(
                        onTap: () => _handleMarkRead(alert),
                        borderRadius: BorderRadius.circular(14),
                        child: Padding(
                          padding: const EdgeInsets.all(14),
                          child: Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              CircleAvatar(
                                backgroundColor: isUnread
                                    ? const Color(0xFF5C9A24).withValues(alpha: 0.15)
                                    : const Color(0xFFF1F5F9),
                                child: Icon(
                                  Icons.notifications_active_outlined,
                                  size: 20,
                                  color: isUnread ? const Color(0xFF5C9A24) : const Color(0xFF94A3B8),
                                ),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Row(
                                      children: [
                                        Expanded(
                                          child: Text(
                                            alert.title,
                                            style: TextStyle(
                                              fontWeight: isUnread ? FontWeight.bold : FontWeight.w600,
                                              fontSize: 14,
                                              color: const Color(0xFF0F172A),
                                            ),
                                          ),
                                        ),
                                        if (isUnread)
                                          Container(
                                            width: 8,
                                            height: 8,
                                            decoration: const BoxDecoration(
                                              color: Color(0xFF5C9A24),
                                              shape: BoxShape.circle,
                                            ),
                                          ),
                                      ],
                                    ),
                                    if (alert.message.isNotEmpty) ...[
                                      const SizedBox(height: 4),
                                      Text(
                                        alert.message,
                                        style: const TextStyle(fontSize: 12, color: Color(0xFF64748B), height: 1.3),
                                      ),
                                    ],
                                    if (alert.createdAt.isNotEmpty) ...[
                                      const SizedBox(height: 8),
                                      Text(
                                        alert.createdAt,
                                        style: const TextStyle(fontSize: 10, color: Color(0xFF94A3B8)),
                                      ),
                                    ],
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    );
                  },
                ),
    );
  }
}

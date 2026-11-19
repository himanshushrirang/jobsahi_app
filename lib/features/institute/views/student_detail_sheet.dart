import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../../shared/widgets/common/top_snackbar.dart';
import '../models/institute_models.dart';
import '../services/institute_api_service.dart';
import 'add_student_screen.dart';

class StudentDetailSheet extends StatefulWidget {
  final InstituteStudent student;
  final VoidCallback? onUpdated;

  const StudentDetailSheet({super.key, required this.student, this.onUpdated});

  static Future<void> show(BuildContext context, {required InstituteStudent student, VoidCallback? onUpdated}) {
    return showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) => StudentDetailSheet(student: student, onUpdated: onUpdated),
    );
  }

  @override
  State<StudentDetailSheet> createState() => _StudentDetailSheetState();
}

class _StudentDetailSheetState extends State<StudentDetailSheet> {
  final InstituteApiService _apiService = InstituteApiService();
  StudentJourney? _journey;
  bool _isLoadingJourney = true;
  bool _isResending = false;

  @override
  void initState() {
    super.initState();
    _loadJourney();
  }

  Future<void> _loadJourney() async {
    final journey = await _apiService.getStudentJourney(widget.student.id);
    if (mounted) {
      setState(() {
        _journey = journey;
        _isLoadingJourney = false;
      });
    }
  }

  Future<void> _makePhoneCall(String phone) async {
    final uri = Uri.parse('tel:$phone');
    if (await canLaunchUrl(uri)) {
      await launchUrl(uri);
    }
  }

  Future<void> _sendEmail(String email) async {
    final uri = Uri.parse('mailto:$email');
    if (await canLaunchUrl(uri)) {
      await launchUrl(uri);
    }
  }

  Future<void> _resendCredentials() async {
    setState(() => _isResending = true);
    final success = await _apiService.resendStudentCredentials(widget.student.id);
    if (mounted) {
      setState(() => _isResending = false);
      if (success) {
        TopSnackBar.showSuccess(context, message: 'Credentials resent to ${widget.student.email}');
      } else {
        TopSnackBar.showError(context, message: 'Failed to resend credentials');
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final student = widget.student;
    final placementLabel = student.placementStatus.isNotEmpty ? student.placementStatus : 'Not Specified';
    final isPlaced = placementLabel.toLowerCase() == 'placed';

    return Container(
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      constraints: BoxConstraints(
        maxHeight: MediaQuery.of(context).size.height * 0.9,
      ),
      child: Column(
        children: [
          Center(
            child: Container(
              margin: const EdgeInsets.only(top: 12, bottom: 8),
              width: 40,
              height: 4,
              decoration: BoxDecoration(
                color: const Color(0xFFE2E8F0),
                borderRadius: BorderRadius.circular(2),
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text(
                  'Student Profile',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Color(0xFF0F172A)),
                ),
                Row(
                  children: [
                    IconButton(
                      icon: const Icon(Icons.edit_outlined, size: 20, color: Color(0xFF5C9A24)),
                      tooltip: 'Edit Student',
                      onPressed: () async {
                        Navigator.of(context).pop();
                        final res = await Navigator.of(context).push(
                          MaterialPageRoute(
                            builder: (_) => AddStudentScreen(student: student),
                          ),
                        );
                        if (res == true && widget.onUpdated != null) {
                          widget.onUpdated!();
                        }
                      },
                    ),
                    IconButton(
                      icon: const Icon(Icons.close, size: 20, color: Color(0xFF64748B)),
                      onPressed: () => Navigator.of(context).pop(),
                    ),
                  ],
                ),
              ],
            ),
          ),
          const Divider(height: 1, color: Color(0xFFF1F5F9)),
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      CircleAvatar(
                        radius: 30,
                        backgroundColor: const Color(0xFF5C9A24).withValues(alpha: 0.12),
                        child: Text(
                          student.name.isNotEmpty ? student.name[0].toUpperCase() : 'S',
                          style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: Color(0xFF5C9A24)),
                        ),
                      ),
                      const SizedBox(width: 14),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              student.name,
                              style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Color(0xFF1E293B)),
                            ),
                            if (student.rollNo.isNotEmpty) ...[
                              const SizedBox(height: 2),
                              Text(
                                'Roll No: ${student.rollNo}',
                                style: const TextStyle(fontSize: 12, color: Color(0xFF64748B), fontWeight: FontWeight.w600),
                              ),
                            ],
                            const SizedBox(height: 6),
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
                              decoration: BoxDecoration(
                                color: isPlaced ? const Color(0xFFDCFCE7) : const Color(0xFFF1F5F9),
                                borderRadius: BorderRadius.circular(10),
                              ),
                              child: Text(
                                placementLabel,
                                style: TextStyle(
                                  fontSize: 11,
                                  fontWeight: FontWeight.bold,
                                  color: isPlaced ? const Color(0xFF16A34A) : const Color(0xFF64748B),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  Row(
                    children: [
                      if (student.phone.isNotEmpty)
                        Expanded(
                          child: OutlinedButton.icon(
                            style: OutlinedButton.styleFrom(
                              foregroundColor: const Color(0xFF5C9A24),
                              side: const BorderSide(color: Color(0xFFDCFCE7)),
                              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                              padding: const EdgeInsets.symmetric(vertical: 10),
                            ),
                            icon: const Icon(Icons.phone, size: 16),
                            label: const Text('Call', style: TextStyle(fontWeight: FontWeight.bold)),
                            onPressed: () => _makePhoneCall(student.phone),
                          ),
                        ),
                      if (student.phone.isNotEmpty && student.email.isNotEmpty)
                        const SizedBox(width: 10),
                      if (student.email.isNotEmpty)
                        Expanded(
                          child: OutlinedButton.icon(
                            style: OutlinedButton.styleFrom(
                              foregroundColor: const Color(0xFF2563EB),
                              side: const BorderSide(color: Color(0xFFEFF6FF)),
                              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                              padding: const EdgeInsets.symmetric(vertical: 10),
                            ),
                            icon: const Icon(Icons.email, size: 16),
                            label: const Text('Email', style: TextStyle(fontWeight: FontWeight.bold)),
                            onPressed: () => _sendEmail(student.email),
                          ),
                        ),
                    ],
                  ),
                  const SizedBox(height: 20),
                  const Text(
                    'Academic Information',
                    style: TextStyle(fontSize: 13, fontWeight: FontWeight.bold, color: Color(0xFF64748B)),
                  ),
                  const SizedBox(height: 8),
                  Container(
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: const Color(0xFFF8FAFC),
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(color: const Color(0xFFE2E8F0)),
                    ),
                    child: Column(
                      children: [
                        _buildRow(Icons.account_tree_outlined, 'Department', student.department.isNotEmpty ? student.department : 'General'),
                        const Divider(height: 16, color: Color(0xFFE2E8F0)),
                        _buildRow(Icons.book_outlined, 'Course', student.course.isNotEmpty ? student.course : 'Undergraduate'),
                        const Divider(height: 16, color: Color(0xFFE2E8F0)),
                        _buildRow(Icons.calendar_today_outlined, 'Batch', student.batch.isNotEmpty ? student.batch : '2022-2026'),
                        if (student.cgpa.isNotEmpty) ...[
                          const Divider(height: 16, color: Color(0xFFE2E8F0)),
                          _buildRow(Icons.grade_outlined, 'CGPA / Percentage', student.cgpa),
                        ],
                        if (student.passingYear.isNotEmpty) ...[
                          const Divider(height: 16, color: Color(0xFFE2E8F0)),
                          _buildRow(Icons.flag_outlined, 'Graduation Year', student.passingYear),
                        ],
                        if (student.skills.isNotEmpty) ...[
                          const Divider(height: 16, color: Color(0xFFE2E8F0)),
                          _buildRow(Icons.stars_outlined, 'Skills', student.skills),
                        ],
                      ],
                    ),
                  ),
                  const SizedBox(height: 20),
                  const Text(
                    'Student Tracking & Activity',
                    style: TextStyle(fontSize: 13, fontWeight: FontWeight.bold, color: Color(0xFF64748B)),
                  ),
                  const SizedBox(height: 8),
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: const Color(0xFFF8FAFC),
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(color: const Color(0xFFE2E8F0)),
                    ),
                    child: _isLoadingJourney
                        ? const Center(child: Padding(padding: EdgeInsets.all(12), child: CircularProgressIndicator(color: Color(0xFF5C9A24), strokeWidth: 2)))
                        : Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  _buildStatPill('Job Apps', '${_journey?.jobApplications ?? 0}'),
                                  const SizedBox(width: 8),
                                  _buildStatPill('Drive Apps', '${_journey?.campusApplications ?? 0}'),
                                  const SizedBox(width: 8),
                                  _buildStatPill('Interviews', '${_journey?.interviews ?? 0}'),
                                  const SizedBox(width: 8),
                                  _buildStatPill('Offers', '${_journey?.placements ?? 0}'),
                                ],
                              ),
                              if (_journey?.milestones.isNotEmpty == true) ...[
                                const SizedBox(height: 14),
                                const Text(
                                  'Placement Milestones',
                                  style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: Color(0xFF334155)),
                                ),
                                const SizedBox(height: 8),
                                ..._journey!.milestones.map((m) {
                                  final isDone = m['done'] == true || m['status'] == 'completed';
                                  final label = (m['label'] ?? m['title'] ?? '').toString();
                                  final date = (m['date'] ?? '').toString();
                                  return Padding(
                                    padding: const EdgeInsets.only(bottom: 6),
                                    child: Row(
                                      children: [
                                        Icon(
                                          isDone ? Icons.check_circle : Icons.radio_button_unchecked,
                                          size: 16,
                                          color: isDone ? const Color(0xFF16A34A) : const Color(0xFF94A3B8),
                                        ),
                                        const SizedBox(width: 8),
                                        Expanded(
                                          child: Text(
                                            label,
                                            style: TextStyle(
                                              fontSize: 12,
                                              color: isDone ? const Color(0xFF0F172A) : const Color(0xFF64748B),
                                              fontWeight: isDone ? FontWeight.w600 : FontWeight.normal,
                                            ),
                                          ),
                                        ),
                                        if (date.isNotEmpty)
                                          Text(date, style: const TextStyle(fontSize: 11, color: Color(0xFF94A3B8))),
                                      ],
                                    ),
                                  );
                                }),
                              ],
                            ],
                          ),
                  ),
                  const SizedBox(height: 20),
                  const Text(
                    'Portal Access & Credentials',
                    style: TextStyle(fontSize: 13, fontWeight: FontWeight.bold, color: Color(0xFF64748B)),
                  ),
                  const SizedBox(height: 8),
                  Container(
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: const Color(0xFFF8FAFC),
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(color: const Color(0xFFE2E8F0)),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Send password reset and login link directly to student\'s registered mobile / email.',
                          style: TextStyle(fontSize: 12, color: Color(0xFF64748B)),
                        ),
                        const SizedBox(height: 12),
                        SizedBox(
                          width: double.infinity,
                          child: ElevatedButton.icon(
                            style: ElevatedButton.styleFrom(
                              backgroundColor: const Color(0xFF5C9A24),
                              foregroundColor: Colors.white,
                              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                              padding: const EdgeInsets.symmetric(vertical: 11),
                            ),
                            icon: _isResending
                                ? const SizedBox(height: 14, width: 14, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white))
                                : const Icon(Icons.send_outlined, size: 16),
                            label: const Text('Resend Login Credentials', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13)),
                            onPressed: _isResending ? null : _resendCredentials,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStatPill(String title, String val) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 8),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(8),
          border: Border.all(color: const Color(0xFFE2E8F0)),
        ),
        child: Column(
          children: [
            Text(val, style: const TextStyle(fontSize: 14, fontWeight: FontWeight.bold, color: Color(0xFF5C9A24))),
            const SizedBox(height: 2),
            Text(title, style: const TextStyle(fontSize: 10, color: Color(0xFF64748B))),
          ],
        ),
      ),
    );
  }

  Widget _buildRow(IconData icon, String label, String value) {
    return Row(
      children: [
        Icon(icon, size: 16, color: const Color(0xFF94A3B8)),
        const SizedBox(width: 10),
        Text(
          '$label: ',
          style: const TextStyle(fontSize: 12, color: Color(0xFF64748B), fontWeight: FontWeight.w500),
        ),
        Expanded(
          child: Text(
            value,
            textAlign: TextAlign.end,
            style: const TextStyle(fontSize: 12, color: Color(0xFF1E293B), fontWeight: FontWeight.bold),
          ),
        ),
      ],
    );
  }
}

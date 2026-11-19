import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';
import '../models/recruiter_models.dart';
import '../services/recruiter_api_service.dart';
import 'schedule_interview_screen.dart';

class CandidateDetailSheet extends StatefulWidget {
  final RecruiterApplicant candidate;
  final Function(RecruiterApplicant updated)? onStatusUpdated;

  const CandidateDetailSheet({
    super.key,
    required this.candidate,
    this.onStatusUpdated,
  });

  static Future<void> show(
    BuildContext context, {
    required RecruiterApplicant candidate,
    Function(RecruiterApplicant updated)? onStatusUpdated,
  }) {
    return showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) => CandidateDetailSheet(
        candidate: candidate,
        onStatusUpdated: onStatusUpdated,
      ),
    );
  }

  @override
  State<CandidateDetailSheet> createState() => _CandidateDetailSheetState();
}

class _CandidateDetailSheetState extends State<CandidateDetailSheet> {
  final RecruiterApiService _apiService = RecruiterApiService();
  late RecruiterApplicant _currentCandidate;
  bool _isUpdatingStatus = false;

  @override
  void initState() {
    super.initState();
    _currentCandidate = widget.candidate;
  }

  Future<void> _updateStatus(String newStatus) async {
    if (_isUpdatingStatus) return;
    setState(() => _isUpdatingStatus = true);

    final success = await _apiService.updateApplicationStatus(
      applicationId: _currentCandidate.applicationId,
      status: newStatus,
    );

    if (mounted) {
      setState(() => _isUpdatingStatus = false);
      if (success) {
        final updated = _currentCandidate.copyWith(status: newStatus);
        setState(() => _currentCandidate = updated);
        widget.onStatusUpdated?.call(updated);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Status updated to $newStatus'),
            backgroundColor: const Color(0xFF5C9A24),
          ),
        );
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Failed to update status. Please try again.'),
            backgroundColor: Color(0xFFEF4444),
          ),
        );
      }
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

  Future<void> _openResume(String url) async {
    if (url.isEmpty) return;
    final uri = Uri.parse(url);
    if (await canLaunchUrl(uri)) {
      await launchUrl(uri, mode: LaunchMode.externalApplication);
    } else {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Could not open resume document')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final candidate = _currentCandidate;

    return Container(
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      constraints: BoxConstraints(
        maxHeight: MediaQuery.of(context).size.height * 0.88,
      ),
      child: Column(
        children: [
          // Drag handle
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

          // Header
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text(
                  'Candidate Profile',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Color(0xFF0F172A)),
                ),
                IconButton(
                  icon: const Icon(Icons.close, size: 20, color: Color(0xFF64748B)),
                  onPressed: () => Navigator.of(context).pop(),
                ),
              ],
            ),
          ),
          const Divider(height: 1, color: Color(0xFFF1F5F9)),

          // Scrollable Profile Content
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Candidate Main Info Card
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      CircleAvatar(
                        radius: 30,
                        backgroundColor: const Color(0xFF5C9A24).withOpacity(0.14),
                        child: Text(
                          candidate.name.isNotEmpty ? candidate.name[0].toUpperCase() : 'C',
                          style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: Color(0xFF5C9A24)),
                        ),
                      ),
                      const SizedBox(width: 14),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              candidate.name,
                              style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Color(0xFF1E293B)),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              candidate.jobTitle,
                              style: const TextStyle(fontSize: 13, color: Color(0xFF64748B), fontWeight: FontWeight.w500),
                            ),
                            const SizedBox(height: 8),
                            _buildStatusPill(candidate.status),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),

                  // Quick Action Contact Buttons
                  Row(
                    children: [
                      if (candidate.phone.isNotEmpty)
                        Expanded(
                          child: OutlinedButton.icon(
                            style: OutlinedButton.styleFrom(
                              foregroundColor: const Color(0xFF2563EB),
                              side: const BorderSide(color: Color(0xFFBFDBFE)),
                              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                              padding: const EdgeInsets.symmetric(vertical: 10),
                            ),
                            icon: const Icon(Icons.phone, size: 16),
                            label: const Text('Call', style: TextStyle(fontWeight: FontWeight.bold)),
                            onPressed: () => _makePhoneCall(candidate.phone),
                          ),
                        ),
                      if (candidate.phone.isNotEmpty && candidate.email.isNotEmpty)
                        const SizedBox(width: 10),
                      if (candidate.email.isNotEmpty)
                        Expanded(
                          child: OutlinedButton.icon(
                            style: OutlinedButton.styleFrom(
                              foregroundColor: const Color(0xFF059669),
                              side: const BorderSide(color: Color(0xFFA7F3D0)),
                              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                              padding: const EdgeInsets.symmetric(vertical: 10),
                            ),
                            icon: const Icon(Icons.email, size: 16),
                            label: const Text('Email', style: TextStyle(fontWeight: FontWeight.bold)),
                            onPressed: () => _sendEmail(candidate.email),
                          ),
                        ),
                    ],
                  ),
                  const SizedBox(height: 20),

                  // Status Progression Section
                  const Text(
                    'Application Stage',
                    style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold, color: Color(0xFF0F172A)),
                  ),
                  const SizedBox(height: 10),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      _buildStageChip('Shortlisted', const Color(0xFF2563EB)),
                      _buildStageChip('Selected', const Color(0xFF059669)),
                      _buildStageChip('Rejected', const Color(0xFFEF4444)),
                    ],
                  ),
                  const SizedBox(height: 24),

                  // Candidate Details Section
                  _buildSectionTitle('Academic & Professional Details'),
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
                        _buildDetailRow(Icons.history, 'Experience', candidate.experience.isNotEmpty ? candidate.experience : 'Fresher / Entry Level'),
                        const Divider(height: 16, color: Color(0xFFE2E8F0)),
                        _buildDetailRow(Icons.school_outlined, 'Education', candidate.education.isNotEmpty ? candidate.education : 'Graduate'),
                        if (candidate.cgpa.isNotEmpty) ...[
                          const Divider(height: 16, color: Color(0xFFE2E8F0)),
                          _buildDetailRow(Icons.grade_outlined, 'CGPA / Percentage', candidate.cgpa),
                        ],
                        if (candidate.location.isNotEmpty) ...[
                          const Divider(height: 16, color: Color(0xFFE2E8F0)),
                          _buildDetailRow(Icons.location_on_outlined, 'Location', candidate.location),
                        ],
                        if (candidate.appliedDate.isNotEmpty) ...[
                          const Divider(height: 16, color: Color(0xFFE2E8F0)),
                          _buildDetailRow(Icons.calendar_today_outlined, 'Applied Date', candidate.appliedDate),
                        ],
                      ],
                    ),
                  ),
                  const SizedBox(height: 20),

                  // Skills Section
                  if (candidate.skills.isNotEmpty) ...[
                    _buildSectionTitle('Key Skills'),
                    const SizedBox(height: 8),
                    Wrap(
                      spacing: 6,
                      runSpacing: 6,
                      children: candidate.skills.map((skill) {
                        return Container(
                          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                          decoration: BoxDecoration(
                            color: const Color(0xFFF1F5F9),
                            borderRadius: BorderRadius.circular(8),
                            border: Border.all(color: const Color(0xFFE2E8F0)),
                          ),
                          child: Text(
                            skill,
                            style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w500, color: Color(0xFF334155)),
                          ),
                        );
                      }).toList(),
                    ),
                    const SizedBox(height: 20),
                  ],

                  // Resume Section
                  if (candidate.resumeUrl.isNotEmpty) ...[
                    _buildSectionTitle('Candidate Resume / CV'),
                    const SizedBox(height: 8),
                    InkWell(
                      onTap: () => _openResume(candidate.resumeUrl),
                      borderRadius: BorderRadius.circular(12),
                      child: Container(
                        padding: const EdgeInsets.all(14),
                        decoration: BoxDecoration(
                          color: const Color(0xFFEFF6FF),
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(color: const Color(0xFFBFDBFE)),
                        ),
                        child: Row(
                          children: [
                            Container(
                              padding: const EdgeInsets.all(8),
                              decoration: BoxDecoration(
                                color: const Color(0xFF2563EB).withOpacity(0.12),
                                shape: BoxShape.circle,
                              ),
                              child: const Icon(Icons.picture_as_pdf, color: Color(0xFF2563EB), size: 20),
                            ),
                            const SizedBox(width: 12),
                            const Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    'View Resume PDF',
                                    style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13, color: Color(0xFF1E3A8A)),
                                  ),
                                  Text(
                                    'Tap to preview candidate CV',
                                    style: TextStyle(fontSize: 11, color: Color(0xFF3B82F6)),
                                  ),
                                ],
                              ),
                            ),
                            const Icon(Icons.open_in_new, size: 18, color: Color(0xFF2563EB)),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 20),
                  ],
                ],
              ),
            ),
          ),

          // Bottom Action Bar
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.white,
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.05),
                  blurRadius: 10,
                  offset: const Offset(0, -3),
                ),
              ],
            ),
            child: SizedBox(
              width: double.infinity,
              height: 48,
              child: ElevatedButton.icon(
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF5C9A24),
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                  elevation: 0,
                ),
                icon: const Icon(Icons.calendar_month, size: 18),
                label: const Text(
                  'Schedule Interview',
                  style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold),
                ),
                onPressed: () async {
                  Navigator.of(context).pop();
                  final res = await ScheduleInterviewScreen.open(
                    context,
                    candidate: candidate,
                  );
                  if (res == true && mounted) {
                    widget.onStatusUpdated?.call(candidate.copyWith(status: 'Interview Scheduled'));
                  }
                },
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStatusPill(String status) {
    Color bg = const Color(0xFFF1F5F9);
    Color text = const Color(0xFF475569);

    final s = status.toLowerCase();
    if (s.contains('shortlist')) {
      bg = const Color(0xFFEFF6FF);
      text = const Color(0xFF2563EB);
    } else if (s.contains('interview')) {
      bg = const Color(0xFFF5F3FF);
      text = const Color(0xFF7C3AED);
    } else if (s.contains('select') || s.contains('hired')) {
      bg = const Color(0xFFDCFCE7);
      text = const Color(0xFF16A34A);
    } else if (s.contains('reject')) {
      bg = const Color(0xFFFEE2E2);
      text = const Color(0xFFDC2626);
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Text(
        status,
        style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: text),
      ),
    );
  }

  Widget _buildStageChip(String stage, Color color) {
    final isCurrent = _currentCandidate.status.toLowerCase() == stage.toLowerCase();

    return InkWell(
      onTap: _isUpdatingStatus ? null : () => _updateStatus(stage),
      borderRadius: BorderRadius.circular(8),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
        decoration: BoxDecoration(
          color: isCurrent ? color : color.withOpacity(0.08),
          borderRadius: BorderRadius.circular(8),
          border: Border.all(color: color.withOpacity(0.3)),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (isCurrent) ...[
              const Icon(Icons.check, size: 14, color: Colors.white),
              const SizedBox(width: 4),
            ],
            Text(
              stage,
              style: TextStyle(
                fontSize: 12,
                fontWeight: isCurrent ? FontWeight.bold : FontWeight.w600,
                color: isCurrent ? Colors.white : color,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSectionTitle(String title) {
    return Text(
      title,
      style: const TextStyle(fontSize: 13, fontWeight: FontWeight.bold, color: Color(0xFF64748B)),
    );
  }

  Widget _buildDetailRow(IconData icon, String label, String value) {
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

